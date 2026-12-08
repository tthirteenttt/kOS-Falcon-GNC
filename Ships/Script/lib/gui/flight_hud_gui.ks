// ============================================================================
// Flight & Recovery Telemetry HUD + Event Log Drawer (flight_hud_gui.ks) v2.0.2
// ----------------------------------------------------------------------------
// Telemetry bar layout:
//   * Stage 1 Ascent & Recovery (856 px):
//       [ALTITUDE ring] [SPEED ring] [PREV - CUR - NEXT / T+ Clock] [MASS ring] [9-ENG OCTAWEB]
//   * Stage 2 Orbital Insertion (636 px, symmetrical):
//       [ALTITUDE ring] [PREV - CUR - NEXT / T+ Clock] [SPEED ring]
// Below the telemetry bar sits a collapsible GNC Console Drawer showing detailed
// FSM phase, V-SPD / H-SPD / PROP / T-GO, throttle bar, context badge, and
// 4-line color-coded event log.
// ============================================================================

RUNONCEPATH("0:/lib/gui/gui_skin.ks").

GLOBAL ACTIVE_HUD_GUI IS FALSE.

FUNCTION format_mission_clock {
    PARAMETER met_sec.
    RETURN sx_format_clock("T+ ", met_sec, FALSE).
}

FUNCTION format_countdown_clock {
    PARAMETER rem_sec.
    RETURN sx_format_clock("T- ", rem_sec, TRUE).
}

FUNCTION resolve_spacex_timeline {
    PARAMETER fsm_phase, mode_str, radar_alt.

    IF fsm_phase = "ST_LAN_WAIT" {
        RETURN LIST("STARTUP", "LAN WAIT", "LIFTOFF").
    }

    IF mode_str = "UPEG-S2" {
        IF fsm_phase = "ST_S2_CLEARANCE" {
            RETURN LIST("MECO", "STAGE SEP", "SES-1").
        }
        IF fsm_phase = "ST_SECO_SETTLE" {
            RETURN LIST("ORBIT BURN", "SECO", "ORBIT").
        }
        IF radar_alt < 91000.0 {
            RETURN LIST("STAGE SEP", "SES-1", "FAIRING").
        }
        RETURN LIST("FAIRING", "ORBIT BURN", "SECO").
    }

    IF mode_str = "ASCENT-S1" {
        IF fsm_phase = "ST_PRELAUNCH" {
            RETURN LIST("STARTUP", "PRELAUNCH", "LIFTOFF").
        }
        IF fsm_phase = "ST_ASCENT_VERTICAL" {
            RETURN LIST("STARTUP", "LIFTOFF", "MAX-Q").
        }
        IF fsm_phase = "ST_ASCENT_GRAVITY_TURN" {
            IF radar_alt < 22000.0 {
                RETURN LIST("LIFTOFF", "MAX-Q", "MECO").
            }
            RETURN LIST("MAX-Q", "ASCENT", "MECO").
        }
        IF fsm_phase = "ST_WAIT_STAGING" {
            RETURN LIST("MECO", "STAGE SEP", "SES-1").
        }
        RETURN LIST("STARTUP", "ASCENT", "MECO").
    }

    // Stage 1 Booster Recovery (ASDS / RTLS)
    IF fsm_phase = "ST_FLIP" {
        IF mode_str = "RTLS" { RETURN LIST("STAGE SEP", "FLIP", "BOOSTBACK"). }
        RETURN LIST("STAGE SEP", "FLIP", "COAST").
    }
    IF fsm_phase = "ST_BOOSTBACK" {
        RETURN LIST("FLIP", "BOOSTBACK", "COAST").
    }
    IF fsm_phase = "ST_COAST" {
        IF mode_str = "RTLS" { RETURN LIST("BOOSTBACK", "COAST", "ENTRY BURN"). }
        RETURN LIST("FLIP", "COAST", "ENTRY BURN").
    }
    IF fsm_phase = "ST_ENTRY_BURN" {
        RETURN LIST("COAST", "ENTRY BURN", "AERO GLIDE").
    }
    IF fsm_phase = "ST_AERO_GLIDE" {
        RETURN LIST("ENTRY BURN", "AERO GLIDE", "LANDING").
    }
    IF fsm_phase = "ST_LANDING_BURN" {
        RETURN LIST("AERO GLIDE", "LANDING", "TOUCHDOWN").
    }
    RETURN LIST("LANDING", "LANDED", "COMPLETE").
}

