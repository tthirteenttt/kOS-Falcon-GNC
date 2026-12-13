// ============================================================================
// Boostback Burn & RTLS Fast-Flip Guidance (boostback_guide.ks)
// ----------------------------------------------------------------------------
// 1. Raw body-frame full-authority CGT zenith-over-top flip (bypasses kOS
//    SteeringManager antipodal pitch/yaw singularity & TorquePI integral windup).
// 2. Predictive RealFuels spool-up early ignition (3.6 s lead for 3x Merlin 1D++
//    turbopump spin-up at <1% thrust) + automatic CGT FORE ullage settling.
// 3. Seamless TVC flip-arrest handover once SHIP:THRUST >= 250 kN, ignition-latch
//    protection, dead-reckoning between RK4 predictor ticks, and throttle ramp.
// ============================================================================

FUNCTION init_boostback_state {
    RETURN LEXICON(
        "INITIALIZED", FALSE,
        "AXIS", SHIP:NORTH:VECTOR,
        "DV_SINCE_PRED", V(0, 0, 0),
        "IGNITION_LATCHED", FALSE,
        "IGNITION_TIME", 0.0,
        "TVC_HANDED_OVER", FALSE,
        "ULLAGE_START_TIME", -1.0
    ).
}

// Query minimum RealFuels propellant stability among currently active ullage engines
FUNCTION get_active_engine_ullage_stability {
    LOCAL min_stab IS 1.0.
    FOR eng_item IN SHIP:ENGINES {
        IF eng_item:IGNITION AND eng_item:HASSUFFIX("ULLAGE") AND eng_item:HASSUFFIX("FUELSTABILITY") {
            IF eng_item:ULLAGE {
                SET min_stab TO MIN(min_stab, eng_item:FUELSTABILITY).
            }
        }
    }
    RETURN min_stab.
}

// Zero raw rotational and ullage channels cleanly before handing over to LOCK STEERING or exit
FUNCTION release_raw_flip_control {
    SET SHIP:CONTROL:PITCH TO 0.0.
    SET SHIP:CONTROL:YAW TO 0.0.
    SET SHIP:CONTROL:ROLL TO 0.0.
    SET SHIP:CONTROL:FORE TO 0.0.
}

