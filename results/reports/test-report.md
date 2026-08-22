# 测试执行报告

日期：2026-08-22

## Simulink Test / Gherkin

- 文件：`tests/plant.feature`
- 模式：Normal，完整模型编译
- 结果：**2 scenarios passed，4 assessments passed，0 failed**
- 场景：零推力自由落体全过程包络；标称推力平衡重力。
- 草稿模式：`NOT APPLICABLE`。Plant 为向量输入接口，draft harness 在测试文件创建阶段报端口维度错误；完整编译结果为权威结论。
- assessment 表达式限制：当前工具对 `when t > 499ms` 的末值条件报计算错误；该表达式已移除，未将工具错误计作 Plant 失败，也未声称当前 Gherkin 覆盖末值带。
- 先前的 decision coverage 调试运行对 Plant 得到 100% execution coverage（8/8）。

## 系统级回归

- 入口：`tests/run_system_regression.m`
- 覆盖：起飞悬停、三维位置转移、30 deg 偏航阶跃、横向阵风、质量 +20%、惯量 +20%、最大推力 55% 降额。
- 最近一次隔离批处理：Run ID `quad6dof_20260822T050123583Z`；输出 `SYSTEM_REGRESSION_PASS`。所有工况的数值有界、约束和仿真运行安全门通过；四个标称跟踪门通过；质量/惯量 +20% 的附加跟踪回归观察通过；降额工况确实触发饱和。

## 干净启动

- `tests/verify_clean_start.m` 在独立 MATLAB 进程中输出 `NOMINAL_SCENARIO_PASS` 与 `CLEAN_START_PASS`。
- 证据日志：`results/reports/clean-start.stdout.log`；标准错误日志为空。

## 工具限制

执行器子系统含连续电机动态与直接监测的 mixed sample time，当前 Simulink Test harness 创建器不支持该组件接口。执行器回归由 S2 区分性仿真和系统级断言覆盖，详见 `tests/README.md`。