FUNCTION detect_s1_engine_lit_count {
    LOCAL cur_thr IS SHIP:THRUST.
    IF cur_thr < 40.0 { RETURN 0. }
    IF cur_thr > 3200.0 { RETURN 9. }
    IF cur_thr > 1050.0 { RETURN 3. }
    RETURN 1.
}

FUNCTION create_flight_hud_gui {
    PARAMETER header_title IS "FALCON 9 GNC", init_mode IS "ASCENT-S1".

    LOCAL win IS GUI(856).
    sx_apply_skin(win).
    SET win:STYLE:NORMAL:BG TO "assets/gui/webcast_bg".
    SET win:STYLE:ON:BG TO "assets/gui/webcast_bg".
    sx_set_rect(win:STYLE:PADDING, 12, 12, 10, 10).
    SET win:X TO 180.
    SET win:Y TO 520.

    LOCAL hud IS LEXICON(
        "WIN", win,
        "MINIMIZED", FALSE,
        "DRAWER_OPEN", TRUE,
        "IS_S2_LAYOUT", FALSE,
        "ENG_STATE", -1,
        "ABORT_REQ", FALSE,
        "LOG_LINES", LIST(),
        "CTX_LEVEL", ""
    ).

    // ---- Compact Top Header Strip ----
    LOCAL hdr IS win:ADDHLAYOUT().
    sx_lbl(hdr, "<b>" + header_title + "</b>", 13, sx_col_white(), "LEFT").
    LOCAL lbl_mode IS sx_lbl(hdr, init_mode, 12, sx_col_cyan(), "RIGHT").
    LOCAL btn_drawer IS sx_btn(hdr, "GNC LOG", "DEFAULT", 78, 22, 11).
    LOCAL btn_min IS sx_btn(hdr, "_", "DEFAULT", 26, 22, 12).

    // ---- Main Webcast Body Container ----
    LOCAL hud_body IS win:ADDVLAYOUT().

    // ========================================================================
    // SPACEX WIDE WEBCAST TELEMETRY BAR
    // S1 (5 slots): [ALT] [SPD_L] [CENTER TIMELINE + CLOCK] [MASS] [OCTAWEB]
    // S2 (3 slots): [ALT]         [CENTER TIMELINE + CLOCK] [SPD_R]
    // ========================================================================
    LOCAL bar_row IS hud_body:ADDHLAYOUT().

    // Slot 1: Altitude circular gauge (always visible)
    LOCAL g_alt IS sx_gauge_ring(bar_row, "ALTITUDE", "0.0", "KM").

    // Slot 2: Speed circular gauge (left side for S1 Ascent & S1 Recovery)
    LOCAL g_spd_l IS sx_gauge_ring(bar_row, "SPEED", "0", "M/S").

    // Slot 3: Center SpaceX Timeline + Mission Clock (380 px)
    LOCAL ctr_col IS bar_row:ADDVLAYOUT().
    SET ctr_col:STYLE:WIDTH TO 380.
    sx_set_rect(ctr_col:STYLE:PADDING, 6, 6, 6, 2).

    // 3-node timeline labels: PREV | CURRENT | NEXT
    LOCAL tl_lbls IS ctr_col:ADDHLAYOUT().
    LOCAL lbl_tl_prev IS sx_lbl(tl_lbls, "STARTUP", 11, sx_col_muted(), "LEFT", 112).
    LOCAL lbl_tl_cur  IS sx_lbl(tl_lbls, "<b>PRELAUNCH</b>", 13, sx_col_white(), "CENTER", 142).
    LOCAL lbl_tl_next IS sx_lbl(tl_lbls, "LIFTOFF", 11, sx_col_muted(), "RIGHT", 112).

    // Thin SpaceX horizontal timeline hairline with center marker dot
    LOCAL tl_line IS ctr_col:ADDHLAYOUT().
    LOCAL l_trk1 IS tl_line:ADDLABEL("").
    SET l_trk1:STYLE:NORMAL:BG TO "assets/gui/timeline_line".
    SET l_trk1:STYLE:HEIGHT TO 6.
    SET l_trk1:STYLE:WIDTH TO 168.
    sx_set_rect(l_trk1:STYLE:MARGIN, 0, 0, 4, 2).
    LOCAL l_dot IS sx_lbl(tl_line, "<color=#00B4FF><b>O</b></color>", 10, sx_col_cyan(), "CENTER", 20).
    sx_set_rect(l_dot:STYLE:MARGIN, 0, 0, 0, 0).
    LOCAL l_trk2 IS tl_line:ADDLABEL("").
    SET l_trk2:STYLE:NORMAL:BG TO "assets/gui/timeline_line".
    SET l_trk2:STYLE:HEIGHT TO 6.
    SET l_trk2:STYLE:WIDTH TO 168.
    sx_set_rect(l_trk2:STYLE:MARGIN, 0, 0, 4, 2).

    // Big SpaceX Mission Clock (T+ 00:00:00)
    LOCAL lbl_clock IS sx_lbl(ctr_col, "<b>T+ 00:00:00</b>", 24, sx_col_white(), "CENTER").
    sx_set_rect(lbl_clock:STYLE:MARGIN, 0, 0, 2, 0).

    // Subtitle: Stage / Recovery Mode + T-GO countdown
    LOCAL lbl_sub IS sx_lbl(ctr_col, "STAGE 1  |  T-GO ---", 12, sx_col_muted(), "CENTER").
    sx_set_rect(lbl_sub:STYLE:MARGIN, 0, 0, 0, 0).

    // Slot 4A (S2 only): Speed circular gauge on right side for clean [ALT]-[STATUS]-[SPD]
    LOCAL g_spd_r IS sx_gauge_ring(bar_row, "SPEED", "0", "M/S").
    g_spd_r["BOX"]:HIDE().

    // Slot 4B (S1 only): Mass circular gauge ("重量窗")
    LOCAL g_mass IS sx_gauge_ring(bar_row, "MASS", "0", "T").

    // Slot 5 (S1 only): 9-Engine Octaweb live cluster icon (4 states: 0/1/3/9)
    LOCAL ico_eng IS sx_octaweb_widget(bar_row).

    // ========================================================================
    // COLLAPSIBLE GNC CONSOLE DRAWER (FSM telemetry + throttle + event log)
    // ========================================================================
    LOCAL drawer IS hud_body:ADDVLAYOUT().

    // Compact horizontal GNC telemetry strip + throttle bar
    LOCAL gnc_card IS drawer:ADDVBOX().
    LOCAL gnc_row IS gnc_card:ADDHLAYOUT().
    LOCAL lbl_fsm   IS sx_lbl(gnc_row, "FSM: INIT", 12, sx_col_cyan(), "LEFT", 158).
    LOCAL lbl_vspd  IS sx_lbl(gnc_row, "V: 0.0 m/s", 12, sx_col_white(), "LEFT", 106).
    LOCAL lbl_hspd  IS sx_lbl(gnc_row, "H: 0.0 m/s", 12, sx_col_white(), "LEFT", 108).
    LOCAL lbl_prop  IS sx_lbl(gnc_row, "PROP: 0.0 t", 12, sx_col_white(), "LEFT", 104).
    LOCAL lbl_thr   IS sx_lbl(gnc_row, "THR: 0%", 12, sx_col_white(), "RIGHT").

    LOCAL thr_fill IS sx_bar_track(gnc_card).

    // Smart Context Banner (staging prompt / live orbit / landing miss)
    LOCAL ctx_box IS sx_badge_box(drawer, "GO").
    LOCAL lbl_ctx IS sx_lbl(ctx_box, "SYSTEM NOMINAL", 12, sx_col_white(), "LEFT", 0, TRUE).
    ctx_box:HIDE().

    // Event Console + Compact Abort Button side-by-side
    LOCAL bot_row IS drawer:ADDHLAYOUT().
    LOCAL log_box IS sx_log_box(bot_row).
    LOCAL lbl_log IS sx_lbl(log_box, "Ready.", 12, RGBA(0.78, 0.85, 0.92, 1.0), "LEFT", 0, TRUE).
    SET lbl_log:STYLE:HEIGHT TO 78.

    LOCAL act_col IS bot_row:ADDVLAYOUT().
    SET act_col:STYLE:WIDTH TO 128.
    sx_set_rect(act_col:STYLE:PADDING, 6, 0, 4, 0).
    LOCAL btn_abort IS sx_btn(act_col, "ABORT", "DANGER", 120, 34, 12).
    LOCAL lbl_abort_hint IS sx_lbl(act_col, "Release all" + CHAR(10) + "flight locks", 10, sx_col_muted(), "CENTER", 120).

    // Minimized Pill Summary (shown only when minimized)
    LOCAL pill_lbl IS sx_lbl(win, "T+ 00:00:00 | INIT | 0.0 km", 13, sx_col_white(), "LEFT").
    pill_lbl:HIDE().

    // ---- Layout Width Helper ----
    LOCAL apply_window_width IS {
        IF hud["MINIMIZED"] {
            SET win:STYLE:WIDTH TO 340.
        } ELSE IF hud["IS_S2_LAYOUT"] {
            SET win:STYLE:WIDTH TO 636.
        } ELSE {
            SET win:STYLE:WIDTH TO 856.
        }
    }.

    // ---- Wire Callbacks ----
    SET btn_drawer:ONCLICK TO {
        SET hud["DRAWER_OPEN"] TO NOT hud["DRAWER_OPEN"].
        IF hud["DRAWER_OPEN"] {
            drawer:SHOW().
            SET btn_drawer:TEXT TO "HIDE LOG".
        } ELSE {
            drawer:HIDE().
            SET btn_drawer:TEXT TO "GNC LOG".
        }
    }.
    SET btn_drawer:TEXT TO "HIDE LOG".

    SET btn_min:ONCLICK TO {
        SET hud["MINIMIZED"] TO NOT hud["MINIMIZED"].
        IF hud["MINIMIZED"] {
            hud_body:HIDE().
            pill_lbl:SHOW().
            SET btn_min:TEXT TO "+".
        } ELSE {
            pill_lbl:HIDE().
            hud_body:SHOW().
            SET btn_min:TEXT TO "_".
        }
        apply_window_width().
    }.

    SET btn_abort:ONCLICK TO {
        SET hud["ABORT_REQ"] TO TRUE.
    }.

    SET hud["BODY"] TO hud_body.
    SET hud["DRAWER"] TO drawer.
    SET hud["PILL_LBL"] TO pill_lbl.
    SET hud["LBL_MODE"] TO lbl_mode.
    SET hud["G_ALT"] TO g_alt.
    SET hud["G_SPD_L"] TO g_spd_l.
    SET hud["G_SPD_R"] TO g_spd_r.
    SET hud["G_MASS"] TO g_mass.
    SET hud["ICO_ENG"] TO ico_eng.
    SET hud["LBL_TL_PREV"] TO lbl_tl_prev.
    SET hud["LBL_TL_CUR"] TO lbl_tl_cur.
    SET hud["LBL_TL_NEXT"] TO lbl_tl_next.
    SET hud["LBL_CLOCK"] TO lbl_clock.
    SET hud["LBL_SUB"] TO lbl_sub.
    SET hud["LBL_FSM"] TO lbl_fsm.
    SET hud["LBL_VSPD"] TO lbl_vspd.
    SET hud["LBL_HSPD"] TO lbl_hspd.
    SET hud["LBL_PROP"] TO lbl_prop.
    SET hud["LBL_THR"] TO lbl_thr.
    SET hud["THR_FILL"] TO thr_fill.
    SET hud["CTX_BOX"] TO ctx_box.
    SET hud["LBL_CTX"] TO lbl_ctx.
    SET hud["LBL_LOG"] TO lbl_log.

    SET ACTIVE_HUD_GUI TO hud.
    win:SHOW().
    RETURN hud.
}

