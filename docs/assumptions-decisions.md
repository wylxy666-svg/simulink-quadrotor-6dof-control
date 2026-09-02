# 假设、决策、失败与学习记录

## 记录规则

每条记录包含状态：`Provisional`、`Confirmed`、`Rejected` 或 `Open`。仿真失败时先记录竞争假设与区分性仿真，再修改模型；确认的认识必须进入模型参数、注释或回归测试。

## 初始假设

| ID | 状态 | 假设/决策 | 依据与验证方式 | 固化位置 |
|---|---|---|---|---|
| A-001 | Provisional | 质心与机体原点重合，惯量积为零 | 对称 X 机架的概念设计假设；通过独立滚/俯/偏力矩阶跃检查耦合 | `init_quadrotor.m`、Plant 参数 |
| A-002 | Provisional | `T=kT*omega^2`、`Q=kQ*omega^2` 足以回答低速悬停和位置控制问题 | 当前问题不要求高速前飞气动；推力降额和参数偏差覆盖一部分不确定性 | Actuator 模型、风险清单 |
| A-003 | Confirmed | 项目无可复用自定义库，只用标准 MathWorks 块 | 用户于 2026-08-22 明确确认“无复用库” | `.satk/reuse-libraries.json` |
| A-004 | Provisional | 完全状态反馈可用于先验证控制/Plant 交互 | 估计器不是当前首要不确定性；若现有门通过仍把传感器/估计器列为后续风险 | 模型边界、最终风险 |

## 预先设计决策

| ID | 状态 | 决策 | 理由 | 需要的证据 |
|---|---|---|---|---|
| D-001 | Confirmed | 外部接口用 ENU，Plant 内部使用 NED/机体系并显式变换 | 用户位置指令直观为 z 向上；Aerospace 6-DOF 常用 NED | S1 自由落体和平衡悬停符号检查 |
| D-002 | Confirmed | 固定步长 1 ms，控制环 2/5/10/20 ms，均含一拍延迟 | 显式体现实时执行并保持时标分离 | S3–S6 稳定性与延迟证据 |
| D-003 | Confirmed | 推力降额工况只冻结安全/有界门，不要求标称精度 | 饱和试验的目标是验证故障下不数值发散；该口径在结果前确定 | S8 指标与回归 |
| D-004 | Confirmed | 不创建自定义 Library；顶层保持架构化、实现放普通子系统 | 用户约束与可读性要求 | 最终结构审计 |
| D-005 | Confirmed | 3D 层使用独立集成模型和原模型引用，不改写权威闭环 | 权威模型哈希保持基线；禁用隔离的位置/Euler 时间轴和样本差均为 0 | S10 模型哈希、结构与禁用回归 |
| D-006 | Confirmed | Unreal 世界轴固定为 `[East,North,Up]`，姿态映射为 `[pi/2-yaw,-pitch,roll]` | 5 个静态场景、24 assessments PASS；动态同步误差接近机器精度 | S10 静态轴向/姿态断言和动态画面 |
| D-007 | Confirmed | 3D pose 与场景统一用 0.05 s（20 Hz） | 最终指标显示 901 个可视化样本/45 s，控制源仍为 45001 个样本/45 s | S10 编译采样、同步误差与运行时间 |
| D-008 | Confirmed | 完整 3D 演示观察窗由 40 s 延长到 45 s | 最终落点误差 0.0353 m；没有显示层地面钳位 | S10 45 s 重跑与末端高度证据 |

## 失败与学习日志

### L-001：6-DOF 重力假设被否定

- 现象：零外力 0.5 s 位置不变；施加 `Fz=-mg` 后 5 s 上升 122.58 m。
- 竞争假设：坐标变换错误；推力符号错误；Aerospace 6-DOF 不自动加入重力。
- 区分性证据：上升距离等于 `0.5*g*5^2`，且零外力无自由落体，确认第三个假设。
- 修正：显式建立 NED 重力向量并用 `DCM_be` 转入机体系后合力。
- 固化：Plant 模型；自由落体与 `T=mg` 平衡回归。

### L-002：向量 State-Space 参数原子性问题

- 现象：MCP 逐项设置 4x4 A/B/C/D 时受默认标量维度的中间校验阻断。
- 结论：不是动力学问题，而是参数设置事务的维度约束。
- 修正：改为 `Demux -> 4x Transfer Fcn -> Mux`，每个电机的一阶动态更可审计。
- 固化：执行器模型和 63.21% 时常回归。

