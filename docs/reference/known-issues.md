---
title: Envelope, Known Issues & Roadmap
nav_order: 5
---

# Operational Envelope, Known Issues & Roadmap

## Important Warning: Disable MechJeb Utilities

> **CRITICAL**: When running `kOS-Falcon-GNC`, **turn OFF all MechJeb autopilot and utility features** — especially **Min Throttle**, **Limit Acceleration**, **Limit Q**, **Prevent Overheats**, **Limit to Terminal Velocity**, **Auto-Stage**, and **Use RCS for Ullage**.
>
> MechJeb utility limiters silently intercept KSP's flight throttle, staging, and RCS channels in the background, causing Stage 1 ascent trajectories to deviate from the 3D-RK4 digital twin, triggering unintended staging or RCS firing, and severely degrading both ASDS/RTLS recovery accuracy and Stage 2 orbital insertion.

---

## Operational Envelope

- **Direct-Insertion Periapsis**: Single-burn closed-loop UPEG is accurate to `< 1 km` for `PERIAPSIS <= 300 km` (including high-apogee MEO and `200 x 35786 km` GTO). For higher circular orbits, insert into a `200 x TargetAp` transfer orbit and circularize at apogee.
- **ASDS Reentry Envelope**: Verified `< 1 km` post-entry-burn overshoot across `24°–28°` terminal pitch profiles and `170–185 t` `MECO_MASS` on standard 5.2 m fairing stacks, with automatic `36 km` floor-guard altitude lift (`68 → up to 74 km`).
- **ASDS Barge Deck Elevation**: `ASDS_PROFILE["DECK_ELEVATION"]` defaults to `5.5 m` (calibrated to the ASOG barge at `0.5 m` ocean offset). Set it to `0.0` when testing water landings without a barge.
- **External Barge Deployment**: Predicted ASDS coordinates are written to `Ships/Script/config/asds_predicted.ks` (`0:/config/asds_predicted.ks`) for seamless integration with [ASDS-Manager](https://github.com/tthirteenttt/ASDS-Manager).

---

## Known Issues

- **MechJeb Utility Interference**: Active MechJeb throttle/Q/acceleration limiters, Auto-Stage, or Auto-RCS-Ullage will interfere with kOS flight locks and degrade guidance precision (see warning above).
- **Crew/Cargo Dragon Payloads (`ASDS` prediction)**: When launching a Dragon capsule (3.7 m profile without the 5.2 m hammerhead fairing), ascent aerodynamic drag is substantially lower than the fairing drag model in `asds_calculator.ks`, making predicted ASDS coordinates noticeably short. Use **RTLS mode** for Dragon missions (consistent with real-world Dragon flights; no fix is planned).
- **High Gravity Losses on Certain Ascent Profiles**: Certain combinations of target inclination and open-loop ascent pitch profile (`TARGET_PITCH_END`, `PITCH_END_ALT`, `PITCH_CURVE_EXP`) can result in higher-than-nominal Stage 2 gravity losses. Adjust `TARGET_PITCH_END` and `MECO_MASS` using the GUI's `PREFLIGHT` envelope feedback.
- **High Physics Warp Accuracy Degradation**: Excessive physics warp multipliers (e.g., `3x`–`4x`) can reduce both Stage 1 booster recovery precision and Stage 2 orbital insertion accuracy. Staying within `1x`–`2x` physics warp is recommended (`ascent.ks` also auto-drops physics warp to `1x` if a Stage 2 attitude upset is detected).

---

## Roadmap

- Further optimize Stage 1 cold-gas RCS (Nitrogen) consumption across coast, entry, and glide phases.
- Extend guidance and multi-booster coordination to support **Falcon Heavy**.
