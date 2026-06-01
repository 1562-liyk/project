%% RC电路参数
RC = 0.1; % 时间常数
t = 0:0.001:1; % 时间轴
h = (1/RC) * exp(-t/RC) .* (t>=0); % 单位冲激响应 h(t)

%% 不同宽度的窄脉冲输入
tau0_list = [0.01, 0.05, 0.1]; % 脉冲宽度
A = 1 ./ tau0_list; % 【修复】逐元素取倒数，保证每个脉冲面积=1

figure('Name','RC电路窄脉冲响应');
hold on; grid on;
plot(t, h, 'k--', 'LineWidth',1.5, 'DisplayName','单位冲激响应 h(t)');

for i = 1:length(tau0_list)
    tau0 = tau0_list(i);
    x = A(i) * ((t >= 0) & (t <= tau0)); % 窄脉冲输入
    y = conv(x, h) * 0.001; % 卷积计算
    t_y = 0:0.001:(length(y)-1)*0.001;
    plot(t_y, y, 'LineWidth',1.2, 'DisplayName',sprintf('τ0=%.2fs',tau0));
end

title('RC一阶低通电路窄脉冲输入响应');
xlabel('t (s)'); ylabel('y(t)');
legend('Location','northeast');