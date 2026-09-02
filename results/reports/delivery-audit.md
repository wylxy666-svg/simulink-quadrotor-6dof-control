# GitHub 发布前交付审计

日期：2026-09-02；权威系统运行：`quad6dof_20260902T071345921Z`

权威模型 SHA-256：`9a3fc83dba3e1eb2c185d113f84e013f165fda7a1cb9d7b35b387b599032c63e`

3D 集成模型 SHA-256：`870de9e708c9d280f8cc36700b707b2aa8473e321d182fd41e404c549d0ca461`

| 审计项 | 结论 | 当前证据 |
|---|---|---|
| 模型结构与身份 | PASS | `models/Quadrotor6DOF.slx` 是权威控制模型；`Quadrotor6DOF_3D.slx` 只以 Model Reference 观察其输出。发布前后两模型磁盘哈希不变。 |
| 七工况系统回归 | PASS | 独立 MATLAB 进程输出 `SYSTEM_REGRESSION_PASS`；七工况均通过冻结的有界性、约束、姿态和适用的跟踪门。 |
| 标称、鲁棒性与降额 | PASS | 标称最终位置误差最大 0.00260 m；质量/惯量 +20% 观察项通过；55% 推力降额饱和比例 0.10416、最大姿态 36.67 deg、最终位置误差 0.16049 m。 |
| 实时 3D 集成 | PASS | 45 s 官方 Unreal UAV 场景执行通过；位置/姿态适配最大误差分别为 `2.66e-15 m`、`6.66e-15 rad`，最终落点误差 0.0353 m。 |
| 3D 非侵入性 | PASS | 完全关闭 3D 后，权威模型的位置和欧拉角时间轴及数据逐样本完全一致，四项最大误差均为 0。 |
| 清洁启动 | PASS | 从非工程目录分别启动两个全新 `matlab -batch` 进程，得到 `CLEAN_START_PASS` 和 `CLEAN_3D_START_PASS`。 |
| 指标提取稳健性 | PASS | 系统指标和隔离比较按根级 Outport 块名解析 Dataset，不再依赖 `yout` 元素下标。 |
| 可追溯与隐私 | PASS | JSON 记录 run ID、UTC、版本和模型/参数/场景/算法哈希；`project_root` 固定为仓库相对路径 `.`，提交候选未发现开发者绝对路径。 |
| GitHub 体积与缓存卫生 | PASS | 原始 `*_signals.mat`、本机 stdout/stderr、`work/`、Harness 元数据和 Simulink 缓存已由 `.gitignore` 排除；仓库保留 JSON/CSV、图和报告。 |
| 文档与许可 | PASS | README 明示依赖、快速入口、3D 入口、工作流来源、联系邮箱和声明边界；根目录包含非商业演示许可。 |
| Plant Gherkin 断言有效性 | DISCLOSED LIMITATION | 现有自由落体 Gherkin 断言冻结全程高度上下界，但单独不能排除“高度始终为零”的退化实现；解析落点仍是独立区分性证据，不把该 Gherkin 场景宣传为对 L-001 的完整回归证明。 |

## 本次独立验证结果

- 系统回归：7/7 工况通过，最终标志 `RELEASE_REGRESSION_PASS`。
- 3D 同步：位置 `2.66e-15 m`，姿态 `6.66e-15 rad`。
- 3D 关闭隔离：位置和姿态的时间/数据最大误差全部为 0。
- 清洁启动：标准入口和 3D 入口各自在全新 MATLAB 进程中通过。
- 代码分析：本轮改动的 5 个 MATLAB 文件没有 warning/error；仅有一条无执行影响的历史 suppression 信息。
- 模型保护：验证前后两个 `.slx` 的 SHA-256 完全一致，未保存或改写模型。

## 资产分类

- 提交：`models/`、`scripts/`、`tests/`、`docs/`、JSON/CSV 指标、结果图、报告、README、Project 元数据、`.satk/`、`.gitignore` 和 `LICENSE`。
- 本地生成但不提交：`results/metrics/*_signals.mat`、运行 stdout/stderr、`work/`、`slprj/`、`.slxc`、Harness 元数据及临时文件。
- 声明边界：当前结论只覆盖仿真与工程演示，不构成真实飞行安全、适航或工业认证。

## 最终判定

当前工程达到 **GitHub 公开演示发布就绪**。它能够作为作者自制 Simulink MBD 工作流的公开产出样例，但不是工业飞行认证模型；上表已保留 Plant 自由落体 Gherkin 的已知断言范围，不用“全绿”掩盖测试有效性边界。
