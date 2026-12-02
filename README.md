# kOS-Falcon-GNC

[![Release](https://img.shields.io/github/v/release/tthirteenttt/kOS-Falcon-GNC?label=Release)](https://github.com/tthirteenttt/kOS-Falcon-GNC/releases)
[![KSP](https://img.shields.io/badge/KSP-1.12.x%20(RSS%2FRO%2FFAR)-blue)](https://tthirteenttt.github.io/kOS-Falcon-GNC/getting-started/installation.html)
[![Docs](https://img.shields.io/badge/Docs-GitHub%20Pages-0ea5e9)](https://tthirteenttt.github.io/kOS-Falcon-GNC/)
[![Demo](https://img.shields.io/badge/YouTube-Flight%20Demo-red)](https://youtu.be/fHC-j8KP-JU)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Autonomous Falcon 9 Block 5 (`Ghidorah 9`) launch, upper-stage orbital insertion (**UPEG**), and first-stage booster recovery (**ASDS / RTLS**) kOS autopilot for **Kerbal Space Program 1.12.x** (**RSS / Sol + Realism Overhaul + FAR**), featuring a custom **SpaceX 9-Slice Mission Control & Webcast Telemetry GUI** and a standalone MIT **RO / FAR / Waterfall** patch suite.

![Falcon 9 Block 5 autonomous hoverslam landing onto ASDS with v2.0 SpaceX Webcast GUI](docs/assets/images/gui-asds-landing.jpg)

---

## Key Features (v2.0.0)

- **Unified SpaceX 9-Slice GUI (`falcongnc.ks`)** — One command replaces manual config editing: configure target orbit, `ASDS / RTLS` mode (with dynamic `LZ.txt` landing pad presets), run the 3D-RK4 pre-flight digital twin with copyable ASDS coordinates and `GO / WARN / NO-GO` badges, and launch directly from the panel.
- **SpaceX Webcast Flight Telemetry HUD** — Circular altitude / speed / mass gauges, live 3-node milestone timeline (`PREV — CURRENT — NEXT`), mission clock (`T+ HH:MM:SS`), live thrust-driven 4-state Falcon 9 Octaweb engine cluster (`9 / 3 / 1 / 0`), automatic Stage 1 (5-panel) → Stage 2 (3-panel) layout switching, and a collapsible GNC event console.
- **Precision Ascent & Closed-Loop UPEG** — Auto-warps to `FIXED` LAN launch windows, flies an AoA-safe gravity turn, handles Stage 2 RCS ullage + MVac ignition, and delivers `< 1 km` orbital insertion with acceleration-scheduled attitude damping and near-zero residual angular rate (`~0.01 deg/s`) at SECO.
- **High-Precision ASDS & RTLS Booster Recovery** — Models RealFuels 3-engine entry-burn spool-up (`3.85 s`) with automatic `36 km` floor-guard altitude lift (`< 1 km` post-EB overshoot across `24°–28°` profiles), automatic stowed grid-fin lock/unlock, high-Q RCS shutoff, and sub-meter Hoverslam touchdown (`< 0.5 m`).
- **Standalone RO / FAR / Waterfall Patches** — 8 non-destructive MIT ModuleManager configs covering Tundra Exploration, Tundra Technologies, and KRE without overwriting any upstream mod files.
- **Flight Demo** — [Watch a full mission on YouTube](https://youtu.be/fHC-j8KP-JU).

---

## Quick Install

- **Manual Installation**: Download the latest zip from [GitHub Releases](https://github.com/tthirteenttt/kOS-Falcon-GNC/releases) and extract:
  1. `GameData/kOS-Falcon-GNC/` → `<KSP_ROOT>/GameData/`
  2. `Ships/Script/*` → `<KSP_ROOT>/Ships/Script/`
  3. `Ships/VAB/Falcon9ForRecoveryupdate.craft` → `<KSP_ROOT>/saves/<YourSave>/Ships/VAB/`
- **CKAN**: *Pending maintainer review (not yet available on CKAN).*

> **Important (MechJeb Users)**: Disable **all** MechJeb utilities before launching — especially *Limit Q*, *Limit Acceleration*, *Min Throttle*, *Prevent Overheats*, *Auto-Stage*, and *Use RCS for Ullage*. Leaving them active fights the kOS autopilot and significantly degrades both orbital and landing accuracy.

---

## Quick Start (1 Command!)

1. **On the Launchpad (Stage 2 kOS terminal)**:
   ```kerboscript
   SWITCH TO 0. RUN falcongnc.
   ```
   Set your orbit & recovery mode (`ASDS` or `RTLS`) in the SpaceX Mission Control GUI → click **`RUN ESTIMATE`** → click **`LAUNCH MISSION`**.
   *(Manual `SPACE` prompts: release launch clamps right after ignition, separate Stage 1 at MECO, and jettison fairings above `91 km`.)*

2. **Booster Recovery (after SECO, switch back to Stage 1 via FMRS, Stage 1 kOS terminal)**:
   ```kerboscript
   SWITCH TO 0. RUN falcongnc.
   ```
   Automatically detects mid-flight Stage 1 recovery and immediately opens the SpaceX Webcast Recovery HUD through touchdown.

*(Direct CLI scripts `estimate.ks`, `ascent.ks`, and `recovery.ks` remain 100% supported.)*

---

## Documentation (GitHub Pages)

| Topic | Link |
| :--- | :--- |
| **Installation & Dependencies** | [Getting Started — Installation](https://tthirteenttt.github.io/kOS-Falcon-GNC/getting-started/installation.html) |
| **Vessel & Staging Setup** | [Getting Started — Vessel Setup](https://tthirteenttt.github.io/kOS-Falcon-GNC/getting-started/vessel-setup.html) |
| **Mission Workflow (English)** | [Mission Guide — Workflow (EN)](https://tthirteenttt.github.io/kOS-Falcon-GNC/guide/mission-workflow.html) |
| **使用教程（中文）** | [Mission Guide — 中文使用教程](https://tthirteenttt.github.io/kOS-Falcon-GNC/guide/mission-workflow-zh.html) |
| **Configuration Reference** | [Mission Guide — Config Parameters](https://tthirteenttt.github.io/kOS-Falcon-GNC/guide/configuration.html) |
| **GNC & Software Architecture** | [Technical — GNC Architecture](https://tthirteenttt.github.io/kOS-Falcon-GNC/technical/gnc-architecture.html) |
| **RO / FAR / Waterfall Patch Suite** | [Technical — Patch Suite & Data Table](https://tthirteenttt.github.io/kOS-Falcon-GNC/technical/ro-far-patches.html) |
| **Envelope, Known Issues & Roadmap** | [Reference — Known Issues & Roadmap](https://tthirteenttt.github.io/kOS-Falcon-GNC/reference/known-issues.html) |

---

## License & Credits

- Released under the **MIT License** (see [LICENSE](LICENSE)).
- RO / FAR / Waterfall patches target **Tundra Exploration** (Damonvv), **Tundra Technologies**, **Kerbal Reusability Expansion** (EmbersArc), **Realism Overhaul**, and **FAR Continued** without modifying upstream files.
- SpaceX / Falcon / Dragon decal textures in `GameData/kOS-Falcon-GNC/Textures/` are modified from **[nessux/TundraExploration4RO](https://github.com/nessux/TundraExploration4RO)** under the **MIT License**.
- Companion mod: **[ASDS-Manager](https://github.com/tthirteenttt/ASDS-Manager)** for automatic drone-ship deployment and deck locking.
- Developed with assistance from **Google Gemini** for GNC modeling, aerospace data verification, ModuleManager patching, and GUI/documentation design.
