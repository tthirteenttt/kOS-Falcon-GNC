---
title: 使用教程（中文）
parent: Mission Guide
nav_order: 2
---

# 使用教程（中文）

> English version: [Mission Workflow (EN)](mission-workflow.html)

在 **v2.0.0** 中，你不再需要手动打开文本编辑器改 `.ks` 配置文件——全程只需使用 **`RUN falcongnc.`**，发射台参数配置、RK4 弹道预测、发射入轨与 FMRS 一级回收全部在同一个游戏内 GUI 中完成。

---

## 发射前准备检查

上台前请确认以下 4 项：
1. **务必关闭 MechJeb 各项辅助功能**：请确保关闭 MechJeb 的**最大动压限制（Limit Q）、加速度限制（Limit Acceleration）、最小节流阀限制（Min Throttle）、防过热限制（Prevent Overheats）、自动分级（Auto-Stage）和使用 RCS 沉底（Use RCS for Ullage）**等所有功能。否则 MechJeb 会与 kOS 争抢节流阀/分级/RCS 控制权，严重影响入轨与回收精度。
2. **发动机与栅格舵**：一级九机（`TE_19_F9_S1_Engine`）全模式设为 **`Merlin1D++`**，二级真空梅林（`TE_19_F9_S2_Engine`）设为 **`Merlin1DVac+`**；4 片栅格舵轴向均为 **Pitch = `-100`**、**Yaw = `-100`**、**Roll = `0`**。
3. **6 级标准分级顺序**（新版自带船体 `Falcon9ForRecoveryupdate.craft` 已配置完毕）：
   - **Stage 5（自动点火）**：一级 9 台 `Merlin1D++` + 一级冷气 RCS
   - **Stage 4（手动 `SPACE`）**：发射塔架 / 发射夹具释放
   - **Stage 3（MECO 后手动 `SPACE`）**：**仅放级间段分离器**
   - **Stage 2（自动点火）**：二级 `Merlin1DVac+` + 二级 RCS
   - **Stage 1（手动 `SPACE`）**：整流罩抛离（过 `91 km` 提示后手动按）
   - **Stage 0（手动 `SPACE`）**：载荷分离
4. **kOS 与 FMRS**：二级与一级级间段各有一个 kOS 终端，并保持 **FMRS** 处于激活状态。

---

## 第一步：在发射台打开 Mission Control GUI 并做预测

火箭在发射台静止后，打开 **二级 kOS 终端** 输入：

```kerboscript
SWITCH TO 0.
RUN falcongnc.
```

屏幕上会自动弹出 **Mission Control GUI** 窗口：
1. **填写目标轨道（`TARGET ORBIT`）**：输入近地点 `Pe (km)`、远地点 `Ap (km)`、倾角 `Inc (deg)`，选择 `IGNORE`（立即发射）或 `FIXED`（自动加速等待目标 LAN 轨道面窗口），并可按需切换发射分支 **`Branch`**（`AUTO` / `NORTH` 北向升交点 / `SOUTH` 南向降交点 / `NEAREST` 在 `FIXED` LAN 下自动选最近窗口）。
2. **填写一级与回收参数（`STAGE 1 & RECOVERY`）**：
   - 切换 **`ASDS DRONE SHIP`**（海上驳船）或 **`RTLS RETURN TO PAD`**（陆地返场），GUI 会自动同步写入两份配置，不会再出现模式不匹配。
   - 输入 `MECO (t)`（保守参考值：ASDS 约 **`170 t + 载荷质量`**，RTLS 约 **`210 t + 载荷质量`**）与末段仰角 `Pitch (deg)`（ASDS 建议 **`24°–28°`**，RTLS 建议 **`32°–38°`**）。
   - **ASDS 模式**：填写甲板高度 `Deck (m)`（ASOG 驳船默认 `5.5`，无驳船海面测试填 `0.0`）。
   - **RTLS 模式**：可直接点击从 `0:/config/LZ.txt` 加载的着陆场预设按钮（`LZ-1` / `LZ-2` / `LZ-40` / `LZ-4`），也可手填 6 位小数十进制经纬度。
3. 点击 **`RUN ESTIMATE`**：
   - 自动保存配置到 `0:/config/`，运行 RK4 弹道预测器，将推荐落船坐标写入 `0:/config/asds_predicted.ks`（可直接配合 [ASDS-Manager](https://github.com/tthirteenttt/ASDS-Manager) 自动部署无人船），并自动切到 **`PREFLIGHT / ASDS`** 结果页。
   - 检查 4 张 `GO / WARN / NO-GO` 状态卡（一级燃料余量、Max-Q 与滑翔包线、EB 窗口、二级 Δv 余量）；如需微调参数，切回首页修改后再点 `RE-ESTIMATE` 即可。

---

## 第二步：发射与二级闭环入轨

在 GUI 中直接点击 **`LAUNCH MISSION`**，窗口会自动切换为 **Flight Telemetry HUD**（点 **`HIDE LOG`** 可收起下方事件日志，点 **`_`** 可最小化窗口）。

上升全程只需注意 **3 次手动按 `SPACE`**：
1. **点火后尽快脱架（Stage 4）**：若开启了 `FIXED` LAN，脚本会自动加速到窗口。一级自动点火后，**请尽快按 `SPACE` 释放发射塔架**。
2. **MECO 后手动分离（Stage 3）**：一级自动关机并出现琥珀色提示 `MECO LOCKED - PRESS [SPACE] TO STAGE` 后，等待约 1 秒推力衰减再按 **`SPACE`**。
3. **过 91 km 后抛整流罩（Stage 1）**：分离后二级自动沉底 2 秒、自动点火 MVac 并切入二级 3 窗 HUD，闭环 UPEG 制导直至平稳 SECO；过 `91 km` 提示后手动按 **`SPACE`** 抛整流罩即可。

---

## 第三步：FMRS 切回一级自主回收

二级入轨完成后：
1. 在 **FMRS** 窗口切回到一级分离存档点。
2. 打开 **一级 kOS 终端**，输入**同一条命令**：

```kerboscript
SWITCH TO 0.
RUN falcongnc.
```

脚本检测到处于空中分离状态后，会**跳过发射台设置界面，直接弹出 Recovery HUD**，实时显示发动机工作状态、预测落点偏差和 `N2` 推进剂余量，全程自动完成翻转、返场点火（RTLS）、栅格舵展开、再入点火、气动滑翔与着陆。着陆后通过 FMRS 合并存档即可。

---

## 常见问题速查

- **务必关闭 MechJeb 辅助限制器**：如未关闭 MechJeb 的最大动压/加速度/最小节流阀/自动分级/RCS 沉底，会导致推力曲线偏离预测或误触发分级。
- **物理加速倍率**：建议全程不超过 **`1x–2x`**；`3x–4x` 会降低回收与入轨精度。
- **载人龙 / 货运龙飞船**：龙飞船无 5.2 m 锤头整流罩，气动外形与常规整流罩差异较大，ASDS 落点预测不可靠，建议按真实任务习惯直接采用 **RTLS 模式**。
- **高圆轨任务**：单次燃烧 UPEG 在近地点 `<= 300 km` 时精度极佳；更高圆轨请先设为 `200 km x 目标远地点` 转移轨，再在远地点自行圆化。
- **旧版 CLI 入口兼容**：`RUN estimate.`、`RUN ascent.`、`RUN recovery.` 仍全部保留可用。
