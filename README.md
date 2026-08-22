# X 型四旋翼六自由度串级控制 Simulink 项目

本工程用非线性 6-DOF Plant 和多速率串级控制回答：在 X 型混控、电机动态、执行器限幅、坐标转换、采样及执行延迟存在时，四旋翼能否完成起飞、位置转移、偏航、阵风恢复、参数偏差和推力降额场景。当前状态以最近一次可追溯回归为准，见 [验证报告](results/reports/verification-report.md)；若报告含 `FAIL` 或 `INCONCLUSIVE`，不得把本 README 理解为全部通过声明。

## 结果预览

| 三维位置转移 | 横向阵风恢复 |
|---|---|
| ![三维位置转移](results/figures/position_step.png) | ![横向阵风恢复](results/figures/wind_gust.png) |

![最大推力降额](results/figures/thrust_derated.png)

项目采用问题驱动、低到高保真和证据门控的 Model-Based Design 流程。完整过程包括建模前冻结验收门、阶段仿真、竞争假设验证、失败原因固化、七工况回归和交付审计。一个具有代表性的学习记录是：首次闭环位置发散并未通过盲目调参处理，而是由 East/North 单轴试验定位到 ENU/NED 姿态映射错误，修正后转化为持久回归证据。

## 软件条件

- 已验证：MATLAB R2025b Update 5、Simulink R2025b、Aerospace Blockset R2025b。
- 运行七工况和系统回归的必需产品：MATLAB、Simulink、Aerospace Blockset。
- 运行 `tests/plant.feature` 的条件产品：Simulink Test；decision coverage 另需 Simulink Coverage。
- 不需要第三方包、硬件支持包或自定义 Simulink Library。

## 从干净 MATLAB 会话快速开始

克隆仓库后，把 MATLAB 当前文件夹切换到仓库根目录。以下命令不依赖预加载变量或先前 MATLAB 路径：

```matlab
projectRoot = pwd;
projectObject = openProject(fullfile(projectRoot,'Quadrotor6DOF.prj'));
addpath(fullfile(projectRoot,'scripts'),fullfile(projectRoot,'models'),fullfile(projectRoot,'tests'));
run(fullfile(projectRoot,'scripts','init_quadrotor.m'));
open_system(fullfile(projectRoot,'models','Quadrotor6DOF.slx'));
[nominalMetrics,nominalOut] = run_nominal_scenario();
run_system_regression();
```

预期成功标志为 `NOMINAL_SCENARIO_PASS` 和 `SYSTEM_REGRESSION_PASS`。系统回归会重跑七工况，并更新 `results/figures/`、`results/metrics/` 与 `results/reports/`。若要复核 clean-start 条件，请另开一个未加载其他工程的 MATLAB，再执行：

```matlab
run(fullfile(projectRoot,'tests','verify_clean_start.m'))
```

## 权威入口

- 模型：`models/Quadrotor6DOF.slx`
- 参数：`scripts/init_quadrotor.m`
- 单一标称工况：`scripts/run_nominal_scenario.m`
- 七工况批处理：`scripts/run_all_scenarios.m`
- 系统回归：`tests/run_system_regression.m`
- Plant 持久测试：`tests/plant.feature`
- 详细操作：[用户指南](docs/user-guide.md)
- 工程问题与证据门：[MBD 指南](docs/mbd-guide.md)
- 假设和学习：[假设与决策](docs/assumptions-decisions.md)
- 验证结论：[验证报告](results/reports/verification-report.md)
- 未关闭风险：[风险清单](results/reports/open-risks.md)
- 最终交付审计：[交付审计](results/reports/delivery-audit.md)

## 目录

`models/` 保存唯一权威模型；`scripts/` 只做初始化、仿真、指标、绘图和报告；`tests/` 保存可失败的回归；`docs/` 保存工程依据与使用说明；`results/` 保存当前运行证据。`work/` 和 Simulink 缓存不属于权威证据。

GitHub 仓库保留当前七张结果图、CSV/JSON 摘要、运行日志和验证报告。体积较大的 `results/metrics/*_signals.mat` 是可再生原始仿真输出，不纳入版本控制；运行 `run_all_scenarios()` 会在本地重新生成它们。

## 使用边界

- 当前 Plant 未建模 IMU/GNSS 噪声、状态估计器、通信抖动、完整桨叶气动、地效和真实接地碰撞。
- 仿真 PASS 只表示当前模型和冻结验收门下的运行证据，不构成真实飞行安全认证。
- 进入 HIL、推进系统台架或飞行试验前，应先替换实测推进参数并关闭[风险清单](results/reports/open-risks.md)中的相关项目。

## 许可

本仓库当前未附开源许可证。公开展示不等于授予复制、修改、再分发或商业使用许可；如需复用，请先取得仓库维护者许可。
