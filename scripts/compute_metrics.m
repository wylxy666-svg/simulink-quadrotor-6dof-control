function metrics = compute_metrics(out,scenario,quad,accept,provenance)
%COMPUTE_METRICS 计算单个 SimulationOutput 的统一验收指标。

posTs = datasetElement(out.yout,'pos_enu_m').Values;
eulTs = datasetElement(out.yout,'euler_rad').Values;
omegaCmdTs = datasetElement(out.yout,'omega_cmd_radps').Values;
omegaTs = datasetElement(out.yout,'omega_radps').Values;
satTs = datasetElement(out.yout,'motor_sat').Values;

pos = squeeze(posTs.Data);
eul = squeeze(eulTs.Data);
omegaCmd = squeeze(omegaCmdTs.Data);
omega = squeeze(omegaTs.Data);
motorSat = squeeze(satTs.Data);
if isvector(pos), pos = reshape(pos,1,[]); end
if isvector(eul), eul = reshape(eul,1,[]); end

tail = eul(eulTs.Time >= scenario.stop_time-3,1:2);
targetYaw = scenario.target_yaw;
yawError = atan2(sin(eul(end,3)-targetYaw),cos(eul(end,3)-targetYaw));
allData = [pos(:);eul(:);omegaCmd(:);omega(:)];
effectiveOmegaMax = quad.omega_max*sqrt(scenario.thrust_scale);

metrics = struct;
metrics.id = char(scenario.id);
metrics.name_cn = char(scenario.name_cn);
metrics.run_id = provenance.run_id;
metrics.raw_result_file = char("results/metrics/" + scenario.id + "_signals.mat");
metrics.requirement_profile = char(scenario.requirement_profile);
metrics.final_position_m = pos(end,:);
metrics.target_position_m = scenario.target_pos;
metrics.final_position_error_m = norm(pos(end,:)-scenario.target_pos);
metrics.final_yaw_deg = rad2deg(eul(end,3));
metrics.target_yaw_deg = rad2deg(targetYaw);
metrics.final_yaw_error_deg = abs(rad2deg(yawError));
metrics.tail_max_roll_pitch_deg = max(abs(rad2deg(tail)),[],'all');
metrics.max_abs_attitude_deg = max(abs(rad2deg(eul)),[],'all');
metrics.omega_cmd_min_radps = min(omegaCmd(:));
metrics.omega_cmd_max_radps = max(omegaCmd(:));
metrics.omega_min_radps = min(omega(:));
metrics.omega_max_radps = max(omega(:));
metrics.motor_saturation_fraction = mean(double(motorSat(:)));
metrics.all_finite = all(isfinite(allData));
metrics.no_flip = metrics.max_abs_attitude_deg < accept.max_abs_attitude_deg;
metrics.motor_command_in_bounds = metrics.omega_cmd_min_radps >= -1e-9 && ...
    metrics.omega_cmd_max_radps <= effectiveOmegaMax+1e-6;
metrics.motor_speed_in_bounds = metrics.omega_min_radps >= -1e-9 && ...
    metrics.omega_max_radps <= effectiveOmegaMax+1e-6;
metrics.position_gate = metrics.final_position_error_m <= accept.final_position_error_m;
metrics.yaw_gate = metrics.final_yaw_error_deg <= accept.final_yaw_error_deg;
metrics.hover_attitude_gate = metrics.tail_max_roll_pitch_deg <= accept.hover_roll_pitch_deg;
metrics.tracking_observed_pass = metrics.position_gate && metrics.yaw_gate && ...
    metrics.hover_attitude_gate;
metrics.tracking_required = scenario.tracking_required;
metrics.boundedness_pass = metrics.all_finite;
metrics.constraint_compliance_pass = metrics.motor_command_in_bounds && ...
    metrics.motor_speed_in_bounds;
metrics.simulation_operational_safety_pass = metrics.all_finite && metrics.no_flip;
metrics.required_gate_pass = metrics.boundedness_pass && ...
    metrics.constraint_compliance_pass && metrics.simulation_operational_safety_pass && ...
    (~metrics.tracking_required || metrics.tracking_observed_pass);
metrics.boundedness_verdict = verdict(metrics.boundedness_pass);
metrics.tracking_observed_verdict = verdict(metrics.tracking_observed_pass);
if metrics.tracking_required
    metrics.tracking_requirement_verdict = metrics.tracking_observed_verdict;
else
    metrics.tracking_requirement_verdict = 'NOT APPLICABLE';
end
metrics.constraint_compliance_verdict = verdict(metrics.constraint_compliance_pass);
metrics.simulation_operational_safety_verdict = ...
    verdict(metrics.simulation_operational_safety_pass);
metrics.required_gate_verdict = verdict(metrics.required_gate_pass);

if all(isfinite(scenario.gust_window))
    idx = posTs.Time >= scenario.gust_window(1);
    displacement = vecnorm(pos(idx,:)-scenario.target_pos,2,2);
    metrics.max_gust_position_deviation_m = max(displacement);
else
    metrics.max_gust_position_deviation_m = NaN;
end
end

function element = datasetElement(dataset,blockName)
% 通过根输出块身份取信号，避免端口顺序变化后静默计算错误指标。
element = [];
for index = 1:dataset.numElements
    candidate = dataset.get(index);
    blockPath = candidate.BlockPath.getBlock(1);
    if endsWith(blockPath,"/" + blockName)
        element = candidate;
        break;
    end
end
assert(~isempty(element),'METRICS:MissingSignal', ...
    '输出 Dataset 中缺少 %s。',blockName);
end

function text = verdict(value)
if value
    text = 'PASS';
else
    text = 'FAIL';
end
end
