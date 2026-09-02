# 原工程同步与验证报告

## 结论

同步验收为 **PASS**。在用户授权后，先完整备份原工程，再把独立工作副本中已验收的 3D 模型、脚本、测试、指南和证据同步到原工程。同步后从原工程路径重新执行项目检查、结构检查、持久测试、动态 3D、禁用隔离、清洁启动及原七工况回归，全部通过。未发布、未推送，也没有删除原工程资产。

## 同步前保护

- 原工程无 Git，因此使用完整目录备份和 SHA-256 身份门。
- 备份包含 225 个文件，共 `59,395,554` bytes。
- 同步前权威模型 SHA-256：`9a3fc83dba3e1eb2c185d113f84e013f165fda7a1cb9d7b35b387b599032c63e`。
- 同步后权威模型 SHA-256：`9a3fc83dba3e1eb2c185d113f84e013f165fda7a1cb9d7b35b387b599032c63e`。
- 新 3D 模型 SHA-256：`870de9e708c9d280f8cc36700b707b2aa8473e321d182fd41e404c549d0ca461`。

## 同步资产

- `models/Quadrotor6DOF_3D.slx`
- `scripts/init_3d_visualization.m`
- `scripts/build_3d_demo_scenario.m`
- `scripts/run_3d_demo.m`
- `tests/pose_adapter_3d.feature`
- `tests/verify_3d_integration.m`
- `tests/verify_3d_disabled_isolation.m`
- `tests/verify_3d_clean_start.m`
- `docs/3d-visualization.md`
- 更新后的 `README.md`、MBD 指南、假设决策和用户指南
- 当前 3D 指标、日志、截图及验证报告
- MATLAB Project 文件登记和 `models/`、`scripts/`、`tests/` 项目路径

`work/`、`slprj/`、`.slxc` 和测试 harness 生成物是本机可再生缓存，不作为同步交付资产或验收证据。

## 原工程重新验证

| 检查 | 同步后证据 | 判定 |
|---|---|---|
| MATLAB Project | 8/8 内置检查通过，ProblemFiles=0 | PASS |
| 结构 | `model_check` status=`healthy` | PASS |
| Plant 持久测试 | 2/2 场景，4/4 assessments | PASS |
| 3D Pose 持久测试 | 5/5 场景，24/24 assessments | PASS |
| 3D 位置适配 | 最大误差 `2.66e-15 m` | PASS |
| 3D 姿态适配 | 最大误差 `6.66e-15 rad` | PASS |
| 动态演示 | 45 s 起飞、悬停、平移、偏航、返回、降落 | PASS |
| 最终落点 | `0.035294 m` | PASS |
| 3D 禁用隔离 | 位置/Euler 时间轴和全样本最大差均为 0 | PASS |
| 清洁启动 | `CLEAN_3D_START_PASS`，stderr 0 bytes，wall-clock `45.10 s` | PASS |
| 数值有限性 | 无 NaN/Inf | PASS |

结构/项目检查的原始输出保存在 `sync-model-audit.stdout.log`，Plant/Pose 持久测试输出保存在 `sync-persistent-tests.stdout.log`；两者对应 stderr 均为 0 bytes。

## 七工况保护

- 同步前 Run ID：`quad6dof_20260822T094329663Z`。
- 同步后 Run ID：`quad6dof_20260829T042047193Z`。
- 两批 CSV 去除 Run ID 后逐字段完全相同。
- 七个 `required_gate_verdict` 全部为 `PASS`，系统日志包含 `SYSTEM_REGRESSION_PASS`，stderr 为 0 bytes。

| 工况 | 同步后最终位置误差 m | 判定 |
|---|---:|---|
| 起飞与 2 m 悬停 | 0.0014613219 | PASS |
| 三维位置转移 | 0.0026044730 | PASS |
| 保持位置时偏航阶跃 | 0.0017201884 | PASS |
| 横向阵风恢复 | 0.0022298126 | PASS |
| 质量增加 20% | 0.0030775100 | PASS |
| 惯量增加 20% | 0.0028329401 | PASS |
| 最大推力降额 | 0.1604909218 | PASS |

## 同步过程中发现并关闭的问题

1. 原项目已登记但缺少可再生的 `Quadrotor6DOF_harnessInfo.xml`，使首次项目文件存在性检查失败。显式初始化标准参数并重跑 Plant/Pose 持久测试后，harness 元数据重新生成，项目 8/8 检查通过。
2. 第一次外部 clean-start 命令被错误引用成 `run(''path'')`，脚本尚未执行。修正外壳引号后同一验收 PASS；失败日志未作为模型证据。

## 行政性残留

主要模型、脚本、测试、文档、3D 指标、clean-start 日志和七工况日志已成功登记，登记后的 MATLAB Project 8/8 检查通过。随后为加强可追溯性又生成了 `sync-model-audit.*.log` 与 `sync-persistent-tests.*.log`；文件内容均 PASS、stderr 均为 0 bytes，但把这四个后生成日志再次 `addFile` 时，新 MATLAB 进程在进入脚本前出现主机级 `System Error: File system inconsistency`，连仅执行 `version` 的探针也同样失败。因此四个补充日志已保存在磁盘，项目登记状态未再次确认；失败的 `sync-project-finalize.*.log` 仅作为主机故障记录，不是模型证据。

该残留不改变权威模型身份、64 个已登记项目文件、8/8 项目健康结果或任何仿真/测试判定。主机 MATLAB 启动恢复后，可选收尾是把四个补充日志登记并重跑 `runChecks`；无需重跑模型验证。

## 当前边界

同步和验证证明软件模型、官方 3D 状态驱动、坐标方向、时间同步及原回归保持一致；不证明碰撞、地效、传感器、HIL 或实机飞行安全。当前没有新增工程问题要求继续提高 3D 或 Plant 物理保真度。
