---
title: Mission Workflow (EN)
parent: Mission Guide
nav_order: 1
---

# Mission Workflow (English)

> 中文用户请查看：[使用教程（中文）](mission-workflow-zh.html)

With **v2.0.0**, you no longer need to edit `.ks` config files manually — one command (`RUN falcongnc.`) handles mission setup, pre-flight landing prediction, ascent, and Stage 1 **FMRS** booster recovery from a single in-game GUI.

---

## Pre-Launch Checklist

Before rolling out to the pad, check these 4 items:
1. **Disable ALL MechJeb Utilities**: Turn OFF *Limit Q*, *Limit Acceleration*, *Min Throttle*, *Prevent Overheats*, *Auto-Stage*, and *Use RCS for Ullage*. Leaving any MechJeb limiter active will conflict with kOS throttle/staging/RCS control and degrade both orbit and landing accuracy.
2. **Engines & Grid Fins**: Stage 1 (`TE_19_F9_S1_Engine`) set to **`Merlin1D++`** on all 3 modes; Stage 2 (`TE_19_F9_S2_Engine`) set to **`Merlin1DVac+`**; all 4 grid fins have **Pitch = `-100`**, **Yaw = `-100`**, **Roll = `0`**.
3. **6-Stage Sequence** *(already set up in `Falcon9ForRecoveryupdate.craft`)*:
   - **Stage 5 (Auto)**: Stage 1 `Merlin1D++` + Stage 1 Cold Gas RCS
   - **Stage 4 (Manual `SPACE`)**: Launch clamps / strongback release
   - **Stage 3 (Manual `SPACE`)**: Interstage decoupler **only**
   - **Stage 2 (Auto)**: Stage 2 `Merlin1DVac+` + Stage 2 RCS
   - **Stage 1 (Manual `SPACE`)**: Payload fairings
   - **Stage 0 (Manual `SPACE`)**: Payload separation
4. **kOS & FMRS**: One kOS CPU on Stage 2, one on the Stage 1 interstage, and **FMRS** enabled.

---

## Step 1: Mission Setup & Pre-Flight Prediction (On Pad)

Open the **Stage 2 kOS terminal** on the launchpad and run:

```kerboscript
SWITCH TO 0.
RUN falcongnc.
```

The **Mission Control GUI** opens automatically:
1. **Target Orbit**: Enter `Pe (km)`, `Ap (km)`, `Inc (deg)`, choose `IGNORE` (immediate launch) or `FIXED` LAN (auto-warps to the target orbital plane), and select the launch **`Branch`** (`AUTO`, `NORTH`, `SOUTH`, or `NEAREST` for the sooner North/South window in `FIXED` LAN mode).
2. **Stage 1 & Recovery**:
   - Choose **`ASDS DRONE SHIP`** or **`RTLS RETURN TO PAD`** (automatically syncs both `ascent_config.ks` and `recovery_config.ks`).
   - Enter `MECO (t)` (conservative starting values: **`170 t + payload`** for ASDS, **`210 t + payload`** for RTLS) and `Pitch (deg)` (**`24°–28°`** ASDS, **`32°–38°`** RTLS).
   - For **ASDS**: set `Deck (m)` (`5.5` for ASOG barge, `0.0` for ocean landing).
   - For **RTLS**: click any pad preset button loaded from `0:/config/LZ.txt` (`LZ-1`, `LZ-2`, `LZ-40`, `LZ-4`) or enter custom decimal coordinates.
3. Click **`RUN ESTIMATE`**:
   - Saves your settings to `0:/config/`, runs the RK4 trajectory predictor, writes `0:/config/asds_predicted.ks` (for [ASDS-Manager](https://github.com/tthirteenttt/ASDS-Manager)), and switches to the **`PREFLIGHT / ASDS`** tab.
   - Review the copyable ASDS coordinates and the 4 `GO / WARN / NO-GO` cards (`S1 Fuel Margin`, `Max-Q / Glide`, `EB Window`, `S2 dV`). Adjust `MECO` / `Pitch` and click **`RE-ESTIMATE`** if needed.

---

## Step 2: Launch & Stage 2 Orbital Insertion

Click **`LAUNCH MISSION`** inside the GUI. The window automatically transitions into the **Flight Telemetry HUD** (click **`HIDE LOG`** to hide the event log, or **`_`** to minimize).

Watch for **3 manual `SPACE` prompts**:
1. **Release clamps right after ignition (Stage 4)**: If `FIXED` LAN is enabled, the script warps to the window automatically. Press **`SPACE`** immediately once Stage 1 ignites so liftoff timing matches the pre-flight prediction.
2. **Separate Stage 1 at MECO (Stage 3)**: When the amber banner shows `MECO LOCKED - PRESS [SPACE] TO STAGE`, wait ~1 s for thrust tail-off and press **`SPACE`**.
3. **Jettison fairings above `91 km` (Stage 1)**: Stage 2 runs 2.0 s of RCS ullage, auto-ignites MVac (Stage 2), switches the HUD to the 3-panel Stage 2 layout, and guides to a clean SECO. Press **`SPACE`** to deploy fairings after the `91 km` reminder.

---

## Step 3: Stage 1 Booster Recovery (FMRS)

After Stage 2 reaches orbit (SECO):
1. Open the **FMRS** window and jump back to the **Stage 1** separation save.
2. Open the **Stage 1 kOS terminal** and run the exact same command:

```kerboscript
SWITCH TO 0.
RUN falcongnc.
```

Because Stage 1 is already mid-flight, `falcongnc.ks` skips the pad setup screen and opens straight into the **Recovery HUD** (showing live engine cluster status, predicted miss distance, and `N2` propellant). Recovery runs completely autonomously from flip through Hoverslam touchdown — once landed, use FMRS to merge back to the main mission.

> Direct CLI commands (`RUN estimate.`, `RUN ascent.`, `RUN recovery.`) remain fully supported for terminal-first workflows.
