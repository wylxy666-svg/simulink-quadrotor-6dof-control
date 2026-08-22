%% 在新的 MATLAB -batch 进程中执行完整系统回归
projectRoot = fileparts(fileparts(mfilename('fullpath')));
projectObject = openProject(fullfile(projectRoot,'Quadrotor6DOF.prj')); %#ok<NASGU>
addpath(fullfile(projectRoot,'scripts'),fullfile(projectRoot,'models'), ...
    fullfile(projectRoot,'tests'));
run_system_regression();
