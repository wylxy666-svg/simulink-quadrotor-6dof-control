# --- front-matter:toml ---
model = "Quadrotor6DOF.slx"
component = "Quadrotor6DOF/Nonlinear_6DOF_Plant"
[inputs]
Fx = "rotor_wrench_body(1)"
Fy = "rotor_wrench_body(2)"
Fz = "rotor_wrench_body(3)"
L = "rotor_wrench_body(4)"
M = "rotor_wrench_body(5)"
N = "rotor_wrench_body(6)"
WindE = "wind_force_enu_N(1)"
WindN = "wind_force_enu_N(2)"
WindU = "wind_force_enu_N(3)"
[outputs]
PosZ = "z_enu_m"
# --- end front-matter ---

Feature: 非线性 6-DOF Plant 重力与平衡回归
  重力必须显式存在，机体系向上推力为负 Fz。

Scenario: 零推力自由落体
  0.5 s 内 z-up 位置应保持在解析自由落体终值下界以上，并且全过程不向上运动。
  Given inputs
    * Fx = const(0)
    * Fy = const(0)
    * Fz = const(0)
    * L = const(0)
    * M = const(0)
    * N = const(0)
    * WindE = const(0)
    * WindN = const(0)
    * WindU = const(0)
  When simulate for 500ms in Normal mode
  Then outputs
    * FreeFallLowerBound: PosZ >= -1.24
    * FreeFallNoUpwardMotion: PosZ <= 0.001

Scenario: 标称推力平衡重力
  `Fz=-m*g` 时 5 s 内 z-up 位置应保持在原点附近。
  Given inputs
    * Fx = const(0)
    * Fy = const(0)
    * Fz = const(-14.709975)
    * L = const(0)
    * M = const(0)
    * N = const(0)
    * WindE = const(0)
    * WindN = const(0)
    * WindU = const(0)
  When simulate for 5s in Normal mode
  Then outputs
    * HoverLowerBound: PosZ > -0.001
    * HoverUpperBound: PosZ < 0.001
