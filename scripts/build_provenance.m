function provenance = build_provenance(projectRoot,runner)
%BUILD_PROVENANCE 构造一次批量证据运行的身份与环境信息。

if nargin < 2
    runner = 'scripts/run_all_scenarios.m';
end

executedAt = datetime('now','TimeZone','UTC', ...
    'Format',"yyyy-MM-dd'T'HH:mm:ss.SSSXXX");
runStamp = string(datetime('now','TimeZone','UTC', ...
    'Format',"yyyyMMdd'T'HHmmssSSS'Z'"));
installed = ver;
wanted = ["MATLAB","Simulink","Aerospace Blockset"];
keep = ismember(string({installed.Name}),wanted);

provenance = struct;
provenance.schema_version = '1.1';
provenance.run_id = char("quad6dof_" + runStamp);
provenance.executed_at_utc = char(string(executedAt));
provenance.runner = runner;
% 发布证据不得写入开发者用户名或机器绝对路径。模型和脚本身份由
% 仓库相对路径与 SHA-256 共同确定；projectRoot 仅用于本次文件访问。
provenance.project_root = '.';
provenance.project_root_policy = 'repository-relative';
provenance.model_file = 'models/Quadrotor6DOF.slx';
provenance.model_sha256 = file_sha256(fullfile(projectRoot,provenance.model_file));
provenance.initialization_file = 'scripts/init_quadrotor.m';
provenance.initialization_sha256 = file_sha256(fullfile(projectRoot,provenance.initialization_file));
provenance.scenario_definition_file = 'scripts/build_scenarios.m';
provenance.scenario_definition_sha256 = ...
    file_sha256(fullfile(projectRoot,provenance.scenario_definition_file));
provenance.metric_algorithm_file = 'scripts/compute_metrics.m';
provenance.metric_algorithm_sha256 = ...
    file_sha256(fullfile(projectRoot,provenance.metric_algorithm_file));
provenance.matlab_release = version('-release');
provenance.matlab_version = version;
provenance.platform = computer;
provenance.required_products = installed(keep);
provenance.raw_result_pattern = 'results/metrics/<scenario>_signals.mat';
provenance.metric_definitions = metricDefinitions();
end

function definitions = metricDefinitions()
names = {'final_position_error_m','final_yaw_error_deg', ...
    'tail_max_roll_pitch_deg','max_abs_attitude_deg', ...
    'motor_saturation_fraction','all_finite'};
observables = {'pos_enu_m','euler_rad','euler_rad','euler_rad', ...
    'motor_sat','pos_enu_m,euler_rad,omega_cmd_radps,omega_radps'};
calculations = { ...
    'norm(final position - target position)', ...
    'absolute wrapped final yaw error', ...
    'maximum absolute roll/pitch during final 3 s', ...
    'maximum absolute Euler attitude over the run', ...
    'mean of the four motor saturation flags over all samples', ...
    'all inspected samples satisfy isfinite'};
units = {'m','deg','deg','deg','fraction','boolean'};
definitions = struct('name',names,'observable',observables, ...
    'calculation',calculations,'unit',units);
end
