%% 三角波的傅里叶合成
clear; clc; close all;
T = 2; A = 1; t = linspace(-T, T, 1000);
f0 = 1/T;
% 理想三角波
x_tri = sawtooth(2*pi*f0*t, 1/2); % 幅值-1~1，调整为0~1
x_tri = (x_tri + 1)/2;

N_max = 20;
figure('Name','三角波合成');
for N = 1:N_max
    x_hat = 0.5*A;
    for n = 1:N
        if mod(n,2) == 1
            An = 4*A/(n^2*pi^2);
            x_hat = x_hat + An * (-1)^((n-1)/2) * cos(2*pi*n*f0*t);
        end
    end
    if mod(N,4)==1 || N==N_max
        subplot(2,3,(N-1)/4+1);
        plot(t, x_tri, 'k--', 'LineWidth',1); hold on;
        plot(t, x_hat, 'r', 'LineWidth',1.5);
        legend('理想三角波',['N=',num2str(N)],'Location','best');
        title(['三角波合成（N=',num2str(N),')']);
        grid on; axis([-T T -0.2 1.2]);
    end
end