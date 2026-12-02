// ============================================================================
// SpaceX Launchpad Mission Control & Preflight GUI (mission_gui.ks) v2.0
// ----------------------------------------------------------------------------
// Pure-English 9-slice SpaceX UI for configuring target orbit, recovery mode
// (ASDS / RTLS + LZ.txt presets), running the 3D-RK4 digital twin predictor,
// inspecting GO/NO-GO envelopes, and launching ascent.ks seamlessly.
// ============================================================================

RUNONCEPATH("0:/lib/gui/gui_skin.ks").
RUNONCEPATH("0:/lib/gui/config_io.ks").

FUNCTION set_badge_style {
    PARAMETER box_w, sk, status_str.
    IF status_str = "GO" {
        SET box_w:STYLE TO sk:GET("SX_BADGE_GO").
    } ELSE IF status_str = "WARN" {
        SET box_w:STYLE TO sk:GET("SX_BADGE_WARN").
    } ELSE {
        SET box_w:STYLE TO sk:GET("SX_BADGE_NOGO").
    }
}

FUNCTION bind_lz_preset_btn {
    PARAMETER btn, tf_lat, tf_lng, lat_str, lng_str.
    SET btn:ONCLICK TO {
        SET tf_lat:TEXT TO lat_str.
        SET tf_lng:TEXT TO lng_str.
    }.
}

