%% 从非工程目录验证 README 的无隐藏状态快速入口
% 权威验证在新 MATLAB -batch 进程中执行；本脚本不关闭用户模型或重置当前会话路径。

projectRoot = fileparts(fileparts(mfilename('fullpath')));
cd(tempdir);
projectObject = openProject(fullfile(projectRoot,'Quadrotor6DOF.prj')); %#ok<NASGU>
addpath(fullfile(projectRoot,'scripts'),fullfile(projectRoot,'models'), ...
    fullfile(projectRoot,'tests'));
run(fullfile(projectRoot,'scripts','init_quadrotor.m'));
assert(exist('quad','var') == 1 && exist('ctrl','var') == 1 && exist('accept','var') == 1, ...
    'CLEAN_START_INIT_FAIL：初始化后缺少 quad、ctrl 或 accept。');
[metrics,~] = run_nominal_scenario();
assert(metrics.required_gate_pass, ...
    'CLEAN_START_NOMINAL_FAIL：快速入口的标称工况未通过。');
assert(isfile(fullfile(projectRoot,'models','Quadrotor6DOF.slx')), ...
    'CLEAN_START_MODEL_FAIL：权威模型不存在。');
disp('CLEAN_START_PASS');
