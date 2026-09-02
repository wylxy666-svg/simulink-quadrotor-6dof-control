%% 四旋翼 Unreal 3D 可视化参数
% 本脚本只初始化可视化参数，不创建或连接 Simulink 模块。

viz3d = struct;
viz3d.sample_time = 0.05;            % s, 20 Hz pose/renderer update
viz3d.pacing_rate = 1.0;             % 1x wall-clock pacing for watching
viz3d.scene = "US city block";
viz3d.actor_name = "Quadrotor3D";
viz3d.world_frame = "ENU / ISO8855";
viz3d.body_frame = "FLU";
viz3d.rotation_order = "ZYX yaw-pitch-roll";
viz3d.position_map = eye(3);
viz3d.euler_map_description = "[yaw3d pitch3d roll3d] = [pi/2-yawNED -pitchNED rollNED]";
