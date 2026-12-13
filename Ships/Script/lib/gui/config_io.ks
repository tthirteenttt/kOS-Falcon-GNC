// ============================================================================
// Mission Config Persistence & RTLS Pad Preset Loader (config_io.ks) v2.0
// ----------------------------------------------------------------------------
// Reads RTLS landing pads from 0:/config/LZ.txt and writes synchronized
// 0:/config/ascent_config.ks & 0:/config/recovery_config.ks cleanly.
// ============================================================================

FUNCTION parse_gui_scalar {
    PARAMETER raw_str, fallback_val.
    LOCAL sentinel IS -987654.321.
    LOCAL cleaned IS raw_str:TRIM.
    IF cleaned:LENGTH = 0 {
        RETURN LEXICON("OK", FALSE, "VAL", fallback_val).
    }
    LOCAL parsed IS cleaned:TONUMBER(sentinel).
    IF ABS(parsed - sentinel) < 0.0001 {
        RETURN LEXICON("OK", FALSE, "VAL", fallback_val).
    }
    RETURN LEXICON("OK", TRUE, "VAL", parsed).
}

FUNCTION bool_to_ks {
    PARAMETER b_val.
    IF b_val { RETURN "TRUE". }
    RETURN "FALSE".
}

FUNCTION ks_quote {
    PARAMETER s_val.
    LOCAL qt_ch IS CHAR(34).
    RETURN qt_ch + s_val + qt_ch.
}

FUNCTION ks_kv_num {
    PARAMETER indent_str, key_name, num_val, trailing_comma IS TRUE.
    LOCAL tail IS "".
    IF trailing_comma { SET tail TO ",". }
    RETURN indent_str + ks_quote(key_name) + ", " + num_val + tail.
}

FUNCTION ks_kv_str {
    PARAMETER indent_str, key_name, str_val, trailing_comma IS TRUE.
    LOCAL tail IS "".
    IF trailing_comma { SET tail TO ",". }
    RETURN indent_str + ks_quote(key_name) + ", " + ks_quote(str_val) + tail.
}

FUNCTION ks_kv_raw {
    PARAMETER indent_str, key_name, raw_expr, trailing_comma IS TRUE.
    LOCAL tail IS "".
    IF trailing_comma { SET tail TO ",". }
    RETURN indent_str + ks_quote(key_name) + ", " + raw_expr + tail.
}

// Parse 0:/config/LZ.txt (triplets: Name / Lat / Lng separated by blank lines)
FUNCTION load_rtls_lz_presets {
    LOCAL presets IS LIST().
    LOCAL lz_path IS "0:/config/LZ.txt".

    IF EXISTS(lz_path) {
        LOCAL raw_txt IS OPEN(lz_path):READALL:STRING.
        LOCAL raw_lines IS raw_txt:SPLIT(CHAR(10)).
        LOCAL non_empty IS LIST().
        FOR raw_ln IN raw_lines {
            LOCAL trimmed_ln IS raw_ln:REPLACE(CHAR(13), ""):TRIM.
            IF trimmed_ln:LENGTH > 0 {
                non_empty:ADD(trimmed_ln).
            }
        }
        LOCAL idx IS 0.
        UNTIL (idx + 2) >= non_empty:LENGTH {
            LOCAL nm IS non_empty[idx].
            LOCAL p_lat IS parse_gui_scalar(non_empty[idx + 1], 0.0).
            LOCAL p_lng IS parse_gui_scalar(non_empty[idx + 2], 0.0).
            IF p_lat["OK"] AND p_lng["OK"] {
                presets:ADD(LEXICON("NAME", nm, "LAT", p_lat["VAL"], "LNG", p_lng["VAL"])).
                SET idx TO idx + 3.
            } ELSE {
                SET idx TO idx + 1.
            }
        }
    }

    IF presets:LENGTH = 0 {
        presets:ADD(LEXICON("NAME", "LZ-1",  "LAT", 28.4858012, "LNG", -80.5429930)).
        presets:ADD(LEXICON("NAME", "LZ-2",  "LAT", 28.4878105, "LNG", -80.5448984)).
        presets:ADD(LEXICON("NAME", "LZ-40", "LAT", 28.5646939, "LNG", -80.5750705)).
        presets:ADD(LEXICON("NAME", "LZ-4",  "LAT", 34.6326990, "LNG", -120.6154840)).
    }
    RETURN presets.
}

