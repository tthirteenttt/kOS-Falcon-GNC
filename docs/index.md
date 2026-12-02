---
title: Home
nav_order: 1
permalink: /
---

# kOS-Falcon-GNC
{: .fs-9 }

Autonomous Falcon 9 Block 5 (`Ghidorah 9`) launch, upper-stage orbital insertion (UPEG), and first-stage booster recovery (**ASDS** / **RTLS**) kOS autopilot with an in-game Mission Control GUI and Flight Telemetry HUD for **KSP 1.12.x** (**RSS / Sol + Realism Overhaul + FAR**).
{: .fs-6 .fw-300 }

[Mission Workflow (EN)](guide/mission-workflow.html){: .btn .btn-primary .fs-5 .mb-4 .mb-md-0 .mr-2 }
[使用教程 (中文)](guide/mission-workflow-zh.html){: .btn .fs-5 .mb-4 .mb-md-0 .mr-2 }
[Watch Demo Video](https://youtu.be/fHC-j8KP-JU){: .btn .fs-5 .mb-4 .mb-md-0 }

![Falcon 9 Block 5 autonomous hoverslam landing onto ASDS with Recovery HUD](assets/images/gui-asds-landing.jpg)

---

## Highlights (v2.0.0)

- **Unified Mission Control GUI (`falcongnc.ks`)**: Configure target orbit, `ASDS / RTLS` recovery (with `LZ.txt` landing pad presets), run the pre-flight RK4 trajectory predictor, and launch — all from a single in-game window. Switching back to Stage 1 via FMRS and running `RUN falcongnc.` opens straight into the Recovery HUD.
- **Flight & Recovery Telemetry HUD**: Real-time `ALTITUDE / SPEED / MASS` gauges, flight timeline bar, mission clock (`T+ HH:MM:SS`), live 4-state Octaweb engine cluster display (`9 / 3 / 1 / 0`), automatic Stage 1 → Stage 2 layout switching, and a collapsible event log.
- **Precision Ascent & UPEG Insertion**: Auto-warps to `FIXED` LAN launch windows, flies an AoA-limited gravity turn, and delivers `< 1 km` orbital insertion accuracy with clean, settled SECO cutoffs.
- **ASDS & RTLS Booster Recovery**: Automated flip, boostback, entry burn, aerodynamic grid-fin glide, and sub-meter Hoverslam touchdown (`< 0.5 m`).
- **Standalone RO / FAR / Waterfall Patches**: 8 non-destructive ModuleManager configs covering **99 parts** across Tundra Exploration, Tundra Technologies, and KRE.

---

## Flight Showcase & Demo Video

| Stage 1 Ascent (5-Panel Flight Telemetry HUD) | Stage 2 UPEG (3-Panel Flight Telemetry HUD) |
| :---: | :---: |
| ![Stage 1 ascent with 5-panel Flight Telemetry HUD](assets/images/gui-ascent-s1.jpg) | ![Stage 2 MVac UPEG with 3-panel Flight Telemetry HUD](assets/images/gui-upeg-s2.jpg) |

| ASDS Touchdown (`Miss = 0.1 m`, `Tilt = 0.05°`) | RTLS Landing Zone (`Miss = 0.2 m`, `Tilt = 0.06°`) |
| :---: | :---: |
| ![Falcon 9 booster landed dead-center on ASDS with 0.1 m miss](assets/images/asds-touchdown-telemetry.jpg) | ![Falcon 9 booster landed on LZ-1 with 0.2 m miss](assets/images/rtls-touchdown-telemetry.jpg) |

[![Watch kOS-Falcon-GNC Flight Demo on YouTube](https://img.youtube.com/vi/fHC-j8KP-JU/maxresdefault.jpg)](https://youtu.be/fHC-j8KP-JU)

---

## Documentation Map

- **Getting Started**: [Installation & Dependencies](getting-started/installation.html) · [Vessel & Staging Setup](getting-started/vessel-setup.html)
- **Mission Guide**: [Mission Workflow (English)](guide/mission-workflow.html) · [使用教程（中文）](guide/mission-workflow-zh.html) · [Configuration Reference](guide/configuration.html)
- **Technical Reference**: [GNC Architecture](technical/gnc-architecture.html) · [RO / FAR / Waterfall Patches](technical/ro-far-patches.html)
- **Reference**: [Operational Envelope, Known Issues & Roadmap](reference/known-issues.html)
