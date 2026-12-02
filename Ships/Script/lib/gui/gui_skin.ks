// ============================================================================
// SpaceX Minimalist 9-Slice GUI Skin (gui_skin.ks) v2.0
// ----------------------------------------------------------------------------
// Applies a matte-obsidian, 1px hairline dark theme using 9-slice PNGs in
// 0:/assets/gui/ (loaded automatically from Archive by kOS StyleState:BG).
// ============================================================================

FUNCTION sx_set_rect {
    PARAMETER r_obj, l_px, r_px, t_px, b_px.
    SET r_obj:LEFT TO l_px.
    SET r_obj:RIGHT TO r_px.
    SET r_obj:TOP TO t_px.
    SET r_obj:BOTTOM TO b_px.
}

FUNCTION sx_col_white { RETURN RGBA(0.95, 0.97, 0.99, 1.0). }
FUNCTION sx_col_muted { RETURN RGBA(0.55, 0.63, 0.74, 1.0). }
FUNCTION sx_col_label { RETURN RGBA(0.47, 0.56, 0.67, 1.0). }
FUNCTION sx_col_cyan  { RETURN RGBA(0.18, 0.73, 1.00, 1.0). }
FUNCTION sx_col_green { RETURN RGBA(0.15, 0.85, 0.48, 1.0). }
FUNCTION sx_col_amber { RETURN RGBA(0.98, 0.69, 0.18, 1.0). }
FUNCTION sx_col_red   { RETURN RGBA(0.95, 0.30, 0.40, 1.0). }

