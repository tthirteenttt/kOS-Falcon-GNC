// ============================================================================
// Dark Minimalist GUI Skin (gui_skin.ks) v2.0.1
// ----------------------------------------------------------------------------
// Matte-obsidian, 1px hairline dark theme using PNG textures in 0:/assets/gui/.
// IMPORTANT kOS RULE: Never mutate :WIDTH/:ALIGN/:HEIGHT on shared SKIN styles;
// use per-widget styler helpers below so every widget owns an independent STYLE.
// ============================================================================

FUNCTION sx_set_rect {
    PARAMETER r_obj, l_px, r_px, t_px, b_px.
    SET r_obj:LEFT TO l_px.
    SET r_obj:RIGHT TO r_px.
    SET r_obj:TOP TO t_px.
    SET r_obj:BOTTOM TO b_px.
}

FUNCTION sx_pad2 {
    PARAMETER n_val.
    LOCAL iv IS FLOOR(MAX(0, n_val)).
    IF iv < 10 { RETURN "0" + iv. }
    RETURN "" + iv.
}

FUNCTION sx_format_clock {
    PARAMETER prefix, sec_val, use_ceil IS FALSE.
    LOCAL tot IS FLOOR(MAX(0.0, sec_val)).
    IF use_ceil { SET tot TO CEILING(MAX(0.0, sec_val)). }
    LOCAL hrs IS FLOOR(tot / 3600).
    LOCAL mins IS FLOOR(MOD(tot, 3600) / 60).
    LOCAL secs IS MOD(tot, 60).
    RETURN prefix + sx_pad2(hrs) + ":" + sx_pad2(mins) + ":" + sx_pad2(secs).
}

FUNCTION sx_col_white { RETURN RGBA(0.96, 0.98, 1.00, 1.0). }
FUNCTION sx_col_muted { RETURN RGBA(0.62, 0.70, 0.80, 1.0). }
FUNCTION sx_col_label { RETURN RGBA(0.52, 0.62, 0.74, 1.0). }
FUNCTION sx_col_cyan  { RETURN RGBA(0.18, 0.74, 1.00, 1.0). }
FUNCTION sx_col_green { RETURN RGBA(0.16, 0.86, 0.50, 1.0). }
FUNCTION sx_col_amber { RETURN RGBA(0.98, 0.70, 0.20, 1.0). }
FUNCTION sx_col_red   { RETURN RGBA(0.96, 0.32, 0.42, 1.0). }