// Full-authority CGT zenith-over-top flip & turbopump spool-up free-coast controller.
// Uses exact KSP/kOS left-handed body signs:
//   e_p = -(rot_vec * star), w_p = -(SHIP:ANGULARVEL * star)  [+PITCH = nose toward TOP]
//   e_y = +(rot_vec * top),  w_y = +(SHIP:ANGULARVEL * top)   [+YAW   = nose toward STAR]
//   w_r = -(SHIP:ANGULARVEL * fore)                           [+ROLL  = clockwise]
FUNCTION step_rtls_fast_flip {
    PARAMETER target_vec, bb_state, spool_phase, mode_ready, state_elapsed.

    LOCAL d_tgt IS safe_normalize(target_vec, -SHIP:VELOCITY:SURFACE).
    LOCAL f_cur IS SHIP:FACING:VECTOR.
    LOCAL t_cur IS SHIP:FACING:TOPVECTOR.
    LOCAL s_cur IS SHIP:FACING:STARVECTOR.
    LOCAL w_cur IS SHIP:ANGULARVEL.

    LOCAL err_deg IS VANG(f_cur, d_tgt).
    LOCAL err_rad IS err_deg * CONSTANT:DEGTORAD.

    // Zenith-guided rotation axis eliminates 180-deg antipodal ambiguity and guarantees
    // an upward flip over zenith (so early Merlin thrust always adds helpful upward loft).
    LOCAL raw_ax IS VCRS(f_cur, d_tgt).
    LOCAL zen_ax IS VCRS(SHIP:UP:VECTOR, d_tgt).
    LOCAL rot_ax IS safe_normalize(raw_ax, safe_normalize(zen_ax, t_cur)).
    IF err_deg > 110.0 {
        SET rot_ax TO safe_normalize(raw_ax + safe_normalize(zen_ax, t_cur) * 0.55, safe_normalize(zen_ax, t_cur)).
    }
    LOCAL rot_vec IS rot_ax * err_rad.

    LOCAL e_p IS -(rot_vec * s_cur).
    LOCAL e_y IS +(rot_vec * t_cur).
    LOCAL e_mag IS SQRT(e_p * e_p + e_y * e_y).
    LOCAL dir_p IS 0.0.
    LOCAL dir_y IS 0.0.
    IF e_mag > 0.0001 {
        SET dir_p TO e_p / e_mag.
        SET dir_y TO e_y / e_mag.
    }

    LOCAL w_p IS -(w_cur * s_cur).
    LOCAL w_y IS +(w_cur * t_cur).
    LOCAL w_r IS -(w_cur * f_cur).
    LOCAL w_close IS w_p * dir_p + w_y * dir_y.
    LOCAL w_close_deg IS w_close * CONSTANT:RADTODEG.
    LOCAL py_rate_deg IS SQRT(w_p * w_p + w_y * w_y) * CONSTANT:RADTODEG.
    LOCAL perp_p IS w_p - w_close * dir_p.
    LOCAL perp_y IS w_y - w_close * dir_y.

    // Tuned SpaceX RTLS flip parameters (calibrated to 3x Merlin 1D++ 3.64 s RF spool curve)
    LOCAL om_cap_deg IS 16.0.
    LOCAL om_cap_rad IS om_cap_deg * CONSTANT:DEGTORAD.
    LOCAL spool_lead_s IS 3.6.
    LOCAL capture_deg IS 20.0.

    LOCAL u_along IS 0.0.
    LOCAL u_fore IS 0.0.
    LOCAL trigger_ign IS FALSE.
    LOCAL fuel_stab IS get_active_engine_ullage_stability().

    IF NOT spool_phase {
        // Phase A: Pre-ignition full-power flip + predictive spool-up trigger
        LOCAL pred_err IS err_deg - w_close_deg * spool_lead_s.
        LOCAL want_ign_soon IS (
            (err_deg <= 115.0 AND w_close_deg > 2.0 AND (err_deg - w_close_deg * (spool_lead_s + 2.0)) <= capture_deg) OR
            (err_deg <= capture_deg + 18.0)
        ).
        IF mode_ready AND want_ign_soon AND fuel_stab < 0.98 {
            SET u_fore TO 1.0.
            IF bb_state["ULLAGE_START_TIME"] < 0.0 {
                SET bb_state["ULLAGE_START_TIME"] TO TIME:SECONDS.
            }
        }
        LOCAL ull_ready IS (fuel_stab >= 0.96).
        IF NOT ull_ready AND bb_state["ULLAGE_START_TIME"] >= 0.0 {
            IF (TIME:SECONDS - bb_state["ULLAGE_START_TIME"]) >= 2.8 {
                SET ull_ready TO TRUE.
            }
        }

        LOCAL want_ign_now IS mode_ready AND state_elapsed > 0.8 AND (
            (err_deg <= 95.0 AND w_close_deg > 2.0 AND pred_err <= capture_deg) OR
            (err_deg <= capture_deg + 10.0 AND py_rate_deg < 20.0)
        ).

        IF want_ign_now AND ull_ready {
            SET trigger_ign TO TRUE.
        }

        // Bang-coast angular-rate profile: accelerate at 100% CGT up to 16 deg/s then free-coast;
        // fallback pure-RCS sqrt braking ONLY if below 35 deg without ignition (e.g. waiting ullage).
        LOCAL tgt_w IS om_cap_rad.
        IF err_deg <= 35.0 AND NOT trigger_ign {
            SET tgt_w TO MIN(om_cap_rad, SQRT(MAX(0.0, 2.0 * 0.015 * e_mag))).
        }
        LOCAL dw IS tgt_w - w_close.
        LOCAL dw_hi IS 0.7 * CONSTANT:DEGTORAD.
        LOCAL dw_db IS 0.3 * CONSTANT:DEGTORAD.
        IF ABS(dw) > dw_hi {
            SET u_along TO CHOOSE 1.0 IF dw > 0.0 ELSE -1.0.
        } ELSE IF ABS(dw) > dw_db {
            SET u_along TO dw / dw_hi.
        } ELSE {
            SET u_along TO 0.0.
        }
    } ELSE {
        // Phase B: Turbopump spinning up (SHIP:THRUST < 250 kN) -> FREE INERTIAL COAST!
        // Keep FORE ullage active only until main thrust exceeds 50 kN (~0.5 m/s^2 self-settling).
        IF SHIP:THRUST < 50.0 AND fuel_stab < 0.98 {
            SET u_fore TO 1.0.
        }
        LOCAL burn_el IS 0.0.
        IF bb_state["IGNITION_LATCHED"] {
            SET burn_el TO MAX(0.0, TIME:SECONDS - bb_state["IGNITION_TIME"]).
        }
        LOCAL t_rem_spool IS MAX(0.0, spool_lead_s - burn_el).
        LOCAL pred_zero IS err_deg - w_close_deg * t_rem_spool.
        IF pred_zero < 4.0 AND w_close_deg > 5.0 {
            SET u_along TO -1.0.
        } ELSE IF w_close_deg < (om_cap_deg - 1.0) AND err_deg > 42.0 {
            SET u_along TO 1.0.
        } ELSE {
            SET u_along TO 0.0.
        }
    }

    LOCAL perp_gain IS 2.0 * CONSTANT:DEGTORAD.
    LOCAL perp_db IS 0.6 * CONSTANT:DEGTORAD.
    IF spool_phase {
        SET perp_gain TO 2.5 * CONSTANT:DEGTORAD.
        SET perp_db TO 0.9 * CONSTANT:DEGTORAD.
    }
    LOCAL damp_p IS 0.0.
    LOCAL damp_y IS 0.0.
    IF ABS(perp_p) > perp_db { SET damp_p TO -perp_p / perp_gain. }
    IF ABS(perp_y) > perp_db { SET damp_y TO -perp_y / perp_gain. }

    LOCAL u_p IS clamp(u_along * dir_p + damp_p, -1.0, 1.0).
    LOCAL u_y IS clamp(u_along * dir_y + damp_y, -1.0, 1.0).
    LOCAL u_r IS 0.0.
    IF ABS(w_r) > (2.0 * CONSTANT:DEGTORAD) {
        SET u_r TO clamp(-w_r / (5.0 * CONSTANT:DEGTORAD), -0.5, 0.5).
    }

    SET SHIP:CONTROL:PITCH TO u_p.
    SET SHIP:CONTROL:YAW TO u_y.
    SET SHIP:CONTROL:ROLL TO u_r.
    SET SHIP:CONTROL:FORE TO u_fore.

    RETURN LEXICON(
        "TRIGGER_IGN", trigger_ign,
        "ERR_DEG", err_deg,
        "W_CLOSE_DEG", w_close_deg,
        "PY_RATE_DEG", py_rate_deg,
        "FUEL_STAB", fuel_stab
    ).
}

