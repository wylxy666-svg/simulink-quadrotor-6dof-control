# 用户指南

## 1. 适用范围

本工程面向控制算法学习、软件在环方案评估和 MBD 教学，支持起飞悬停、三维位置转移、30 deg 偏航阶跃、横向阵风、质量/惯量偏差和推力降额。它不表示真实飞控、适航安全模型或硬件认证证据；未包含传感器、状态估计器、电池、详细旋翼气动、地效、桨间耦合及真实接地碰撞。

## 2. 架构和信号流

权威模型为 `models/Quadrotor6DOF.slx`：

```text
Scenario_Command
  -> Cascaded_Controller
  -> X_Mixer_And_Motors
  -> Nonlinear_6DOF_Plant
  -> 状态反馈、监视器和结果记录
```

外部位置使用 ENU 坐标：`x` 向东、`y` 向北、`z` 向上，单位为 m；速度为 m/s，姿态和角速度在模型接口分别为 rad、rad/s。Plant 内部采用 NED/机体系，并用显式矩阵完成 ENU/NED 和惯性系/机体系变换。旋翼顺序为前右、后右、后左、前左。

Plant/电机固定基步长 1 ms；角速度、姿态、高度、水平位置环分别为 2、5、10、20 ms，每个控制环均含一拍执行延迟。求解器为固定步长 `ode4`。控制器包含水平位置 PD、高度 PID 中受限的离散 I 支路、姿态 P、角速度 P、倾角/速率/力矩/总推力限制；电机为 30 ms 一阶动态。

## 3. 运行方法

先执行根目录 README 的干净会话快速入口。常用命令：

```matlab
[metrics,out] = run_nominal_scenario(); % 只运行起飞至 2 m 悬停
metrics = run_all_scenarios();          % 七工况、图、指标和报告
run_system_regression();                % 七工况并执行断言
run(fullfile(projectRoot,'tests','verify_clean_start.m'));
```

Plant Gherkin 由支持 Simulink MCP `model_test` 的环境执行 `tests/plant.feature`。没有 Simulink Test 时，将该组件测试标为 `NOT APPLICABLE`，但仍可运行系统回归。

## 4. 参数修改

参数集中在 `scripts/init_quadrotor.m`：质量 kg、惯量 kg·m²、臂长 m、`kT` N/(rad/s)²、`kQ` N·m/(rad/s)²、电机时常 s、转速 rad/s，以及控制增益和采样周期。建议遵守：质量/惯量缩放先在 `[0.8,1.2]` 内试验；可用推力缩放不要低于本项目已验证的 `0.55`；基步长必须整除 2/5/10/20 ms 控制周期；最大倾角不得超过 25 deg，除非重新评估 Euler 奇异性和控制有效性。

修改 Plant、混控、采样、延迟、增益、限幅或场景后，至少重跑 `run_system_regression()`；修改重力或坐标/力符号还必须重跑 `plant.feature`。真实电机/桨参数替换后必须重新检查悬停裕度和降额场景。

## 5. 工况与结论解释

七个工况定义在 `scripts/build_scenarios.m`。机器指标位于 `results/metrics/scenario_metrics.json` 和 `.csv`；每个 `*_signals.mat` 保存原始 Dataset、场景、指标和同一次运行的来源信息。图位于 `results/figures/`，含中文标题、图例、单位和工况说明。

结论分为四个维度：

- 数值有界：检查 NaN/Inf。
- 跟踪观察：位置 0.2 m、偏航 2 deg、尾段滚俯 2 deg 的既有参考。
- 约束：命令和实际转速均在场景可用范围。
- 仿真运行安全：数值有限且姿态小于 80 deg；这不是物理飞行安全认证。

每项使用 `PASS`、`FAIL`、`NOT APPLICABLE` 或 `INCONCLUSIVE`。参数偏差和推力降额的冻结必需门是安全/有界性，但报告仍显示跟踪观察，不能用总体 PASS 隐藏性能退化。

## 6. 安全扩展点

优先在现有四个普通子系统内扩展，不创建自定义 Library。增加传感器和估计器时放在 Plant 输出与控制器反馈之间；增加电池/推进气动时放在混控和刚体 Plant 之间；增加接地动力学时需先定义新工程问题和接触验收门。每次扩展都必须保留重力符号、混控方向、多速率延迟、阵风恢复、参数偏差和饱和回归。

## 7. 排错

- 找不到模型或变量：确认已打开 `Quadrotor6DOF.prj`，并按 README 运行初始化；不要依赖旧 base workspace。
- referenced model 未解析：本工程没有 Model Reference；若出现该错误，多半是路径或缓存污染，关闭模型并运行 `tests/verify_clean_start.m`。
- 缺少产品：批处理需要 Aerospace Blockset；Plant Gherkin 还需要 Simulink Test。
- 求解器或采样错误：确认固定步长 0.001 s、`ode4`，且控制周期仍为其整数倍。
- 图或报告与 JSON 不一致：视为陈旧产物，重新运行 `run_system_regression()`；只引用同一 run ID 的证据。
- harness mixed sample time：执行器子系统的组件 harness 受当前工具限制，使用系统级断言覆盖，详见 `tests/README.md`。

## 8. 已知限制与硬件验证

Euler 角接近 90 deg 时奇异；推力/反扭矩参数仍需台架辨识；噪声、估计延迟、通信抖动、气动耦合和接触动力学未验证。进入实机前仍需推进台架、HIL、系留飞行、失效保护和逐步飞行包线扩展。任何软件在环 PASS 都不能替代这些活动。
