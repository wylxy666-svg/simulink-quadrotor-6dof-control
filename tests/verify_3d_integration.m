function metrics = verify_3d_integration()
%VERIFY_3D_INTEGRATION 验证官方 3D 后端、状态同步与完整动态场景。

projectRoot = fileparts(fileparts(mfilename('fullpath')));
projectFile = fullfile(projectRoot,'Quadrotor6DOF.prj');

try
    projectObject = currentProject;
    assert(strcmpi(projectObject.RootFolder,projectRoot), ...
        'VERIFY3D:ProjectConflict', ...
        '请先关闭其他 MATLAB Project，再执行 3D 集成回归。');
catch exception
    if strcmp(exception.identifier,'MATLAB:project:api:NoProjectCurrentlyLoaded')
        projectObject = openProject(projectFile); %#ok<NASGU>
    else
        rethrow(exception);
    end
end

[out,runSummary] = run_3d_demo(true,false,false);
dataset = out.yout;
sourcePosition = datasetElement(dataset,'source_pos_enu_m').Values;
sourceEuler = datasetElement(dataset,'source_euler_rpy_rad').Values;
translation3D = datasetElement(dataset,'translation_iso_m').Values;
rotation3D = datasetElement(dataset,'rotation_ypr_rad').Values;

positionAt3DTime = interp1(sourcePosition.Time,sourcePosition.Data, ...
    translation3D.Time,'linear');
eulerAt3DTime = interp1(sourceEuler.Time,sourceEuler.Data, ...
    rotation3D.Time,'linear');
expectedRotation = [pi/2-eulerAt3DTime(:,3), ...
    -eulerAt3DTime(:,2),eulerAt3DTime(:,1)];

metrics = struct;
metrics.schema_version = '1.0';
metrics.executed_at_utc = char(string(datetime('now','TimeZone','UTC', ...
    'Format',"yyyy-MM-dd'T'HH:mm:ss.SSSXXX")));
metrics.backend = 'UAV Toolbox Simulation 3D UAV Vehicle / Unreal Engine';
metrics.scene = 'US city block';
metrics.control_sample_time_s = 0.001;
metrics.visualization_sample_time_s = median(diff(translation3D.Time));
metrics.wall_clock_time_s = runSummary.wall_clock_time_s;
metrics.source_sample_count = numel(sourcePosition.Time);
metrics.visualization_sample_count = numel(translation3D.Time);
metrics.position_adapter_max_error_m = ...
    max(abs(translation3D.Data-positionAt3DTime),[],'all');
metrics.attitude_adapter_max_error_rad = ...
    max(abs(rotation3D.Data-expectedRotation),[],'all');
metrics.all_finite = all(isfinite([sourcePosition.Data;sourceEuler.Data]),'all');
metrics.max_abs_roll_pitch_deg = ...
    max(abs(rad2deg(sourceEuler.Data(:,1:2))),[],'all');
metrics.initial_position_norm_m = norm(sourcePosition.Data(1,:));
metrics.maximum_altitude_m = max(sourcePosition.Data(:,3));
metrics.minimum_altitude_m = min(sourcePosition.Data(:,3));
metrics.position_at_16s_m = sampleAt(sourcePosition,16);
metrics.position_error_at_16s_m = ...
    norm(metrics.position_at_16s_m-[2 -1 2.5]);
metrics.yaw_at_22s_deg = rad2deg(sampleAt(sourceEuler,22,3));
metrics.yaw_error_at_22s_deg = abs(metrics.yaw_at_22s_deg-60);
metrics.position_at_30s_m = sampleAt(sourcePosition,30);
metrics.return_error_at_30s_m = ...
    norm(metrics.position_at_30s_m-[0 0 2]);
metrics.final_position_m = sourcePosition.Data(end,:);
metrics.final_landing_error_m = norm(metrics.final_position_m);
metrics.final_yaw_deg = rad2deg(sourceEuler.Data(end,3));
metrics.model_file = 'models/Quadrotor6DOF_3D.slx';
metrics.model_sha256 = file_sha256(fullfile(projectRoot,metrics.model_file));
metrics.authoritative_model_sha256 = ...
    file_sha256(fullfile(projectRoot,'models','Quadrotor6DOF.slx'));
metrics.init_sha256 = ...
    file_sha256(fullfile(projectRoot,'scripts','init_quadrotor.m'));