FUNCTION update_boostback_dead_reckoning {
    PARAMETER bb_state, dt, pred_flight_time.

    IF SHIP:THRUST > 1.0 {
        LOCAL a_thrust IS (SHIP:THRUST / MAX(SHIP:MASS, 1.0)) * SHIP:FACING:VECTOR.
        LOCAL a_horiz IS vxcl(SHIP:UP:VECTOR, a_thrust).
        SET bb_state["DV_SINCE_PRED"] TO bb_state["DV_SINCE_PRED"] + a_horiz * dt.
    }
    LOCAL eff_time IS MAX(60.0, pred_flight_time) * 0.72.
    RETURN bb_state["DV_SINCE_PRED"] * eff_time.
}

FUNCTION step_boostback_guidance {
    PARAMETER target_geo, pred_geo, pred_flight_time, dt, bb_state, early_ign_armed IS FALSE.

    LOCAL up_vec IS SHIP:UP:VECTOR.
    LOCAL dr_reckon IS update_boostback_dead_reckoning(bb_state, dt, pred_flight_time).

    LOCAL est_pred_pos IS pred_geo:POSITION + dr_reckon.
    LOCAL raw_miss IS target_geo:POSITION - est_pred_pos.
    LOCAL horiz_miss IS vxcl(up_vec, raw_miss).

    IF NOT bb_state["INITIALIZED"] AND horiz_miss:MAG > 100.0 {
        SET bb_state["AXIS"] TO horiz_miss:NORMALIZED.
        SET bb_state["INITIALIZED"] TO TRUE.
    }
    LOCAL u_bb IS safe_normalize(vxcl(up_vec, bb_state["AXIS"]), SHIP:NORTH:VECTOR).
    SET bb_state["AXIS"] TO u_bb.

    LOCAL range_lead IS compute_hoverslam_range_lead().
    LOCAL total_horiz_miss IS horiz_miss + u_bb * range_lead.

    LOCAL e_lon IS total_horiz_miss * u_bb.
    LOCAL e_cross_vec IS total_horiz_miss - (u_bb * e_lon).

    // Moderate cross-track gain with 2 km longitudinal floor prevents terminal whip
    LOCAL steer_horiz IS u_bb * MAX(2000.0, e_lon) + e_cross_vec * 2.0.
    LOCAL steer_vec IS safe_normalize(steer_horiz, u_bb).

    LOCAL att_err IS VANG(SHIP:FACING:VECTOR, steer_vec).
    LOCAL py_omega_deg_s IS vxcl(SHIP:FACING:VECTOR, SHIP:ANGULARVEL):MAG * (180.0 / CONSTANT:PI).

    // Latch ignition immediately when handed off from predictive RTLS fast-flip (att_err <= 95 deg),
    // or once aligned (< 32 deg, < 20 deg/s) for direct/fallback entry.
    IF NOT bb_state["IGNITION_LATCHED"] {
        IF (early_ign_armed AND att_err < 96.0) OR (att_err < 32.0 AND py_omega_deg_s < 20.0) {
            STEERINGMANAGER:RESETPIDS().
            SET bb_state["IGNITION_LATCHED"] TO TRUE.
            SET bb_state["IGNITION_TIME"] TO TIME:SECONDS.
            log_info("BOOSTBACK", "Ignition latched (att err " + ROUND(att_err, 1) + " deg, pyRate " + ROUND(py_omega_deg_s, 1) + " deg/s).").
        } ELSE {
            RETURN LEXICON(
                "STEER_VEC", steer_vec,
                "THROTTLE", 0.0,
                "CUTOFF", FALSE,
                "LON_ERR", e_lon,
                "CROSS_ERR", e_cross_vec:MAG
            ).
        }
    }

    // Never command 0.0 throttle before cutoff once latched (preserves RF ignition & TVC).
    // While turbopump spools (< 250 kN) or att_err > 28 deg, hold idle (0.05 -> 36.1% = 990 kN,
    // 1553 kN*m TVC arrest); smoothly ramp 0.05 -> 1.0 as TVC pulls att_err from 28 deg to 14 deg.
    LOCAL dist_throt IS 1.0.
    IF e_lon < 25000.0 {
        SET dist_throt TO clamp((e_lon - 3000.0) / 22000.0, 0.05, 1.0).
    }

    LOCAL align_throt IS 0.05.
    IF SHIP:THRUST >= 250.0 {
        IF att_err <= 14.0 {
            SET align_throt TO 1.0.
        } ELSE IF att_err < 28.0 {
            SET align_throt TO clamp(0.05 + ((28.0 - att_err) / 14.0) * 0.95, 0.05, 1.0).
        } ELSE {
            SET align_throt TO 0.05.
        }
    }
    LOCAL cmd_throt IS MIN(align_throt, dist_throt).

    LOCAL cutoff_reached IS (bb_state["INITIALIZED"] AND e_lon <= 0.0).

    RETURN LEXICON(
        "STEER_VEC", steer_vec,
        "THROTTLE", cmd_throt,
        "CUTOFF", cutoff_reached,
        "LON_ERR", e_lon,
        "CROSS_ERR", e_cross_vec:MAG
    ).
}

FUNCTION calculate_boostback_vector {
    PARAMETER target_geo, pred_geo.
    LOCAL horiz_miss IS vxcl(SHIP:UP:VECTOR, target_geo:POSITION - pred_geo:POSITION).
    RETURN safe_normalize(horiz_miss, -SHIP:VELOCITY:SURFACE).
}
