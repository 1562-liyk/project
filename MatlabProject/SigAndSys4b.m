%% ==============================================
%% 实验项目4：基于FFT的信号频谱分析（增强版）
%% 新增：三角窗、正弦/余弦信号、不截断方波
%% ==============================================
clear; clc; close all;

%% ===================== 基础参数 =====================
f0 = 10;          % 方波/正弦信号频率 10Hz
T0 = 1/f0;        % 基波周期
Fs = 1000;        % 采样频率 1000Hz
dt = 1/Fs;        % 采样间隔

%% ===================== 实验1：不截断方波 vs 截断方波（频谱泄漏） =====================
% 1.1 不截断（理想无限周期）方波（用足够多周期近似）
T_long = 10*T0;   % 10个周期，近似“不截断”
t_long = 0:dt:T_long-dt;
x_square_nocut = square(2*pi*f0*t_long, 50);
N_nocut = length(x_square_nocut);
X_nocut = fftshift(fft(x_square_nocut)/N_nocut);
f_nocut = (-N_nocut/2:N_nocut/2-1)*(Fs/N_nocut);

% 1.2 整数倍周期截断（2个周期）
T_trunc_int = 2*T0;
t_int = 0:dt:T_trunc_int-dt;
x_int = square(2*pi*f0*t_int, 50);
N_int = length(x_int);
X_int = fftshift(fft(x_int)/N_int);
f_int = (-N_int/2:N_int/2-1)*(Fs/N_int);

% 1.3 非整数倍周期截断（2.5个周期）
T_trunc_nonint = 2.5*T0;
t_nonint = 0:dt:T_trunc_nonint-dt;
x_nonint = square(2*pi*f0*t_nonint, 50);
N_nonint = length(x_nonint);
X_nonint = fftshift(fft(x_nonint)/N_nonint);
f_nonint = (-N_nonint/2:N_nonint/2-1)*(Fs/N_nonint);

figure('Name','不截断/截断方波频谱对比');
subplot(3,2,1);
plot(t_long, x_square_nocut, 'LineWidth',1.2);
title('不截断方波（10个周期）时域波形');xlabel('时间(s)');grid on;
subplot(3,2,2);
plot(f_nocut, abs(X_nocut), 'LineWidth',1.2);
title('不截断方波频谱（无泄漏）');xlabel('频率(Hz)');xlim([-50 50]);grid on;

subplot(3,2,3);
plot(t_int, x_int, 'LineWidth',1.2);
title('整数倍周期截断（2个周期）时域波形');xlabel('时间(s)');grid on;
subplot(3,2,4);
plot(f_int, abs(X_int), 'LineWidth',1.2);
title('整数倍周期截断频谱（无泄漏）');xlabel('频率(Hz)');xlim([-50 50]);grid on;

subplot(3,2,5);
plot(t_nonint, x_nonint, 'r','LineWidth',1.2);
title('非整数倍周期截断（2.5个周期）时域波形');xlabel('时间(s)');grid on;
subplot(3,2,6);
plot(f_nonint, abs(X_nonint), 'r','LineWidth',1.2);
title('非整数倍周期截断频谱（有泄漏）');xlabel('频率(Hz)');xlim([-50 50]);grid on;

%% ===================== 实验2：不同窗函数对比（新增三角窗） =====================
T_trunc = 2.5*T0;
t = 0:dt:T_trunc-dt;
x = square(2*pi*f0*t, 50);
N = length(x);

% 窗函数定义
w_rect = ones(1, N);          % 矩形窗
w_tri = triang(N)';           % 三角窗（新增）
w_hann = hann(N)';            % 汉宁窗
w_hamm = hamming(N)';         % 汉明窗

% 加窗处理
x_rect = x .* w_rect;
x_tri = x .* w_tri;
x_hann = x .* w_hann;
x_hamm = x .* w_hamm;

% FFT计算（按窗能量归一化）
X_rect = fftshift(fft(x_rect)/sum(w_rect));
X_tri = fftshift(fft(x_tri)/sum(w_tri));
X_hann = fftshift(fft(x_hann)/sum(w_hann));
X_hamm = fftshift(fft(x_hamm)/sum(w_hamm));

f = (-N/2:N/2-1)*(Fs/N);