FUNCTION sx_apply_skin {
    PARAMETER win.

    LOCAL sk IS win:SKIN.

    // 1. Main Window Frame — apply to BOTH skin template AND win:STYLE directly
    // (GUI() clones SKIN:WINDOW at creation time, before sx_apply_skin runs!)
    LOCAL w_st IS sk:WINDOW.
    SET w_st:NORMAL:BG TO "assets/gui/win_bg".
    SET w_st:ON:BG TO "assets/gui/win_bg".
    SET w_st:NORMAL:TEXTCOLOR TO sx_col_white().
    sx_set_rect(w_st:BORDER, 5, 5, 5, 5).
    sx_set_rect(w_st:PADDING, 14, 14, 14, 14).
    sx_set_rect(w_st:MARGIN, 0, 0, 0, 0).

    SET win:STYLE:NORMAL:BG TO "assets/gui/win_bg".
    SET win:STYLE:ON:BG TO "assets/gui/win_bg".
    SET win:STYLE:NORMAL:TEXTCOLOR TO sx_col_white().
    sx_set_rect(win:STYLE:BORDER, 5, 5, 5, 5).
    sx_set_rect(win:STYLE:PADDING, 14, 14, 14, 14).
    sx_set_rect(win:STYLE:MARGIN, 0, 0, 0, 0).

    // 2. Default Card Box
    LOCAL b_st IS sk:BOX.
    SET b_st:NORMAL:BG TO "assets/gui/card_bg".
    SET b_st:NORMAL:TEXTCOLOR TO sx_col_white().
    sx_set_rect(b_st:BORDER, 4, 4, 4, 4).
    sx_set_rect(b_st:PADDING, 11, 11, 8, 8).
    sx_set_rect(b_st:MARGIN, 0, 0, 4, 4).

    // 3. Default Label (readable 14px, clean white)
    LOCAL l_st IS sk:LABEL.
    SET l_st:NORMAL:TEXTCOLOR TO sx_col_white().
    SET l_st:FONTSIZE TO 14.
    SET l_st:RICHTEXT TO TRUE.
    SET l_st:WORDWRAP TO FALSE.
    sx_set_rect(l_st:PADDING, 0, 0, 1, 1).
    sx_set_rect(l_st:MARGIN, 0, 0, 2, 2).

    // 4. Default Text Input Field (generous 30px tall, crisp 14px text)
    LOCAL tf_st IS sk:TEXTFIELD.
    SET tf_st:NORMAL:BG TO "assets/gui/input_bg".
    SET tf_st:HOVER:BG TO "assets/gui/input_bg".
    SET tf_st:FOCUSED:BG TO "assets/gui/input_focus".
    SET tf_st:ACTIVE:BG TO "assets/gui/input_focus".
    SET tf_st:NORMAL:TEXTCOLOR TO sx_col_white().
    SET tf_st:HOVER:TEXTCOLOR TO sx_col_white().
    SET tf_st:FOCUSED:TEXTCOLOR TO sx_col_white().
    SET tf_st:ACTIVE:TEXTCOLOR TO sx_col_white().
    SET tf_st:FONTSIZE TO 14.
    SET tf_st:ALIGN TO "RIGHT".
    SET tf_st:HEIGHT TO 30.
    sx_set_rect(tf_st:BORDER, 4, 4, 4, 4).
    sx_set_rect(tf_st:PADDING, 8, 8, 4, 4).
    sx_set_rect(tf_st:MARGIN, 2, 2, 2, 2).

    // 5. Default Button (generous 32px tall, crisp 13px text)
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
    SET btn_st:FONTSIZE TO 13.
    SET btn_st:ALIGN TO "CENTER".
    SET btn_st:HEIGHT TO 32.
    sx_set_rect(btn_st:BORDER, 4, 4, 4, 4).
    sx_set_rect(btn_st:PADDING, 10, 10, 4, 4).
    sx_set_rect(btn_st:MARGIN, 2, 2, 2, 2).

    // 6. Default Toggle / Checkbox
    LOCAL tg_st IS sk:TOGGLE.
    SET tg_st:NORMAL:TEXTCOLOR TO sx_col_muted().
    SET tg_st:HOVER:TEXTCOLOR TO sx_col_white().
    SET tg_st:ON:TEXTCOLOR TO sx_col_cyan().
    SET tg_st:HOVER_ON:TEXTCOLOR TO sx_col_cyan().
    SET tg_st:FONTSIZE TO 13.
    sx_set_rect(tg_st:MARGIN, 4, 2, 4, 2).
}

// ---- Per-Widget Style Helpers (mutate ONLY the widget's private STYLE!) ----

FUNCTION sx_lbl {
    PARAMETER parent, txt, fs IS 14, col IS sx_col_white(), align_s IS "LEFT", w_px IS 0, wrap_on IS FALSE.
    LOCAL lbl IS parent:ADDLABEL(txt).
    SET lbl:STYLE:FONTSIZE TO fs.
    SET lbl:STYLE:NORMAL:TEXTCOLOR TO col.
    SET lbl:STYLE:ALIGN TO align_s.
    SET lbl:STYLE:RICHTEXT TO TRUE.
    SET lbl:STYLE:WORDWRAP TO wrap_on.
    IF w_px > 0 { SET lbl:STYLE:WIDTH TO w_px. }
    RETURN lbl.
}

FUNCTION sx_field {
    PARAMETER parent, init_txt, w_px IS 0.
    LOCAL fld IS parent:ADDTEXTFIELD(init_txt).
    SET fld:STYLE:FONTSIZE TO 14.
    SET fld:STYLE:HEIGHT TO 30.
    SET fld:STYLE:ALIGN TO "RIGHT".
    IF w_px > 0 { SET fld:STYLE:WIDTH TO w_px. }
    RETURN fld.
}

