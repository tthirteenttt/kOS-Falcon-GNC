// ============================================================================
// kOS-Falcon-GNC - Falcon 9 Bootloader v2.0 (Informational Menu Only)
// ----------------------------------------------------------------------------
// FMRS-safe design: never auto-runs flight scripts or holds control locks.
// Unified GUI entry from Archive (0:/):
//     SWITCH TO 0.
//     RUN falcongnc.
// ============================================================================

CLEARSCREEN.
PRINT "--------------------------------------------------".
PRINT " [BOOT] Falcon 9 GNC Suite v2.0 - READY          ".
PRINT " Target: Tundra Exploration Ghidorah 9 (RO/FAR)  ".
PRINT "--------------------------------------------------".
PRINT " Unified Mission GUI Entry (SWITCH TO 0.)        ".
PRINT "   > RUN falcongnc.  (Pad Setup OR S1 Recovery)  ".
PRINT "--------------------------------------------------".
PRINT " Direct CLI Entrypoints (still supported):       ".
PRINT "   [1] RUN estimate.  |  [2] RUN ascent.         ".
PRINT "   [3] RUN recovery.                             ".
PRINT "--------------------------------------------------".

IF EXISTS("0:/config/ascent_config.ks") AND EXISTS("0:/config/recovery_config.ks") {
    PRINT " [BOOT] Archive (0:/) config files verified OK.  ".
} ELSE {
    PRINT " [BOOT ERROR] Missing 0:/config/*.ks on Archive! ".
}
