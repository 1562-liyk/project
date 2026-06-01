%% 1. 连续信号定义
t_continuous = 0:0.001:2; % 连续时间轴（高分辨率）
x_continuous = (t_continuous >= 0) & (t_continuous <= 1); % x(t) = u(t)-u(t-1)
h_continuous = (t_continuous >= 0) & (t_continuous <= 0.5); % h(t) = u(t)-u(t-0.5)
y_continuous = conv(x_continuous, h_continuous) * 0.001; % 连续卷积（高采样近似）
t_y_continuous = 0:0.001:4;

%% 2. 采样间隔 Ts=0.01s
Ts1 = 0.01;
t1 = 0:Ts1:2;
x1 = (t1 >= 0) & (t1 <= 1);
h1 = (t1 >= 0) & (t1 <= 0.5);
y1 = conv(x1, h1) * Ts1; % 离散卷积+采样间隔修正
t_y1 = 0:Ts1:(length(y1)-1)*Ts1;

%% 3. 采样间隔 Ts=0.1s
Ts2 = 0.1;
t2 = 0:Ts2:2;
x2 = (t2 >= 0) & (t2 <= 1);
h2 = (t2 >= 0) & (t2 <= 0.5);
y2 = conv(x2, h2) * Ts2;
t_y2 = 0:Ts2:(length(y2)-1)*Ts2;

%% 4. 绘图对比
figure('Name','不同采样间隔卷积对比');
subplot(2,1,1);
plot(t_y_continuous, y_continuous, 'k-', 'LineWidth',1.5); hold on;
stem(t_y1, y1, 'r.', 'MarkerSize',10);
title('Ts=0.01s 离散卷积 vs 连续卷积');
xlabel('t (s)'); ylabel('y(t)');
legend('连续卷积','离散卷积近似'); grid on;

subplot(2,1,2);
plot(t_y_continuous, y_continuous, 'k-', 'LineWidth',1.5); hold on;
stem(t_y2, y2, 'b.', 'MarkerSize',10);
title('Ts=0.1s 离散卷积 vs 连续卷积');
xlabel('t (s)'); ylabel('y(t)');
legend('连续卷积','离散卷积近似'); grid on;