FUNCTION run_mission_setup_gui {
    PARAMETER asc_cfg, rec_cfg.

    CLEARGUIS().
    LOCAL win IS GUI(376).
    sx_apply_skin(win).
    LOCAL sk IS win:SKIN.
    SET win:X TO 48.
    SET win:Y TO 72.

    // Local mutable working copies of config state
    LOCAL tgt_o IS asc_cfg["TARGET_ORBIT"].
    LOCAL prof IS asc_cfg["ASCENT_PROFILE"].
    LOCAL rec_mode IS asc_cfg["RECOVERY_MODE"].
    LOCAL lan_mode IS "IGNORE".
    IF tgt_o:HASKEY("LAN_MODE") { SET lan_mode TO tgt_o["LAN_MODE"]. }
    LOCAL auto_warp_val IS TRUE.
    IF tgt_o:HASKEY("AUTO_WARP") { SET auto_warp_val TO tgt_o["AUTO_WARP"]. }
    LOCAL deck_elev IS 5.5.
    IF rec_cfg:HASKEY("ASDS_PROFILE") AND rec_cfg["ASDS_PROFILE"]:HASKEY("DECK_ELEVATION") {
        SET deck_elev TO rec_cfg["ASDS_PROFILE"]["DECK_ELEVATION"].
    }

    LOCAL lz_presets IS load_rtls_lz_presets().
    LOCAL init_rtls_lat IS lz_presets[0]["LAT"].
    LOCAL init_rtls_lng IS lz_presets[0]["LNG"].
    LOCAL init_rtls_elev IS 0.0.
    IF rec_cfg:HASKEY("RECOVERY_MODE") AND rec_cfg["RECOVERY_MODE"] = "RTLS" AND rec_cfg:HASKEY("LANDING_SITE") {
        SET init_rtls_lat TO rec_cfg["LANDING_SITE"]["LATITUDE"].
        SET init_rtls_lng TO rec_cfg["LANDING_SITE"]["LONGITUDE"].
        SET init_rtls_elev TO rec_cfg["LANDING_SITE"]["ELEVATION"].
    }

    LOCAL state IS LEXICON(
        "REC_MODE", rec_mode,
        "LAN_MODE", lan_mode,
        "AUTO_WARP", auto_warp_val,
        "ACTION", "WAIT",
        "HAS_EST", FALSE,
        "EST_REQ", FALSE
    ).

    // ---- Title Bar ----
    LOCAL hdr IS win:ADDHLAYOUT().
    LOCAL lbl_hdr IS hdr:ADDLABEL("<b>FALCON 9 GNC</b>").
    SET lbl_hdr:STYLE TO sk:GET("SX_TITLE").
    LOCAL lbl_ver IS hdr:ADDLABEL("v2.0 MISSION CONTROL").
    SET lbl_ver:STYLE TO sk:GET("SX_MUTED").
    SET lbl_ver:STYLE:ALIGN TO "RIGHT".
    LOCAL btn_close IS hdr:ADDBUTTON("X").
    SET btn_close:STYLE TO sk:GET("SX_BTN_SM").
    SET btn_close:STYLE:WIDTH TO 24.

    // ---- Top Navigation Tabs (ADDSTACK) ----
    LOCAL tab_bar IS win:ADDHLAYOUT().
    LOCAL btn_tab_cfg IS tab_bar:ADDBUTTON("MISSION SETUP").
    LOCAL btn_tab_pre IS tab_bar:ADDBUTTON("PREFLIGHT / ASDS").
    SET btn_tab_cfg:STYLE TO sk:GET("SX_TAB_ON").
    SET btn_tab_pre:STYLE TO sk:GET("SX_TAB_OFF").

    LOCAL pages IS win:ADDSTACK().

    // ========================================================================
    // PAGE 1: MISSION SETUP (Orbit + Recovery + Launchpad Controls)
    // ========================================================================
    LOCAL pg_cfg IS pages:ADDVLAYOUT().

    // ---- Card A: Target Orbit ----
    LOCAL orb_card IS pg_cfg:ADDVBOX().
    SET orb_card:STYLE TO sk:BOX.
    LOCAL orb_sec IS orb_card:ADDLABEL("TARGET ORBIT").
    SET orb_sec:STYLE TO sk:GET("SX_SECTION").

    // Row: Periapsis / Apoapsis (km)
    LOCAL r_peap IS orb_card:ADDHLAYOUT().
    LOCAL l_pe IS r_peap:ADDLABEL("Pe (km)").
    SET l_pe:STYLE TO sk:GET("SX_MUTED").
    SET l_pe:STYLE:WIDTH TO 58.
    LOCAL tf_pe IS r_peap:ADDTEXTFIELD("" + ROUND(tgt_o["PERIAPSIS"] / 1000.0, 2)).
    SET tf_pe:STYLE:WIDTH TO 96.
    LOCAL sp1 IS r_peap:ADDLABEL("").
    SET sp1:STYLE:WIDTH TO 12.
    LOCAL l_ap IS r_peap:ADDLABEL("Ap (km)").
    SET l_ap:STYLE TO sk:GET("SX_MUTED").
    SET l_ap:STYLE:WIDTH TO 58.
    LOCAL tf_ap IS r_peap:ADDTEXTFIELD("" + ROUND(tgt_o["APOAPSIS"] / 1000.0, 2)).
    SET tf_ap:STYLE:WIDTH TO 96.

    // Row: Inclination / LAN Mode
    LOCAL r_inc IS orb_card:ADDHLAYOUT().
    LOCAL l_inc IS r_inc:ADDLABEL("Inc (deg)").
    SET l_inc:STYLE TO sk:GET("SX_MUTED").
    SET l_inc:STYLE:WIDTH TO 58.
    LOCAL tf_inc IS r_inc:ADDTEXTFIELD("" + ROUND(tgt_o["INCLINATION"], 2)).
    SET tf_inc:STYLE:WIDTH TO 96.
    LOCAL sp2 IS r_inc:ADDLABEL("").
    SET sp2:STYLE:WIDTH TO 12.
    LOCAL l_lm IS r_inc:ADDLABEL("LAN").
    SET l_lm:STYLE TO sk:GET("SX_MUTED").
    SET l_lm:STYLE:WIDTH TO 34.
    LOCAL btn_lan_ign IS r_inc:ADDBUTTON("IGN").
    SET btn_lan_ign:STYLE:WIDTH TO 58.
    LOCAL btn_lan_fix IS r_inc:ADDBUTTON("FIXED").
    SET btn_lan_fix:STYLE:WIDTH TO 58.

    // Conditional FIXED LAN row
    LOCAL lan_box IS orb_card:ADDVLAYOUT().
    LOCAL r_lan IS lan_box:ADDHLAYOUT().
    LOCAL l_lan IS r_lan:ADDLABEL("LAN (deg)").
    SET l_lan:STYLE TO sk:GET("SX_MUTED").
    SET l_lan:STYLE:WIDTH TO 58.
    LOCAL tf_lan IS r_lan:ADDTEXTFIELD("" + ROUND(tgt_o["LAN"], 2)).
    SET tf_lan:STYLE:WIDTH TO 74.
    LOCAL l_lead IS r_lan:ADDLABEL("Lead (s)").
    SET l_lead:STYLE TO sk:GET("SX_MUTED").
    SET l_lead:STYLE:WIDTH TO 52.
    LOCAL tf_lead IS r_lan:ADDTEXTFIELD("" + ROUND(tgt_o["LAN_LEAD_TIME"], 0)).
    SET tf_lead:STYLE:WIDTH TO 58.
    LOCAL chk_warp IS r_lan:ADDCHECKBOX("Warp", auto_warp_val).
    SET chk_warp:STYLE:WIDTH TO 62.

    // ---- Card B: Stage 1 & Recovery ----
    LOCAL rec_card IS pg_cfg:ADDVBOX().
    SET rec_card:STYLE TO sk:BOX.
    LOCAL rec_sec IS rec_card:ADDLABEL("STAGE 1 & RECOVERY").
    SET rec_sec:STYLE TO sk:GET("SX_SECTION").

    // Segmented Recovery Mode selector
    LOCAL r_rmode IS rec_card:ADDHLAYOUT().
    LOCAL btn_asds IS r_rmode:ADDBUTTON("ASDS  DRONE SHIP").
    LOCAL btn_rtls IS r_rmode:ADDBUTTON("RTLS  RETURN TO PAD").

    // MECO Mass / Terminal Pitch End
    LOCAL r_meco IS rec_card:ADDHLAYOUT().
    LOCAL l_meco IS r_meco:ADDLABEL("MECO (t)").
    SET l_meco:STYLE TO sk:GET("SX_MUTED").
    SET l_meco:STYLE:WIDTH TO 62.
    LOCAL tf_meco IS r_meco:ADDTEXTFIELD("" + ROUND(asc_cfg["MECO_MASS"], 1)).
    SET tf_meco:STYLE:WIDTH TO 92.
    LOCAL sp3 IS r_meco:ADDLABEL("").
    SET sp3:STYLE:WIDTH TO 12.
    LOCAL l_pit IS r_meco:ADDLABEL("Pitch (deg)").
    SET l_pit:STYLE TO sk:GET("SX_MUTED").
    SET l_pit:STYLE:WIDTH TO 66.
    LOCAL tf_pit IS r_meco:ADDTEXTFIELD("" + ROUND(prof["TARGET_PITCH_END"], 1)).
    SET tf_pit:STYLE:WIDTH TO 88.

    // Conditional ASDS details
    LOCAL asds_box IS rec_card:ADDVLAYOUT().
    LOCAL r_deck IS asds_box:ADDHLAYOUT().
    LOCAL l_deck IS r_deck:ADDLABEL("Deck Elev (m)").
    SET l_deck:STYLE TO sk:GET("SX_MUTED").
    SET l_deck:STYLE:WIDTH TO 88.
    LOCAL tf_deck IS r_deck:ADDTEXTFIELD("" + ROUND(deck_elev, 1)).
    SET tf_deck:STYLE:WIDTH TO 66.
    LOCAL lbl_asds_hint IS r_deck:ADDLABEL("  5.5 ASOG / 0.0 Sea").
    SET lbl_asds_hint:STYLE TO sk:GET("SX_MUTED").
    SET lbl_asds_hint:STYLE:FONTSIZE TO 10.

    LOCAL lbl_asds_cur IS asds_box:ADDLABEL("ASDS: " + ROUND(PREDICTED_ASDS_LAT, 5) + ", " + ROUND(PREDICTED_ASDS_LNG, 5)).
    SET lbl_asds_cur:STYLE TO sk:GET("SX_VAL_CYAN").
    SET lbl_asds_cur:STYLE:FONTSIZE TO 11.

    // Conditional RTLS details (LZ.txt dynamic pad preset buttons + editable coords)
    LOCAL rtls_box IS rec_card:ADDVLAYOUT().
    LOCAL r_lz_btns IS rtls_box:ADDHLAYOUT().
    LOCAL l_lz_cap IS r_lz_btns:ADDLABEL("Pads").
    SET l_lz_cap:STYLE TO sk:GET("SX_MUTED").
    SET l_lz_cap:STYLE:WIDTH TO 38.

    LOCAL r_lz_c1 IS rtls_box:ADDHLAYOUT().
    LOCAL l_rlat IS r_lz_c1:ADDLABEL("Lat").
    SET l_rlat:STYLE TO sk:GET("SX_MUTED").
    SET l_rlat:STYLE:WIDTH TO 28.
    LOCAL tf_rlat IS r_lz_c1:ADDTEXTFIELD("" + ROUND(init_rtls_lat, 6)).
    SET tf_rlat:STYLE:WIDTH TO 102.
    LOCAL l_rlng IS r_lz_c1:ADDLABEL(" Lng").
    SET l_rlng:STYLE TO sk:GET("SX_MUTED").
    SET l_rlng:STYLE:WIDTH TO 34.
    LOCAL tf_rlng IS r_lz_c1:ADDTEXTFIELD("" + ROUND(init_rtls_lng, 6)).
    SET tf_rlng:STYLE:WIDTH TO 106.
    LOCAL l_relv IS r_lz_c1:ADDLABEL(" El").
    SET l_relv:STYLE TO sk:GET("SX_MUTED").
    SET l_relv:STYLE:WIDTH TO 20.
    LOCAL tf_relv IS r_lz_c1:ADDTEXTFIELD("" + ROUND(init_rtls_elev, 1)).
    SET tf_relv:STYLE:WIDTH TO 44.

    // Populate RTLS preset buttons from LZ.txt (up to 5 buttons in one clean row)
    LOCAL lz_i IS 0.
    UNTIL lz_i >= lz_presets:LENGTH OR lz_i >= 5 {
        LOCAL pad_item IS lz_presets[lz_i].
        LOCAL p_btn IS r_lz_btns:ADDBUTTON(pad_item["NAME"]).
        SET p_btn:STYLE TO sk:GET("SX_BTN_SM").
        LOCAL p_lat_str IS "" + ROUND(pad_item["LAT"], 7).
        LOCAL p_lng_str IS "" + ROUND(pad_item["LNG"], 7).
        bind_lz_preset_btn(p_btn, tf_rlat, tf_rlng, p_lat_str, p_lng_str).
        SET lz_i TO lz_i + 1.
    }

    // Status / Validation strip
    LOCAL lbl_status IS pg_cfg:ADDLABEL("Ready on launchpad.").
    SET lbl_status:STYLE TO sk:GET("SX_MUTED").
    SET lbl_status:STYLE:FONTSIZE TO 11.
    SET lbl_status:STYLE:WORDWRAP TO TRUE.

    // Action Bar (Page 1)
    LOCAL act_cfg IS pg_cfg:ADDHLAYOUT().
    LOCAL btn_est IS act_cfg:ADDBUTTON("RUN ESTIMATE").
    SET btn_est:STYLE TO sk:GET("SX_BTN_PRIMARY").
    LOCAL btn_launch1 IS act_cfg:ADDBUTTON("LAUNCH MISSION").
    SET btn_launch1:STYLE TO sk:BUTTON.

    // ========================================================================
    // PAGE 2: PREFLIGHT DIGITAL TWIN RESULTS & GO/NO-GO BOARD
    // ========================================================================
    LOCAL pg_pre IS pages:ADDVLAYOUT().

    LOCAL pre_meco_card IS pg_pre:ADDVBOX().
    SET pre_meco_card:STYLE TO sk:BOX.
    LOCAL pre_s1 IS pre_meco_card:ADDLABEL("DIGITAL TWIN PREDICTION").
    SET pre_s1:STYLE TO sk:GET("SX_SECTION").
    LOCAL lbl_pre_meco IS pre_meco_card:ADDLABEL("Run Estimate to compute trajectory & ASDS.").
    SET lbl_pre_meco:STYLE TO sk:GET("SX_VAL_MD").
    SET lbl_pre_meco:STYLE:WORDWRAP TO TRUE.
    LOCAL lbl_pre_eb IS pre_meco_card:ADDLABEL("").
    SET lbl_pre_eb:STYLE TO sk:GET("SX_MUTED").
    SET lbl_pre_eb:STYLE:WORDWRAP TO TRUE.

    // Copyable ASDS Coordinates Card
    LOCAL pre_asds_card IS pg_pre:ADDVBOX().
    SET pre_asds_card:STYLE TO sk:BOX.
    LOCAL pre_s2 IS pre_asds_card:ADDLABEL("PREDICTED ASDS COORDINATES (COPYABLE)").
    SET pre_s2:STYLE TO sk:GET("SX_SECTION").
    LOCAL r_asds_cp IS pre_asds_card:ADDHLAYOUT().
    LOCAL l_cplat IS r_asds_cp:ADDLABEL("Lat").
    SET l_cplat:STYLE TO sk:GET("SX_MUTED").
    SET l_cplat:STYLE:WIDTH TO 28.
    LOCAL tf_asds_lat IS r_asds_cp:ADDTEXTFIELD("" + ROUND(PREDICTED_ASDS_LAT, 6)).
    SET tf_asds_lat:STYLE:WIDTH TO 126.
    LOCAL l_cplng IS r_asds_cp:ADDLABEL("  Lng").
    SET l_cplng:STYLE TO sk:GET("SX_MUTED").
    SET l_cplng:STYLE:WIDTH TO 38.
    LOCAL tf_asds_lng IS r_asds_cp:ADDTEXTFIELD("" + ROUND(PREDICTED_ASDS_LNG, 6)).
    SET tf_asds_lng:STYLE:WIDTH TO 132.
    LOCAL lbl_pre_dr IS pre_asds_card:ADDLABEL("Downrange: --- km | Flight Time: --- s").
    SET lbl_pre_dr:STYLE TO sk:GET("SX_MUTED").

    // 4 Envelope GO/NO-GO Badges
    LOCAL bd_fuel IS pg_pre:ADDVBOX().
    SET bd_fuel:STYLE TO sk:GET("SX_BADGE_GO").
    LOCAL lbl_bd_fuel IS bd_fuel:ADDLABEL("S1 FUEL MARGIN : ---").
    SET lbl_bd_fuel:STYLE TO sk:GET("SX_VAL_MD").
    SET lbl_bd_fuel:STYLE:FONTSIZE TO 11.

    LOCAL bd_aero IS pg_pre:ADDVBOX().
    SET bd_aero:STYLE TO sk:GET("SX_BADGE_GO").
    LOCAL lbl_bd_aero IS bd_aero:ADDLABEL("AERO / GLIDE   : ---").
    SET lbl_bd_aero:STYLE TO sk:GET("SX_VAL_MD").
    SET lbl_bd_aero:STYLE:FONTSIZE TO 11.

    LOCAL bd_eb IS pg_pre:ADDVBOX().
    SET bd_eb:STYLE TO sk:GET("SX_BADGE_GO").
    LOCAL lbl_bd_eb IS bd_eb:ADDLABEL("EB WINDOW      : ---").
    SET lbl_bd_eb:STYLE TO sk:GET("SX_VAL_MD").
    SET lbl_bd_eb:STYLE:FONTSIZE TO 11.

    LOCAL bd_s2 IS pg_pre:ADDVBOX().
    SET bd_s2:STYLE TO sk:GET("SX_BADGE_GO").
    LOCAL lbl_bd_s2 IS bd_s2:ADDLABEL("S2 DELTA-V     : ---").
    SET lbl_bd_s2:STYLE TO sk:GET("SX_VAL_MD").
    SET lbl_bd_s2:STYLE:FONTSIZE TO 11.

    // Action Bar (Page 2)
    LOCAL act_pre IS pg_pre:ADDHLAYOUT().
    LOCAL btn_reest IS act_pre:ADDBUTTON("RE-ESTIMATE").
    SET btn_reest:STYLE TO sk:BUTTON.
    LOCAL btn_launch2 IS act_pre:ADDBUTTON("LAUNCH MISSION").
    SET btn_launch2:STYLE TO sk:GET("SX_BTN_PRIMARY").

    // ---- Helper: Sync dynamic visual states ----
    LOCAL refresh_mode_ui IS {
        IF state["LAN_MODE"] = "FIXED" {
            SET btn_lan_ign:STYLE TO sk:GET("SX_SEG_OFF").
            SET btn_lan_fix:STYLE TO sk:GET("SX_SEG_ON").
            lan_box:SHOW().
        } ELSE {
            SET btn_lan_ign:STYLE TO sk:GET("SX_SEG_ON").
            SET btn_lan_fix:STYLE TO sk:GET("SX_SEG_OFF").
            lan_box:HIDE().
        }
        SET btn_lan_ign:STYLE:WIDTH TO 58.
        SET btn_lan_fix:STYLE:WIDTH TO 58.

        IF state["REC_MODE"] = "RTLS" {
            SET btn_asds:STYLE TO sk:GET("SX_SEG_OFF").
            SET btn_rtls:STYLE TO sk:GET("SX_SEG_ON").
            asds_box:HIDE().
            rtls_box:SHOW().
            pre_asds_card:HIDE().
        } ELSE {
            SET btn_asds:STYLE TO sk:GET("SX_SEG_ON").
            SET btn_rtls:STYLE TO sk:GET("SX_SEG_OFF").
            rtls_box:HIDE().
            asds_box:SHOW().
            pre_asds_card:SHOW().
        }
    }.

    LOCAL show_tab IS {
        PARAMETER tab_idx.
        IF tab_idx = 0 {
            pages:SHOWONLY(pg_cfg).
            SET btn_tab_cfg:STYLE TO sk:GET("SX_TAB_ON").
            SET btn_tab_pre:STYLE TO sk:GET("SX_TAB_OFF").
        } ELSE {
            pages:SHOWONLY(pg_pre).
            SET btn_tab_cfg:STYLE TO sk:GET("SX_TAB_OFF").
            SET btn_tab_pre:STYLE TO sk:GET("SX_TAB_ON").
        }
    }.

    // ---- Helper: Validate & persist GUI inputs to asc_cfg, rec_cfg, and disk ----
    LOCAL apply_and_save_inputs IS {
        LOCAL v_pe   IS parse_gui_scalar(tf_pe:TEXT, -1.0).
        LOCAL v_ap   IS parse_gui_scalar(tf_ap:TEXT, -1.0).
        LOCAL v_inc  IS parse_gui_scalar(tf_inc:TEXT, -1.0).
        LOCAL v_lan  IS parse_gui_scalar(tf_lan:TEXT, 0.0).
        LOCAL v_lead IS parse_gui_scalar(tf_lead:TEXT, 150.0).
        LOCAL v_meco IS parse_gui_scalar(tf_meco:TEXT, -1.0).
        LOCAL v_pit  IS parse_gui_scalar(tf_pit:TEXT, -1.0).
        LOCAL v_deck IS parse_gui_scalar(tf_deck:TEXT, 5.5).
        LOCAL v_rlat IS parse_gui_scalar(tf_rlat:TEXT, 28.4858012).
        LOCAL v_rlng IS parse_gui_scalar(tf_rlng:TEXT, -80.5429930).
        LOCAL v_relv IS parse_gui_scalar(tf_relv:TEXT, 0.0).

        IF (NOT v_pe["OK"]) OR v_pe["VAL"] < 120.0 OR v_pe["VAL"] > 2000.0 {
            SET lbl_status:TEXT TO "<color=#F5A623>Invalid Periapsis (must be 120 - 2000 km).</color>".
            RETURN FALSE.
        }
        IF (NOT v_ap["OK"]) OR v_ap["VAL"] < v_pe["VAL"] {
            SET lbl_status:TEXT TO "<color=#F5A623>Invalid Apoapsis (must be >= Periapsis).</color>".
            RETURN FALSE.
        }
        IF (NOT v_inc["OK"]) OR v_inc["VAL"] < 0.0 OR v_inc["VAL"] > 180.0 {
            SET lbl_status:TEXT TO "<color=#F5A623>Invalid Inclination (must be 0 - 180 deg).</color>".
            RETURN FALSE.
        }
        IF (NOT v_meco["OK"]) OR v_meco["VAL"] < 100.0 OR v_meco["VAL"] > 450.0 {
            SET lbl_status:TEXT TO "<color=#F5A623>Invalid MECO Mass (must be 100 - 450 t).</color>".
            RETURN FALSE.
        }
        IF (NOT v_pit["OK"]) OR v_pit["VAL"] < 10.0 OR v_pit["VAL"] > 60.0 {
            SET lbl_status:TEXT TO "<color=#F5A623>Invalid Pitch End (must be 10 - 60 deg).</color>".
            RETURN FALSE.
        }
        IF state["REC_MODE"] = "RTLS" AND ((NOT v_rlat["OK"]) OR (NOT v_rlng["OK"])) {
            SET lbl_status:TEXT TO "<color=#F5A623>Invalid RTLS Pad Latitude / Longitude.</color>".
            RETURN FALSE.
        }

        SET asc_cfg["MECO_MASS"] TO v_meco["VAL"].
        SET asc_cfg["RECOVERY_MODE"] TO state["REC_MODE"].
        SET asc_cfg["TARGET_ORBIT"]["PERIAPSIS"] TO v_pe["VAL"] * 1000.0.
        SET asc_cfg["TARGET_ORBIT"]["APOAPSIS"] TO v_ap["VAL"] * 1000.0.
        SET asc_cfg["TARGET_ORBIT"]["INCLINATION"] TO v_inc["VAL"].
        SET asc_cfg["TARGET_ORBIT"]["LAN_MODE"] TO state["LAN_MODE"].
        IF v_lan["OK"]  { SET asc_cfg["TARGET_ORBIT"]["LAN"] TO v_lan["VAL"]. }
        IF v_lead["OK"] { SET asc_cfg["TARGET_ORBIT"]["LAN_LEAD_TIME"] TO v_lead["VAL"]. }
        SET asc_cfg["TARGET_ORBIT"]["AUTO_WARP"] TO chk_warp:PRESSED.
        SET asc_cfg["ASCENT_PROFILE"]["TARGET_PITCH_END"] TO v_pit["VAL"].

        SET rec_cfg["RECOVERY_MODE"] TO state["REC_MODE"].
        IF v_deck["OK"] AND rec_cfg:HASKEY("ASDS_PROFILE") {
            SET rec_cfg["ASDS_PROFILE"]["DECK_ELEVATION"] TO v_deck["VAL"].
        }
        IF state["REC_MODE"] = "RTLS" {
            SET rec_cfg["LANDING_SITE"]["LATITUDE"] TO v_rlat["VAL"].
            SET rec_cfg["LANDING_SITE"]["LONGITUDE"] TO v_rlng["VAL"].
            IF v_relv["OK"] { SET rec_cfg["LANDING_SITE"]["ELEVATION"] TO v_relv["VAL"]. }
        }

        write_ascent_config_file(asc_cfg).
        write_recovery_config_file(rec_cfg, state["REC_MODE"], v_rlat["VAL"], v_rlng["VAL"], v_relv["VAL"]).
        SET lbl_status:TEXT TO "<color=#18D26E>Configs saved to 0:/config/.</color>".
        RETURN TRUE.
    }.

    // ---- Wire Callbacks ----
    SET btn_close:ONCLICK TO { SET state["ACTION"] TO "EXIT". }.
    SET btn_tab_cfg:ONCLICK TO { show_tab(0). }.
    SET btn_tab_pre:ONCLICK TO { show_tab(1). }.

    SET btn_lan_ign:ONCLICK TO { SET state["LAN_MODE"] TO "IGNORE". refresh_mode_ui(). }.
    SET btn_lan_fix:ONCLICK TO { SET state["LAN_MODE"] TO "FIXED". refresh_mode_ui(). }.
    SET btn_asds:ONCLICK TO { SET state["REC_MODE"] TO "ASDS". refresh_mode_ui(). }.
    SET btn_rtls:ONCLICK TO { SET state["REC_MODE"] TO "RTLS". refresh_mode_ui(). }.

    SET btn_est:ONCLICK TO { SET state["EST_REQ"] TO TRUE. }.
    SET btn_reest:ONCLICK TO { SET state["EST_REQ"] TO TRUE. }.

    LOCAL on_launch_click IS {
        IF apply_and_save_inputs() {
            SET state["ACTION"] TO "LAUNCH".
        } ELSE {
            show_tab(0).
        }
    }.
    SET btn_launch1:ONCLICK TO on_launch_click.
    SET btn_launch2:ONCLICK TO on_launch_click.

    refresh_mode_ui().
    show_tab(0).
    win:SHOW().

    // ---- Interactive Pad Event Loop ----
    UNTIL state["ACTION"] <> "WAIT" {
        IF state["EST_REQ"] {
            SET state["EST_REQ"] TO FALSE.
            IF apply_and_save_inputs() {
                SET lbl_status:TEXT TO "<color=#00A3FF>Running 3D-RK4 Digital Twin...</color>".
                WAIT 0.02.
                LOCAL old_ipu IS CONFIG:IPU.
                SET CONFIG:IPU TO 2000.
                LOCAL t0 IS TIME:SECONDS.
                LOCAL sim IS run_preflight_asds_digital_twin(asc_cfg, rec_cfg, 1.00).
                LOCAL elapsed IS TIME:SECONDS - t0.
                SET CONFIG:IPU TO old_ipu.

                LOCAL asc IS sim["ASC"].
                LOCAL desc IS sim["DESC"].
                LOCAL asds_geo IS desc["ASDS_GEO"].

                // Persist updated ASDS coordinates and refresh recovery_config
                write_asds_predicted_file(asds_geo:LAT, asds_geo:LNG).
                SET PREDICTED_ASDS_LAT TO ROUND(asds_geo:LAT, 6).
                SET PREDICTED_ASDS_LNG TO ROUND(asds_geo:LNG, 6).

                SET tf_asds_lat:TEXT TO "" + ROUND(asds_geo:LAT, 6).
                SET tf_asds_lng:TEXT TO "" + ROUND(asds_geo:LNG, 6).
                SET lbl_asds_cur:TEXT TO "ASDS: " + ROUND(asds_geo:LAT, 5) + ", " + ROUND(asds_geo:LNG, 5).

                LOCAL br_str IS "North".
                IF sim["GO_SOUTH"] { SET br_str TO "South". }
                SET lbl_pre_meco:TEXT TO "Az " + ROUND(sim["AZIMUTH_DEG"], 1) + " deg (" + br_str + ") | MECO T+" +
                                         ROUND(asc["T_MECO"], 0) + "s @ " + ROUND(asc["H_MECO"] / 1000.0, 1) +
                                         " km (Ap " + ROUND(desc["MAX_ALT_M"] / 1000.0, 0) + " km)".
                SET lbl_pre_dr:TEXT TO "Downrange: " + ROUND(sim["DOWNRANGE_KM"], 1) + " km  |  Flight: " +
                                       ROUND(desc["TOTAL_TIME"], 0) + " s  (" + ROUND(elapsed, 1) + "s sim)".

                // Badge 1: S1 Fuel Margin
                IF sim["FUEL_OK"] {
                    set_badge_style(bd_fuel, sk, "GO").
                    SET lbl_bd_fuel:TEXT TO "[GO]    S1 Margin: +" + ROUND(sim["FUEL_MARGIN_T"], 2) + " t  (EB " + ROUND(sim["EB_FUEL_T"], 1) + "t / Land " + ROUND(sim["LAND_FUEL_T"], 1) + "t)".
                } ELSE IF sim["FUEL_MARGIN_T"] > 1.0 {
                    set_badge_style(bd_fuel, sk, "WARN").
                    SET lbl_bd_fuel:TEXT TO "[WARN]  S1 Margin: +" + ROUND(sim["FUEL_MARGIN_T"], 2) + " t (tight; raise MECO_MASS)".
                } ELSE {
                    set_badge_style(bd_fuel, sk, "NOGO").
                    SET lbl_bd_fuel:TEXT TO "[NO-GO] S1 Margin: " + ROUND(sim["FUEL_MARGIN_T"], 2) + " t (raise MECO_MASS)".
                }

                // Badge 2: Aero / Glide
                IF sim["AERO_OK"] {
                    set_badge_style(bd_aero, sk, "GO").
                    SET lbl_bd_aero:TEXT TO "[GO]    Max-Q " + ROUND(desc["MAX_Q_KPA"], 1) + " kPa (" + ROUND(desc["MAX_G"], 1) + " G) | Glide +/-" + ROUND(desc["GLIDE_RADIUS_M"] / 1000.0, 1) + " km".
                } ELSE {
                    set_badge_style(bd_aero, sk, "WARN").
                    SET lbl_bd_aero:TEXT TO "[WARN]  Max-Q " + ROUND(desc["MAX_Q_KPA"], 1) + " kPa (" + ROUND(desc["MAX_G"], 1) + " G) | Steep entry".
                }

                // Badge 3: EB Interface & Window
                IF state["REC_MODE"] <> "RTLS" {
                    LOCAL lift_tag IS "".
                    IF sim["EB_ALT_LIFTED"] { SET lift_tag TO " (auto-lifted)". }
                    SET lbl_pre_eb:TEXT TO "EB Start " + ROUND(sim["COAST_ENTRY_ALT_KM"], 1) + " km" + lift_tag +
                                           " | Near End " + ROUND(sim["EB_NEAR_ALT_KM"], 1) + " km / " +
                                           ROUND(sim["EB_NEAR_SPD"], 0) + " m/s (" + sim["EB_NEAR_REASON"] + ")".
                    IF sim["EB_WINDOW_KM"] >= 4.5 AND sim["EB_NEAR_ALT_KM"] >= 38.0 AND sim["EB_NEAR_REASON"] <> "FUEL" {
                        set_badge_style(bd_eb, sk, "GO").
                        SET lbl_bd_eb:TEXT TO "[GO]    EB Win " + ROUND(sim["EB_WINDOW_KM"], 1) + " km (-" + ROUND(sim["EB_NEAR_MARGIN_KM"], 1) + " / +" + ROUND(sim["EB_FAR_MARGIN_KM"], 1) + " km)".
                    } ELSE {
                        set_badge_style(bd_eb, sk, "WARN").
                        SET lbl_bd_eb:TEXT TO "[WARN]  EB Win " + ROUND(sim["EB_WINDOW_KM"], 1) + " km (" + sim["EB_NEAR_REASON"] + " @ " + ROUND(sim["EB_NEAR_ALT_KM"], 1) + " km)".
                    }
                } ELSE {
                    SET lbl_pre_eb:TEXT TO "RTLS Pad: " + tf_rlat:TEXT + ", " + tf_rlng:TEXT.
                    set_badge_style(bd_eb, sk, "GO").
                    SET lbl_bd_eb:TEXT TO "[GO]    RTLS Boostback Mode (58.0 km interface)".
                }

                // Badge 4: S2 Delta-V
                IF sim["S2_OK"] {
                    set_badge_style(bd_s2, sk, "GO").
                    SET lbl_bd_s2:TEXT TO "[GO]    S2 dV: " + ROUND(sim["S2_DV_REQ"], 0) + " / " + ROUND(sim["S2_DV_AVAIL"], 0) + " m/s (+" + ROUND(sim["S2_DV_MARGIN"], 0) + ")".
                } ELSE {
                    set_badge_style(bd_s2, sk, "NOGO").
                    SET lbl_bd_s2:TEXT TO "[NO-GO] S2 dV: " + ROUND(sim["S2_DV_REQ"], 0) + " / " + ROUND(sim["S2_DV_AVAIL"], 0) + " m/s (" + ROUND(sim["S2_DV_MARGIN"], 0) + ")".
                }

                SET state["HAS_EST"] TO TRUE.
                SET btn_launch1:STYLE TO sk:GET("SX_BTN_PRIMARY").
                SET lbl_status:TEXT TO "<color=#18D26E>Estimate complete (" + ROUND(elapsed, 1) + "s). ASDS saved.</color>".
                show_tab(1).
            }
        }
        WAIT 0.05.
    }

    win:HIDE().
    win:DISPOSE().
    RETURN state["ACTION"].
}
