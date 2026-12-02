// ============================================================================
// SpaceX Compact Flight Telemetry HUD (flight_hud_gui.ks) v2.0
// ----------------------------------------------------------------------------
// Lightweight 5 Hz webcast-style telemetry display for Ascent, S2 UPEG, and
// Stage 1 Booster Recovery (ASDS / RTLS). Supports one-click pill minimize,
// live phase banner, slim throttle bar, and 5-line event console.
// ============================================================================

RUNONCEPATH("0:/lib/gui/gui_skin.ks").

GLOBAL ACTIVE_HUD_GUI IS FALSE.

FUNCTION create_flight_hud_gui {
    PARAMETER header_title IS "FALCON 9 GNC", init_mode IS "FLIGHT".

    LOCAL win IS GUI(344).
    sx_apply_skin(win).
    LOCAL sk IS win:SKIN.
    SET win:X TO 48.
    SET win:Y TO 84.

    LOCAL hud IS LEXICON(
        "WIN", win,
        "SKIN", sk,
        "MINIMIZED", FALSE,
        "ABORT_REQ", FALSE,
        "LOG_LINES", LIST(),
        "BAR_MAX_W", 304
    ).

    // ---- Top Header Row ----
    LOCAL hdr IS win:ADDHLAYOUT().
    LOCAL lbl_title IS hdr:ADDLABEL("<b>" + header_title + "</b>").
    SET lbl_title:STYLE TO sk:GET("SX_TITLE").
    LOCAL lbl_mode IS hdr:ADDLABEL(init_mode).
    SET lbl_mode:STYLE TO sk:GET("SX_VAL_CYAN").
    SET lbl_mode:STYLE:ALIGN TO "RIGHT".
    LOCAL btn_min IS hdr:ADDBUTTON("_").
    SET btn_min:STYLE TO sk:GET("SX_BTN_SM").
    SET btn_min:STYLE:WIDTH TO 24.

    // ---- Main Body Container (hidden when minimized to pill) ----
    LOCAL body IS win:ADDVLAYOUT().

    // Phase + T-GO Banner Card
    LOCAL phase_card IS body:ADDVBOX().
    SET phase_card:STYLE TO sk:BOX.
    LOCAL p_row IS phase_card:ADDHLAYOUT().
    LOCAL lbl_phase_cap IS p_row:ADDLABEL("PHASE").
    SET lbl_phase_cap:STYLE TO sk:GET("SX_SECTION").
    LOCAL lbl_tgo_cap IS p_row:ADDLABEL("T-GO").
    SET lbl_tgo_cap:STYLE TO sk:GET("SX_SECTION").
    SET lbl_tgo_cap:STYLE:ALIGN TO "RIGHT".

    LOCAL pv_row IS phase_card:ADDHLAYOUT().
    LOCAL lbl_phase IS pv_row:ADDLABEL("INIT").
    SET lbl_phase:STYLE TO sk:GET("SX_VAL_CYAN").
    SET lbl_phase:STYLE:FONTSIZE TO 13.
    LOCAL lbl_tgo IS pv_row:ADDLABEL("---").
    SET lbl_tgo:STYLE TO sk:GET("SX_VAL_LG").
    SET lbl_tgo:STYLE:ALIGN TO "RIGHT".

    // 2x2 Telemetry Grid Card
    LOCAL grid_card IS body:ADDVBOX().
    SET grid_card:STYLE TO sk:BOX.

    LOCAL g1_cap IS grid_card:ADDHLAYOUT().
    LOCAL c_alt IS g1_cap:ADDLABEL("ALTITUDE").
    SET c_alt:STYLE TO sk:GET("SX_SECTION").
    SET c_alt:STYLE:WIDTH TO 150.
    LOCAL c_vspd IS g1_cap:ADDLABEL("VERT SPEED").
    SET c_vspd:STYLE TO sk:GET("SX_SECTION").

    LOCAL g1_val IS grid_card:ADDHLAYOUT().
    LOCAL v_alt IS g1_val:ADDLABEL("0 m").
    SET v_alt:STYLE TO sk:GET("SX_VAL_LG").
    SET v_alt:STYLE:WIDTH TO 150.
    LOCAL v_vspd IS g1_val:ADDLABEL("0.0 m/s").
    SET v_vspd:STYLE TO sk:GET("SX_VAL_LG").

    LOCAL g2_cap IS grid_card:ADDHLAYOUT().
    LOCAL c_hspd IS g2_cap:ADDLABEL("HORIZ SPEED").
    SET c_hspd:STYLE TO sk:GET("SX_SECTION").
    SET c_hspd:STYLE:WIDTH TO 150.
    LOCAL c_prop IS g2_cap:ADDLABEL("PROPELLANT").
    SET c_prop:STYLE TO sk:GET("SX_SECTION").

    LOCAL g2_val IS grid_card:ADDHLAYOUT().
    LOCAL v_hspd IS g2_val:ADDLABEL("0.0 m/s").
    SET v_hspd:STYLE TO sk:GET("SX_VAL_LG").
    SET v_hspd:STYLE:WIDTH TO 150.
    LOCAL v_prop IS g2_val:ADDLABEL("0.0 t").
    SET v_prop:STYLE TO sk:GET("SX_VAL_LG").

    // Throttle Bar
    LOCAL th_row IS grid_card:ADDHLAYOUT().
    LOCAL c_thr IS th_row:ADDLABEL("THROTTLE").
    SET c_thr:STYLE TO sk:GET("SX_SECTION").
    LOCAL v_thr IS th_row:ADDLABEL("0 %").
    SET v_thr:STYLE TO sk:GET("SX_VAL_MD").
    SET v_thr:STYLE:ALIGN TO "RIGHT".

    LOCAL thr_track IS grid_card:ADDHBOX().
    SET thr_track:STYLE TO sk:GET("SX_BAR_TRACK").
    LOCAL thr_fill IS thr_track:ADDLABEL("").
    SET thr_fill:STYLE TO sk:GET("SX_BAR_CYAN").
    SET thr_fill:STYLE:WIDTH TO 2.

    // Smart Context Banner (staging prompt / live orbit / landing miss)
    LOCAL ctx_box IS body:ADDVBOX().
    SET ctx_box:STYLE TO sk:GET("SX_BADGE_GO").
    LOCAL lbl_ctx IS ctx_box:ADDLABEL("SYSTEM NOMINAL").
    SET lbl_ctx:STYLE TO sk:GET("SX_VAL_MD").
    SET lbl_ctx:STYLE:FONTSIZE TO 11.
    ctx_box:HIDE().

    // Compact 5-Line Event Console
    LOCAL log_box IS body:ADDVBOX().
    SET log_box:STYLE TO sk:GET("SX_LOG_BOX").
    LOCAL lbl_log IS log_box:ADDLABEL("Ready.").
    SET lbl_log:STYLE TO sk:GET("SX_LOG_TEXT").
    SET lbl_log:STYLE:HEIGHT TO 78.

    // Bottom Action Row
    LOCAL foot IS body:ADDHLAYOUT().
    LOCAL btn_abort IS foot:ADDBUTTON("ABORT / RELEASE LOCKS").
    SET btn_abort:STYLE TO sk:GET("SX_BTN_DANGER").

    // Minimized Pill Summary (shown only when minimized)
    LOCAL pill_lbl IS win:ADDLABEL("INIT | 0 m | T-GO ---").
    SET pill_lbl:STYLE TO sk:GET("SX_MUTED").
    SET pill_lbl:STYLE:FONTSIZE TO 11.
    pill_lbl:HIDE().

    // Wire Callbacks
    SET btn_min:ONCLICK TO {
        SET hud["MINIMIZED"] TO NOT hud["MINIMIZED"].
        IF hud["MINIMIZED"] {
            body:HIDE().
            pill_lbl:SHOW().
            SET btn_min:TEXT TO "+".
            SET win:STYLE:WIDTH TO 250.
        } ELSE {
            pill_lbl:HIDE().
            body:SHOW().
            SET btn_min:TEXT TO "_".
            SET win:STYLE:WIDTH TO 344.
        }
    }.

    SET btn_abort:ONCLICK TO {
        SET hud["ABORT_REQ"] TO TRUE.
    }.

    SET hud["BODY"] TO body.
    SET hud["PILL_LBL"] TO pill_lbl.
    SET hud["LBL_MODE"] TO lbl_mode.
    SET hud["LBL_PHASE"] TO lbl_phase.
    SET hud["LBL_TGO"] TO lbl_tgo.
    SET hud["LBL_ALT"] TO v_alt.
    SET hud["LBL_VSPD"] TO v_vspd.
    SET hud["LBL_HSPD"] TO v_hspd.
    SET hud["LBL_PROP_CAP"] TO c_prop.
    SET hud["LBL_PROP"] TO v_prop.
    SET hud["LBL_THR"] TO v_thr.
    SET hud["THR_FILL"] TO thr_fill.
    SET hud["CTX_BOX"] TO ctx_box.
    SET hud["LBL_CTX"] TO lbl_ctx.
    SET hud["LBL_LOG"] TO lbl_log.
    SET hud["CTX_LEVEL"] TO "".

    SET ACTIVE_HUD_GUI TO hud.
    win:SHOW().
    RETURN hud.
}

