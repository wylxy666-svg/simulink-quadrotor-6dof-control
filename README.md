# X 型四旋翼六自由度串级控制 Simulink 项目

本工程用非线性 6-DOF Plant 和多速率串级控制回答：在 X 型混控、电机动态、执行器限幅、坐标转换、采样及执行延迟存在时，四旋翼能否完成起飞、位置转移、偏航、阵风恢复、参数偏差和推力降额场景。当前状态以最近一次可追溯回归为准，见 [验证报告](results/reports/verification-report.md)；若报告含 `FAIL` 或 `INCONCLUSIVE`，不得把本 README 理解为全部通过声明。

![四旋翼实时 3D 飞行动画](results/figures/quadrotor_3d_realtime.png)

> 本项目由 Codex 在作者自制的 **Simulink MBD 工作流**驱动下完成：先冻结工程问题与验收门，再分阶段建模、仿真、记录失败学习并形成回归证据。这里公开的是工作流产出的工程样例，不是工作流商品本体。对工作流、Simulink 自动化建模或合作感兴趣，可联系 **209814917@qq.com**。

## 软件条件

- 已验证：MATLAB R2025b Update 5、Simulink R2025b、Aerospace Blockset R2025b、UAV Toolbox R2025b、Simulink 3D Animation R2025b。
- 运行七工况和系统回归的必需产品：MATLAB、Simulink、Aerospace Blockset。
- 运行实时 3D 动画的附加必需产品：UAV Toolbox、Simulink 3D Animation，以及 Windows DirectX Runtime。本机首次运行还启用了 Windows `.NET Framework 3.5` 前置组件。
- 运行 `tests/plant.feature` 的条件产品：Simulink Test；decision coverage 另需 Simulink Coverage。
- 不需要第三方包、硬件支持包或自定义 Simulink Library。

## 从干净 MATLAB 会话快速开始

先把 MATLAB 当前文件夹切换到工程根目录；以下命令不包含用户名或机器绝对路径，也不依赖预加载变量：

```matlab
projectFile = fullfile(pwd,'Quadrotor6DOF.prj');
assert(isfile(projectFile),'当前文件夹不是工程根目录。');
projectRoot = fileparts(projectFile);
projectObject = openProject(projectFile);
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

## 实时 3D 飞行动画

3D 集成模型 `models/Quadrotor6DOF_3D.slx` 通过 Model Reference 调用权威 `Quadrotor6DOF`，并将当前仿真的 `pos_enu_m`、`euler_rad` 经唯一坐标适配层后以 20 Hz 直接驱动官方 Unreal UAV 块。它不是离线 `plot3`、预录视频或独立演示轨迹。

```matlab
run_3d_demo();                    % 45 s、1 倍实时、显示 3D Viewer
run_3d_demo(false,false,false);   % 完全禁用 3D，只运行权威模型
verify_3d_integration();          % 无窗口 3D 集成、同步和动态断言
verify_3d_disabled_isolation();   % 比较启用/禁用时权威状态，要求逐样本完全一致
```

演示依次包含地面启动、起飞、悬停、三维平移、60 deg 偏航、返回和降落。原有七工况仍由 `run_system_regression()` 独立保护；3D 综合演示不替代七工况。坐标、依赖、操作和故障排查见 [3D 可视化指南](docs/3d-visualization.md)，当前截图见 [实时 3D 证据](results/figures/quadrotor_3d_realtime.png)。

## 权威入口

- 模型：`models/Quadrotor6DOF.slx`
- 独立 3D 集成模型：`models/Quadrotor6DOF_3D.slx`
- 参数：`scripts/init_quadrotor.m`
- 单一标称工况：`scripts/run_nominal_scenario.m`
- 七工况批处理：`scripts/run_all_scenarios.m`
- 系统回归：`tests/run_system_regression.m`
- Plant 持久测试：`tests/plant.feature`
- 3D 坐标持久测试：`tests/pose_adapter_3d.feature`
- 3D 集成/禁用隔离：`tests/verify_3d_integration.m`、`tests/verify_3d_disabled_isolation.m`
- 详细操作：[用户指南](docs/user-guide.md)
- 工程问题与证据门：[MBD 指南](docs/mbd-guide.md)
- 假设和学习：[假设与决策](docs/assumptions-decisions.md)
- 验证结论：[验证报告](results/reports/verification-report.md)
- 未关闭风险：[风险清单](results/reports/open-risks.md)

## 目录

`models/` 保存权威控制模型及与其隔离的 3D 集成模型；`scripts/` 只做初始化、仿真、指标、绘图和报告；`tests/` 保存可失败的回归；`docs/` 保存工程依据与使用说明；`results/` 保存当前运行证据。`work/` 和 Simulink 缓存不属于权威证据。

## GitHub 发布说明

- 仓库提交模型、脚本、测试、文档、机器可读摘要和结果图。
- `*_signals.mat`、`*.stdout.log`、`*.stderr.log`、`work/`、Harness 元数据和 Simulink 缓存由测试重新生成，默认不提交，以避免仓库膨胀和泄露本机路径。
- 本仓库采用非商业演示许可：允许查看、学习和按 README 复现；未经书面许可，不得作为收费课包、模型商品或代做成果再次销售。详见 [LICENSE](LICENSE)。
