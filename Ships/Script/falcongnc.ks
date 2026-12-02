// ============================================================================
// [UNIFIED ENTRY] Falcon 9 GNC Suite v2.0 (falcongnc.ks)
// ----------------------------------------------------------------------------
// Usage:
//     SWITCH TO 0.
//     RUN falcongnc.
//
// Auto-detects flight context:
//   * Stationary on launchpad -> Opens SpaceX Mission Control & Preflight GUI
//     (configure orbit, ASDS/RTLS recovery, run 3D-RK4 estimate, and launch).
//   * In flight (e.g. FMRS switch to Stage 1 booster) -> Immediately enters
//     recovery guidance with the compact SpaceX Flight Telemetry HUD.
// ============================================================================

RUNONCEPATH("0:/vessels/tundra_f9_profile.ks").
RUNONCEPATH("0:/lib/core/math.ks").
RUNONCEPATH("0:/lib/core/logger.ks").
RUNONCEPATH("0:/lib/physics/aero_atmo.ks").
RUNONCEPATH("0:/lib/guidance/lan_window.ks").
RUNONCEPATH("0:/lib/guidance/predictor_rk4.ks").
RUNONCEPATH("0:/lib/guidance/asds_calculator.ks").
RUNONCEPATH("0:/lib/gui/mission_gui.ks").

LOCAL on_launchpad IS (SHIP:ALTITUDE < 1000.0 AND SHIP:VELOCITY:SURFACE:MAG < 5.0).

IF on_launchpad {
    RUNPATH("0:/config/ascent_config.ks").
    RUNPATH("0:/config/recovery_config.ks").

    LOCAL choice IS run_mission_setup_gui(ASCENT_CONFIG, RECOVERY_CONFIG).
    IF choice = "LAUNCH" {
        // Bypass kOS RUNPATH bytecode cache: ascent.ks consumes live in-memory ASCENT_CONFIG
        // updated by Mission Control (which has also been persisted to 0:/config/*.ks).
        GLOBAL GNC_GUI_CONFIG_READY IS TRUE.
        RUNPATH("0:/ascent.ks").
    } ELSE {
        log_info("GNC", "Mission Control closed.").
    }
} ELSE {
    // Mid-flight (FMRS Stage 1 booster recovery): enter compact recovery HUD immediately
    RUNPATH("0:/recovery.ks").
}
