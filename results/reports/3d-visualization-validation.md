# 3D 飞行动画最终验证报告

## 1. 结论

本轮 3D 可视化验收为 **PASS**。`Quadrotor6DOF_3D` 使用官方 UAV/Unreal 3D 后端，并由同一次当前 Simulink 仿真的位置和姿态实时驱动。静态方向、动态场景、时间同步、3D 禁用隔离、清洁启动、模型结构和原七工况回归均有独立证据。

开发和首轮验证在独立工作副本中完成。用户授权同步后，先完整备份原工程，再把已验收资产同步至原工程，并在原工程路径重新执行结构、持久测试、动态 3D、禁用隔离、清洁启动和七工况回归。没有发布或推送。

## 2. 后端和依赖

- 后端：UAV Toolbox `Simulation 3D UAV Vehicle` + `Simulation 3D Scene Configuration`，Unreal `US city block`。
- 已验证版本：MATLAB/Simulink R2025b Update 5，UAV Toolbox 25.2，Simulink 3D Animation 25.2，Aerospace Blockset 25.2。
- Windows 运行条件：DirectX Runtime；本机首次安装同时启用了 `.NET Framework 3.5`。
- 第三方包和自定义 Simulink Library：无。

## 3. 实现与坐标定义

独立模型 `models/Quadrotor6DOF_3D.slx` 通过 Model Reference 调用权威 `models/Quadrotor6DOF.slx`。3D 旁路为：

```text
Plant state -> Pose_Adapter_3D -> 20 Hz ZOH -> official UAV actor
```

- 平移：`[X,Y,Z]3D = [East,North,Up]`，m。
- 原姿态：NED/FRD Euler `[roll,pitch,yaw]`，rad。
- 3D 姿态：FLU、ZYX `[yaw,pitch,roll]`，rad。
- 唯一公式：`[pi/2-yaw_NED, -pitch_NED, roll_NED]`。
- Plant/控制基步长保持 1 ms；3D 抽取和场景刷新为 50 ms。
- 3D 信号没有返回权威闭环。

## 4. 静态和结构验证

- `model_check`：healthy；无 error 级未连接端口、悬空信号或 Stateflow lint。
- `tests/pose_adapter_3d.feature`：5/5 场景、24/24 assessments PASS。
- MATLAB Project：本轮 23 个相关资产已注册，依赖已更新；8/8 内置项目检查 PASS，ProblemFiles 均为 0。
- 覆盖：原点水平、ENU 正 X/正 Y/正 Z、`+90 deg` roll、pitch、yaw。
- 六个新增标量审计端口仅供测试，顶层接 Terminator，不进入 UAV 驱动或控制回路。

## 5. 动态、同步和可视化结果

最终综合演示时长 45 s，包含地面启动、起飞、悬停、平移至 `[2,-1,2.5] m`、60 deg 正偏航、返回和降落。

| 指标 | 结果 | 门限 | 判定 |
|---|---:|---:|---|
| 位置适配最大差 | `2.66e-15 m` | `<=1e-12 m` | PASS |
| 姿态适配最大差 | `6.66e-15 rad` | `<=1e-12 rad` | PASS |
| 可视化周期 | `0.05 s` | `0.05 s` | PASS |
| 16 s 位置误差 | `0.0544 m` | `<=0.15 m` | PASS |
| 22 s 偏航误差 | `2.99e-7 deg` | `<=2 deg` | PASS |
| 30 s 返回误差 | `0.0943 m` | `<=0.20 m` | PASS |
| 45 s 落点误差 | `0.0353 m` | `<=0.10 m` | PASS |
| 最大横滚/俯仰 | `1.8597 deg` | `<=5 deg` | PASS |
| NaN/Inf | 无 | 不允许 | PASS |

同步后的原工程清洁会话 3D wall-clock 为 `45.10 s`；同一原工程的缓存会话无窗口运行约 `31.46 s`。实时 Viewer 截图为 `results/figures/quadrotor_3d_realtime.png`，其 SHA-256 为 `3caa7792dde7406f69d76762a78e0057d6d80ac114f00080cf60fe851d9059e2`。截图只证明可观看性，不替代同步指标。

## 6. 3D 禁用与原回归保护

3D 禁用隔离结果：

- 位置时间轴最大差：0 s。
- 位置全部样本最大差：0 m。
- Euler 时间轴最大差：0 s。
- Euler 全部样本最大差：0 rad。