metrics.visualization_init_sha256 = ...
    file_sha256(fullfile(projectRoot,'scripts','init_3d_visualization.m'));
metrics.scenario_sha256 = ...
    file_sha256(fullfile(projectRoot,'scripts','build_3d_demo_scenario.m'));
metrics.runner_sha256 = ...
    file_sha256(fullfile(projectRoot,'scripts','run_3d_demo.m'));
metrics.verification_sha256 = file_sha256(which(mfilename));
metrics.matlab_release = version('-release');
metrics.matlab_version = version;
metrics.platform = computer;

assert(metrics.all_finite,'VERIFY3D:Finite', ...
    '源位置或姿态包含 NaN/Inf。');
assert(abs(metrics.visualization_sample_time_s-0.05) <= 1e-12, ...
    'VERIFY3D:SampleTime','3D 刷新周期不是冻结的 0.05 s。');
assert(metrics.position_adapter_max_error_m <= 1e-12, ...
    'VERIFY3D:PositionSync','3D 位置与源状态不一致。');
assert(metrics.attitude_adapter_max_error_rad <= 1e-12, ...
    'VERIFY3D:AttitudeSync','3D 姿态与冻结坐标公式不一致。');
assert(metrics.initial_position_norm_m <= 1e-12, ...
    'VERIFY3D:GroundStart','动态场景没有从原点地面状态开始。');
assert(metrics.maximum_altitude_m >= 2.3, ...
    'VERIFY3D:Takeoff','动态场景没有完成明显垂直起飞。');
assert(metrics.position_error_at_16s_m <= 0.15, ...
    'VERIFY3D:Translation','16 s 时未完成水平位置转移。');
assert(metrics.yaw_error_at_22s_deg <= 2, ...
    'VERIFY3D:Yaw','22 s 时 60 deg 正偏航没有收敛。');
assert(metrics.return_error_at_30s_m <= 0.20, ...
    'VERIFY3D:Return','30 s 时未返回原悬停点附近。');
assert(metrics.final_landing_error_m <= 0.10, ...
    'VERIFY3D:Landing','45 s 时没有降落到原点 0.10 m 范围内。');
assert(metrics.max_abs_roll_pitch_deg <= 5, ...
    'VERIFY3D:AttitudeBound','完整场景的横滚/俯仰超过 5 deg。');

metrics.pass = true;
metricsFile = fullfile(projectRoot,'results','metrics', ...
    '3d_visualization_metrics.json');
signalsFile = fullfile(projectRoot,'results','metrics', ...
    '3d_visualization_signals.mat');
fid = fopen(metricsFile,'w');
assert(fid >= 0,'VERIFY3D:WriteMetrics','无法写入 3D 指标文件。');
cleanup = onCleanup(@() fclose(fid)); %#ok<NASGU>
fprintf(fid,'%s',jsonencode(metrics,PrettyPrint=true));

signals = struct;
signals.source_time_s = sourcePosition.Time;
signals.source_position_enu_m = sourcePosition.Data;
signals.source_euler_rpy_rad = sourceEuler.Data;
signals.visualization_time_s = translation3D.Time;
signals.translation_iso_m = translation3D.Data;
signals.rotation_ypr_rad = rotation3D.Data;
save(signalsFile,'signals','-v7.3');

fprintf(['VERIFY_3D_INTEGRATION_PASS: pos sync %.3g m, attitude sync ' ...
    '%.3g rad, final landing %.3f m\n'], ...
    metrics.position_adapter_max_error_m, ...
    metrics.attitude_adapter_max_error_rad, ...
    metrics.final_landing_error_m);
end

function element = datasetElement(dataset,blockName)
element = [];
for index = 1:dataset.numElements
    candidate = dataset.get(index);
    blockPath = candidate.BlockPath.getBlock(1);
    if endsWith(blockPath,"/" + blockName)
        element = candidate;
        break;
    end
end
assert(~isempty(element),'VERIFY3D:MissingSignal', ...
    '输出 Dataset 中缺少 %s。',blockName);
end

function value = sampleAt(signal,timeSeconds,column)
if nargin < 3
    value = interp1(signal.Time,signal.Data,timeSeconds,'linear');
else
    value = interp1(signal.Time,signal.Data(:,column),timeSeconds,'linear');
end
end
