// ============================================================================
// Telemetry and Event Logger
// ============================================================================

FUNCTION log_info {
    PARAMETER tag, msg_text.
    PRINT " [" + tag + "] " + msg_text.
    IF DEFINED ACTIVE_HUD_GUI AND ACTIVE_HUD_GUI:ISTYPE("Lexicon") {
        push_flight_hud_log(ACTIVE_HUD_GUI, tag, msg_text, "INFO").
    }
}

FUNCTION log_warn {
    PARAMETER tag, msg_text.
    PRINT " [WARN: " + tag + "] " + msg_text.
    IF DEFINED ACTIVE_HUD_GUI AND ACTIVE_HUD_GUI:ISTYPE("Lexicon") {
        push_flight_hud_log(ACTIVE_HUD_GUI, tag, msg_text, "WARN").
    }
}

FUNCTION log_error {
    PARAMETER tag, msg_text.
    PRINT " [ERROR: " + tag + "] " + msg_text.
    IF DEFINED ACTIVE_HUD_GUI AND ACTIVE_HUD_GUI:ISTYPE("Lexicon") {
        push_flight_hud_log(ACTIVE_HUD_GUI, tag, msg_text, "ERROR").
    }
}
