# --- front-matter:toml ---
model = "Quadrotor6DOF_3D.slx"
component = "Quadrotor6DOF_3D/Pose_Adapter_3D"
[inputs]
PosE = "pos_enu_m(1)"
PosN = "pos_enu_m(2)"
PosU = "pos_enu_m(3)"
Roll = "euler_rpy_rad(1)"
Pitch = "euler_rpy_rad(2)"
Yaw = "euler_rpy_rad(3)"
[outputs]
X3D = "audit_x_enu_m"
Y3D = "audit_y_enu_m"
Z3D = "audit_z_enu_m"
Yaw3D = "audit_yaw_3d_rad"
Pitch3D = "audit_pitch_3d_rad"
Roll3D = "audit_roll_3d_rad"
# --- end front-matter ---

Feature: NED FRD 到 Unreal ENU FLU 的唯一姿态适配
  适配层必须保持 ENU 位置，并输出 ZYX 顺序的 yaw、pitch、roll。

Scenario: origin_level_pose
  原点水平姿态；原机头指向北，对应 3D 世界 +Y，故 3D yaw 为 +pi/2。
  Given inputs
    * PosE = const(0)
    * PosN = const(0)
    * PosU = const(0)
    * Roll = const(0)
    * Pitch = const(0)
    * Yaw = const(0)
  When simulate for 100ms in Normal mode
  Then outputs
    * OriginXLower: X3D >= -1e-12
    * OriginXUpper: X3D <= 1e-12
    * OriginYLower: Y3D >= -1e-12
    * OriginYUpper: Y3D <= 1e-12
    * OriginZLower: Z3D >= -1e-12
    * OriginZUpper: Z3D <= 1e-12
    * NorthHeadingLower: Yaw3D >= 1.57079632
    * NorthHeadingUpper: Yaw3D <= 1.57079634
    * LevelPitchLower: Pitch3D >= -1e-12
    * LevelPitchUpper: Pitch3D <= 1e-12
    * LevelRollLower: Roll3D >= -1e-12
    * LevelRollUpper: Roll3D <= 1e-12

Scenario: positive_enu_axes
  ENU 正三轴位移必须分别进入 3D 世界的 +X、+Y、+Z。
  Given inputs
    * PosE = const(1)
    * PosN = const(2)
    * PosU = const(3)
    * Roll = const(0)
    * Pitch = const(0)
    * Yaw = const(0)
  When simulate for 100ms in Normal mode
  Then outputs
    * EastToXLower: X3D >= 0.999999999999
    * EastToXUpper: X3D <= 1.000000000001
    * NorthToYLower: Y3D >= 1.999999999999
    * NorthToYUpper: Y3D <= 2.000000000001
    * UpToZLower: Z3D >= 2.999999999999
    * UpToZUpper: Z3D <= 3.000000000001

Scenario: positive_90deg_roll
  原模型 +90 deg 横滚必须在 3D FLU 车辆姿态中保持为 +90 deg roll。
  Given inputs
    * PosE = const(0)
    * PosN = const(0)
    * PosU = const(1)
    * Roll = const(1.5707963267948966)
    * Pitch = const(0)
    * Yaw = const(0)
  When simulate for 100ms in Normal mode
  Then outputs
    * RollPreservedLower: Roll3D >= 1.57079632
    * RollPreservedUpper: Roll3D <= 1.57079634

Scenario: positive_90deg_pitch
  原模型 +90 deg pitch 经 FRD 到 FLU 适配后必须为 -90 deg pitch。
  Given inputs
    * PosE = const(0)
    * PosN = const(0)
    * PosU = const(1)
    * Roll = const(0)
    * Pitch = const(1.5707963267948966)
    * Yaw = const(0)
  When simulate for 100ms in Normal mode
  Then outputs
    * PitchSignConvertedLower: Pitch3D >= -1.57079634
    * PitchSignConvertedUpper: Pitch3D <= -1.57079632

Scenario: positive_90deg_yaw
  原模型从北向东正偏航 90 deg 后，3D 车辆应沿世界 +X，故 3D yaw 为零。
  Given inputs
    * PosE = const(0)
    * PosN = const(0)
    * PosU = const(1)
    * Roll = const(0)
    * Pitch = const(0)
    * Yaw = const(1.5707963267948966)
  When simulate for 100ms in Normal mode
  Then outputs
    * NorthToEastHeadingLower: Yaw3D >= -1e-12
    * NorthToEastHeadingUpper: Yaw3D <= 1e-12