### L-003：未隔离试验导致的伪轴耦合

- 现象：临时固定 5 deg 横滚时俯仰一度达到约 18 deg。
- 竞争假设：X 混控耦合；惯量耦合；水平位置外环为抵消横移而主动补偿。
- 区分性仿真：临时关闭位置 P/D 后，最终姿态 `[4.999,0,0] deg`。
- 结论：第三个假设确认；混控和刚体轴向无异常。
- 固化：组件隔离回归，不以完整外环曲线替代局部方向测试。

### L-004：ENU/NED 水平姿态映射错误

- 现象：首次完整闭环最终水平位置约 `[-613,-618] m`，高度和偏航仍收敛，状态有限且无电机饱和。
- 竞争假设：水平增益不稳定；执行器方向错误；East/North 到 roll/pitch 的映射轴向与符号错误。
- 区分性证据：S2/S3 已证明执行器和姿态内环方向；推导并分别运行 East、North 1 m 阶跃后均精确收敛。
- 修正：`roll=(a_E*cos(psi)-a_N*sin(psi))/g`；`pitch=-(a_N*cos(psi)+a_E*sin(psi))/g`。
- 固化：控制器 Fcn 块、East/North 单轴回归和本记录。

### L-005：新增高度积分支路的增益乘法维度失败

- 现象：S9 为消除质量 +20% 的高度稳态偏差加入三轴向量积分支路后，首次区分性仿真在编译阶段失败；`Altitude_I_Gain` 输出被推断为 `3x3`。
- 竞争假设：积分器状态维度错误；限幅上下界维度错误；Gain 块使用逐元素乘法而不是 `K*u` 矩阵乘法。
- 区分性证据：错误发生在 Gain 输出到积分器输入之间，且输入为三元素位置误差、增益为 `3x3` 对角矩阵；先核对已通过仿真的 `Position_P` 与新增 Gain 的 `Multiplication` 参数。
- 结论：核对 `Position_P` 后确认第三个假设；新增 Gain 的 `Multiplication` 为 `Element-wise(K.*u)`，而已验证位置增益为 `Matrix(K*u)`。
- 修正与证据：通过 MCP 明确配置为 `Matrix(K*u)` 后结构检查 healthy，质量 +20% 区分性仿真编译通过，最终位置误差由 0.4359 m 降至 0.00308 m。
- 状态：`Confirmed`。固化于 `Altitude_I_Gain` 参数、受限离散积分结构、本记录和系统鲁棒性回归；完整七工况无退化仍是交付前门。

### L-006：七工况完成但报告生成与会话卫生门失败

- 现象：修改后的七个仿真均完成，但 `generate_report.m` 用固定长度切片追加可变行数，赋值维度不一致；回归断言因此没有执行。MATLAB 同时报告另一个 PMSM 工程在路径中存在重名模型。
- 结论：动力学结果不能替代完整交付流水线成功；受污染会话的警告也阻止把该次运行作为 clean-start 证据。
- 修正：报告改用向量串接，不再手工维护追加行数；随后先执行 `tests/verify_clean_start.m` 恢复默认路径并重新打开本工程，再重跑系统回归。
- 状态：`Confirmed/Closed`。隔离进程已输出 `CLEAN_START_PASS`、`NOMINAL_SCENARIO_PASS` 和 `SYSTEM_REGRESSION_PASS`；当前七工况、JSON/CSV、图和报告均绑定 Run ID `quad6dof_20260822T050123583Z` 与模型 SHA-256 `9a3fc83d...32c63e`。

### L-007：clean-start 脚本错误假设 `currentProject` 无工程时返回空值

- 现象：隔离 MATLAB 进程在没有打开工程时调用 `currentProject`，R2025b 直接报错而非返回空对象。
- 结论：clean-start 验证不需要关闭任何对象；在隔离新进程中，无条件关闭/重置还会给手工运行带来不必要风险。
- 修正：脚本只从 `tempdir` 用绝对 `.prj` 路径打开工程，不关闭模型、不重置调用者路径；权威执行由独立 `matlab -batch` 进程保证起点干净。
- 状态：`Confirmed`，固化于 `tests/verify_clean_start.m` 和 README 的运行说明。

### L-008：标称函数入口对初始化脚本作用域的隐式假设