FUNCTION push_flight_hud_log {
    PARAMETER hud, tag, msg_text, level IS "INFO".

    LOCAL lines IS hud["LOG_LINES"].
    LOCAL prefix IS "<color=#4DA8FF>[" + tag + "]</color> ".
    IF level = "WARN" {
        SET prefix TO "<color=#F5A623>[" + tag + "]</color> ".
    } ELSE IF level = "ERROR" {
        SET prefix TO "<color=#E83F5B>[" + tag + "]</color> ".
    }
    lines:ADD(prefix + msg_text).
    UNTIL lines:LENGTH <= 5 {
        lines:REMOVE(0).
    }

    LOCAL joined IS "".
    LOCAL i IS 0.
    UNTIL i >= lines:LENGTH {
        IF i > 0 { SET joined TO joined + CHAR(10). }
        SET joined TO joined + lines[i].
        SET i TO i + 1.
    }
    SET hud["LBL_LOG"]:TEXT TO joined.
}

FUNCTION update_flight_hud_gui {
    PARAMETER hud, fsm_phase, mode_str, radar_alt, vert_speed, horiz_speed, throt_val, prop_left, t_go_val, ctx_text IS "", ctx_level IS "NONE".

    LOCAL alt_str IS ROUND(radar_alt, 0) + " m".
    IF radar_alt >= 10000.0 {
        SET alt_str TO ROUND(radar_alt / 1000.0, 2) + " km".
    }
    LOCAL tgo_str IS ROUND(MAX(0.0, t_go_val), 1) + " s".
    LOCAL phase_short IS fsm_phase:REPLACE("ST_", "").

    IF hud["MINIMIZED"] {
        SET hud["PILL_LBL"]:TEXT TO phase_short + " | " + alt_str + " | T-" + tgo_str.
        RETURN.
    }

    SET hud["LBL_MODE"]:TEXT TO mode_str.
    SET hud["LBL_PHASE"]:TEXT TO phase_short.
    SET hud["LBL_TGO"]:TEXT TO tgo_str.
    SET hud["LBL_ALT"]:TEXT TO alt_str.
    SET hud["LBL_VSPD"]:TEXT TO ROUND(vert_speed, 1) + " m/s".
    SET hud["LBL_HSPD"]:TEXT TO ROUND(horiz_speed, 1) + " m/s".

    IF mode_str = "UPEG-S2" {
        SET hud["LBL_PROP_CAP"]:TEXT TO "STACK MASS".
    } ELSE {
        SET hud["LBL_PROP_CAP"]:TEXT TO "PROPELLANT".
    }
    SET hud["LBL_PROP"]:TEXT TO ROUND(prop_left, 1) + " t".

    LOCAL thr_clamped IS clamp(throt_val, 0.0, 1.0).
    SET hud["LBL_THR"]:TEXT TO ROUND(thr_clamped * 100.0, 0) + " %".
    LOCAL fill_w IS MAX(2, ROUND(hud["BAR_MAX_W"] * thr_clamped, 0)).
    SET hud["THR_FILL"]:STYLE:WIDTH TO fill_w.

    IF ctx_text:LENGTH > 0 AND ctx_level <> "NONE" {
        IF hud["CTX_LEVEL"] <> ctx_level {
            SET hud["CTX_LEVEL"] TO ctx_level.
            IF ctx_level = "WARN" {
                SET hud["CTX_BOX"]:STYLE TO hud["SKIN"]:GET("SX_BADGE_WARN").
            } ELSE IF ctx_level = "NOGO" {
                SET hud["CTX_BOX"]:STYLE TO hud["SKIN"]:GET("SX_BADGE_NOGO").
            } ELSE {
                SET hud["CTX_BOX"]:STYLE TO hud["SKIN"]:GET("SX_BADGE_GO").
            }
        }
        SET hud["LBL_CTX"]:TEXT TO ctx_text.
        hud["CTX_BOX"]:SHOW().
    } ELSE {
        hud["CTX_BOX"]:HIDE().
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
