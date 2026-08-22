# 最终交付审计

日期：2026-08-22  
权威系统运行：`quad6dof_20260822T050123583Z`  
模型 SHA-256：`9a3fc83dba3e1eb2c185d113f84e013f165fda7a1cb9d7b35b387b599032c63e`

| 审计项 | 结论 | 当前证据 |
|---|---|---|
| 模型结构与身份 | PASS | `models/Quadrotor6DOF.slx` 是唯一权威模型；磁盘哈希与 JSON/报告一致；根级结构检查无连接错误。 |
| 无复用库约束 | PASS | 未创建自定义 Simulink Library；`.satk/reuse-libraries.json` 记录 `confirmedNone=true`。 |
| Plant 组件行为 | PASS | `tests/plant.feature` 完整编译：2 场景、4 assessment 全部通过；draft 向量端口限制标为 NOT APPLICABLE。 |
| 七工况系统回归 | PASS | 隔离进程日志含 `SYSTEM_REGRESSION_PASS`；七工况均有限、不翻转且电机命令/转速不越界。 |
| 标称验收 | PASS | 标称位置误差最大 0.00260 m；偏航阶跃末误差约 0 deg；尾段滚俯远小于 2 deg。 |
| 鲁棒性与饱和 | PASS | 质量/惯量 +20% 跟踪观察通过；55% 推力降额饱和比例 0.10416、最大姿态 36.67 deg、位置误差 0.16049 m。 |
| 可重复与可追溯 | PASS | clean-start 日志含 `NOMINAL_SCENARIO_PASS`、`CLEAN_START_PASS`；JSON 记录 run ID、UTC、环境和模型/参数/场景/指标算法哈希。 |
| 图、指标与报告 | PASS | 七份原始信号 MAT、JSON/CSV、七张当前中文结果图及验证报告来自同一系统运行；旧 overview 图已移除。 |
| 路径卫生 | PASS | 已关闭 Dirty=off 的 PMSM 模型，移除 5 条 PMSM 路径并清除本工程 `work/` 下 6 个 PMSM 可再生缓存目标；四旋翼解析唯一。 |
| 安全声明边界 | PASS | 报告使用“仿真运行安全”，不把仿真 PASS 表述为真实飞行认证；未关闭风险单独保留。 |

## 资产分类

- 权威：`models/`、`scripts/`、`tests/`、`docs/`、`results/metrics/`、七张工况图、`results/reports/`、README 和 Project 文件。
- 可再生/非权威：`work/`、`slprj/`、`.slxc`、自动 harness 元数据及临时测试文件；不得作为验收证据引用。
- 已清理的陈旧资产：另一个 PMSM 工程遗留缓存、旧的 `quadrotor_all_scenarios_overview.png`、测试重建前的旧 `.mldatx`/harness 元数据。

## 最终判定

本轮交付门为 **PASS**。现有保真度已经回答起飞/悬停、位置转移、偏航、阵风恢复、参数偏差和推力降额下的数值有界问题。进入真实硬件、HIL 或飞行验证前，才有必要按风险清单增加传感器/估计器、推进辨识、电池、桨叶气动、地效与接地动力学。