- 现象：隔离进程能够打开工程并完成仿真，但 `run_nominal_scenario` 计算指标时把未定义变量 `quad` 解析成 MATLAB 同名数值积分函数。
- 结论：函数入口不能假设 `run(init_script)` 后参数一定存在于其局部 workspace，也不能依赖用户预先运行初始化。
- 修正：与七工况入口保持一致，在 base workspace 显式执行初始化并立即读回 `quad`、`accept` 参数结构；SimulationInput 仍显式覆盖场景变量。
- 状态：`Confirmed`，固化于 `scripts/run_nominal_scenario.m` 和 clean-start 回归。

### L-009：Windows `Start-Process -ArgumentList` 的长 `-batch` 代码未可靠执行

- 现象：把含多条语句和空格的 MATLAB 代码直接作为 `-batch` 参数时，进程正常退出但日志只有启动信息，没有进入系统回归。
- 结论：跨 PowerShell/MATLAB 的长命令行引用不是可靠证据入口。
- 修正：把隔离运行逻辑固化为 `tests/run_isolated_system_regression.m`，命令行只调用一个绝对路径 `run(...)`。
- 状态：`Confirmed`；隔离脚本必须产生 `SYSTEM_REGRESSION_PASS` 才算权威回归完成。

### L-010：MCP 修改后的内存模型尚未保存到磁盘

- 现象：交互式 MATLAB 中质量 +20% 得到 0.00308 m，但隔离进程按相同脚本得到旧值 0.4359 m；其 JSON 将跟踪观察判为 `FAIL`，鲁棒性回归随即失败。
- 区分性证据：两次运行的工作区和模型来源不同；隔离进程只能读取磁盘 `.slx`，说明新增高度积分当时只存在于已打开的内存模型。
- 修正：确认 `get_param('Quadrotor6DOF','FileName')` 指向本工程权威模型后显式 `save_system`，并确认 Dirty=`off`；后续只承认隔离进程按磁盘模型哈希产生的结果。
- 状态：`Confirmed`，固化为模型身份/哈希来源要求和隔离回归门。

### L-011：Plant Gherkin 测试文件创建维度错误

- 现象：清除 PMSM 模型和五条 PMSM 路径后，Plant draft 测试仍在创建 Simulink Test 文件时以 `2x2` 对 `2x1` 赋值失败；仅运行平衡单场景也相同。
- 竞争假设：新增时间条件断言有问题；现有自动生成 `.mldatx`/harness 关联冲突；Plant 接口维度不受 harness 生成器支持。
- 区分性证据：在主模型 Dirty=`off` 时清除可再生的 `.mldatx` 与 harness 元数据后，draft 仍失败；这与 draft 把向量端口当标量 double 的已知限制一致。改用完整模型编译后，模型成功运行。新增的 `when t > 499ms` 条件无论采用区间或两个不等式都在 assessment 计算阶段报错，而信号范围为 `[-1.23,0] m`；移除该工具不稳定条件后，原四个可执行断言全部通过。
- 结论与固化：Plant 不因工具表达式错误判 FAIL。`plant.feature` 冻结为全过程自由落体包络与 `T=mg` 平衡的 4 个断言；解析末值 `-1.225831 m` 作为 S1 区分性仿真证据保留，不虚构为当前 Gherkin 断言。完整编译 2 场景/4 assessment PASS，draft 对该向量接口记为 `NOT APPLICABLE`。
- 状态：`Confirmed/Closed`。

### L-012：并行工程造成路径与缓存污染

- 现象：同一 MATLAB 会话曾同时加载四旋翼与 PMSM 模型，本工程路径中出现 5 条 PMSM 工程路径，`work/` 也包含 PMSM harness/varcache。
- 区分性检查：PMSM 模型 Dirty=`off`，四旋翼模型唯一解析到本工程 `models/Quadrotor6DOF.slx`；关闭 PMSM 并只删除包含 `pmsm_foc_project` 的路径后，四旋翼模型解析仍唯一且完整回归证据的模型哈希不变。
- 修正：删除本工程 `work/` 下 6 个精确识别的 PMSM 可再生缓存目标；未修改另一个工程的模型或源码。后续权威回归使用隔离 MATLAB 进程，测试期间不切换当前目录。
- 状态：`Confirmed/Closed`，固化于 clean-start/isolated regression 和交付审计。

### L-013：向量元素 Gherkin 评估在当前工具版本报错