figure('Name','不同窗函数对频谱泄漏的抑制效果（含三角窗）');
plot(f, abs(X_rect), 'k', ...
     f, abs(X_tri), 'g', ...
     f, abs(X_hann), 'b', ...
     f, abs(X_hamm), 'r', 'LineWidth',1.2);
legend('矩形窗','三角窗','汉宁窗','汉明窗');
title('窗函数对比（非整数倍周期截断）');xlabel('频率(Hz)');xlim([-50 50]);grid on;

%% ===================== 实验3：正弦/余弦信号的FFT分析 =====================
T_sin = 5*T0;    % 5个周期，避免泄漏
t_sin = 0:dt:T_sin-dt;
x_sin = sin(2*pi*f0*t_sin);     % 正弦信号
x_cos = cos(2*pi*f0*t_sin);     % 余弦信号
N_sin = length(t_sin);

X_sin = fftshift(fft(x_sin)/N_sin);
X_cos = fftshift(fft(x_cos)/N_sin);
f_sin = (-N_sin/2:N_sin/2-1)*(Fs/N_sin);

figure('Name','正弦/余弦信号的频谱对比');
subplot(2,2,1);
plot(t_sin, x_sin, 'b','LineWidth',1.2);
title('正弦信号时域波形');xlabel('时间(s)');grid on;
subplot(2,2,2);
plot(f_sin, abs(X_sin), 'b','LineWidth',1.2);
title('正弦信号频谱');xlabel('频率(Hz)');xlim([-20 20]);grid on;

subplot(2,2,3);
plot(t_sin, x_cos, 'r','LineWidth',1.2);
title('余弦信号时域波形');xlabel('时间(s)');grid on;
subplot(2,2,4);
plot(f_sin, abs(X_cos), 'r','LineWidth',1.2);
title('余弦信号频谱');xlabel('频率(Hz)');xlim([-20 20]);grid on;

%% ===================== 实验4：离散周期信号的栅栏效应与补零 =====================
n = 0:19;  % 原始数据长度N=20
Fs_d = 100; % 采样频率100Hz
t_d = n/Fs_d;
x_d = sin(2*pi*5*t_d) + 0.5*sin(2*pi*6*t_d); % 离散信号

% N=20点FFT
N20 = 20;
X20 = fftshift(fft(x_d, N20)/N20);
f20 = (-N20/2:N20/2-1)*(Fs_d/N20);

% N=100点FFT（补零到100点）
N100 = 100;
X100 = fftshift(fft(x_d, N100)/N20);
f100 = (-N100/2:N100/2-1)*(Fs_d/N100);

% 真实100点数据（高分辨率）
n_long = 0:99;
t_long = n_long/Fs_d;
x_long = sin(2*pi*5*t_long) + 0.5*sin(2*pi*6*t_long);
X_long = fftshift(fft(x_long, N100)/N100);

figure('Name','栅栏效应与补零的影响');
subplot(2,1,1);
plot(f20, abs(X20), 'o-', 'LineWidth',1.2, 'MarkerSize',4);
title('N=20点FFT（栅栏效应明显，无法分辨6Hz分量）');xlabel('频率(Hz)');grid on;xlim([0 10]);
subplot(2,1,2);
plot(f100, abs(X100), 'r--', 'LineWidth',1.2); hold on;
plot(f100, abs(X_long), 'k', 'LineWidth',1.2);
legend('N=20补零到100点（高密度）','真实N=100点FFT（高分辨率）');
title('补零高密度频谱 vs 真实高分辨率频谱');xlabel('频率(Hz)');grid on;xlim([0 10]);

%% ===================== 实验结论输出 =====================
disp('=== 实验关键结论 ===');
disp('1. 不截断方波/整数倍周期截断无频谱泄漏，非整数倍周期截断会产生泄漏；');
disp('2. 三角窗对泄漏的抑制效果介于矩形窗和汉宁窗之间，主瓣比矩形窗宽，旁瓣更低；');
disp('3. 正弦/余弦信号频谱均为对称谱线，相位差异体现在FFT的虚部上；');
disp('4. 补零仅提高频谱密度，不改变频率分辨率，真实分辨率由时域数据长度决定。');