# 实时 3D 飞行动画指南

## 1. 后端、环境和边界

本工程采用 MathWorks 官方 `Simulation 3D UAV Vehicle` 与 `Simulation 3D Scene Configuration`，场景为 `US city block`，运行时使用 Unreal Engine。当前验证环境为 MATLAB/Simulink R2025b Update 5、UAV Toolbox R2025b、Simulink 3D Animation R2025b 和 Aerospace Blockset R2025b。Windows 还必须具有 DirectX Runtime；本机首次启动安装了 `.NET Framework 3.5` 前置组件。

官方接口依据：

- [Simulation 3D UAV Vehicle](https://www.mathworks.com/help/uav/ref/simulation3duavvehicle.html)
- [Simulation 3D Scene Configuration](https://www.mathworks.com/help/driving/ref/simulation3dsceneconfiguration.html)

3D 层只观察当前闭环状态，不向控制器、混控、电机或 Plant 回馈碰撞、传感器或力。权威控制资产始终是 `models/Quadrotor6DOF.slx`。本轮未创建自定义 Simulink Library。

## 2. 架构

```text
Quadrotor6DOF Model Reference
  ├─ source_pos_enu_m ───────────────┐
  └─ source_euler_rpy_rad ───────────┤
                                     v
                              Pose_Adapter_3D
                          位置 ENU -> ISO8855
                          姿态 NED/FRD -> FLU
                          20 Hz Zero-Order Hold
                                     |
                                     v
                         Simulation 3D UAV Vehicle
                                     |
                         Simulation 3D Scene Configuration
```

`models/Quadrotor6DOF_3D.slx` 使用 Model Reference 调用权威模型。根级输出同时保留适配前后的状态，用于逐时间戳比较。六个标量审计端口只服务静态姿态 Gherkin 测试，顶层接 Terminator，不进入车辆驱动或闭环。

## 3. 唯一坐标适配定义

| 项目 | 适配层输入 | 官方 3D 输出 |
|---|---|---|
| 世界位置 | ENU `[East, North, Up]`，m | ISO8855 世界 `[X,Y,Z]=[East,North,Up]`，m |
| 原姿态 | NED/FRD Euler `[roll,pitch,yaw]`，rad | FLU、ZYX `[yaw,pitch,roll]`，rad |
| 公式 | — | `[pi/2-yaw_NED, -pitch_NED, roll_NED]` |
| 零偏航 | 机头朝 North | 3D yaw=`+pi/2`，机头沿世界 `+Y` |
| 高度 | `z_enu_m` 向上为正 | 世界 `+Z` 向上为正 |

位置没有隐式换轴或翻转。姿态转换只在 `Pose_Adapter_3D` 出现一次；入口脚本、场景脚本和报告脚本不重复转换。

静态门覆盖：原点水平、ENU 正三轴，以及原模型 `+90 deg` roll/pitch/yaw。当前完整编译结果为 5 场景、24 assessments 全部 PASS。

## 4. 采样和执行

- Plant/电机固定步长：1 ms。
- 角速度、姿态、高度、水平位置环：2/5/10/20 ms，保持原模型设置。
- 3D pose 与场景：50 ms，即 20 Hz。
- 可视化分支使用 ZOH 抽取，不改变控制模型求解器或步长。
- UAV 块执行优先级 `-1`，Scene Configuration 优先级 `0`。

最终同步证据：位置最大差 `2.66e-15 m`，姿态最大差 `6.66e-15 rad`；启用与禁用 3D 时权威位置/Euler 时间轴和全部样本完全一致，最大差为 0。

## 5. 演示工况

`scripts/build_3d_demo_scenario.m` 定义 45 s 综合演示：

1. `0–0.5 s`：地面原点启动。
2. `0.5–5 s`：爬升至 `[0,0,2] m`。
3. `5–8 s`：悬停。
4. `8–12 s`：平移至 `[2,-1,2.5] m`。
5. `16 s`：正偏航指令跳变到 60 deg，保持至 24 s。
6. `24–30 s`：偏航复位并返回 `[0,0,2] m`。
7. `30–36 s`：降落指令降至零高度；保持到 45 s 观察收敛。

45 s 而不是 40 s 是预先记录的证据驱动调整：40 s 时实际高度仍有约 `-0.10 m` 暂态。显示层不得用地面钳位篡改状态，因此只延长观察时间。最终落点误差为 `0.0353 m`。

该综合演示是额外的 3D 验收工况，不替代原有七工况系统回归。

## 6. 使用

先把 MATLAB 当前文件夹切换到工程根目录：

```matlab
projectFile = fullfile(pwd,'Quadrotor6DOF.prj');
projectRoot = fileparts(projectFile);
openProject(projectFile);
run_3d_demo();
```

其他入口：

```matlab
run_3d_demo(true,false,false);    % 官方 3D 后端，无窗口、非实时快速运行
run_3d_demo(false,false,false);   % 禁用 3D，仅权威模型
verify_3d_integration();          % 同步、动态和有限性断言
verify_3d_disabled_isolation();   % 关闭 3D 的逐样本隔离断言
run(fullfile(projectRoot,'tests','verify_3d_clean_start.m'));
```

实时入口使用一倍 wall-clock pacing。固定自由相机位于 `[-4,-4,3] m`，能覆盖完整短程轨迹。R2025b 当前默认 UAV 场景的 Scene view 下拉项只暴露 `Custom/Scene Origin`，未暴露 `Quadrotor3D` 作为可选跟随对象，因此本轮没有伪造非官方跟随相机。

## 7. 证据与判定

- 结构：`model_check` 无 error 级未连接端口或悬空信号。
- 静态坐标：`tests/pose_adapter_3d.feature`，5/5 场景、24/24 assessments PASS。
- 动态与同步：`tests/verify_3d_integration.m` 和 `results/metrics/3d_visualization_metrics.json`。
- 禁用隔离：`tests/verify_3d_disabled_isolation.m` 和 `results/metrics/3d_disabled_isolation_metrics.json`。
- 清洁启动：本地运行 `verify_3d_clean_start.m` 必须输出 `CLEAN_3D_START_PASS` 且 stderr 为空；原始 stdout/stderr 日志可重新生成，默认不提交 Git。
- 截图：`results/figures/quadrotor_3d_realtime.png`，由实时运行中的 Simulation 3D Viewer 捕获；截图不是唯一验收证据。
- 原回归：本地运行 `run_system_regression.m` 必须输出 `SYSTEM_REGRESSION_PASS`；原始 stdout/stderr 日志可重新生成，默认不提交 Git。

## 8. 限制与排错

- 首次启动 Unreal 较慢；当前清洁会话官方 3D 运行 wall-clock 约 45.6 s，缓存会话无窗口运行约 23 s。
- 若提示缺少 DirectX，安装 Windows DirectX Runtime；若安装器要求 `.NET Framework 3.5`，完成 Windows 功能安装后重启。
- 若入口报告 Scene Configuration 未加载，确认使用当前 `scripts/run_3d_demo.m`；入口已在查找块前显式 `load_system`。
- 若 3D Viewer 能打开但方向错误，不得修改相机掩盖问题，应先运行静态坐标回归。
- Plant 没有真实接地碰撞，演示中的轻微负高度属于权威模型状态，3D 层不会钳位。
- 本轮没有传感器图像、碰撞、地效、详细气动或视频作为验收门；视频即使生成也不能替代信号同步证据。