- 现象：`Pose_Adapter_3D` 五个静态场景均生成了与公式一致的数值轨迹，但同一向量端口的元素级 assessments 全部报“评估计算错误”。中文场景名还会折叠为相同下划线缓存文件名。
- 区分性证据：同一会话、同一 `model_test` 后端运行标量 `plant.feature` 可通过；将 3D 场景名改为唯一 ASCII 标识后缓存互相覆盖消失，但向量元素 assessment 错误仍存在。
- 结论：错误位于当前测试工具的向量元素评估路径，不是坐标适配数值错误。
- 固化：通过 Simulink MCP 在适配子系统增加六个只读标量审计输出，顶层全部接 Terminator，不进入车辆驱动或权威闭环；Gherkin 改绑定标量端口。完整编译结果为 5 场景、24 assessments 全部 PASS。
- 状态：`Confirmed/Closed`；向量元素工具限制仍作为环境说明保留。

### L-014：3D 入口隐式依赖模型已在交互会话中加载

- 现象：交互式 MATLAB 中 `run_3d_demo` 可运行，但从 `tempdir` 启动的全新 `-batch` 会话在查找 Scene Configuration 块时报“系统未加载或未指定值”。
- 区分性证据：工程与初始化均已成功，错误精确发生在 `find_system`；交互会话此前已经打开 `Quadrotor6DOF_3D`，清洁会话没有。
- 修正：入口在查找和覆盖场景块参数前显式 `load_system(modelName)`。
- 状态：`Confirmed/Closed`；最终隔离日志包含 `CLEAN_3D_START_PASS`，stderr 为空。

### L-015：默认 UAV 场景未暴露车辆跟随视角

- 现象：尝试把 Scene Configuration 的 `vehTag` 设置为 `Quadrotor3D` 时，官方掩码拒绝该值；当前有效列表只有 `Custom` 和 `Scene Origin`。
- 区分性证据：查询官方块全部参数确认 UAV Actor 名为 `Quadrotor3D`，但 Scene view 的 `vehTagList` 仍不包含该 Actor；相对附着参数已恢复为零。
- 决策：不绕过官方掩码，也不伪造脚本相机。采用较近的固定自由相机 `[-4,-4,3] m`，覆盖完整短程轨迹，并用实时 Viewer 截图核查可辨认性。
- 状态：`Confirmed/Closed for current backend`；更复杂跟随相机列为可选后续增强，不是当前同步验收缺口。

### L-016：原项目健康检查暴露缺失的可再生 Plant harness 元数据

- 现象：同步核心文件并注册项目后，8 项项目检查只有 `ProjectFilesExist` 失败，唯一问题文件为已登记但磁盘不存在的 `models/Quadrotor6DOF_harnessInfo.xml`。
- 区分性证据：3D `model_check` 同时返回 healthy；标准参数未初始化时 Plant 与 Pose 两个 harness 均在创建阶段中止，说明共同前置状态而非两个模型结构同时损坏。运行 `init_quadrotor.m` 与 `init_3d_visualization.m` 后，Plant 2/2 场景、4/4 assessments 及 Pose 5/5 场景、24/24 assessments 全部通过，并重新生成 harness 元数据；随后项目 8/8 检查通过。
- 结论与固化：持久 `model_test` 的清洁调用必须先显式初始化参数；不删除有效项目登记，也不把缓存当权威资产。
- 状态：`Confirmed/Closed`。

### L-017：清洁启动外壳引号错误不属于模型失败

- 现象：同步后的第一次外部 `-batch` 调用在进入 MATLAB 脚本前失败，stderr 显示命令被拼成 `run(''path'')`。
- 区分性证据：修正为单层 `run('path')` 后，同一原工程、同一脚本和同一门限完成 45 s 3D 仿真，输出 `CLEAN_3D_START_PASS`，stderr 为 0 bytes。
- 结论与固化：启动外壳语法错误与模型/3D 后端分开归因；只以实际进入脚本后的清洁运行作为验收证据。
- 状态：`Confirmed/Closed`。

## 未关闭风险

- Euler 角模型的大姿态奇异性；本轮以 80 deg 安全门避免把奇异区误认为有效飞行。
- 未加入传感器噪声、IMU 偏置、状态估计器、地效和真实接地碰撞。
- 旋翼推力系数与反扭矩系数需由具体电机/桨台架辨识后替换。
- 仿真通过不能替代 HIL、推进系统台架与系留飞行验证。
