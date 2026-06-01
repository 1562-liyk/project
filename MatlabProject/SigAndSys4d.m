%% ==============================================
%% 实验4：FFT频谱分析（纯正正弦 + 连续谱叠加 + 窗函数分图显示）
%% ==============================================
clear; clc; close all;

%% ===================== 实验1：正弦信号 泄漏 + 连续理论频谱 =====================
f0 = 5;               % 频率
Fs = 1000;            % 采样率
T0 = 1/f0;
dt = 1/Fs;

% ========== 1 整周期截断（无泄漏） ==========
T_int = 4*T0;
t_int = 0:dt:T_int-dt;
x_int = sin(2*pi*f0*t_int);   
N_int = length(x_int);
f_int = (0:N_int-1)*Fs/N_int;
X_int = fft(x_int)/N_int;

% 连续理论频谱
f_cont = linspace(0,15,1000);
X_cont_int = zeros(size(f_cont));
X_cont_int(abs(f_cont-f0)<0.1) = 0.5;  % 理论冲激

% ========== 2 非整周期截断（有泄漏） ==========
T_non = 4.3*T0;
t_non = 0:dt:T_non-dt;
x_non = sin(2*pi*f0*t_non);
N_non = length(x_non);
f_non = (0:N_non-1)*Fs/N_non;
X_non = fft(x_non)/N_non;

% FFT插值得到连续包络（近似原连续频谱）
f_cont_non = linspace(0,15,1000);
X_cont_non = interp1(f_non, abs(X_non), f_cont_non, 'linear');

% ========== Figure 1：绘图（含连续频谱） ==========
figure('Name','Figure1：频谱泄漏 + 连续理论频谱');
subplot(2,2,1);
plot(t_int, x_int, 'LineWidth',1.2); grid on;
title('整周期截断 时域'); xlabel('t(s)');

subplot(2,2,2);
hold on; grid on;
stem(f_int, abs(X_int), 'b', 'filled','DisplayName','FFT离散谱');
plot(f_cont, X_cont_int, 'r-','LineWidth',1.5,'DisplayName','连续理论谱');
xlim([0 15]); ylim([0 0.6]);
title('整周期截断频谱（无泄漏）'); legend;

subplot(2,2,3);
plot(t_non, x_non, 'r','LineWidth',1.2); grid on;
title('非整周期截断 时域'); xlabel('t(s)');

subplot(2,2,4);
hold on; grid on;
stem(f_non, abs(X_non), 'r', 'filled','DisplayName','FFT离散谱');
plot(f_cont_non, X_cont_non, 'm-','LineWidth',1.5,'DisplayName','连续频谱包络');
xlim([0 15]); ylim([0 0.6]);
title('非整周期截断频谱（含泄漏）'); legend;

%% ===================== 实验2：窗函数对比 + 分图显示 + 连续谱 =====================
x = x_non;
N = length(x);
f = (0:N-1)*Fs/N;
f_cont_win = linspace(0,15,1000);

% 窗
w_rect = ones(1,N);
w_tri  = triang(N)';
w_hamm = hamming(N)';

x_rect = x.*w_rect;
x_tri  = x.*w_tri;
x_hamm = x.*w_hamm;

X_rect = fft(x_rect)/sum(w_rect);
X_tri  = fft(x_tri)/sum(w_tri);
X_hamm = fft(x_hamm)/sum(w_hamm);

% 连续包络
Xr_cont = interp1(f,abs(X_rect),f_cont_win,'linear');
Xt_cont = interp1(f,abs(X_tri),f_cont_win,'linear');
Xh_cont = interp1(f,abs(X_hamm),f_cont_win,'linear');

% ========== Figure 2：每个窗单独显示（分图） ==========
figure('Name','Figure2：窗函数频谱（分窗显示 + 连续谱）');
subplot(3,1,1);
hold on; grid on;
stem(f, abs(X_rect), 'b','filled');
plot(f_cont_win, Xr_cont, 'r-','LineWidth',1.5);
xlim([0 15]); title('矩形窗 + 连续频谱');

subplot(3,1,2);
hold on; grid on;
stem(f, abs(X_tri), 'g','filled');
plot(f_cont_win, Xt_cont, 'r-','LineWidth',1.5);
xlim([0 15]); title('三角窗 + 连续频谱');

subplot(3,1,3);
hold on; grid on;
stem(f, abs(X_hamm), 'm','filled');
plot(f_cont_win, Xh_cont, 'r-','LineWidth',1.5);
xlim([0 15]); title('汉明窗 + 连续频谱');

%% ===================== 实验3：栅栏效应 & 补零 =====================
n = 0:19;        % N=20
x_d = cos(2*pi*5*n/100) + cos(2*pi*6*n/100);
N20 = 20; N100 = 100;
Fs_d = 100;

% N=20 FFT
f20 = (0:N20-1)*Fs_d/N20;
X20 = fft(x_d, N20)/N20;

% 补零到100
x_pad = [x_d zeros(1,80)];
f100 = (0:N100-1)*Fs_d/N100;
X_pad = fft(x_pad,N100)/N20;

% 真实100点
n_long = 0:99;
x_long = cos(2*pi*5*n_long/100)+cos(2*pi*6*n_long/100);
X_long = fft(x_long,N100)/N100;

% ========== Figure 3：无任何BUG，完美显示 ==========
figure('Name','Figure3：栅栏效应与补零（已修复）');
subplot(3,2,1);
stem(n, x_d, 'b','filled'); grid on;
title('N=20 原始序列'); xlabel('n');

subplot(3,2,2);
stem(f20, abs(X20), 'b','filled'); grid on;
xlim([0 10]); title('N=20 FFT（栅栏效应）');

subplot(3,2,3);
stem(0:99, x_pad, 'g','filled'); grid on;
title('N=20 补零到100'); xlabel('n');

subplot(3,2,4);
stem(f100, abs(X_pad), 'g','filled'); grid on;
xlim([0 10]); title('补零 100点 FFT');

subplot(3,2,5);
stem(n_long, x_long, 'm','filled'); grid on;
title('N=100 真实序列'); xlabel('n');

subplot(3,2,6);
stem(f100, abs(X_long), 'm','filled'); grid on;
xlim([0 10]); title('N=100 FFT（高分辨率）');

disp('✅ 全部运行完成：Figure1加连续谱 | Figure2分窗显示 | Figure3无错误');