FUNCTION sx_set_btn_variant {
    PARAMETER btn, variant_name.
    LOCAL st IS btn:STYLE.
    IF variant_name = "PRIMARY" {
        SET st:NORMAL:BG TO "assets/gui/btn_primary".
        SET st:HOVER:BG TO "assets/gui/btn_primary_hover".
        SET st:ACTIVE:BG TO "assets/gui/btn_active".
        SET st:NORMAL:TEXTCOLOR TO sx_col_white().
        SET st:HOVER:TEXTCOLOR TO sx_col_white().
    } ELSE IF variant_name = "DANGER" {
        SET st:NORMAL:BG TO "assets/gui/btn_danger".
        SET st:HOVER:BG TO "assets/gui/btn_danger_hover".
        SET st:ACTIVE:BG TO "assets/gui/btn_danger".
        SET st:NORMAL:TEXTCOLOR TO sx_col_white().
        SET st:HOVER:TEXTCOLOR TO sx_col_white().
    } ELSE IF variant_name = "SEG_ON" {
        SET st:NORMAL:BG TO "assets/gui/btn_primary".
        SET st:HOVER:BG TO "assets/gui/btn_primary_hover".
        SET st:ACTIVE:BG TO "assets/gui/btn_primary".
        SET st:NORMAL:TEXTCOLOR TO sx_col_white().
        SET st:HOVER:TEXTCOLOR TO sx_col_white().
    } ELSE IF variant_name = "SEG_OFF" {
        SET st:NORMAL:BG TO "assets/gui/btn_idle".
        SET st:HOVER:BG TO "assets/gui/btn_hover".
        SET st:ACTIVE:BG TO "assets/gui/btn_active".
        SET st:NORMAL:TEXTCOLOR TO sx_col_muted().
        SET st:HOVER:TEXTCOLOR TO sx_col_white().
    } ELSE IF variant_name = "TAB_ON" {
        SET st:NORMAL:BG TO "assets/gui/tab_on".
        SET st:HOVER:BG TO "assets/gui/tab_on".
        SET st:ACTIVE:BG TO "assets/gui/tab_on".
        SET st:NORMAL:TEXTCOLOR TO sx_col_cyan().
        SET st:HOVER:TEXTCOLOR TO sx_col_cyan().
    } ELSE IF variant_name = "TAB_OFF" {
        SET st:NORMAL:BG TO "assets/gui/tab_off".
        SET st:HOVER:BG TO "assets/gui/tab_off".
        SET st:ACTIVE:BG TO "assets/gui/tab_on".
        SET st:NORMAL:TEXTCOLOR TO sx_col_muted().
        SET st:HOVER:TEXTCOLOR TO sx_col_white().
    } ELSE {
        SET st:NORMAL:BG TO "assets/gui/btn_idle".
        SET st:HOVER:BG TO "assets/gui/btn_hover".
        SET st:ACTIVE:BG TO "assets/gui/btn_active".
        SET st:NORMAL:TEXTCOLOR TO sx_col_white().
        SET st:HOVER:TEXTCOLOR TO sx_col_white().
    }
}

FUNCTION sx_btn {
    PARAMETER parent, txt, variant_name IS "DEFAULT", w_px IS 0, h_px IS 32, fs IS 13.
    LOCAL btn IS parent:ADDBUTTON(txt).
    sx_set_btn_variant(btn, variant_name).
    SET btn:STYLE:FONTSIZE TO fs.
    SET btn:STYLE:HEIGHT TO h_px.
    SET btn:STYLE:ALIGN TO "CENTER".
    IF w_px > 0 { SET btn:STYLE:WIDTH TO w_px. }
    RETURN btn.
}

FUNCTION sx_set_badge_kind {
    PARAMETER box_w, kind_str.
    LOCAL st IS box_w:STYLE.
    IF kind_str = "GO" {
        SET st:NORMAL:BG TO "assets/gui/badge_go".
    } ELSE IF kind_str = "WARN" {
        SET st:NORMAL:BG TO "assets/gui/badge_warn".
    } ELSE IF kind_str = "NOGO" {
        SET st:NORMAL:BG TO "assets/gui/badge_nogo".
    } ELSE IF kind_str = "LOG" {
        SET st:NORMAL:BG TO "assets/gui/log_bg".
    } ELSE {
        SET st:NORMAL:BG TO "assets/gui/card_bg".
    }
    sx_set_rect(st:BORDER, 4, 4, 4, 4).
}

