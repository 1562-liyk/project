
clear; clc; close all;


f0 = 10;          % 方波频率 10Hz
T0 = 1/f0;        % 方波周期
Fs = 1000;        % 采样频率 1000Hz
dt = 1/Fs;        % 采样间隔


T_trunc1 = 2*T0;  
T_trunc2 = 2.5*T0;

t1 = 0:dt:T_trunc1-dt;
t2 = 0:dt:T_trunc2-dt;

x1 = square(2*pi*f0*t1,50); 
x2 = square(2*pi*f0*t2,50);

N1 = length(x1);
N2 = length(x2);


X1 = fftshift(fft(x1)/N1);
X2 = fftshift(fft(x2)/N2);

f1 = (-N1/2:N1/2-1)*(Fs/N1);
f2 = (-N2/2:N2/2-1)*(Fs/N2);

figure('Name','频谱泄漏现象对比');
subplot(2,2,1);
plot(t1, x1, 'LineWidth',1.5);
title('整数倍周期截断（2个周期）时域波形');xlabel('时间(s)');grid on;
subplot(2,2,2);
plot(f1, abs(X1), 'LineWidth',1.5);
title('整数倍周期截断频谱（无泄漏）');xlabel('频率(Hz)');xlim([-50 50]);grid on;

subplot(2,2,3);
plot(t2, x2, 'LineWidth',1.5, 'Color','r');
title('非整数倍周期截断（2.5个周期）时域波形');xlabel('时间(s)');grid on;
subplot(2,2,4);
plot(f2, abs(X2), 'LineWidth',1.5, 'Color','r');
title('非整数倍周期截断频谱（有泄漏）');xlabel('频率(Hz)');xlim([-50 50]);grid on;


T_trunc = 2.5*T0;  % 固定非整数倍截断长度
t = 0:dt:T_trunc-dt;
x = square(2*pi*f0*t,50);
N = length(x);

% 窗函数定义
w_rect = ones(1, N);          % 矩形窗
w_hann = hann(N)';            % 汉宁窗
w_hamm = hamming(N)';         % 汉明窗

% 加窗处理
x_rect = x .* w_rect;
x_hann = x .* w_hann;
x_hamm = x .* w_hamm;

% FFT计算
X_rect = fftshift(fft(x_rect)/sum(w_rect));
X_hann = fftshift(fft(x_hann)/sum(w_hann));
X_hamm = fftshift(fft(x_hamm)/sum(w_hamm));

f = (-N/2:N/2-1)*(Fs/N);

figure('Name','不同窗函数对频谱泄漏的抑制效果');
plot(f, abs(X_rect), 'k', f, abs(X_hann), 'b', f, abs(X_hamm), 'r', 'LineWidth',1.2);
legend('矩形窗','汉宁窗','汉明窗');
title('窗函数对比（非整数倍周期截断）');xlabel('频率(Hz)');xlim([-50 50]);grid on;



n = 0:19;  
Fs_d = 100;
t_d = n/Fs_d;
x_d = sin(2*pi*5*t_d) + 0.5*sin(2*pi*6*t_d);


N20 = 20;
X20 = fftshift(fft(x_d, N20)/N20);
f20 = (-N20/2:N20/2-1)*(Fs_d/N20);

N100 = 100;
X100 = fftshift(fft(x_d, N100)/N20);
f100 = (-N100/2:N100/2-1)*(Fs_d/N100);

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

disp('=== 实验说明 ===');
disp('1. 频谱泄漏：非整数倍周期截断导致能量扩散，窗函数可抑制泄漏但会降低频率分辨率');
disp('2. 栅栏效应：N=20点FFT频率间隔大，无法分辨相邻频率分量；补零仅增加频域采样点（高密度），不提高频率分辨率，真实分辨率需增加时域数据长度');