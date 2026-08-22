function run_system_regression()
%RUN_SYSTEM_REGRESSION 重跑系统级七工况并以断言给出明确 PASS/FAIL。
projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(projectRoot,'scripts'));
metrics = run_all_scenarios();
assert(all([metrics.boundedness_pass]), ...
    'BOUNDedness_FAIL：至少一个工况出现 NaN/Inf。');
assert(all([metrics.constraint_compliance_pass]), ...
    'CONSTRAINT_FAIL：至少一个工况电机命令或实际转速越界。');
assert(all([metrics.simulation_operational_safety_pass]), ...
    'SIM_OPERATIONAL_SAFETY_FAIL：至少一个工况数值非有限或姿态达到 80 deg。');
assert(all([metrics.required_gate_pass]), ...
    'REQUIRED_GATE_FAIL：至少一个工况未通过其预先冻结的必需门。');

nominal = [metrics.tracking_required];
assert(all([metrics(nominal).tracking_observed_pass]), ...
    'NOMINAL_TRACKING_FAIL：标称工况未满足位置、偏航或尾段姿态门。');

ids = string({metrics.id});
learnedRobustness = ismember(ids,["mass_plus20","inertia_plus20"]);
assert(all([metrics(learnedRobustness).tracking_observed_pass]), ...
    'ROBUSTNESS_REGRESSION_FAIL：质量/惯量 +20%% 不再满足既有标称跟踪参考。');

gust = metrics(ids == "wind_gust");
assert(gust.max_gust_position_deviation_m > 0.1 && gust.tracking_observed_pass, ...
    'GUST_EFFECTIVENESS_FAIL：阵风未造成可观察偏移或系统未恢复。');
derated = metrics(ids == "thrust_derated");
assert(derated.motor_saturation_fraction > 0 && derated.required_gate_pass, ...
    'DERATED_EFFECTIVENESS_FAIL：降额工况未触发饱和或未保持安全有界。');
disp('SYSTEM_REGRESSION_PASS');
end