FUNCTION sx_badge_box {
    PARAMETER parent, kind_str IS "GO".
    LOCAL bx IS parent:ADDVBOX().
    sx_set_badge_kind(bx, kind_str).
    sx_set_rect(bx:STYLE:PADDING, 10, 8, 6, 6).
    sx_set_rect(bx:STYLE:MARGIN, 0, 0, 3, 3).
    RETURN bx.
}

FUNCTION sx_log_box {
    PARAMETER parent.
    LOCAL bx IS parent:ADDVBOX().
    sx_set_badge_kind(bx, "LOG").
    sx_set_rect(bx:STYLE:PADDING, 8, 8, 6, 6).
    sx_set_rect(bx:STYLE:MARGIN, 0, 0, 4, 4).
    RETURN bx.
}

FUNCTION sx_bar_track {
    PARAMETER parent.
    LOCAL trk IS parent:ADDHBOX().
    SET trk:STYLE:NORMAL:BG TO "assets/gui/bar_track".
    SET trk:STYLE:HEIGHT TO 10.
    sx_set_rect(trk:STYLE:BORDER, 2, 2, 2, 2).
    sx_set_rect(trk:STYLE:PADDING, 1, 1, 1, 1).
    sx_set_rect(trk:STYLE:MARGIN, 0, 0, 3, 4).
    LOCAL fill IS trk:ADDLABEL("").
    SET fill:STYLE:NORMAL:BG TO "assets/gui/bar_fill_cyan".
    SET fill:STYLE:HEIGHT TO 8.
    SET fill:STYLE:WIDTH TO 2.
    sx_set_rect(fill:STYLE:BORDER, 2, 2, 2, 2).
    sx_set_rect(fill:STYLE:PADDING, 0, 0, 0, 0).
    sx_set_rect(fill:STYLE:MARGIN, 0, 0, 0, 0).
    RETURN fill.
}

// 104x104 circular arc telemetry gauge (caption / big value / unit)
FUNCTION sx_gauge_ring {
    PARAMETER parent, cap_txt, init_val, unit_txt.
    LOCAL ring IS parent:ADDVBOX().
    SET ring:STYLE:NORMAL:BG TO "assets/gui/gauge_ring".
    SET ring:STYLE:WIDTH TO 104.
    SET ring:STYLE:HEIGHT TO 104.
    sx_set_rect(ring:STYLE:BORDER, 0, 0, 0, 0).
    sx_set_rect(ring:STYLE:PADDING, 4, 4, 18, 12).
    sx_set_rect(ring:STYLE:MARGIN, 4, 4, 2, 2).

    LOCAL l_cap IS sx_lbl(ring, cap_txt, 10, sx_col_muted(), "CENTER").
    LOCAL l_val IS sx_lbl(ring, "<b>" + init_val + "</b>", 22, sx_col_white(), "CENTER").
    LOCAL l_uni IS sx_lbl(ring, unit_txt, 10, sx_col_muted(), "CENTER").
    sx_set_rect(l_cap:STYLE:MARGIN, 0, 0, 0, 0).
    sx_set_rect(l_val:STYLE:MARGIN, 0, 0, 0, 0).
    sx_set_rect(l_uni:STYLE:MARGIN, 0, 0, 0, 0).

    RETURN LEXICON("BOX", ring, "CAP", l_cap, "VAL", l_val, "UNIT", l_uni).
}

// 104x104 9-Engine Octaweb status icon (swaps eng_0 / eng_1 / eng_3 / eng_9)
FUNCTION sx_octaweb_widget {
    PARAMETER parent.
    LOCAL ico IS parent:ADDLABEL("").
    SET ico:STYLE:NORMAL:BG TO "assets/gui/eng_0".
    SET ico:STYLE:WIDTH TO 104.
    SET ico:STYLE:HEIGHT TO 104.
    sx_set_rect(ico:STYLE:BORDER, 0, 0, 0, 0).
    sx_set_rect(ico:STYLE:PADDING, 0, 0, 0, 0).
    sx_set_rect(ico:STYLE:MARGIN, 4, 4, 2, 2).
    RETURN ico.
}
