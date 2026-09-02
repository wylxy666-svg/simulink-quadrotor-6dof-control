function [out,summary] = run_3d_demo(enable3D,realtimePacing,showWindow)
%RUN_3D_DEMO 从工程相对位置启动当前状态驱动的 3D 飞行动画。
%   run_3d_demo()                    实时、显示 Unreal 窗口
%   run_3d_demo(false,false,false)   禁用 3D，只运行权威控制模型
%   run_3d_demo(true,false,false)    无窗口快速验证 3D 集成模型

arguments
    enable3D (1,1) logical = true
    realtimePacing (1,1) logical = true
    showWindow (1,1) logical = true
end

projectRoot = fileparts(fileparts(mfilename('fullpath')));
projectFile = fullfile(projectRoot,'Quadrotor6DOF.prj');

try
    projectObject = currentProject;
    assert(strcmpi(projectObject.RootFolder,projectRoot), ...
        'RUN_3D_PROJECT_CONFLICT：请先关闭其他 MATLAB Project，再运行本入口。');
catch exception
    if strcmp(exception.identifier,'MATLAB:project:api:NoProjectCurrentlyLoaded')
        projectObject = openProject(projectFile); %#ok<NASGU>
    else
        rethrow(exception);
    end
end

initFile = fullfile(projectRoot,'scripts','init_quadrotor.m');
vizInitFile = fullfile(projectRoot,'scripts','init_3d_visualization.m');
evalin('base',"run('" + replace(initFile,"'","''") + "')");
evalin('base',"run('" + replace(vizInitFile,"'","''") + "')");
scenario = build_3d_demo_scenario();

if enable3D
    modelName = 'Quadrotor6DOF_3D';
else
    modelName = 'Quadrotor6DOF';
end

in = Simulink.SimulationInput(modelName);
in = in.setModelParameter('StopTime',num2str(scenario.stop_time), ...
    'OutputSaveName','yout','SaveFormat','Dataset', ...
    'EnablePacing',onOff(realtimePacing),'PacingRate','1');
in = in.setVariable('scenario_pos_cmd',scenario.pos_cmd);
in = in.setVariable('scenario_yaw_cmd',scenario.yaw_cmd);
in = in.setVariable('scenario_wind_force',scenario.wind_force);
in = in.setVariable('scenario_mass_scale',scenario.mass_scale);
in = in.setVariable('scenario_inertia_scale',scenario.inertia_scale);
in = in.setVariable('scenario_thrust_scale',scenario.thrust_scale);

if enable3D
    load_system(modelName);
    sceneBlock = find_system(modelName,'SearchDepth',1, ...
        'MaskType','Simulation 3D Scene Configuration');
    assert(numel(sceneBlock) == 1,'RUN_3D_SCENE_BLOCK_FAIL：3D 场景块数量不是 1。');
    in = in.setBlockParameter(sceneBlock{1},'EnableWindow',onOff(showWindow));
end

wallClock = tic;
out = sim(in);
elapsedSeconds = toc(wallClock);

summary = struct;
summary.model = string(modelName);
summary.enable_3d = enable3D;
summary.realtime_pacing = realtimePacing;
summary.show_window = showWindow;
summary.simulation_time_s = scenario.stop_time;
summary.wall_clock_time_s = elapsedSeconds;
summary.completed = true;

if enable3D
    fprintf('3D_DEMO_EXECUTION_COMPLETE: simulation %.1f s, wall clock %.2f s\n', ...
        scenario.stop_time,elapsedSeconds);
else
    fprintf('3D_DISABLED_BASELINE_COMPLETE: simulation %.1f s, wall clock %.2f s\n', ...
        scenario.stop_time,elapsedSeconds);
end
end

function value = onOff(flag)
if flag
    value = 'on';
else
    value = 'off';
end
end
