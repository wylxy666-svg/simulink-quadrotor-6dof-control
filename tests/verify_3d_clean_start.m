%% 从清洁 MATLAB 会话和非工程目录验证官方 3D 一键入口
projectRoot = fileparts(fileparts(mfilename('fullpath')));
cd(tempdir);
projectObject = openProject(fullfile(projectRoot,'Quadrotor6DOF.prj')); %#ok<NASGU>
addpath(fullfile(projectRoot,'scripts'),fullfile(projectRoot,'models'), ...
    fullfile(projectRoot,'tests'));
metrics = verify_3d_integration();
assert(metrics.pass,'CLEAN3D:Integration','清洁会话 3D 集成回归未通过。');
assert(strcmp(metrics.model_sha256, ...
    file_sha256(fullfile(projectRoot,'models','Quadrotor6DOF_3D.slx'))), ...
    'CLEAN3D:Identity','清洁会话证据未绑定当前 3D 模型。');
disp('CLEAN_3D_START_PASS');