同步后从原工程路径执行的七工况隔离回归 Run ID 为 `quad6dof_20260829T042047193Z`，输出 `SYSTEM_REGRESSION_PASS`。与同步前备份 Run ID `quad6dof_20260822T094329663Z` 比较，七个工况的全部 CSV 数值和 PASS/FAIL 字段完全相同；只有运行身份和时间更新。

| 工况 | 当前最终位置误差 m | 当前必需门 | 与原工程结果 |
|---|---:|---|---|
| 起飞与 2 m 悬停 | 0.0014613 | PASS | 相同 |
| 三维位置转移 | 0.0026045 | PASS | 相同 |
| 保持位置时偏航阶跃 | 0.0017202 | PASS | 相同 |
| 横向阵风恢复 | 0.0022298 | PASS | 相同 |
| 质量增加 20% | 0.0030775 | PASS | 相同 |
| 惯量增加 20% | 0.0028329 | PASS | 相同 |
| 最大推力降额 | 0.1604909 | PASS | 相同 |

## 7. 模型与参数身份

| 资产 | SHA-256 |
|---|---|
| 开发前原工程 `Quadrotor6DOF.slx` | `9a3fc83dba3e1eb2c185d113f84e013f165fda7a1cb9d7b35b387b599032c63e` |
| 工作副本当前 `Quadrotor6DOF.slx` | `9a3fc83dba3e1eb2c185d113f84e013f165fda7a1cb9d7b35b387b599032c63e` |
| 新增 `Quadrotor6DOF_3D.slx` | `870de9e708c9d280f8cc36700b707b2aa8473e321d182fd41e404c549d0ca461` |
| `init_quadrotor.m` | `91a11865f6b68f0c1ba04f9ccba6bce324f27a5317aeb7aad9a5b01e0c0ebbfa` |
| `build_3d_demo_scenario.m` | `77926d6831a8e6b5ca28f3fc914338c2ed0f0996135baaebf5b2061180654ad8` |
| `run_3d_demo.m` | `6de9801599995b293f79d8a53f5e37e2898856621f52ec49c7baebfc23b4bf8e` |

指标 JSON 还绑定 `init_3d_visualization.m` 和验证脚本哈希。最终清洁启动日志包含 `CLEAN_3D_START_PASS`，stderr 为空。

## 8. 失败、学习和已知限制

- 首次启动失败源于缺少 DirectX Runtime；安装 `.NET Framework 3.5` 前置组件并重启后，官方后端可运行。
- 首次 clean-start 失败源于入口隐式依赖模型已加载；已在 `find_system` 前显式 `load_system`，最终隔离重跑 PASS。
- `model_test` 对向量元素 assessments 报评估错误；增加只读标量审计端口后，持久测试全部 PASS。
- 默认 UAV 场景未把 `Quadrotor3D` 暴露为 Scene view 跟随对象；官方掩码拒绝附着设置。本轮使用覆盖完整短程轨迹的固定近景相机，不绕过掩码。
- Plant 没有真实接地碰撞；轻微负高度是真实模型状态，3D 层不钳位。
- 未验证传感器图像、碰撞、地效、复杂气动、HIL 或实机安全。

当前证据已经回答“能否由真实状态实时驱动、方向是否正确、时间是否同步、关闭 3D 是否无影响”。继续增加 3D 物理保真度对本轮工程问题不是必要条件；跟随相机、轨迹 Actor、接地动力学或传感器应作为新的独立阶段，并重新冻结验收门。

## 9. 已同步回原工程的文件

用户授权后已同步并在原工程重新验证：

- `models/Quadrotor6DOF_3D.slx`
- `scripts/init_3d_visualization.m`
- `scripts/build_3d_demo_scenario.m`
- `scripts/run_3d_demo.m`
- `tests/pose_adapter_3d.feature`
- `tests/verify_3d_integration.m`
- `tests/verify_3d_disabled_isolation.m`
- `tests/verify_3d_clean_start.m`
- `docs/3d-visualization.md`
- 本轮更新的 `README.md`、`docs/mbd-guide.md`、`docs/assumptions-decisions.md`、`docs/user-guide.md`
- `results/metrics/3d_*`、`results/figures/quadrotor_3d_realtime.png`、本报告和 clean-start 日志
- MATLAB Project 注册元数据和 `models/`、`scripts/`、`tests/` 项目路径
- `results/reports/synchronization-validation.md`

`work/`、`slprj/`、`.slxc` 与测试 harness 生成物只作为可再生缓存，不列为同步交付资产。同步过程没有删除原工程文件，也未发布或推送；完整同步证据见 `results/reports/synchronization-validation.md`。
