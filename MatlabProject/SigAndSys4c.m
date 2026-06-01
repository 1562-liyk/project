clear; clc; close all;

f0 = 4;              
T0 = 1/f0;          
Fs = 100;            
dt = 1/Fs;


t_nocut = 0:dt:8*T0-dt;
x_s_nocut = sin(2*pi*f0*t_nocut);
x_c_nocut = cos(2*pi*f0*t_nocut);


t_int = 0:dt:2*T0-dt;
x_s_int = sin(2*pi*f0*t_int);


t_non = 0:dt:2.3*T0-dt;
x_s_non = sin(2*pi*f0*t_non);


X_nocut = fft(x_s_nocut)/length(x_s_nocut);
X_int   = fft(x_s_int)/length(x_s_int);
X_non   = fft(x_s_non)/length(x_s_non);

f_nocut = (0:length(x_s_nocut)-1)*Fs/length(x_s_nocut);
f_int   = (0:length(x_s_int)-1)*Fs/length(x_s_int);
f_non   = (0:length(x_s_non)-1)*Fs/length(x_s_non);

figure('Name','正余弦 不截断/整周期/非整周期 频谱泄漏');
subplot(3,2,1);plot(t_nocut,x_s_nocut);title('正弦 不截断');grid on;
subplot(3,2,2);stem(f_nocut,abs(X_nocut),'filled');xlim([0 10]);title('对应DFT');grid on;

subplot(3,2,3);plot(t_int,x_s_int);title('正弦 整周期截断');grid on;
subplot(3,2,4);stem(f_int,abs(X_int),'filled');xlim([0 10]);title('对应DFT无泄漏');grid on;

subplot(3,2,5);plot(t_non,x_s_non,'r');title('正弦 非整周期截断');grid on;
subplot(3,2,6);stem(f_non,abs(X_non),'r','filled');xlim([0 10]);title('对应DFT有泄漏');grid on;

t = t_non;       
x = sin(2*pi*f0*t);
N = length(x);

w_rect = ones(1,N);
w_tri  = triang(N)';
w_hann = hann(N)';

x1 = x .* w_rect;
x2 = x .* w_tri;
x3 = x .* w_hann;

X1 = fft(x1)/sum(w_rect);
X2 = fft(x2)/sum(w_tri);
X3 = fft(x3)/sum(w_hann);
f = (0:N-1)*Fs/N;

figure('Name','三角窗/矩形窗/汉宁窗 正余弦频谱对比');
hold on; grid on;
stem(f,abs(X1),'k','filled','DisplayName','矩形窗');
stem(f,abs(X2),'g','filled','DisplayName','三角窗');
stem(f,abs(X3),'b','filled','DisplayName','汉宁窗');
xlim([0 10]); legend;
title('不同窗对正弦信号频谱泄漏抑制');
xlabel('频率 Hz'); ylabel('幅度');

n = 0:9;
x = cos(0.38*pi*n) + cos(0.42*pi*n);

N1 = 10;
X1 = fft(x,N1)/N1;
w1 = (0:N1-1)*2*pi/N1;

N2 = 100;
X2 = fft(x,N2)/N1;
w2 = (0:N2-1)*2*pi/N2;

n_long = 0:99;
x_long = cos(0.38*pi*n_long) + cos(0.42*pi*n_long);
X3 = fft(x_long,N2)/N2;

figure('Name','栅栏效应 补零 高分辨率DFT');
subplot(3,2,1);stem(n,x,'filled');title('序列 x(n) N=10');grid on;
subplot(3,2,2);stem(w1/pi,abs(X1),'filled');xlim([0 1]);title('N=10 DFT 栅栏效应');grid on;

subplot(3,2,3);stem([0:99],[x zeros(1,90)],'filled');title('补零到100点');grid on;
subplot(3,2,4);stem(w2/pi,abs(X2),'filled');xlim([0 1]);title('补零高密度DFT');grid on;

subplot(3,2,5);stem(n_long,x_long,'filled');title('真实100点序列');grid on;
subplot(3,2,6);stem(w2/pi,abs(X3),'filled');xlim([0 1]);title('高分辨率DFT');grid on;