FUNCTION push_flight_hud_log {
    PARAMETER hud, tag, msg_text, level IS "INFO".

    IF msg_text:CONTAINS("==========") { RETURN. }

    LOCAL lines IS hud["LOG_LINES"].
    LOCAL prefix IS "<color=#4DA8FF>[" + tag + "]</color> ".
    IF level = "WARN" {
        SET prefix TO "<color=#F5A623>[" + tag + "]</color> ".
    } ELSE IF level = "ERROR" {
        SET prefix TO "<color=#E83F5B>[" + tag + "]</color> ".
    }
    lines:ADD(prefix + msg_text).
    UNTIL lines:LENGTH <= 4 {
        lines:REMOVE(0).
    }

    LOCAL joined IS "".
    LOCAL idx IS 0.
    UNTIL idx >= lines:LENGTH {
        IF idx > 0 { SET joined TO joined + CHAR(10). }
        SET joined TO joined + lines[idx].
        SET idx TO idx + 1.
    }
    SET hud["LBL_LOG"]:TEXT TO joined.
}

FUNCTION update_flight_hud_gui {
    PARAMETER hud, fsm_phase, mode_str, radar_alt, vert_speed, horiz_speed, throt_val, prop_left, t_go_val, ctx_text IS "", ctx_level IS "NONE", clk_override IS "", sub_override IS "".

    // 1. Auto-switch between S1 5-panel bar and S2 3-panel symmetrical bar
    LOCAL want_s2 IS (mode_str = "UPEG-S2").
    IF want_s2 <> hud["IS_S2_LAYOUT"] {
        SET hud["IS_S2_LAYOUT"] TO want_s2.
        IF want_s2 {
            hud["G_SPD_L"]["BOX"]:HIDE().
            hud["G_MASS"]["BOX"]:HIDE().
            hud["ICO_ENG"]:HIDE().
            hud["G_SPD_R"]["BOX"]:SHOW().
            IF NOT hud["MINIMIZED"] { SET hud["WIN"]:STYLE:WIDTH TO 636. }
        } ELSE {
            hud["G_SPD_R"]["BOX"]:HIDE().
            hud["G_SPD_L"]["BOX"]:SHOW().
            hud["G_MASS"]["BOX"]:SHOW().
            hud["ICO_ENG"]:SHOW().
            IF NOT hud["MINIMIZED"] { SET hud["WIN"]:STYLE:WIDTH TO 856. }
        }
    }

    LOCAL clk_str IS format_mission_clock(MISSIONTIME).
    IF clk_override:LENGTH > 0 { SET clk_str TO clk_override. }
    LOCAL phase_short IS fsm_phase:REPLACE("ST_", ""):REPLACE("ASCENT_GRAVITY_TURN", "GRAVITY_TURN").

    // Format Altitude for SpaceX ring
    LOCAL alt_num IS "0".
    LOCAL alt_unit IS "M".
    IF radar_alt < 1000.0 {
        SET alt_num TO "" + ROUND(MAX(0.0, radar_alt), 0).
        SET alt_unit TO "M".
    } ELSE IF radar_alt < 100000.0 {
        SET alt_num TO "" + ROUND(radar_alt / 1000.0, 1).
        SET alt_unit TO "KM".
    } ELSE {
        SET alt_num TO "" + ROUND(radar_alt / 1000.0, 0).
        SET alt_unit TO "KM".
    }

    // Minimized Pill Mode
    IF hud["MINIMIZED"] {
        IF fsm_phase = "ST_LAN_WAIT" AND sub_override:LENGTH > 0 {
            SET hud["PILL_LBL"]:TEXT TO clk_str + "  |  " + sub_override.
        } ELSE {
            SET hud["PILL_LBL"]:TEXT TO clk_str + "  |  " + phase_short + "  |  " + alt_num + " " + alt_unit.
        }
        RETURN.
    }

    // 2. Speed for SpaceX ring (Orbital speed on S2, Surface speed on S1)
    LOCAL spd_val IS SHIP:VELOCITY:SURFACE:MAG.
    IF want_s2 { SET spd_val TO SHIP:VELOCITY:ORBIT:MAG. }
    LOCAL spd_str IS "" + ROUND(spd_val, 0).

    // 3. Update Circular Gauges
    SET hud["LBL_MODE"]:TEXT TO mode_str.
    SET hud["G_ALT"]["VAL"]:TEXT TO "<b>" + alt_num + "</b>".
    SET hud["G_ALT"]["UNIT"]:TEXT TO alt_unit.

    IF want_s2 {
        SET hud["G_SPD_R"]["VAL"]:TEXT TO "<b>" + spd_str + "</b>".
    } ELSE {
        SET hud["G_SPD_L"]["VAL"]:TEXT TO "<b>" + spd_str + "</b>".
        LOCAL m_cur IS SHIP:MASS.
        LOCAL m_str IS "" + ROUND(m_cur, 1).
        IF m_cur >= 100.0 { SET m_str TO "" + ROUND(m_cur, 0). }
        SET hud["G_MASS"]["VAL"]:TEXT TO "<b>" + m_str + "</b>".

        // Live 4-state Octaweb 9-engine cluster icon (0 / 1 / 3 / 9)
        LOCAL lit_n IS detect_s1_engine_lit_count().
        IF lit_n <> hud["ENG_STATE"] {
            SET hud["ENG_STATE"] TO lit_n.
            IF lit_n = 9 {
                SET hud["ICO_ENG"]:STYLE:NORMAL:BG TO "assets/gui/eng_9".
            } ELSE IF lit_n = 3 {
                SET hud["ICO_ENG"]:STYLE:NORMAL:BG TO "assets/gui/eng_3".
            } ELSE IF lit_n = 1 {
                SET hud["ICO_ENG"]:STYLE:NORMAL:BG TO "assets/gui/eng_1".
            } ELSE {
                SET hud["ICO_ENG"]:STYLE:NORMAL:BG TO "assets/gui/eng_0".
            }
        }
    }

    // 4. Update Center SpaceX Timeline & Mission Clock
    LOCAL tl IS resolve_spacex_timeline(fsm_phase, mode_str, radar_alt).
    SET hud["LBL_TL_PREV"]:TEXT TO tl[0].
    SET hud["LBL_TL_CUR"]:TEXT TO "<b>" + tl[1] + "</b>".
    SET hud["LBL_TL_NEXT"]:TEXT TO tl[2].
    SET hud["LBL_CLOCK"]:TEXT TO "<b>" + clk_str + "</b>".

    IF sub_override:LENGTH > 0 {
        SET hud["LBL_SUB"]:TEXT TO sub_override.
    } ELSE {
        LOCAL stage_tag IS "STAGE 1".
        IF want_s2 { SET stage_tag TO "STAGE 2". }
        ELSE IF mode_str = "ASDS" OR mode_str = "RTLS" { SET stage_tag TO "BOOSTER " + mode_str. }
        SET hud["LBL_SUB"]:TEXT TO stage_tag + "   |   T-GO " + ROUND(MAX(0.0, t_go_val), 1) + " s".
    }

    // 5. Update Collapsible GNC Console Drawer (only when open!)
    IF hud["DRAWER_OPEN"] {
        SET hud["LBL_FSM"]:TEXT TO "FSM: " + phase_short.
        SET hud["LBL_VSPD"]:TEXT TO "V: " + ROUND(vert_speed, 1) + " m/s".
        SET hud["LBL_HSPD"]:TEXT TO "H: " + ROUND(horiz_speed, 1) + " m/s".
        IF want_s2 {
            SET hud["LBL_PROP"]:TEXT TO "MASS: " + ROUND(prop_left, 1) + " t".
        } ELSE {
            SET hud["LBL_PROP"]:TEXT TO "PROP: " + ROUND(prop_left, 1) + " t".
        }

        LOCAL thr_clamped IS clamp(throt_val, 0.0, 1.0).
        SET hud["LBL_THR"]:TEXT TO "THR: " + ROUND(thr_clamped * 100.0, 0) + "%".
        LOCAL max_bar_w IS 798.
        IF want_s2 { SET max_bar_w TO 578. }
        SET hud["THR_FILL"]:STYLE:WIDTH TO MAX(2, ROUND(max_bar_w * thr_clamped, 0)).

        IF ctx_text:LENGTH > 0 AND ctx_level <> "NONE" {
            IF hud["CTX_LEVEL"] <> ctx_level {
                SET hud["CTX_LEVEL"] TO ctx_level.
                sx_set_badge_kind(hud["CTX_BOX"], ctx_level).
            }
            SET hud["LBL_CTX"]:TEXT TO ctx_text.
            hud["CTX_BOX"]:SHOW().
        } ELSE {
            hud["CTX_BOX"]:HIDE().
        }
    }
}

FUNCTION close_flight_hud_gui {
    PARAMETER hud.
    IF hud:ISTYPE("Lexicon") AND hud:HASKEY("WIN") {
        hud["WIN"]:HIDE().
        hud["WIN"]:DISPOSE().
    }
    SET ACTIVE_HUD_GUI TO FALSE.
}