FUNCTION write_ascent_config_file {
    PARAMETER asc_cfg.

    LOCAL out_p IS "0:/config/ascent_config.ks".
    IF EXISTS(out_p) { DELETEPATH(out_p). }

    LOCAL o IS asc_cfg["TARGET_ORBIT"].
    LOCAL p IS asc_cfg["ASCENT_PROFILE"].
    LOCAL s IS asc_cfg["STAGING"].
    LOCAL u IS asc_cfg["UPEG"].

    LOCAL ls_val IS "AUTO".
    IF p:HASKEY("LAUNCH_SOUTH") { SET ls_val TO p["LAUNCH_SOUTH"]. }
    LOCAL launch_south_expr IS ks_quote("AUTO").
    IF ls_val:ISTYPE("Boolean") {
        SET launch_south_expr TO bool_to_ks(ls_val).
    } ELSE {
        LOCAL ls_raw IS "" + ls_val.
        LOCAL ls_up IS ls_raw:TOUPPER.
        IF ls_up = "TRUE" OR ls_up = "SOUTH" {
            SET launch_south_expr TO "TRUE".
        } ELSE IF ls_up = "FALSE" OR ls_up = "NORTH" {
            SET launch_south_expr TO "FALSE".
        } ELSE IF ls_up = "NEAREST" {
            SET launch_south_expr TO ks_quote("NEAREST").
        } ELSE {
            SET launch_south_expr TO ks_quote("AUTO").
        }
    }

    LOCAL i4 IS "    ".
    LOCAL i8 IS "        ".

    LOG "// ============================================================================" TO out_p.
    LOG "// Ascent & Upper-Stage UPEG Guidance Configuration (ascent_config.ks)" TO out_p.
    LOG "// Auto-saved by Falcon GNC GUI v2.0 (100% compatible with CLI scripts)." TO out_p.
    LOG "// ============================================================================" TO out_p.
    LOG "SET ASCENT_CONFIG TO LEXICON(" TO out_p.
    LOG ks_kv_num(i4, "MECO_MASS", ROUND(asc_cfg["MECO_MASS"], 2)) TO out_p.
    LOG ks_kv_num(i4, "MIN_MECO_ALT", ROUND(asc_cfg["MIN_MECO_ALT"], 1)) TO out_p.
    LOG ks_kv_raw(i4, "TARGET_ORBIT", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "PERIAPSIS", ROUND(o["PERIAPSIS"], 1)) TO out_p.
    LOG ks_kv_num(i8, "APOAPSIS", ROUND(o["APOAPSIS"], 1)) TO out_p.
    LOG ks_kv_num(i8, "INCLINATION", ROUND(o["INCLINATION"], 3)) TO out_p.
    LOG ks_kv_str(i8, "LAN_MODE", o["LAN_MODE"]) TO out_p.
    LOG ks_kv_num(i8, "LAN", ROUND(o["LAN"], 3)) TO out_p.
    LOG ks_kv_num(i8, "LAN_LEAD_TIME", ROUND(o["LAN_LEAD_TIME"], 1)) TO out_p.
    LOG ks_kv_raw(i8, "AUTO_WARP", bool_to_ks(o["AUTO_WARP"]), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "ASCENT_PROFILE", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "PITCH_START_ALT", ROUND(p["PITCH_START_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "PITCH_END_ALT", ROUND(p["PITCH_END_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "TARGET_PITCH_END", ROUND(p["TARGET_PITCH_END"], 2)) TO out_p.
    LOG ks_kv_num(i8, "PITCH_CURVE_EXP", ROUND(p["PITCH_CURVE_EXP"], 3)) TO out_p.
    LOG ks_kv_num(i8, "MAX_AOA_DEG", ROUND(p["MAX_AOA_DEG"], 2)) TO out_p.
    LOG ks_kv_raw(i8, "AUTO_IGNITE", bool_to_ks(p["AUTO_IGNITE"])) TO out_p.
    LOG ks_kv_num(i8, "IGNITION_WAIT", ROUND(p["IGNITION_WAIT"], 2)) TO out_p.
    LOG ks_kv_raw(i8, "USE_TARGET_AZIMUTH", bool_to_ks(p["USE_TARGET_AZIMUTH"])) TO out_p.
    LOG ks_kv_num(i8, "MANUAL_AZIMUTH", ROUND(p["MANUAL_AZIMUTH"], 2)) TO out_p.
    LOG ks_kv_raw(i8, "LAUNCH_SOUTH", launch_south_expr, FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "STAGING", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "STAGE_MASS_DROP", ROUND(s["STAGE_MASS_DROP"], 1)) TO out_p.
    LOG ks_kv_num(i8, "UPPER_STAGE_MIN_MASS", ROUND(s["UPPER_STAGE_MIN_MASS"], 1)) TO out_p.
    LOG ks_kv_num(i8, "S2_CLEARANCE_WAIT", ROUND(s["S2_CLEARANCE_WAIT"], 2)) TO out_p.
    LOG ks_kv_raw(i8, "S2_IGNITION_STAGE", bool_to_ks(s["S2_IGNITION_STAGE"])) TO out_p.
    LOG ks_kv_num(i8, "S2_IGNITION_WAIT", ROUND(s["S2_IGNITION_WAIT"], 2)) TO out_p.
    LOG ks_kv_num(i8, "FAIRING_REMINDER_ALT", ROUND(s["FAIRING_REMINDER_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "STAGING_TIMEOUT", ROUND(s["STAGING_TIMEOUT"], 1), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "UPEG", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "MAX_BURN_TIME", ROUND(u["MAX_BURN_TIME"], 1), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_str(i4, "RECOVERY_MODE", asc_cfg["RECOVERY_MODE"]) TO out_p.
    LOG ks_kv_raw(i4, "FALLBACK_RESERVE_ON", bool_to_ks(asc_cfg["FALLBACK_RESERVE_ON"])) TO out_p.
    LOG ks_kv_num(i4, "MAX_ASCENT_TIME", ROUND(asc_cfg["MAX_ASCENT_TIME"], 1), FALSE) TO out_p.
    LOG ")." TO out_p.
}

FUNCTION write_recovery_config_file {
    PARAMETER rec_cfg, rec_mode, rtls_lat, rtls_lng, rtls_elev.

    LOCAL out_p IS "0:/config/recovery_config.ks".
    IF EXISTS(out_p) { DELETEPATH(out_p). }

    LOCAL st IS rec_cfg["STATE_THRESHOLDS"].
    LOCAL gd IS rec_cfg["GUIDANCE"].
    LOCAL pr IS rec_cfg["PREDICTOR"].
    LOCAL ae IS rec_cfg["AERO"].
    LOCAL la IS rec_cfg["LANDING_ATTITUDE"].
    LOCAL sm IS rec_cfg["STEERING_MANAGER"].
    LOCAL ac IS rec_cfg["ACTUATORS"].
    LOCAL sf IS rec_cfg["SAFETY"].
    LOCAL ap IS rec_cfg["ASDS_PROFILE"].
    LOCAL rp IS rec_cfg["RTLS_PROFILE"].

    LOCAL lat_expr IS "PREDICTED_ASDS_LAT".
    LOCAL lng_expr IS "PREDICTED_ASDS_LNG".
    LOCAL elev_val IS 0.0.
    IF rec_mode = "RTLS" {
        SET lat_expr TO "" + ROUND(rtls_lat, 7).
        SET lng_expr TO "" + ROUND(rtls_lng, 7).
        SET elev_val TO ROUND(rtls_elev, 2).
    }

    LOCAL i4 IS "    ".
    LOCAL i8 IS "        ".

    LOG "// ============================================================================" TO out_p.
    LOG "// Stage 1 Booster Recovery Guidance Configuration (recovery_config.ks)" TO out_p.
    LOG "// Auto-saved by Falcon GNC GUI v2.0 (100% compatible with CLI scripts)." TO out_p.
    LOG "// ============================================================================" TO out_p.
    LOG "RUNONCEPATH(" + ks_quote("0:/config/asds_predicted.ks") + ")." TO out_p.
    LOG "SET RECOVERY_CONFIG TO LEXICON(" TO out_p.
    LOG ks_kv_str(i4, "RECOVERY_MODE", rec_mode) TO out_p.
    LOG ks_kv_raw(i4, "LANDING_SITE", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_raw(i8, "LATITUDE", lat_expr) TO out_p.
    LOG ks_kv_raw(i8, "LONGITUDE", lng_expr) TO out_p.
    LOG ks_kv_num(i8, "ELEVATION", elev_val, FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_str(i4, "INITIAL_STATE", rec_cfg["INITIAL_STATE"]) TO out_p.
    LOG ks_kv_raw(i4, "STATE_THRESHOLDS", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "FLIP_MIN_ALT", ROUND(st["FLIP_MIN_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "COAST_MIN_ALT", ROUND(st["COAST_MIN_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "ENTRY_MIN_ALT", ROUND(st["ENTRY_MIN_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_MIN_ALT", ROUND(st["GLIDE_MIN_ALT"], 1), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "GUIDANCE", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "COAST_ENTRY_ALT", ROUND(gd["COAST_ENTRY_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "ENTRY_BURN_END_ALT", ROUND(gd["ENTRY_BURN_END_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "ENTRY_BURN_END_SPEED", ROUND(gd["ENTRY_BURN_END_SPEED"], 1)) TO out_p.
    LOG ks_kv_num(i8, "ENTRY_BURN_THROTTLE", ROUND(gd["ENTRY_BURN_THROTTLE"], 3)) TO out_p.
    LOG ks_kv_num(i8, "HOVERSLAM_MARGIN", ROUND(gd["HOVERSLAM_MARGIN"], 1)) TO out_p.
    LOG ks_kv_num(i8, "LANDING_THROTTLE_MAX", ROUND(gd["LANDING_THROTTLE_MAX"], 3)) TO out_p.
    LOG ks_kv_num(i8, "LEGS_DEPLOY_ALT", ROUND(gd["LEGS_DEPLOY_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "TOUCHDOWN_ALT", ROUND(gd["TOUCHDOWN_ALT"], 2), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "PREDICTOR", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "MAX_STEPS", ROUND(pr["MAX_STEPS"], 0)) TO out_p.
    LOG ks_kv_num(i8, "DT", ROUND(pr["DT"], 2)) TO out_p.
    LOG ks_kv_num(i8, "ATM_TOP", ROUND(pr["ATM_TOP"], 1)) TO out_p.
    LOG ks_kv_num(i8, "DRAG_CD", ROUND(pr["DRAG_CD"], 3)) TO out_p.
    LOG ks_kv_num(i8, "DRAG_AREA", ROUND(pr["DRAG_AREA"], 3)) TO out_p.
    LOG ks_kv_num(i8, "ROTATION_SIGN", ROUND(pr["ROTATION_SIGN"], 1)) TO out_p.
    LOG ks_kv_num(i8, "MIN_ALT", ROUND(pr["MIN_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "UPDATE_PERIOD", ROUND(pr["UPDATE_PERIOD"], 2), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "AERO", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "MAX_AOA_DEG", ROUND(ae["MAX_AOA_DEG"], 2)) TO out_p.
    LOG ks_kv_num(i8, "Q_SCALE_KPA", ROUND(ae["Q_SCALE_KPA"], 2)) TO out_p.
    LOG ks_kv_num(i8, "AUTH_MIN_M", ROUND(ae["AUTH_MIN_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "AUTH_MAX_M", ROUND(ae["AUTH_MAX_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "HANDOFF_OVERSHOOT_M", ROUND(ae["HANDOFF_OVERSHOOT_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "DOWN_KP", ROUND(ae["DOWN_KP"], 2)) TO out_p.
    LOG ks_kv_num(i8, "DOWN_KI", ROUND(ae["DOWN_KI"], 3)) TO out_p.
    LOG ks_kv_num(i8, "DOWN_KD", ROUND(ae["DOWN_KD"], 3)) TO out_p.
    LOG ks_kv_num(i8, "CROSS_KP", ROUND(ae["CROSS_KP"], 2)) TO out_p.
    LOG ks_kv_num(i8, "CROSS_KI", ROUND(ae["CROSS_KI"], 3)) TO out_p.
    LOG ks_kv_num(i8, "CROSS_KD", ROUND(ae["CROSS_KD"], 3)) TO out_p.
    LOG ks_kv_num(i8, "STEER_SLEW_ALPHA", ROUND(ae["STEER_SLEW_ALPHA"], 3)) TO out_p.
    LOG ks_kv_num(i8, "DEADBAND_M", ROUND(ae["DEADBAND_M"], 2)) TO out_p.
    LOG ks_kv_num(i8, "MIN_Q_FOR_GLIDE", ROUND(ae["MIN_Q_FOR_GLIDE"], 4)) TO out_p.
    LOG ks_kv_num(i8, "RCS_Q_CUTOFF", ROUND(ae["RCS_Q_CUTOFF"], 3), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "LANDING_ATTITUDE", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "CN_ALPHA_LAND", ROUND(la["CN_ALPHA_LAND"], 2)) TO out_p.
    LOG ks_kv_num(i8, "CD_POWERED", ROUND(la["CD_POWERED"], 3)) TO out_p.
    LOG ks_kv_num(i8, "MAX_TILT_DEG", ROUND(la["MAX_TILT_DEG"], 1)) TO out_p.
    LOG ks_kv_num(i8, "MAX_AOA_DEG", ROUND(la["MAX_AOA_DEG"], 1)) TO out_p.
    LOG ks_kv_num(i8, "POLARITY_MIN_ETA", ROUND(la["POLARITY_MIN_ETA"], 3)) TO out_p.
    LOG ks_kv_num(i8, "POLARITY_FULL_ETA", ROUND(la["POLARITY_FULL_ETA"], 3)) TO out_p.
    LOG ks_kv_num(i8, "ALIGN_GATE_ALT", ROUND(la["ALIGN_GATE_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "UPRIGHT_LOCK_ALT", ROUND(la["UPRIGHT_LOCK_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "VEL_TAU_S", ROUND(la["VEL_TAU_S"], 2)) TO out_p.
    LOG ks_kv_num(i8, "FLARE_TAU_S", ROUND(la["FLARE_TAU_S"], 2)) TO out_p.
    LOG ks_kv_num(i8, "HANDOFF_OVERSHOOT_M", ROUND(la["HANDOFF_OVERSHOOT_M"], 1), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "STEERING_MANAGER", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "MAX_STOPPING_TIME", ROUND(sm["MAX_STOPPING_TIME"], 2)) TO out_p.
    LOG ks_kv_num(i8, "PITCH_TS", ROUND(sm["PITCH_TS"], 2)) TO out_p.
    LOG ks_kv_num(i8, "YAW_TS", ROUND(sm["YAW_TS"], 2)) TO out_p.
    LOG ks_kv_num(i8, "ROLL_TS", ROUND(sm["ROLL_TS"], 2)) TO out_p.
    LOG ks_kv_num(i8, "PID_KD", ROUND(sm["PID_KD"], 2)) TO out_p.
    LOG ks_kv_num(i8, "TORQUE_EPSILON_MAX", ROUND(sm["TORQUE_EPSILON_MAX"], 4)) TO out_p.
    LOG ks_kv_num(i8, "ROLL_CONTROL_ANGLE_RANGE", ROUND(sm["ROLL_CONTROL_ANGLE_RANGE"], 1), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "ACTUATORS", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "ENGINE_MODE_AT_START", ROUND(ac["ENGINE_MODE_AT_START"], 0)) TO out_p.
    LOG ks_kv_str(i8, "GRIDFIN_EVENT_KEYWORD", ac["GRIDFIN_EVENT_KEYWORD"]) TO out_p.
    LOG ks_kv_str(i8, "GRIDFIN_PART_KEYWORD", ac["GRIDFIN_PART_KEYWORD"]) TO out_p.
    LOG ks_kv_str(i8, "LEG_PART_KEYWORD", ac["LEG_PART_KEYWORD"]) TO out_p.
    LOG ks_kv_str(i8, "LEG_EVENT_KEYWORD", ac["LEG_EVENT_KEYWORD"], FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "SAFETY", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "MAX_FLIGHT_TIME", ROUND(sf["MAX_FLIGHT_TIME"], 1)) TO out_p.
    LOG ks_kv_num(i8, "KOS_IPU", ROUND(sf["KOS_IPU"], 0)) TO out_p.
    LOG ks_kv_raw(i8, "RESTORE_IPU", bool_to_ks(sf["RESTORE_IPU"]), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOG ks_kv_raw(i4, "ASDS_PROFILE", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "DECK_ELEVATION", ROUND(ap["DECK_ELEVATION"], 2)) TO out_p.
    LOG ks_kv_num(i8, "COAST_ENTRY_ALT", ROUND(ap["COAST_ENTRY_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_MAX_ENTRY_ALT", ROUND(ap["EB_MAX_ENTRY_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_TARGET_END_ALT", ROUND(ap["EB_TARGET_END_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_WINDOW_BIAS", ROUND(ap["EB_WINDOW_BIAS"], 3)) TO out_p.
    LOG ks_kv_num(i8, "COAST_PITCH_DEG", ROUND(ap["COAST_PITCH_DEG"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_END_SPEED", ROUND(ap["EB_END_SPEED"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_MAX_SAFE_SPEED", ROUND(ap["EB_MAX_SAFE_SPEED"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_TAILOFF_TAU_S", ROUND(ap["EB_TAILOFF_TAU_S"], 2)) TO out_p.
    LOG ks_kv_num(i8, "EB_MIN_LANDING_PROP_T", ROUND(ap["EB_MIN_LANDING_PROP_T"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_RCS_Q_CUTOFF", ROUND(ap["GLIDE_RCS_Q_CUTOFF"], 3)) TO out_p.
    LOG ks_kv_raw(i8, "USE_AUTH_NORM", bool_to_ks(ap["USE_AUTH_NORM"])) TO out_p.
    LOG ks_kv_num(i8, "Q_SCALE_KPA", ROUND(ap["Q_SCALE_KPA"], 2)) TO out_p.
    LOG ks_kv_num(i8, "AUTH_MIN_M", ROUND(ap["AUTH_MIN_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "AUTH_MAX_M", ROUND(ap["AUTH_MAX_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "HANDOFF_OVERSHOOT_M", ROUND(ap["HANDOFF_OVERSHOOT_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_DOWN_KP", ROUND(ap["GLIDE_DOWN_KP"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_CROSS_KP", ROUND(ap["GLIDE_CROSS_KP"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_MAX_AOA", ROUND(ap["GLIDE_MAX_AOA"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_PRED_DT", ROUND(ap["GLIDE_PRED_DT"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_PRED_STEPS", ROUND(ap["GLIDE_PRED_STEPS"], 0), FALSE) TO out_p.
    LOG "    )," TO out_p.
    LOCAL rp_max_alt IS 64000.0.
    IF rp:HASKEY("EB_MAX_ENTRY_ALT") { SET rp_max_alt TO rp["EB_MAX_ENTRY_ALT"]. }
    LOCAL rp_tgt_alt IS 37500.0.
    IF rp:HASKEY("EB_TARGET_END_ALT") { SET rp_tgt_alt TO rp["EB_TARGET_END_ALT"]. }

    LOG ks_kv_raw(i4, "RTLS_PROFILE", "LEXICON(", FALSE) TO out_p.
    LOG ks_kv_num(i8, "DECK_ELEVATION", ROUND(rp["DECK_ELEVATION"], 2)) TO out_p.
    LOG ks_kv_num(i8, "COAST_ENTRY_ALT", ROUND(rp["COAST_ENTRY_ALT"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_MAX_ENTRY_ALT", ROUND(rp_max_alt, 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_TARGET_END_ALT", ROUND(rp_tgt_alt, 1)) TO out_p.
    LOG ks_kv_num(i8, "COAST_PITCH_DEG", ROUND(rp["COAST_PITCH_DEG"], 1)) TO out_p.
    LOG ks_kv_num(i8, "BB_AIM_EB_END_SPEED", ROUND(rp["BB_AIM_EB_END_SPEED"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_END_SPEED", ROUND(rp["EB_END_SPEED"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_MAX_SAFE_SPEED", ROUND(rp["EB_MAX_SAFE_SPEED"], 1)) TO out_p.
    LOG ks_kv_num(i8, "EB_TAILOFF_TAU_S", ROUND(rp["EB_TAILOFF_TAU_S"], 2)) TO out_p.
    LOG ks_kv_num(i8, "EB_MIN_LANDING_PROP_T", ROUND(rp["EB_MIN_LANDING_PROP_T"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_RCS_Q_CUTOFF", ROUND(rp["GLIDE_RCS_Q_CUTOFF"], 3)) TO out_p.
    LOG ks_kv_raw(i8, "USE_AUTH_NORM", bool_to_ks(rp["USE_AUTH_NORM"])) TO out_p.
    LOG ks_kv_num(i8, "Q_SCALE_KPA", ROUND(rp["Q_SCALE_KPA"], 2)) TO out_p.
    LOG ks_kv_num(i8, "AUTH_MIN_M", ROUND(rp["AUTH_MIN_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "AUTH_MAX_M", ROUND(rp["AUTH_MAX_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "HANDOFF_OVERSHOOT_M", ROUND(rp["HANDOFF_OVERSHOOT_M"], 1)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_DOWN_KP", ROUND(rp["GLIDE_DOWN_KP"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_CROSS_KP", ROUND(rp["GLIDE_CROSS_KP"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_MAX_AOA", ROUND(rp["GLIDE_MAX_AOA"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_PRED_DT", ROUND(rp["GLIDE_PRED_DT"], 2)) TO out_p.
    LOG ks_kv_num(i8, "GLIDE_PRED_STEPS", ROUND(rp["GLIDE_PRED_STEPS"], 0), FALSE) TO out_p.
    LOG "    )" TO out_p.
    LOG ")." TO out_p.
}

FUNCTION write_asds_predicted_file {
    PARAMETER lat_deg, lng_deg.
    LOCAL out_p IS "0:/config/asds_predicted.ks".
    IF EXISTS(out_p) { DELETEPATH(out_p). }
    LOG "// Auto-generated by estimate.ks (RK4 Trajectory Predictor)" TO out_p.
    LOG "GLOBAL PREDICTED_ASDS_LAT IS " + ROUND(lat_deg, 6) + "." TO out_p.
    LOG "GLOBAL PREDICTED_ASDS_LNG IS " + ROUND(lng_deg, 6) + "." TO out_p.
}
