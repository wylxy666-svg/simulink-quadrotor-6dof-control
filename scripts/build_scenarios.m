function scenarios = build_scenarios()
%BUILD_SCENARIOS 构造预先定义的可重复工况。

dt = 0.001;
basePosT = [0; 0.5; 5; 7.999; 8; 30];
basePos = [0 0 0; 0 0 0; 0 0 2; 0 0 2; 2 -1 2.5; 2 -1 2.5];
baseYawT = [0; 15.999; 16; 30];
baseYaw = deg2rad([0;0;30;30]);
zeroWind = timeseries(zeros(2,3),[0;30]);

template = struct('id',"",'name_cn',"",'description',"", ...
    'stop_time',30,'pos_cmd',timeseries(),'yaw_cmd',timeseries(), ...
    'wind_force',timeseries(),'mass_scale',1,'inertia_scale',1, ...
    'thrust_scale',1,'target_pos',[0 0 0],'target_yaw',0, ...
    'requirement_profile',"nominal_tracking_and_safety", ...
    'tracking_required',true,'gust_window',[NaN NaN]);
scenarios = repmat(template,7,1);

scenarios(1) = template;
scenarios(1).id = "takeoff_hover";
scenarios(1).name_cn = "起飞与 2 m 悬停";
scenarios(1).description = "0.5–5 s 线性爬升至 [0,0,2] m";
scenarios(1).pos_cmd = timeseries([0 0 0;0 0 0;0 0 2;0 0 2],[0;0.5;5;30]);
scenarios(1).yaw_cmd = timeseries([0;0],[0;30]);
scenarios(1).wind_force = zeroWind;
scenarios(1).target_pos = [0 0 2];

scenarios(2) = template;
scenarios(2).id = "position_step";
scenarios(2).name_cn = "三维位置转移";
scenarios(2).description = "8 s 从 [0,0,2] m 阶跃至 [2,-1,2.5] m";
scenarios(2).pos_cmd = timeseries(basePos,basePosT);
scenarios(2).yaw_cmd = timeseries([0;0],[0;30]);
scenarios(2).wind_force = zeroWind;
scenarios(2).target_pos = [2 -1 2.5];

scenarios(3) = template;
scenarios(3).id = "yaw_step";
scenarios(3).name_cn = "保持位置时偏航阶跃";
scenarios(3).description = "悬停在 [0,0,2] m，16 s 偏航阶跃 30 deg";
scenarios(3).pos_cmd = timeseries([0 0 0;0 0 0;0 0 2;0 0 2],[0;0.5;5;30]);
scenarios(3).yaw_cmd = timeseries(baseYaw,baseYawT);
scenarios(3).wind_force = zeroWind;
scenarios(3).target_pos = [0 0 2];
scenarios(3).target_yaw = deg2rad(30);

scenarios(4) = template;
scenarios(4).id = "wind_gust";
scenarios(4).name_cn = "横向阵风恢复";
scenarios(4).description = "10–12 s 在 ENU +x 方向施加 3 N 阵风等效力";
scenarios(4).pos_cmd = scenarios(3).pos_cmd;
scenarios(4).yaw_cmd = timeseries([0;0],[0;30]);
windT = [0;10-dt;10;12;12+dt;30];
wind = [0 0 0;0 0 0;3 0 0;3 0 0;0 0 0;0 0 0];
scenarios(4).wind_force = timeseries(wind,windT);
scenarios(4).target_pos = [0 0 2];
scenarios(4).gust_window = [10 12];

scenarios(5) = template;
scenarios(5).id = "mass_plus20";
scenarios(5).name_cn = "质量增加 20%";
scenarios(5).description = "Plant 质量为标称 1.2 倍，控制器保持标称参数";
scenarios(5).pos_cmd = timeseries(basePos,basePosT);
scenarios(5).yaw_cmd = timeseries(baseYaw,baseYawT);
scenarios(5).wind_force = zeroWind;
scenarios(5).mass_scale = 1.2;
scenarios(5).target_pos = [2 -1 2.5];
scenarios(5).target_yaw = deg2rad(30);
scenarios(5).requirement_profile = "robustness_safety_only";
scenarios(5).tracking_required = false;

scenarios(6) = template;
scenarios(6).id = "inertia_plus20";
scenarios(6).name_cn = "惯量增加 20%";
scenarios(6).description = "Plant 三轴惯量为标称 1.2 倍，控制器保持标称参数";
scenarios(6).pos_cmd = timeseries(basePos,basePosT);
scenarios(6).yaw_cmd = timeseries(baseYaw,baseYawT);
scenarios(6).wind_force = zeroWind;
scenarios(6).inertia_scale = 1.2;
scenarios(6).target_pos = [2 -1 2.5];
scenarios(6).target_yaw = deg2rad(30);
scenarios(6).requirement_profile = "robustness_safety_only";
scenarios(6).tracking_required = false;

scenarios(7) = template;
scenarios(7).id = "thrust_derated";
scenarios(7).name_cn = "最大推力降额";
scenarios(7).description = "每个旋翼最大推力降至标称 55%，验证饱和时有界性";
scenarios(7).pos_cmd = timeseries(basePos,basePosT);
scenarios(7).yaw_cmd = timeseries(baseYaw,baseYawT);
scenarios(7).wind_force = zeroWind;
scenarios(7).thrust_scale = 0.55;
scenarios(7).target_pos = [2 -1 2.5];
scenarios(7).target_yaw = deg2rad(30);
scenarios(7).requirement_profile = "derated_actuator_safety_only";
scenarios(7).tracking_required = false;
end
