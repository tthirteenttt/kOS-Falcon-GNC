// ============================================================================
// Launchpad Mission Control & Preflight GUI (mission_gui.ks) v2.0.1
// ----------------------------------------------------------------------------
// 500 px dark UI for configuring target orbit, recovery mode (ASDS / RTLS +
// LZ.txt presets), running the pre-flight RK4 trajectory predictor, inspecting
// GO/NO-GO checks, and launching ascent.ks directly.
// ============================================================================

RUNONCEPATH("0:/lib/gui/gui_skin.ks").
RUNONCEPATH("0:/lib/gui/config_io.ks").
RUNONCEPATH("0:/lib/guidance/lan_window.ks").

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
    LOCAL win IS GUI(500).
    sx_apply_skin(win).
    SET win:X TO 48.
    SET win:Y TO 72.

    LOCAL tgt_o IS asc_cfg["TARGET_ORBIT"].
    LOCAL prof IS asc_cfg["ASCENT_PROFILE"].
    LOCAL rec_mode IS asc_cfg["RECOVERY_MODE"].
    LOCAL lan_mode IS "IGNORE".
    IF tgt_o:HASKEY("LAN_MODE") { SET lan_mode TO tgt_o["LAN_MODE"]. }
    LOCAL auto_warp_val IS TRUE.
    IF tgt_o:HASKEY("AUTO_WARP") { SET auto_warp_val TO tgt_o["AUTO_WARP"]. }
    LOCAL branch_mode IS "AUTO".
    IF prof:HASKEY("LAUNCH_SOUTH") {
        LOCAL raw_ls IS prof["LAUNCH_SOUTH"].
        IF raw_ls:ISTYPE("Boolean") {
            IF raw_ls { SET branch_mode TO "SOUTH". }
            ELSE { SET branch_mode TO "NORTH". }
        } ELSE {
            LOCAL ls_raw IS "" + raw_ls.
            LOCAL ls_up IS ls_raw:TOUPPER.
            IF ls_up = "TRUE" OR ls_up = "SOUTH" { SET branch_mode TO "SOUTH". }
            ELSE IF ls_up = "FALSE" OR ls_up = "NORTH" { SET branch_mode TO "NORTH". }
            ELSE IF ls_up = "NEAREST" { SET branch_mode TO "NEAREST". }
            ELSE { SET branch_mode TO "AUTO". }
        }
    }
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
        "BRANCH", branch_mode,
        "AUTO_WARP", auto_warp_val,
        "ACTION", "WAIT",
        "HAS_EST", FALSE,
        "EST_REQ", FALSE,
        "LAUNCH_REQ", FALSE
    ).

    // ---- Title Bar ----
    LOCAL hdr IS win:ADDHLAYOUT().
    sx_lbl(hdr, "<b>FALCON 9 GNC</b>", 16, sx_col_white(), "LEFT").
    sx_lbl(hdr, "v2.0 MISSION CONTROL", 13, sx_col_muted(), "RIGHT").
    LOCAL btn_close IS sx_btn(hdr, "X", "DEFAULT", 30, 26, 13).

    // ---- Top Navigation Tabs (ADDSTACK) ----
    LOCAL tab_bar IS win:ADDHLAYOUT().
    LOCAL btn_tab_cfg IS sx_btn(tab_bar, "MISSION SETUP", "TAB_ON", 0, 32, 13).
    LOCAL btn_tab_pre IS sx_btn(tab_bar, "PREFLIGHT / ASDS", "TAB_OFF", 0, 32, 13).
    sx_set_rect(btn_tab_cfg:STYLE:MARGIN, 0, 0, 2, 6).
    sx_set_rect(btn_tab_pre:STYLE:MARGIN, 0, 0, 2, 6).

    LOCAL pages IS win:ADDSTACK().

    // ========================================================================
    // PAGE 1: MISSION SETUP (Orbit + Recovery + Launchpad Controls)
    // ========================================================================
    LOCAL pg_cfg IS pages:ADDVLAYOUT().

    // ---- Card A: Target Orbit ----
    LOCAL orb_card IS pg_cfg:ADDVBOX().
    sx_lbl(orb_card, "TARGET ORBIT", 11, sx_col_label(), "LEFT").

    // Row: Periapsis / Apoapsis (km)
    LOCAL r_peap IS orb_card:ADDHLAYOUT().
    sx_lbl(r_peap, "Pe (km)", 13, sx_col_muted(), "LEFT", 82).
    LOCAL tf_pe IS sx_field(r_peap, "" + ROUND(tgt_o["PERIAPSIS"] / 1000.0, 2), 124).
    sx_lbl(r_peap, "", 12, sx_col_muted(), "LEFT", 20).
    sx_lbl(r_peap, "Ap (km)", 13, sx_col_muted(), "LEFT", 82).
    LOCAL tf_ap IS sx_field(r_peap, "" + ROUND(tgt_o["APOAPSIS"] / 1000.0, 2), 124).

    // Row: Inclination / LAN Mode
    LOCAL r_inc IS orb_card:ADDHLAYOUT().
    sx_lbl(r_inc, "Inc (deg)", 13, sx_col_muted(), "LEFT", 82).
    LOCAL tf_inc IS sx_field(r_inc, "" + ROUND(tgt_o["INCLINATION"], 2), 124).
    sx_lbl(r_inc, "", 12, sx_col_muted(), "LEFT", 20).
    sx_lbl(r_inc, "LAN", 13, sx_col_muted(), "LEFT", 48).
    LOCAL btn_lan_ign IS sx_btn(r_inc, "IGNORE", "SEG_ON", 76, 30, 12).
    LOCAL btn_lan_fix IS sx_btn(r_inc, "FIXED", "SEG_OFF", 76, 30, 12).

    // Conditional FIXED LAN row
    LOCAL lan_box IS orb_card:ADDVLAYOUT().
    LOCAL r_lan IS lan_box:ADDHLAYOUT().
    sx_lbl(r_lan, "LAN (deg)", 13, sx_col_muted(), "LEFT", 82).
    LOCAL tf_lan IS sx_field(r_lan, "" + ROUND(tgt_o["LAN"], 2), 92).
    sx_lbl(r_lan, "Lead (s)", 13, sx_col_muted(), "RIGHT", 76).
    LOCAL tf_lead IS sx_field(r_lan, "" + ROUND(tgt_o["LAN_LEAD_TIME"], 0), 76).
    LOCAL chk_warp IS r_lan:ADDCHECKBOX("Auto Warp", auto_warp_val).
    SET chk_warp:STYLE:FONTSIZE TO 13.
    SET chk_warp:STYLE:WIDTH TO 102.
    LOCAL lbl_lan_win IS sx_lbl(lan_box, "Window: T- --:--:--", 12, sx_col_cyan(), "LEFT").

    // Row: Launch Branch / Azimuth direction (AUTO / NORTH / SOUTH / NEAREST)
    LOCAL r_br IS orb_card:ADDHLAYOUT().
    sx_lbl(r_br, "Branch", 13, sx_col_muted(), "LEFT", 82).
    LOCAL btn_br_auto IS sx_btn(r_br, "AUTO",    "SEG_ON",  76, 28, 12).
    LOCAL btn_br_n    IS sx_btn(r_br, "NORTH",   "SEG_OFF", 82, 28, 12).
    LOCAL btn_br_s    IS sx_btn(r_br, "SOUTH",   "SEG_OFF", 82, 28, 12).
    LOCAL btn_br_near IS sx_btn(r_br, "NEAREST", "SEG_OFF", 96, 28, 12).

    // ---- Card B: Stage 1 & Recovery ----
    LOCAL rec_card IS pg_cfg:ADDVBOX().
    sx_lbl(rec_card, "STAGE 1 & RECOVERY", 11, sx_col_label(), "LEFT").

    // Segmented Recovery Mode selector (full-width 50/50 split)
    LOCAL r_rmode IS rec_card:ADDHLAYOUT().
    LOCAL btn_asds IS sx_btn(r_rmode, "ASDS  DRONE SHIP", "SEG_ON", 0, 32, 13).
    LOCAL btn_rtls IS sx_btn(r_rmode, "RTLS  RETURN TO PAD", "SEG_OFF", 0, 32, 13).

    // MECO Mass / Terminal Pitch End
    LOCAL r_meco IS rec_card:ADDHLAYOUT().
    sx_lbl(r_meco, "MECO (t)", 13, sx_col_muted(), "LEFT", 82).
    LOCAL tf_meco IS sx_field(r_meco, "" + ROUND(asc_cfg["MECO_MASS"], 1), 124).
    sx_lbl(r_meco, "", 12, sx_col_muted(), "LEFT", 20).
    sx_lbl(r_meco, "Pitch (deg)", 13, sx_col_muted(), "LEFT", 82).
    LOCAL tf_pit IS sx_field(r_meco, "" + ROUND(prof["TARGET_PITCH_END"], 1), 124).

    // Conditional ASDS details
    LOCAL asds_box IS rec_card:ADDVLAYOUT().
    LOCAL r_deck IS asds_box:ADDHLAYOUT().
    sx_lbl(r_deck, "Deck (m)", 13, sx_col_muted(), "LEFT", 82).
    LOCAL tf_deck IS sx_field(r_deck, "" + ROUND(deck_elev, 1), 92).
    sx_lbl(r_deck, "   5.5 m ASOG barge  /  0.0 m Ocean", 12, sx_col_muted(), "LEFT").

    LOCAL lbl_asds_cur IS sx_lbl(asds_box, "Predicted ASDS: " + ROUND(PREDICTED_ASDS_LAT, 5) + ",  " + ROUND(PREDICTED_ASDS_LNG, 5), 13, sx_col_cyan(), "LEFT").

    // Conditional RTLS details (LZ.txt dynamic pad preset buttons + editable coords)
    LOCAL rtls_box IS rec_card:ADDVLAYOUT().
    LOCAL r_lz_btns IS rtls_box:ADDHLAYOUT().
    sx_lbl(r_lz_btns, "LZ Pads", 13, sx_col_muted(), "LEFT", 68).

    LOCAL r_lz_c1 IS rtls_box:ADDHLAYOUT().
    sx_lbl(r_lz_c1, "Lat", 13, sx_col_muted(), "LEFT", 32).
    LOCAL tf_rlat IS sx_field(r_lz_c1, "" + ROUND(init_rtls_lat, 6), 136).
    sx_lbl(r_lz_c1, "Lng", 13, sx_col_muted(), "RIGHT", 42).
    LOCAL tf_rlng IS sx_field(r_lz_c1, "" + ROUND(init_rtls_lng, 6), 140).
    sx_lbl(r_lz_c1, "El", 13, sx_col_muted(), "RIGHT", 28).
    LOCAL tf_relv IS sx_field(r_lz_c1, "" + ROUND(init_rtls_elev, 1), 54).

    // Populate RTLS preset buttons from LZ.txt (up to 5 buttons in one clean row)
    LOCAL lz_i IS 0.
    UNTIL lz_i >= lz_presets:LENGTH OR lz_i >= 5 {
        LOCAL pad_item IS lz_presets[lz_i].
        LOCAL p_btn IS sx_btn(r_lz_btns, pad_item["NAME"], "DEFAULT", 0, 28, 12).
        LOCAL p_lat_str IS "" + ROUND(pad_item["LAT"], 7).
        LOCAL p_lng_str IS "" + ROUND(pad_item["LNG"], 7).
        bind_lz_preset_btn(p_btn, tf_rlat, tf_rlng, p_lat_str, p_lng_str).
        SET lz_i TO lz_i + 1.
    }

    // Status / Validation strip
    LOCAL lbl_status IS sx_lbl(pg_cfg, "Ready on launchpad.", 13, sx_col_muted(), "LEFT", 0, TRUE).

    // Action Bar (Page 1)
    LOCAL act_cfg IS pg_cfg:ADDHLAYOUT().
    LOCAL btn_est IS sx_btn(act_cfg, "RUN ESTIMATE", "PRIMARY", 0, 36, 13).
    LOCAL btn_launch1 IS sx_btn(act_cfg, "LAUNCH MISSION", "DEFAULT", 0, 36, 13).

    // ========================================================================
    // PAGE 2: PREFLIGHT PREDICTION RESULTS & GO/NO-GO BOARD
    // ========================================================================
    LOCAL pg_pre IS pages:ADDVLAYOUT().

    LOCAL pre_meco_card IS pg_pre:ADDVBOX().
    sx_lbl(pre_meco_card, "TRAJECTORY PREDICTION", 11, sx_col_label(), "LEFT").
    LOCAL lbl_pre_meco IS sx_lbl(pre_meco_card, "Run Estimate to compute trajectory & ASDS.", 13, sx_col_white(), "LEFT", 0, TRUE).
    LOCAL lbl_pre_eb IS sx_lbl(pre_meco_card, "", 13, sx_col_muted(), "LEFT", 0, TRUE).

    // Copyable ASDS Coordinates Card
    LOCAL pre_asds_card IS pg_pre:ADDVBOX().
    sx_lbl(pre_asds_card, "PREDICTED ASDS COORDINATES (COPYABLE)", 11, sx_col_label(), "LEFT").
    LOCAL r_asds_cp IS pre_asds_card:ADDHLAYOUT().
    sx_lbl(r_asds_cp, "Lat", 13, sx_col_muted(), "LEFT", 34).
    LOCAL tf_asds_lat IS sx_field(r_asds_cp, "" + ROUND(PREDICTED_ASDS_LAT, 6), 174).
    sx_lbl(r_asds_cp, "Lng", 13, sx_col_muted(), "RIGHT", 46).
    LOCAL tf_asds_lng IS sx_field(r_asds_cp, "" + ROUND(PREDICTED_ASDS_LNG, 6), 178).
    LOCAL lbl_pre_dr IS sx_lbl(pre_asds_card, "Downrange: --- km  |  Flight Time: --- s", 13, sx_col_muted(), "LEFT", 0, TRUE).

    // 4 Envelope GO/NO-GO Badges
    LOCAL bd_fuel IS sx_badge_box(pg_pre, "GO").
    LOCAL lbl_bd_fuel IS sx_lbl(bd_fuel, "S1 FUEL MARGIN : ---", 13, sx_col_white(), "LEFT", 0, TRUE).

    LOCAL bd_aero IS sx_badge_box(pg_pre, "GO").
    LOCAL lbl_bd_aero IS sx_lbl(bd_aero, "AERO / GLIDE   : ---", 13, sx_col_white(), "LEFT", 0, TRUE).

    LOCAL bd_eb IS sx_badge_box(pg_pre, "GO").
    LOCAL lbl_bd_eb IS sx_lbl(bd_eb, "EB WINDOW      : ---", 13, sx_col_white(), "LEFT", 0, TRUE).

    LOCAL bd_s2 IS sx_badge_box(pg_pre, "GO").
    LOCAL lbl_bd_s2 IS sx_lbl(bd_s2, "S2 DELTA-V     : ---", 13, sx_col_white(), "LEFT", 0, TRUE).

    // Action Bar (Page 2)
    LOCAL act_pre IS pg_pre:ADDHLAYOUT().
    LOCAL btn_reest IS sx_btn(act_pre, "RE-ESTIMATE", "DEFAULT", 0, 36, 13).
    LOCAL btn_launch2 IS sx_btn(act_pre, "LAUNCH MISSION", "PRIMARY", 0, 36, 13).

    // ---- Helper: Sync dynamic visual states (mutates ONLY private button styles) ----
    LOCAL refresh_mode_ui IS {
        IF state["LAN_MODE"] = "FIXED" {
            sx_set_btn_variant(btn_lan_ign, "SEG_OFF").
            sx_set_btn_variant(btn_lan_fix, "SEG_ON").
            lan_box:SHOW().
        } ELSE {
            sx_set_btn_variant(btn_lan_ign, "SEG_ON").
            sx_set_btn_variant(btn_lan_fix, "SEG_OFF").
            lan_box:HIDE().
        }

        sx_set_btn_variant(btn_br_auto, "SEG_OFF").
        sx_set_btn_variant(btn_br_n,    "SEG_OFF").
        sx_set_btn_variant(btn_br_s,    "SEG_OFF").
        sx_set_btn_variant(btn_br_near, "SEG_OFF").
        IF state["BRANCH"] = "NORTH" {
            sx_set_btn_variant(btn_br_n, "SEG_ON").
        } ELSE IF state["BRANCH"] = "SOUTH" {
            sx_set_btn_variant(btn_br_s, "SEG_ON").
        } ELSE IF state["BRANCH"] = "NEAREST" {
            sx_set_btn_variant(btn_br_near, "SEG_ON").
        } ELSE {
            sx_set_btn_variant(btn_br_auto, "SEG_ON").
        }

        IF state["REC_MODE"] = "RTLS" {
            sx_set_btn_variant(btn_asds, "SEG_OFF").
            sx_set_btn_variant(btn_rtls, "SEG_ON").
            asds_box:HIDE().
            rtls_box:SHOW().
            pre_asds_card:HIDE().
        } ELSE {
            sx_set_btn_variant(btn_asds, "SEG_ON").
            sx_set_btn_variant(btn_rtls, "SEG_OFF").
            rtls_box:HIDE().
            asds_box:SHOW().
            pre_asds_card:SHOW().
        }
    }.

    LOCAL show_tab IS {
        PARAMETER tab_idx.
        IF tab_idx = 0 {
            pages:SHOWONLY(pg_cfg).
            sx_set_btn_variant(btn_tab_cfg, "TAB_ON").
            sx_set_btn_variant(btn_tab_pre, "TAB_OFF").
        } ELSE {
            pages:SHOWONLY(pg_pre).
            sx_set_btn_variant(btn_tab_cfg, "TAB_OFF").
            sx_set_btn_variant(btn_tab_pre, "TAB_ON").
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
        IF state["BRANCH"] = "SOUTH" {
            SET asc_cfg["ASCENT_PROFILE"]["LAUNCH_SOUTH"] TO TRUE.
        } ELSE IF state["BRANCH"] = "NORTH" {
            SET asc_cfg["ASCENT_PROFILE"]["LAUNCH_SOUTH"] TO FALSE.
        } ELSE IF state["BRANCH"] = "NEAREST" {
            SET asc_cfg["ASCENT_PROFILE"]["LAUNCH_SOUTH"] TO "NEAREST".
        } ELSE {
            SET asc_cfg["ASCENT_PROFILE"]["LAUNCH_SOUTH"] TO "AUTO".
        }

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
    SET btn_br_auto:ONCLICK TO { SET state["BRANCH"] TO "AUTO".    refresh_mode_ui(). }.
    SET btn_br_n:ONCLICK    TO { SET state["BRANCH"] TO "NORTH".   refresh_mode_ui(). }.
    SET btn_br_s:ONCLICK    TO { SET state["BRANCH"] TO "SOUTH".   refresh_mode_ui(). }.
    SET btn_br_near:ONCLICK TO {
        SET state["BRANCH"] TO "NEAREST".
        IF state["LAN_MODE"] <> "FIXED" {
            SET lbl_status:TEXT TO "<color=#8E96A4>NEAREST picks the sooner North/South window in FIXED LAN mode.</color>".
        }
        refresh_mode_ui().
    }.
    SET btn_asds:ONCLICK TO { SET state["REC_MODE"] TO "ASDS". refresh_mode_ui(). }.
    SET btn_rtls:ONCLICK TO { SET state["REC_MODE"] TO "RTLS". refresh_mode_ui(). }.

    SET btn_est:ONCLICK TO { SET state["EST_REQ"] TO TRUE. }.
    SET btn_reest:ONCLICK TO { SET state["EST_REQ"] TO TRUE. }.

    SET btn_launch1:ONCLICK TO { SET state["LAUNCH_REQ"] TO TRUE. }.
    SET btn_launch2:ONCLICK TO { SET state["LAUNCH_REQ"] TO TRUE. }.

    refresh_mode_ui().
    show_tab(0).
    win:SHOW().

    // ---- Interactive Pad Event Loop (all disk I/O runs safely outside ONCLICK triggers) ----
    LOCAL win_tick IS 0.
    UNTIL state["ACTION"] <> "WAIT" {
        IF state["LAN_MODE"] = "FIXED" AND MOD(win_tick, 5) = 0 {
            LOCAL w_inc  IS parse_gui_scalar(tf_inc:TEXT, 28.6).
            LOCAL w_lan  IS parse_gui_scalar(tf_lan:TEXT, 0.0).
            LOCAL w_lead IS parse_gui_scalar(tf_lead:TEXT, 150.0).
            IF w_inc["OK"] AND w_lan["OK"] AND w_lead["OK"] {
                LOCAL w_ls IS "AUTO".
                IF state["BRANCH"] = "SOUTH" { SET w_ls TO TRUE. }
                ELSE IF state["BRANCH"] = "NORTH" { SET w_ls TO FALSE. }
                ELSE IF state["BRANCH"] = "NEAREST" { SET w_ls TO "NEAREST". }
                LOCAL w_gs IS resolve_launch_south_branch(
                    SHIP:GEOPOSITION, w_inc["VAL"], w_ls, w_lan["VAL"], w_lead["VAL"], TRUE
                ).
                LOCAL w_st IS compute_lan_window_status(w_inc["VAL"], w_lan["VAL"], w_gs, w_lead["VAL"]).
                LOCAL w_br IS "North".
                IF w_gs { SET w_br TO "South". }
                LOCAL w_clk IS sx_format_clock("T- ", w_st["T_WAIT"], TRUE).
                SET lbl_lan_win:TEXT TO "Window: " + w_clk + "  |  " + w_br + "  |  dLAN " + ROUND(w_st["DELTA_LAN"], 2) + " deg".
            } ELSE {
                SET lbl_lan_win:TEXT TO "Window: enter valid Inc / LAN / Lead".
            }
        }
        SET win_tick TO win_tick + 1.
        IF state["LAUNCH_REQ"] {
            SET state["LAUNCH_REQ"] TO FALSE.
            IF apply_and_save_inputs() {
                SET state["ACTION"] TO "LAUNCH".
            } ELSE {
                show_tab(0).
            }
        }
        IF state["EST_REQ"] {
            SET state["EST_REQ"] TO FALSE.
            IF apply_and_save_inputs() {
                SET lbl_status:TEXT TO "<color=#00A3FF>Running RK4 Trajectory Predictor...</color>".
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

                write_asds_predicted_file(asds_geo:LAT, asds_geo:LNG).
                SET PREDICTED_ASDS_LAT TO ROUND(asds_geo:LAT, 6).
                SET PREDICTED_ASDS_LNG TO ROUND(asds_geo:LNG, 6).
                IF state["REC_MODE"] <> "RTLS" {
                    SET rec_cfg["LANDING_SITE"]["LATITUDE"] TO PREDICTED_ASDS_LAT.
                    SET rec_cfg["LANDING_SITE"]["LONGITUDE"] TO PREDICTED_ASDS_LNG.
                }

                SET tf_asds_lat:TEXT TO "" + ROUND(asds_geo:LAT, 6).
                SET tf_asds_lng:TEXT TO "" + ROUND(asds_geo:LNG, 6).
                SET lbl_asds_cur:TEXT TO "Predicted ASDS: " + ROUND(asds_geo:LAT, 5) + ",  " + ROUND(asds_geo:LNG, 5).

                LOCAL br_str IS "North".
                IF sim["GO_SOUTH"] { SET br_str TO "South". }
                SET lbl_pre_meco:TEXT TO "Az " + ROUND(sim["AZIMUTH_DEG"], 1) + " deg (" + br_str + ")  |  MECO T+" +
                                         ROUND(asc["T_MECO"], 0) + "s @ " + ROUND(asc["H_MECO"] / 1000.0, 1) +
                                         " km  (Ap " + ROUND(desc["MAX_ALT_M"] / 1000.0, 0) + " km)".
                SET lbl_pre_dr:TEXT TO "Downrange: " + ROUND(sim["DOWNRANGE_KM"], 1) + " km  |  Flight Time: " +
                                       ROUND(desc["TOTAL_TIME"], 0) + " s  (" + ROUND(elapsed, 1) + "s sim)".

                // Badge 1: S1 Fuel Margin
                IF sim["FUEL_OK"] {
                    sx_set_badge_kind(bd_fuel, "GO").
                    SET lbl_bd_fuel:TEXT TO "[GO]    S1 Margin: +" + ROUND(sim["FUEL_MARGIN_T"], 2) + " t  (EB " + ROUND(sim["EB_FUEL_T"], 1) + "t / Land " + ROUND(sim["LAND_FUEL_T"], 1) + "t)".
                } ELSE IF sim["FUEL_MARGIN_T"] > 1.0 {
                    sx_set_badge_kind(bd_fuel, "WARN").
                    SET lbl_bd_fuel:TEXT TO "[WARN]  S1 Margin: +" + ROUND(sim["FUEL_MARGIN_T"], 2) + " t  (tight; raise MECO_MASS)".
                } ELSE {
                    sx_set_badge_kind(bd_fuel, "NOGO").
                    SET lbl_bd_fuel:TEXT TO "[NO-GO] S1 Margin: " + ROUND(sim["FUEL_MARGIN_T"], 2) + " t  (raise MECO_MASS)".
                }

                // Badge 2: Aero / Glide
                IF sim["AERO_OK"] {
                    sx_set_badge_kind(bd_aero, "GO").
                    SET lbl_bd_aero:TEXT TO "[GO]    Max-Q " + ROUND(desc["MAX_Q_KPA"], 1) + " kPa (" + ROUND(desc["MAX_G"], 1) + " G)  |  Glide +/-" + ROUND(desc["GLIDE_RADIUS_M"] / 1000.0, 1) + " km".
                } ELSE {
                    sx_set_badge_kind(bd_aero, "WARN").
                    SET lbl_bd_aero:TEXT TO "[WARN]  Max-Q " + ROUND(desc["MAX_Q_KPA"], 1) + " kPa (" + ROUND(desc["MAX_G"], 1) + " G)  |  Steep entry".
                }

                // Badge 3: EB Interface & Window
                IF state["REC_MODE"] <> "RTLS" {
                    LOCAL lift_tag IS "".
                    IF sim["EB_ALT_LIFTED"] { SET lift_tag TO " (auto-lifted)". }
                    SET lbl_pre_eb:TEXT TO "EB Start " + ROUND(sim["COAST_ENTRY_ALT_KM"], 1) + " km" + lift_tag +
                                           "  |  Near End " + ROUND(sim["EB_NEAR_ALT_KM"], 1) + " km / " +
                                           ROUND(sim["EB_NEAR_SPD"], 0) + " m/s (" + sim["EB_NEAR_REASON"] + ")".
                    IF sim["EB_WINDOW_KM"] >= 4.5 AND sim["EB_NEAR_ALT_KM"] >= 38.0 AND sim["EB_NEAR_REASON"] <> "FUEL" {
                        sx_set_badge_kind(bd_eb, "GO").
                        SET lbl_bd_eb:TEXT TO "[GO]    EB Window " + ROUND(sim["EB_WINDOW_KM"], 1) + " km  (-" + ROUND(sim["EB_NEAR_MARGIN_KM"], 1) + " / +" + ROUND(sim["EB_FAR_MARGIN_KM"], 1) + " km)".
                    } ELSE {
                        sx_set_badge_kind(bd_eb, "WARN").
                        SET lbl_bd_eb:TEXT TO "[WARN]  EB Window " + ROUND(sim["EB_WINDOW_KM"], 1) + " km  (" + sim["EB_NEAR_REASON"] + " @ " + ROUND(sim["EB_NEAR_ALT_KM"], 1) + " km)".
                    }
                } ELSE {
                    SET lbl_pre_eb:TEXT TO "RTLS Pad: " + tf_rlat:TEXT + ",  " + tf_rlng:TEXT.
                    sx_set_badge_kind(bd_eb, "GO").
                    SET lbl_bd_eb:TEXT TO "[GO]    RTLS Boostback Mode  (58.0 km interface)".
                }

                // Badge 4: S2 Delta-V
                IF sim["S2_OK"] {
                    sx_set_badge_kind(bd_s2, "GO").
                    SET lbl_bd_s2:TEXT TO "[GO]    S2 dV: " + ROUND(sim["S2_DV_REQ"], 0) + " / " + ROUND(sim["S2_DV_AVAIL"], 0) + " m/s  (+" + ROUND(sim["S2_DV_MARGIN"], 0) + " m/s)".
                } ELSE {
                    sx_set_badge_kind(bd_s2, "NOGO").
                    SET lbl_bd_s2:TEXT TO "[NO-GO] S2 dV: " + ROUND(sim["S2_DV_REQ"], 0) + " / " + ROUND(sim["S2_DV_AVAIL"], 0) + " m/s  (" + ROUND(sim["S2_DV_MARGIN"], 0) + " m/s)".
                }

                SET state["HAS_EST"] TO TRUE.
                sx_set_btn_variant(btn_launch1, "PRIMARY").
                SET lbl_status:TEXT TO "<color=#18D26E>Estimate complete (" + ROUND(elapsed, 1) + "s). ASDS coordinates saved.</color>".
                show_tab(1).
            }
        }
        WAIT 0.05.
    }

    win:HIDE().
    win:DISPOSE().
    RETURN state["ACTION"].
}
