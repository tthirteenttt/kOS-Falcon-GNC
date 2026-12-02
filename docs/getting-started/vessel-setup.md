---
title: Vessel & Staging Setup
parent: Getting Started
nav_order: 2
---

# Vessel & Staging Setup

You do **not** have to use the bundled `Falcon9ForRecoveryupdate.craft` — custom payloads, satellites, or Dragon capsules all work as long as your rocket meets the setup rules below.

---

## 1. Engine & Hardware Setup

| Part | Required Setup |
| :--- | :--- |
| **Stage 1 Cluster (`TE_19_F9_S1_Engine`)** | Set RealFuels config to **`Merlin1D++`** on all 3 modes (`AllEngines` / `ThreeLanding` / `CenterOnly`) |
| **Stage 2 Engine (`TE_19_F9_S2_Engine`)** | Set RealFuels config to **`Merlin1DVac+`** |
| **Grid Fins** | 4x KRE Medium Titanium Grid Fins (`Grid Fin M Titanium`) mounted radially on the interstage — verify FAR control axes are set to **Pitch = `-100`**, **Yaw = `-100`**, **Roll = `0`** on all 4 fins |
| **Landing Legs** | 4x KRE Falcon Landing Gear Mk2 Medium (`KRE-FalconLegMk2-M`) |
| **Stage 1 & 2 RCS** | 2x `TE2_19_F9_CGT` (Nitrogen) on Stage 1; `TE_F9_S2_RCS` (Nitrogen) on Stage 2 |

> The bundled patches in `GameData/kOS-Falcon-GNC/Patches/` configure these parts automatically to match `vessels/tundra_f9_profile.ks`.

---

## 2. Standard 6-Stage Sequence

Arrange your staging list in the following order (already configured in `Falcon9ForRecoveryupdate.craft`):

| Stage | Triggered By | Contents & Notes |
| :---: | :--- | :--- |
| **Stage 5** | Auto (`ascent.ks`) | Stage 1 `Merlin1D++` cluster ignition + Stage 1 Cold Gas Thrusters |
| **Stage 4** | **Manual (`SPACE`)** | Launch Clamp / Transporter Erector release — **press `SPACE` as soon as possible after ignition** so liftoff timing matches the pre-flight prediction |
| **Stage 3** | **Manual (`SPACE`)** | Interstage decoupler **ONLY** — keep this separate from MVac ignition so Stage 2 can perform 2.0 s of RCS ullage and safely clear the interstage |
| **Stage 2** | Auto (`ascent.ks`) | Stage 2 `Merlin1DVac+` ignition + Stage 2 RCS |
| **Stage 1** | **Manual (`SPACE`)** | Payload fairing jettison (press `SPACE` after the `91 km` altitude reminder) |
| **Stage 0** | Manual (`SPACE`) | Payload adapter / spacecraft separation |

---

## 3. kOS Processor Placement & MechJeb Check

1. Place **two** kOS CPUs on the rocket:
   - **Stage 2 CPU** (on the Payload Adapter or upper stage): runs `RUN falcongnc.` on the pad for mission setup, landing prediction, and ascent through SECO.
   - **Stage 1 CPU** (on the Interstage): runs `RUN falcongnc.` after switching back to Stage 1 via **FMRS** for autonomous recovery.
2. **Disable MechJeb Utilities**: Before launch, make sure **all MechJeb limiters and helpers are turned OFF** — especially *Limit Q*, *Limit Acceleration*, *Min Throttle*, *Prevent Overheats*, *Auto-Stage*, and *Use RCS for Ullage*. Any active MechJeb utility will override kOS throttle/staging/RCS commands and degrade trajectory and landing accuracy.
