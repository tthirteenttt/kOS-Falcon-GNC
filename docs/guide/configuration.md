---
title: Configuration Reference
parent: Mission Guide
nav_order: 3
---

# Configuration Reference

In **v2.0.0**, all primary mission parameters (orbit, `LAN_MODE`, `LAUNCH_SOUTH` branch, `RECOVERY_MODE`, `MECO_MASS`, `TARGET_PITCH_END`, `DECK_ELEVATION`, and RTLS pad coordinates) can be edited directly inside the **`RUN falcongnc.`** Mission Control GUI. Saving or estimating in the GUI writes clean `.ks` files back to `Ships/Script/config/`, preserving every advanced parameter below.

---

## 1. RTLS Landing Zone Presets (`config/LZ.txt`)

`Ships/Script/config/LZ.txt` stores reusable RTLS landing pad presets that appear automatically as one-click buttons in the Mission Control GUI (up to 5 buttons in the pad row). Format each entry as a 3-line block (`Name`, `Latitude`, `Longitude`) separated by a blank line:

```text
LZ-1
28.4858012
-80.5429930

LZ-4
34.6326990
-120.615484
```

---

## 2. `ascent_config.ks`

### Top-Level & Staging

| Key | Default | Description |
| :--- | :--- | :--- |
| `MECO_MASS` | `180.0` | Target total stack mass (t) at MECO, excluding launch clamps. Baseline: `170 + payload` (ASDS), `210 + payload` (RTLS). |
| `MIN_MECO_ALT` | `40000.0` | Minimum ASL altitude (m) before MECO is permitted. |
| `RECOVERY_MODE` | `"ASDS"` | `"ASDS"` or `"RTLS"` — automatically synced with `recovery_config.ks` by the GUI. |
| `FALLBACK_RESERVE_ON` | `TRUE` | Forces MECO early if Stage 1 hits the recovery propellant reserve floor. |
| `MAX_ASCENT_TIME` | `750.0` | Overall script safety runtime cap (s). |

### `TARGET_ORBIT`

| Key | Default | Description |
| :--- | :--- | :--- |
| `PERIAPSIS` | `200000.0` | Target periapsis altitude (m). Direct single-burn UPEG is accurate for `<= 300 km`. |
| `APOAPSIS` | `200000.0` | Target apoapsis altitude (m, `>= PERIAPSIS`). Supports MEO and `35786 km` GTO. |
| `INCLINATION` | `28.6` | Target inclination (deg, `>= |launch_lat|`; `> 90` for retrograde SSO). |
| `LAN_MODE` | `"IGNORE"` | `"IGNORE"` launches immediately; `"FIXED"` waits for the orbital plane window and locks LAN. |
| `LAN` | `0.0` | Target longitude of ascending node (deg, `0..360`, used in `"FIXED"` mode). |
| `LAN_LEAD_TIME` | `150.0` | Earth-rotation launch lead compensation (s) for `"FIXED"` LAN windows. |
| `AUTO_WARP` | `TRUE` | Automatically rails-warps to the launch window (BetterTimeWarp compatible) and stops before ignition. |

### `ASCENT_PROFILE`, `STAGING` & `UPEG`

| Key | Default | Description |
| :--- | :--- | :--- |
| `ASCENT_PROFILE.TARGET_PITCH_END` | `24.0` | Terminal Stage 1 pitch angle (deg; `24–28` ASDS, `32–38` RTLS). |
| `ASCENT_PROFILE.MAX_AOA_DEG` | `5.0` | Reference AoA limit (deg), tightened dynamically above `2.5 kPa` dynamic pressure. |
| `ASCENT_PROFILE.LAUNCH_SOUTH` | `"AUTO"` | `"AUTO"` / `"NEAREST"` (FIXED LAN) / `TRUE` (descending) / `FALSE` (ascending). |
| `STAGING.S2_CLEARANCE_WAIT` | `2.0` | Stage 2 RCS ullage and nozzle-clearance duration (s) before MVac ignition. |
| `STAGING.FAIRING_REMINDER_ALT` | `91000.0` | Altitude (m) to display manual fairing jettison reminder. |
| `UPEG.MAX_BURN_TIME` | `600.0` | Safety burn-time cap (s) for Stage 2 UPEG. |

---

## 3. `recovery_config.ks`

### Core Target & Mode Profiles (`ASDS_PROFILE` / `RTLS_PROFILE`)

| Parameter | ASDS Default | RTLS Default | Notes |
| :--- | :---: | :---: | :--- |
| `DECK_ELEVATION` | `5.5 m` | `0.0 m` | Set ASDS to `0.0` for water landings without a barge. |
| `COAST_ENTRY_ALT` | `68,000 m` | `58,000 m` | Nominal entry burn interface altitude. |
| `EB_MAX_ENTRY_ALT` | `74,000 m` | `64,000 m` | Upper cap for automatic entry altitude lift on steep/heavy reentries (keeps cutoff above `36 km`). |
| `EB_TARGET_END_ALT` | `40,500 m` | `37,500 m` | Minimum target entry-burn cutoff altitude used to calculate altitude lift. |
| `EB_WINDOW_BIAS` | `0.58` | — | ASDS placement fraction inside `[near, far]` entry-burn window (`0.50` = midpoint; `0.58` adds extra shortening margin). |
| `COAST_PITCH_DEG` | `25.0°` | `62.0°` | Pre-entry glide/coast pitch alignment. |
| `BB_AIM_EB_END_SPEED` | — | `760 m/s` | Nominal RTLS post-entry-burn velocity targeted by boostback and 2-DOF entry burn pitch guidance. |
| `EB_END_SPEED` | `800 m/s` | `660 m/s` | Hard lower entry-burn velocity floor (overflow margin for large overshoots). |
| `EB_MAX_SAFE_SPEED` | `1,250 m/s` | `760 m/s` | Maximum allowed velocity for range-based entry-burn cutoff (caps peak Max-Q and G-load). |
| `EB_MIN_LANDING_PROP_T` | `4.6 t` | `4.6 t` | Hard propellant reserve floor protected for terminal hoverslam. |
| `GLIDE_MAX_AOA` | `16.0°` | `16.5°` | Mode-specific aerodynamic glide AoA ceiling. |
| `AERO.RCS_Q_CUTOFF` | `0.09 atm` | `0.09 atm` | Dynamic pressure above which glide RCS shuts off (hysteresis re-enable `< 0.06 atm`). |
