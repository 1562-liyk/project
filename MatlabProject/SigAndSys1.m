clear; clc; close all;

fc = 10;
fm = 1;
Ac = 1;
Am = 0.5;
fs_cont = 1000;
fs_disc = 20;
T_total = 5;

t_cont = 0:1/fs_cont:T_total;
m_t = Am * cos(2*pi*fm*t_cont);
c_t = Ac * cos(2*pi*fc*t_cont);
s_t = (Ac + m_t) .* cos(2*pi*fc*t_cont);
env_cont = Ac + m_t;

t_disc = 0:1/fs_disc:T_total;
m_disc = Am * cos(2*pi*fm*t_disc);
s_disc = (Ac + m_disc) .* cos(2*pi*fc*t_disc);
env_disc = Ac + m_disc;

figure('Position',[100,100,800,400]);
plot(t_cont, s_t, 'b-', 'LineWidth', 1.2); hold on;
plot(t_cont, env_cont, 'r--', 'LineWidth', 1.5);
plot(t_cont, -env_cont, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('时间 t (s)');
ylabel('幅值');
title('连续调幅(AM)余弦信号及其包络');
legend('已调信号','包络','Location','best');
axis tight;

figure('Position',[100,100,800,400]);
stem(t_disc, s_disc, 'filled', 'b', 'LineWidth', 1); hold on;
plot(t_disc, env_disc, 'r--', 'LineWidth', 1.5);
plot(t_disc, -env_disc, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('时间 t (s)');
ylabel('幅值');
title('离散调幅(AM)余弦信号及其包络');
legend('离散已调信号','包络','Location','best');
axis tight;

f1 = 1;   f2 = 2;   f3 = 5;
A1 = 1;   A2 = 0.8; A3 = 0.5;
t = 0:0.001:2;

s1 = A1*sin(2*pi*f1*t);
s2 = A2*sin(2*pi*f2*t);
s3 = A3*sin(2*pi*f3*t);

c1 = A1*cos(2*pi*f1*t);
c2 = A2*cos(2*pi*f2*t);
c3 = A3*cos(2*pi*f3*t);

p1 = A1 * rectpuls(t - 0.5, 0.5);
p2 = A2 * rectpuls(t - 1.0, 0.4);
p3 = A3 * rectpuls(t - 1.5, 0.3);

figure('Position',[50,50,1000,800]);

subplot(3,3,1);
plot(t, s1, 'b-', 'LineWidth', 1.2);
grid on; title('正弦信号 f=1Hz, A=1');
xlabel('t (s)'); ylabel('幅值'); axis tight;

subplot(3,3,2);
plot(t, s2, 'g-', 'LineWidth', 1.2);
grid on; title('正弦信号 f=2Hz, A=0.8');
xlabel('t (s)'); ylabel('幅值'); axis tight;

subplot(3,3,3);
plot(t, s3, 'r-', 'LineWidth', 1.2);
grid on; title('正弦信号 f=5Hz, A=0.5');
xlabel('t (s)'); ylabel('幅值'); axis tight;

subplot(3,3,4);
plot(t, c1, 'b-', 'LineWidth', 1.2);
grid on; title('余弦信号 f=1Hz, A=1');
xlabel('t (s)'); ylabel('幅值'); axis tight;

subplot(3,3,5);
plot(t, c2, 'g-', 'LineWidth', 1.2);
grid on; title('余弦信号 f=2Hz, A=0.8');
xlabel('t (s)'); ylabel('幅值'); axis tight;

subplot(3,3,6);
plot(t, c3, 'r-', 'LineWidth', 1.2);
grid on; title('余弦信号 f=5Hz, A=0.5');
xlabel('t (s)'); ylabel('幅值'); axis tight;

subplot(3,3,7);
plot(t, p1, 'b-', 'LineWidth', 1.2);
grid on; title('矩形脉冲 rectpuls 1');
xlabel('t (s)'); ylabel('幅值'); axis tight;

subplot(3,3,8);
plot(t, p2, 'g-', 'LineWidth', 1.2);
grid on; title('矩形脉冲 rectpuls 2');
xlabel('t (s)'); ylabel('幅值'); axis tight;

subplot(3,3,9);
plot(t, p3, 'r-', 'LineWidth', 1.2);
grid on; title('矩形脉冲 rectpuls 3');
xlabel('t (s)'); ylabel('幅值'); axis tight;

sgtitle('subplot多组正弦、余弦、矩形脉冲信号对比');