function plot_scenario_results(out,scenario,projectRoot,quad)
%PLOT_SCENARIO_RESULTS 生成带中文标题、图例、单位与工况说明的结果图。

posTs = out.yout.getElement(1).Values;
eulTs = out.yout.getElement(3).Values;
omegaCmdTs = out.yout.getElement(5).Values;
omegaTs = out.yout.getElement(6).Values;
satTs = out.yout.getElement(7).Values;
posCmdTs = out.yout.getElement(8).Values;
yawCmdTs = out.yout.getElement(9).Values;
windTs = out.yout.getElement(10).Values;

pos = squeeze(posTs.Data); posCmd = squeeze(posCmdTs.Data);
eul = squeeze(eulTs.Data); yawCmd = squeeze(yawCmdTs.Data);
omegaCmd = squeeze(omegaCmdTs.Data); omega = squeeze(omegaTs.Data);
motorSat = squeeze(satTs.Data); wind = squeeze(windTs.Data);

fig = figure('Visible','off','Color','w','Position',[100 100 1280 820]);
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

nexttile;
plot(posTs.Time,pos,'LineWidth',1.2); hold on;
plot(posCmdTs.Time,posCmd,'--','LineWidth',1.0); grid on;
xlabel('时间 (s)'); ylabel('位置 (m)'); title('位置响应与指令');
legend('x','y','z','x 指令','y 指令','z 指令','Location','best');

nexttile;
plot(eulTs.Time,rad2deg(eul),'LineWidth',1.2); hold on;
plot(yawCmdTs.Time,rad2deg(yawCmd),'k--','LineWidth',1.0); grid on;
xlabel('时间 (s)'); ylabel('姿态角 (deg)'); title('横滚、俯仰与偏航');
legend('横滚','俯仰','偏航','偏航指令','Location','best');

nexttile;
plot(omegaTs.Time,omega,'LineWidth',1.0); hold on;
plot(omegaCmdTs.Time,omegaCmd,'--','LineWidth',0.9);
yline(quad.omega_max*sqrt(scenario.thrust_scale),'r:','可用上限'); grid on;
xlabel('时间 (s)'); ylabel('电机角速度 (rad/s)'); title('四电机实际/命令转速');

nexttile;
yyaxis left; plot(windTs.Time,wind,'LineWidth',1.1); ylabel('阵风等效力 (N)');
yyaxis right; plot(satTs.Time,double(motorSat),'LineWidth',0.9); ylabel('饱和标志');
grid on; xlabel('时间 (s)'); title('阵风与执行器饱和');
legend('F_x','F_y','F_z','M1','M2','M3','M4','Location','best');

sgtitle(sprintf('工况：%s｜%s',scenario.name_cn,scenario.description),'Interpreter','none');
file = fullfile(projectRoot,'results','figures',scenario.id + ".png");
exportgraphics(fig,file,'Resolution',160);
close(fig);
end
