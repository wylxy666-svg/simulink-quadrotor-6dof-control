function [metrics,out] = run_nominal_scenario()
%RUN_NOMINAL_SCENARIO 从工程文件定位自身并运行起飞悬停标称工况。

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(projectRoot,'scripts'),fullfile(projectRoot,'models'));
initFile = fullfile(projectRoot,'scripts','init_quadrotor.m');
evalin('base',"run('" + replace(initFile,"'","''") + "')");
quadParams = evalin('base','quad');
acceptParams = evalin('base','accept');
scenarios = build_scenarios();
scenario = scenarios(1);
provenance = build_provenance(projectRoot,'scripts/run_nominal_scenario.m');

in = Simulink.SimulationInput('Quadrotor6DOF');
in = in.setModelParameter('StopTime',num2str(scenario.stop_time), ...
    'OutputSaveName','yout','SaveFormat','Dataset');
in = in.setVariable('scenario_pos_cmd',scenario.pos_cmd);
in = in.setVariable('scenario_yaw_cmd',scenario.yaw_cmd);
in = in.setVariable('scenario_wind_force',scenario.wind_force);
in = in.setVariable('scenario_mass_scale',scenario.mass_scale);
in = in.setVariable('scenario_inertia_scale',scenario.inertia_scale);
in = in.setVariable('scenario_thrust_scale',scenario.thrust_scale);
out = sim(in);
metrics = compute_metrics(out,scenario,quadParams,acceptParams,provenance);

fprintf('NOMINAL_SCENARIO_%s: position=%.6g m, yaw=%.6g deg, tail roll/pitch=%.6g deg\n', ...
    metrics.required_gate_verdict,metrics.final_position_error_m, ...
    metrics.final_yaw_error_deg,metrics.tail_max_roll_pitch_deg);
end
