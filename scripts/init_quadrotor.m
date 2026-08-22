%% X 型四旋翼标称参数与预冻结控制配置
% 本脚本只初始化参数，不创建或连接 Simulink 模块。

quad = struct;
quad.m = 1.50;                         % kg
quad.g = 9.80665;                      % m/s^2
quad.J = diag([0.029, 0.029, 0.055]);  % kg*m^2
quad.arm = 0.225;                      % m, 质心到电机
quad.arm_x = quad.arm/sqrt(2);         % X 构型投影臂长
quad.kT = 8.54858e-6;                  % N/(rad/s)^2
quad.kQ = 1.60e-7;                     % N*m/(rad/s)^2
quad.motor_tau = 0.030;                % s
quad.omega_min = 0;                    % rad/s
quad.omega_max = 950;                  % rad/s
quad.omega_hover = sqrt(quad.m*quad.g/(4*quad.kT));
quad.max_rotor_thrust = quad.kT*quad.omega_max^2;

% 电机顺序：1 前右、2 后右、3 后左、4 前左；1/3 与 2/4 反向旋转。
a = quad.arm_x;
c = quad.kQ/quad.kT;
quad.mix_forward = [ ...
     1,  1,  1,  1; ...               % 总推力，N
    -a, -a,  a,  a; ...               % 滚转力矩，N*m
     a, -a, -a,  a; ...               % 俯仰力矩，N*m
     c, -c,  c, -c];                   % 偏航反扭矩，N*m
quad.mix_inverse = inv(quad.mix_forward);
quad.rotor_to_body_wrench = [ ...
    zeros(2,4); ...
    -ones(1,4); ...
    quad.mix_forward(2:4,:)];           % [Fx;Fy;Fz;L;M;N]

% ENU <-> NED。该矩阵正交且对称：NED=[North;East;Down]。
quad.C_enu_to_ned = [0 1 0; 1 0 0; 0 0 -1];
quad.C_ned_to_enu = quad.C_enu_to_ned.';

sample = struct;
sample.plant = 0.001;
sample.rate = 0.002;
sample.attitude = 0.005;
sample.altitude = 0.010;
sample.position = 0.020;

ctrl = struct;
ctrl.Kp_pos_xy = 1.20;
ctrl.Kd_pos_xy = 1.80;
ctrl.Kp_alt = 4.50;
ctrl.Kd_alt = 3.20;
ctrl.Ki_alt = 0.80;
ctrl.Kp_att = [5.5; 5.5; 3.5];
ctrl.Kp_rate = [0.26; 0.26; 0.34];
ctrl.max_tilt = deg2rad(25);
ctrl.max_rate = deg2rad([220;220;150]);
ctrl.max_moment = [1.2;1.2;0.35];
ctrl.min_total_thrust = 0;
ctrl.max_total_thrust = 4*quad.max_rotor_thrust;
ctrl.alt_integrator_limit = 3.0;

accept = struct;
accept.final_position_error_m = 0.20;
accept.final_yaw_error_deg = 2.0;
accept.hover_roll_pitch_deg = 2.0;
accept.max_abs_attitude_deg = 80.0;

scenario_id = 1;
scenario_mass_scale = 1.0;
scenario_inertia_scale = 1.0;
scenario_thrust_scale = 1.0;
scenario_wind_scale = 1.0;

% 模型可独立打开时的默认综合标称命令。阶跃用 1 ms 过渡点显式定义。
tPos = [0; 0.5; 5; 7.999; 8.000; 30];
scenario_pos_cmd = timeseries([0 0 0; 0 0 0; 0 0 2; 0 0 2; 2 -1 2.5; 2 -1 2.5],tPos);
tYaw = [0; 15.999; 16.000; 30];
scenario_yaw_cmd = timeseries(deg2rad([0;0;30;30]),tYaw);
scenario_wind_force = timeseries(zeros(2,3),[0;30]);

clear a c tPos tYaw
