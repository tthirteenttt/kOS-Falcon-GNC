---
title: Home
nav_order: 1
permalink: /
---

# kOS-Falcon-GNC
{: .fs-9 }

Autonomous Falcon 9 Block 5 (`Ghidorah 9`) launch, upper-stage orbital insertion (UPEG), and first-stage booster recovery (**ASDS** / **RTLS**) kOS autopilot with a **SpaceX 9-Slice Mission Control & Webcast Telemetry GUI** for **KSP 1.12.x** (**RSS / Sol + Realism Overhaul + FAR**).
{: .fs-6 .fw-300 }

[Mission Workflow (EN)](guide/mission-workflow.html){: .btn .btn-primary .fs-5 .mb-4 .mb-md-0 .mr-2 }
[使用教程 (中文)](guide/mission-workflow-zh.html){: .btn .fs-5 .mb-4 .mb-md-0 .mr-2 }
[Watch Demo Video](https://youtu.be/fHC-j8KP-JU){: .btn .fs-5 .mb-4 .mb-md-0 }

![Falcon 9 Block 5 autonomous hoverslam landing onto ASDS with v2.0 SpaceX Webcast GUI](assets/images/gui-asds-landing.jpg)

---

## Highlights (v2.0.0)

- **One-Command SpaceX GUI (`falcongnc.ks`)**: Configure target orbit, `ASDS / RTLS` recovery (with `LZ.txt` landing pad presets), run the 3D-RK4 pre-flight digital twin, and launch — all without editing text files. Switching back to Stage 1 via FMRS and running `RUN falcongnc.` jumps straight into the recovery HUD.
- **Webcast-Style Flight Telemetry Bar**: Circular `ALTITUDE / SPEED / MASS` gauges, live 3-node timeline (`PREV — CURRENT — NEXT`), mission clock (`T+ HH:MM:SS`), live 4-state Octaweb engine graphic (`9 / 3 / 1 / 0`), automatic Stage 1 (5-panel) → Stage 2 (3-panel) switching, and a collapsible GNC event drawer.
- **Closed-Loop Ascent & UPEG**: Auto-warps to `FIXED` LAN windows, protects against FAR ascent flip, and delivers `< 1 km` insertion accuracy with acceleration-scheduled MVac attitude damping and `~0.01 deg/s` zero-tumble SECO settlement.
- **Precision ASDS & RTLS Recovery**: Models RealFuels 3-engine entry-burn spool-up (`3.85 s`) + automatic `36 km` floor-guard altitude lift (`< 1 km` post-entry-burn overshoot), stowed grid-fin deflection lock/unlock, high-Q RCS shutoff, and sub-meter Hoverslam touchdown.
- **Standalone RO / FAR / Waterfall Patches**: 8 non-destructive MIT ModuleManager configs covering all **99 parts** across Tundra Exploration, Tundra Technologies, and KRE.

---

## Flight Showcase & Demo Video

| Stage 1 Ascent (5-Panel Bar & 9-Engine Octaweb) | Stage 2 UPEG (Symmetrical 3-Panel Bar) |
| :---: | :---: |
| ![Stage 1 ascent with 5-panel SpaceX webcast telemetry bar](assets/images/gui-ascent-s1.jpg) | ![Stage 2 MVac UPEG with symmetrical 3-panel SpaceX telemetry bar](assets/images/gui-upeg-s2.jpg) |

| ASDS Touchdown (`Miss = 0.1 m`, `Tilt = 0.05°`) | RTLS Landing Zone (`Miss = 0.2 m`, `Tilt = 0.06°`) |
| :---: | :---: |
| ![Falcon 9 booster landed dead-center on ASDS with 0.1 m miss](assets/images/asds-touchdown-telemetry.jpg) | ![Falcon 9 booster landed on LZ-1 with 0.2 m miss](assets/images/rtls-touchdown-telemetry.jpg) |

[![Watch kOS-Falcon-GNC Flight Demo on YouTube](https://img.youtube.com/vi/fHC-j8KP-JU/maxresdefault.jpg)](https://youtu.be/fHC-j8KP-JU)

---

## Documentation Map

- **Getting Started**: [Installation & Dependencies](getting-started/installation.html) · [Vessel & Staging Setup](getting-started/vessel-setup.html)
- **Mission Guide**: [Mission Workflow (English)](guide/mission-workflow.html) · [使用教程（中文）](guide/mission-workflow-zh.html) · [Configuration Reference](guide/configuration.html)
- **Technical Reference**: [GNC Architecture](technical/gnc-architecture.html) · [RO / FAR / Waterfall Patch Suite](technical/ro-far-patches.html)
- **Reference**: [Operational Envelope, Known Issues & Roadmap](reference/known-issues.html)
