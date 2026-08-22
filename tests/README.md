# 测试说明

## 可执行测试

- `plant.feature`：由 Simulink Test `model_test` 完整 harness 执行；覆盖零推力自由落体全过程包络和 `T=mg` 平衡。当前工具的时间条件 assessment 对该向量接口报评估错误，因此解析末值只作为 S1 区分性证据，不被夸写为 Gherkin 断言。结果以 `results/reports/test-report.md` 的当前执行记录为准。
- `run_system_regression.m`：调用 `run_all_scenarios` 重跑七个系统工况，分别断言数值有界、跟踪、约束、仿真运行安全、阵风有效性和降额饱和有效性；任一失败会返回非零错误。
- `verify_clean_start.m`：关闭模型/Project、恢复默认 MATLAB 路径并从非工程目录重新打开工程，验证 README 快速入口没有隐藏路径或 workspace 前置条件。

## 已知 harness 限制

Plant 输入为向量端口；draft harness 把端口按 scalar double 构造并在测试文件创建阶段报维度错误，因此 Plant 的权威结果必须使用 `draft_mode=false` 完整编译。

`X_Mixer_And_Motors` 的同一输入同时驱动连续电机动态和直接饱和监测通道，Simulink Test 将其判定为 mixed sample time，当前 harness 创建器不支持这种组件接口。因此不保留一个必然报工具错误的 `actuator.feature`。执行器的推力/滚转/俯仰/偏航方向、30 ms 一阶时常和极端命令饱和由 S2 区分性 SimulationInput 仿真、模型结构及系统级回归覆盖。
