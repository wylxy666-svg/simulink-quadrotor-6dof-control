function metrics = run_all_scenarios()
%RUN_ALL_SCENARIOS 批量仿真、保存指标、信号、中文图和报告。

projectRoot = fileparts(fileparts(mfilename('fullpath')));
initFile = fullfile(projectRoot,'scripts','init_quadrotor.m');
evalin('base',"run('" + replace(initFile,"'","''") + "')");
quadParams = evalin('base','quad');
acceptParams = evalin('base','accept');
scenarios = build_scenarios();
provenance = build_provenance(projectRoot);
n = numel(scenarios);
in(1,n) = Simulink.SimulationInput('Quadrotor6DOF');
for k = 1:n
    in(k) = Simulink.SimulationInput('Quadrotor6DOF');
    in(k) = in(k).setModelParameter('StopTime',num2str(scenarios(k).stop_time), ...
        'OutputSaveName','yout','SaveFormat','Dataset');
    in(k) = in(k).setVariable('scenario_pos_cmd',scenarios(k).pos_cmd);
    in(k) = in(k).setVariable('scenario_yaw_cmd',scenarios(k).yaw_cmd);
    in(k) = in(k).setVariable('scenario_wind_force',scenarios(k).wind_force);
    in(k) = in(k).setVariable('scenario_mass_scale',scenarios(k).mass_scale);
    in(k) = in(k).setVariable('scenario_inertia_scale',scenarios(k).inertia_scale);
    in(k) = in(k).setVariable('scenario_thrust_scale',scenarios(k).thrust_scale);
end

out = sim(in,'UseFastRestart','on');
metrics = compute_metrics(out(1),scenarios(1),quadParams,acceptParams,provenance);
metrics(1,n) = metrics(1);
for k = 1:n
    metrics(k) = compute_metrics(out(k),scenarios(k),quadParams,acceptParams,provenance);
    yout = out(k).yout; %#ok<NASGU>
    scenarioRecord = scenarios(k); %#ok<NASGU>
    metricsRecord = metrics(k); %#ok<NASGU>
    save(fullfile(projectRoot,'results','metrics',scenarios(k).id + "_signals.mat"), ...
        'yout','scenarioRecord','metricsRecord','provenance','-v7.3');
    plot_scenario_results(out(k),scenarios(k),projectRoot,quadParams);
end

evidence = struct('provenance',provenance,'acceptance',acceptParams, ...
    'scenarios',metrics);
json = jsonencode(evidence,'PrettyPrint',true);
writelines(string(json),fullfile(projectRoot,'results','metrics','scenario_metrics.json'),'Encoding','UTF-8');

ids = string({metrics.id}).';
names = string({metrics.name_cn}).';
runIds = string({metrics.run_id}).';
profiles = string({metrics.requirement_profile}).';
posErr = [metrics.final_position_error_m].';
yawErr = [metrics.final_yaw_error_deg].';
tailRP = [metrics.tail_max_roll_pitch_deg].';
maxAtt = [metrics.max_abs_attitude_deg].';
satFraction = [metrics.motor_saturation_fraction].';
boundedness = string({metrics.boundedness_verdict}).';
trackingObserved = string({metrics.tracking_observed_verdict}).';
trackingRequired = [metrics.tracking_required].';
constraints = string({metrics.constraint_compliance_verdict}).';
safety = string({metrics.simulation_operational_safety_verdict}).';
requiredVerdict = string({metrics.required_gate_verdict}).';
summary = table(runIds,ids,names,profiles,posErr,yawErr,tailRP,maxAtt,satFraction, ...
    boundedness,trackingObserved,trackingRequired,constraints,safety,requiredVerdict, ...
    'VariableNames',{'run_id','id','name_cn','requirement_profile', ...
    'final_position_error_m','final_yaw_error_deg', ...
    'tail_max_roll_pitch_deg','max_abs_attitude_deg','motor_saturation_fraction', ...
    'boundedness_verdict','tracking_observed_verdict','tracking_required', ...
    'constraint_compliance_verdict','simulation_operational_safety_verdict', ...
    'required_gate_verdict'});
writetable(summary,fullfile(projectRoot,'results','metrics','scenario_metrics.csv'));
generate_report(metrics,scenarios,projectRoot,provenance);

disp(summary);
end