FUNCTION sx_apply_skin {
    PARAMETER win.

    LOCAL sk IS win:SKIN.

    // 1. Main Window Frame (obsidian + 2px SpaceX cyan top bar)
    LOCAL w_st IS sk:WINDOW.
    SET w_st:NORMAL:BG TO "assets/gui/win_bg".
    SET w_st:ON:BG TO "assets/gui/win_bg".
    SET w_st:NORMAL:TEXTCOLOR TO sx_col_white().
    sx_set_rect(w_st:BORDER, 5, 5, 5, 5).
    sx_set_rect(w_st:PADDING, 10, 10, 10, 10).
    sx_set_rect(w_st:MARGIN, 0, 0, 0, 0).

    // 2. Default Card Box
    LOCAL b_st IS sk:BOX.
    SET b_st:NORMAL:BG TO "assets/gui/card_bg".
    SET b_st:NORMAL:TEXTCOLOR TO sx_col_white().
    sx_set_rect(b_st:BORDER, 4, 4, 4, 4).
    sx_set_rect(b_st:PADDING, 8, 8, 6, 6).
    sx_set_rect(b_st:MARGIN, 0, 0, 3, 3).

    // 3. Default Label
    LOCAL l_st IS sk:LABEL.
    SET l_st:NORMAL:TEXTCOLOR TO sx_col_white().
    SET l_st:FONTSIZE TO 12.
    SET l_st:RICHTEXT TO TRUE.
    SET l_st:WORDWRAP TO FALSE.
    sx_set_rect(l_st:PADDING, 0, 0, 1, 1).
    sx_set_rect(l_st:MARGIN, 0, 0, 1, 1).

    // 4. Text Input Fields (recessed obsidian + cyan focus ring)
    LOCAL tf_st IS sk:TEXTFIELD.
    SET tf_st:NORMAL:BG TO "assets/gui/input_bg".
    SET tf_st:HOVER:BG TO "assets/gui/input_bg".
    SET tf_st:FOCUSED:BG TO "assets/gui/input_focus".
    SET tf_st:ACTIVE:BG TO "assets/gui/input_focus".
    SET tf_st:NORMAL:TEXTCOLOR TO sx_col_white().
    SET tf_st:HOVER:TEXTCOLOR TO sx_col_white().
    SET tf_st:FOCUSED:TEXTCOLOR TO sx_col_white().
    SET tf_st:ACTIVE:TEXTCOLOR TO sx_col_white().
    SET tf_st:FONTSIZE TO 12.
    SET tf_st:ALIGN TO "RIGHT".
    SET tf_st:HEIGHT TO 23.
    sx_set_rect(tf_st:BORDER, 4, 4, 4, 4).
    sx_set_rect(tf_st:PADDING, 6, 6, 3, 3).
    sx_set_rect(tf_st:MARGIN, 1, 1, 1, 1).

    // 5. Default Buttons (matte slate + cyan hover hairline)
    LOCAL btn_st IS sk:BUTTON.
    SET btn_st:NORMAL:BG TO "assets/gui/btn_idle".
    SET btn_st:HOVER:BG TO "assets/gui/btn_hover".
    SET btn_st:ACTIVE:BG TO "assets/gui/btn_active".
    SET btn_st:ON:BG TO "assets/gui/btn_active".
    SET btn_st:HOVER_ON:BG TO "assets/gui/btn_active".
    SET btn_st:ACTIVE_ON:BG TO "assets/gui/btn_active".
    SET btn_st:NORMAL:TEXTCOLOR TO sx_col_white().
    SET btn_st:HOVER:TEXTCOLOR TO sx_col_white().
    SET btn_st:ACTIVE:TEXTCOLOR TO sx_col_white().
    SET btn_st:ON:TEXTCOLOR TO sx_col_white().
    SET btn_st:HOVER_ON:TEXTCOLOR TO sx_col_white().
    SET btn_st:FONTSIZE TO 11.
    SET btn_st:ALIGN TO "CENTER".
    SET btn_st:HEIGHT TO 26.
    sx_set_rect(btn_st:BORDER, 4, 4, 4, 4).
    sx_set_rect(btn_st:PADDING, 8, 8, 3, 3).
    sx_set_rect(btn_st:MARGIN, 2, 2, 2, 2).

    // 6. Toggle / Checkbox
    LOCAL tg_st IS sk:TOGGLE.
    SET tg_st:NORMAL:TEXTCOLOR TO sx_col_muted().
    SET tg_st:HOVER:TEXTCOLOR TO sx_col_white().
    SET tg_st:ON:TEXTCOLOR TO sx_col_cyan().
    SET tg_st:HOVER_ON:TEXTCOLOR TO sx_col_cyan().
    SET tg_st:FONTSIZE TO 11.
    sx_set_rect(tg_st:MARGIN, 2, 2, 2, 2).

    // 7. PopupMenu
    LOCAL pm_st IS sk:POPUPMENU.
    SET pm_st:NORMAL:BG TO "assets/gui/btn_idle".
    SET pm_st:HOVER:BG TO "assets/gui/btn_hover".
    SET pm_st:ACTIVE:BG TO "assets/gui/btn_active".
    SET pm_st:NORMAL:TEXTCOLOR TO sx_col_white().
    SET pm_st:HOVER:TEXTCOLOR TO sx_col_white().
    SET pm_st:FONTSIZE TO 11.
    SET pm_st:HEIGHT TO 24.
    sx_set_rect(pm_st:BORDER, 4, 4, 4, 4).
    sx_set_rect(pm_st:PADDING, 6, 6, 3, 3).

    // ---- Custom Named SpaceX Styles ----

    // Title Header
    LOCAL st_title IS sk:ADD("SX_TITLE", sk:LABEL).
    SET st_title:FONTSIZE TO 13.
    SET st_title:NORMAL:TEXTCOLOR TO sx_col_white().

    // Muted Section Header (UPPERCASE)
    LOCAL st_sec IS sk:ADD("SX_SECTION", sk:LABEL).
    SET st_sec:FONTSIZE TO 10.
    SET st_sec:NORMAL:TEXTCOLOR TO sx_col_label().
    sx_set_rect(st_sec:PADDING, 0, 0, 2, 2).

    // Muted Field Label
    LOCAL st_muted IS sk:ADD("SX_MUTED", sk:LABEL).
    SET st_muted:FONTSIZE TO 11.
    SET st_muted:NORMAL:TEXTCOLOR TO sx_col_muted().

    // Large Webcast Telemetry Value
    LOCAL st_vlg IS sk:ADD("SX_VAL_LG", sk:LABEL).
    SET st_vlg:FONTSIZE TO 16.
    SET st_vlg:NORMAL:TEXTCOLOR TO sx_col_white().

    // Medium Telemetry Value
    LOCAL st_vmd IS sk:ADD("SX_VAL_MD", sk:LABEL).
    SET st_vmd:FONTSIZE TO 12.
    SET st_vmd:NORMAL:TEXTCOLOR TO sx_col_white().

    // Cyan Accent Readout
    LOCAL st_vcy IS sk:ADD("SX_VAL_CYAN", sk:LABEL).
    SET st_vcy:FONTSIZE TO 12.
    SET st_vcy:NORMAL:TEXTCOLOR TO sx_col_cyan().

    // Primary CTA Button (SpaceX Blue)
    LOCAL st_pri IS sk:ADD("SX_BTN_PRIMARY", sk:BUTTON).
    SET st_pri:NORMAL:BG TO "assets/gui/btn_primary".
    SET st_pri:HOVER:BG TO "assets/gui/btn_primary_hover".
    SET st_pri:ACTIVE:BG TO "assets/gui/btn_active".
    SET st_pri:HEIGHT TO 28.
    SET st_pri:FONTSIZE TO 11.

    // Danger / Abort Button (Crimson)
    LOCAL st_dng IS sk:ADD("SX_BTN_DANGER", sk:BUTTON).
    SET st_dng:NORMAL:BG TO "assets/gui/btn_danger".
    SET st_dng:HOVER:BG TO "assets/gui/btn_danger_hover".
    SET st_dng:ACTIVE:BG TO "assets/gui/btn_danger".
    SET st_dng:HEIGHT TO 26.
    SET st_dng:FONTSIZE TO 11.

    // Compact Utility Button (LZ preset / header icon)
    LOCAL st_sm IS sk:ADD("SX_BTN_SM", sk:BUTTON).
    SET st_sm:HEIGHT TO 22.
    SET st_sm:FONTSIZE TO 10.
    sx_set_rect(st_sm:PADDING, 5, 5, 2, 2).
    sx_set_rect(st_sm:MARGIN, 1, 1, 1, 1).

    // Segmented Active Button (selected mode)
    LOCAL st_seg_on IS sk:ADD("SX_SEG_ON", sk:BUTTON).
    SET st_seg_on:NORMAL:BG TO "assets/gui/btn_primary".
    SET st_seg_on:HOVER:BG TO "assets/gui/btn_primary_hover".
    SET st_seg_on:ACTIVE:BG TO "assets/gui/btn_primary".
    SET st_seg_on:NORMAL:TEXTCOLOR TO sx_col_white().
    SET st_seg_on:HEIGHT TO 24.
    SET st_seg_on:FONTSIZE TO 11.

    LOCAL st_seg_off IS sk:ADD("SX_SEG_OFF", sk:BUTTON).
    SET st_seg_off:NORMAL:BG TO "assets/gui/btn_idle".
    SET st_seg_off:HOVER:BG TO "assets/gui/btn_hover".
    SET st_seg_off:NORMAL:TEXTCOLOR TO sx_col_muted().
    SET st_seg_off:HEIGHT TO 24.
    SET st_seg_off:FONTSIZE TO 11.

    // Tabs (underline indicator)
    LOCAL st_toff IS sk:ADD("SX_TAB_OFF", sk:BUTTON).
    SET st_toff:NORMAL:BG TO "assets/gui/tab_off".
    SET st_toff:HOVER:BG TO "assets/gui/tab_off".
    SET st_toff:ACTIVE:BG TO "assets/gui/tab_on".
    SET st_toff:NORMAL:TEXTCOLOR TO sx_col_muted().
    SET st_toff:HOVER:TEXTCOLOR TO sx_col_white().
    SET st_toff:HEIGHT TO 26.
    SET st_toff:FONTSIZE TO 11.
    sx_set_rect(st_toff:BORDER, 4, 4, 4, 4).
    sx_set_rect(st_toff:MARGIN, 0, 0, 0, 4).

    LOCAL st_ton IS sk:ADD("SX_TAB_ON", sk:BUTTON).
    SET st_ton:NORMAL:BG TO "assets/gui/tab_on".
    SET st_ton:HOVER:BG TO "assets/gui/tab_on".
    SET st_ton:ACTIVE:BG TO "assets/gui/tab_on".
    SET st_ton:NORMAL:TEXTCOLOR TO sx_col_cyan().
    SET st_ton:HOVER:TEXTCOLOR TO sx_col_cyan().
    SET st_ton:HEIGHT TO 26.
    SET st_ton:FONTSIZE TO 11.
    sx_set_rect(st_ton:BORDER, 4, 4, 4, 4).
    sx_set_rect(st_ton:MARGIN, 0, 0, 0, 4).

    // Recessed Console Log Box & Text
    LOCAL st_logb IS sk:ADD("SX_LOG_BOX", sk:BOX).
    SET st_logb:NORMAL:BG TO "assets/gui/log_bg".
    sx_set_rect(st_logb:BORDER, 4, 4, 4, 4).
    sx_set_rect(st_logb:PADDING, 6, 6, 5, 5).

    LOCAL st_logt IS sk:ADD("SX_LOG_TEXT", sk:LABEL).
    SET st_logt:FONTSIZE TO 10.
    SET st_logt:NORMAL:TEXTCOLOR TO RGBA(0.74, 0.81, 0.89, 1.0).
    SET st_logt:WORDWRAP TO TRUE.
    SET st_logt:RICHTEXT TO TRUE.

    // Envelope Status Badges (GO / WARN / NO-GO)
    LOCAL st_go IS sk:ADD("SX_BADGE_GO", sk:BOX).
    SET st_go:NORMAL:BG TO "assets/gui/badge_go".
    sx_set_rect(st_go:BORDER, 4, 4, 4, 4).
    sx_set_rect(st_go:PADDING, 8, 6, 4, 4).
    sx_set_rect(st_go:MARGIN, 0, 0, 2, 2).

    LOCAL st_warn IS sk:ADD("SX_BADGE_WARN", sk:BOX).
    SET st_warn:NORMAL:BG TO "assets/gui/badge_warn".
    sx_set_rect(st_warn:BORDER, 4, 4, 4, 4).
    sx_set_rect(st_warn:PADDING, 8, 6, 4, 4).
    sx_set_rect(st_warn:MARGIN, 0, 0, 2, 2).

    LOCAL st_nogo IS sk:ADD("SX_BADGE_NOGO", sk:BOX).
    SET st_nogo:NORMAL:BG TO "assets/gui/badge_nogo".
    sx_set_rect(st_nogo:BORDER, 4, 4, 4, 4).
    sx_set_rect(st_nogo:PADDING, 8, 6, 4, 4).
    sx_set_rect(st_nogo:MARGIN, 0, 0, 2, 2).

    // Progress Bar Track & Fills
    LOCAL st_trk IS sk:ADD("SX_BAR_TRACK", sk:BOX).
    SET st_trk:NORMAL:BG TO "assets/gui/bar_track".
    SET st_trk:HEIGHT TO 8.
    sx_set_rect(st_trk:BORDER, 2, 2, 2, 2).
    sx_set_rect(st_trk:PADDING, 1, 1, 1, 1).
    sx_set_rect(st_trk:MARGIN, 0, 0, 2, 4).

    LOCAL st_fc IS sk:ADD("SX_BAR_CYAN", sk:LABEL).
    SET st_fc:NORMAL:BG TO "assets/gui/bar_fill_cyan".
    SET st_fc:HEIGHT TO 6.
    sx_set_rect(st_fc:BORDER, 2, 2, 2, 2).
    sx_set_rect(st_fc:PADDING, 0, 0, 0, 0).
    sx_set_rect(st_fc:MARGIN, 0, 0, 0, 0).

    LOCAL st_fg IS sk:ADD("SX_BAR_GREEN", sk:LABEL).
    SET st_fg:NORMAL:BG TO "assets/gui/bar_fill_green".
    SET st_fg:HEIGHT TO 6.
    sx_set_rect(st_fg:BORDER, 2, 2, 2, 2).
    sx_set_rect(st_fg:PADDING, 0, 0, 0, 0).
    sx_set_rect(st_fg:MARGIN, 0, 0, 0, 0).

    LOCAL st_fa IS sk:ADD("SX_BAR_AMBER", sk:LABEL).
    SET st_fa:NORMAL:BG TO "assets/gui/bar_fill_amber".
    SET st_fa:HEIGHT TO 6.
    sx_set_rect(st_fa:BORDER, 2, 2, 2, 2).
    sx_set_rect(st_fa:PADDING, 0, 0, 0, 0).
    sx_set_rect(st_fa:MARGIN, 0, 0, 0, 0).

    // Minimized Pill Window Style
    LOCAL st_pill IS sk:ADD("SX_PILL", sk:BOX).
    SET st_pill:NORMAL:BG TO "assets/gui/pill_bg".
    sx_set_rect(st_pill:BORDER, 4, 4, 4, 4).
    sx_set_rect(st_pill:PADDING, 8, 8, 4, 4).
}
