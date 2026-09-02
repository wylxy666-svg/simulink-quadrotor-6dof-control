function metrics = verify_3d_disabled_isolation()
%VERIFY_3D_DISABLED_ISOLATION 证明关闭 3D 不改变权威闭环输出。

projectRoot = fileparts(fileparts(mfilename('fullpath')));
metricFolder = fullfile(projectRoot,'results','metrics');
integrationMetricFile = fullfile(metricFolder,'3d_visualization_metrics.json');
integrationSignalFile = fullfile(metricFolder,'3d_visualization_signals.mat');
assert(isfile(integrationMetricFile) && isfile(integrationSignalFile), ...
    'VERIFY3DISO:MissingEvidence', ...
    '请先运行 tests/verify_3d_integration.m 生成绑定当前模型的 3D 证据。');

integration = jsondecode(fileread(integrationMetricFile));
assert(strcmp(integration.model_sha256, ...
    file_sha256(fullfile(projectRoot,'models','Quadrotor6DOF_3D.slx'))), ...
    'VERIFY3DISO:StaleModel','3D 集成证据不属于当前 3D 模型。');
assert(strcmp(integration.scenario_sha256, ...
    file_sha256(fullfile(projectRoot,'scripts','build_3d_demo_scenario.m'))), ...
    'VERIFY3DISO:StaleScenario','3D 集成证据不属于当前演示场景。');

saved = load(integrationSignalFile,'signals');
[out,runSummary] = run_3d_demo(false,false,false);
position = datasetElement(out.yout,'pos_enu_m').Values;
euler = datasetElement(out.yout,'euler_rad').Values;

metrics = struct;
metrics.schema_version = '1.0';
metrics.executed_at_utc = char(string(datetime('now','TimeZone','UTC', ...
    'Format',"yyyy-MM-dd'T'HH:mm:ss.SSSXXX")));
metrics.wall_clock_time_s = runSummary.wall_clock_time_s;
metrics.position_time_max_error_s = ...
    max(abs(position.Time-saved.signals.source_time_s));
metrics.position_data_max_error_m = ...
    max(abs(position.Data-saved.signals.source_position_enu_m),[],'all');
metrics.euler_time_max_error_s = ...
    max(abs(euler.Time-saved.signals.source_time_s));
metrics.euler_data_max_error_rad = ...
    max(abs(euler.Data-saved.signals.source_euler_rpy_rad),[],'all');
metrics.authoritative_model_sha256 = ...
    file_sha256(fullfile(projectRoot,'models','Quadrotor6DOF.slx'));
metrics.three_d_model_sha256 = integration.model_sha256;
metrics.scenario_sha256 = integration.scenario_sha256;

assert(metrics.position_time_max_error_s == 0, ...
    'VERIFY3DISO:PositionTime','关闭 3D 后位置时间轴发生变化。');
assert(metrics.position_data_max_error_m == 0, ...
    'VERIFY3DISO:PositionData','关闭 3D 后位置输出发生变化。');
assert(metrics.euler_time_max_error_s == 0, ...
    'VERIFY3DISO:EulerTime','关闭 3D 后姿态时间轴发生变化。');
assert(metrics.euler_data_max_error_rad == 0, ...
    'VERIFY3DISO:EulerData','关闭 3D 后姿态输出发生变化。');
metrics.pass = true;

outputFile = fullfile(metricFolder,'3d_disabled_isolation_metrics.json');
fid = fopen(outputFile,'w');
assert(fid >= 0,'VERIFY3DISO:WriteMetrics','无法写入隔离指标。');
cleanup = onCleanup(@() fclose(fid)); %#ok<NASGU>
fprintf(fid,'%s',jsonencode(metrics,PrettyPrint=true));

fprintf('VERIFY_3D_DISABLED_ISOLATION_PASS: position/euler exact match\n');
end

function element = datasetElement(dataset,blockName)
% 使用块身份而非 Dataset 下标，保证新增输出不会让隔离检查静默错位。
element = [];
for index = 1:dataset.numElements
    candidate = dataset.get(index);
    blockPath = candidate.BlockPath.getBlock(1);
    if endsWith(blockPath,"/" + blockName)
        element = candidate;
        break;
    end
end
assert(~isempty(element),'VERIFY3DISO:MissingSignal', ...
    '输出 Dataset 中缺少 %s。',blockName);
end
