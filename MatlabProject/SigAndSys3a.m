clear; clc; close all;


T = 2;         
A = 1;        
t = linspace(-T, T, 1000); 
f0 = 1/T;      
N_max = 20;    

x_square = A * square(2*pi*f0*t, 50)/2 + 0.5;

figure('Name','各次谐波成分');
for n = 1:10
    if mod(n,2) == 0
        subplot(5,2,n);
        plot(t, zeros(size(t)), 'LineWidth',1.5);
        title(['n=',num2str(n),', 偶次谐波，幅值为0']);
        grid on;
    else
        An = 2*A/(n*pi);
        xn = An * sin(2*pi*n*f0*t);
        subplot(5,2,n);
        plot(t, xn, 'LineWidth',1.5);
        title(['n=',num2str(n),', 幅值=',num2str(An)]);
        grid on;
    end
end
sgtitle('前10次谐波成分');

error_list = zeros(1, N_max); 
figure('Name','方波合成与吉布斯现象');
for N = 1:N_max
    x_hat = 0.5*A; 
    for n = 1:N
        if mod(n,2) == 1 
            An = 2*A/(n*pi);
            x_hat = x_hat + An * sin(2*pi*n*f0*t);
        end
    end
    error = mean((x_hat - x_square).^2) / mean(x_square.^2);
    error_list(N) = error;
    
    if mod(N,4)==1 || N==N_max
        subplot(2,3,(N-1)/4+1);
        plot(t, x_square, 'k--', 'LineWidth',1); hold on;
        plot(t, x_hat, 'r', 'LineWidth',1.5);
        legend('理想方波',['N=',num2str(N)],'Location','best');
        title(['合成波形（N=',num2str(N),')']);
        grid on; axis([-T T -0.2 1.2]);
    end
end



figure('Name','相对均方误差变化趋势');
plot(1:N_max, error_list, '-o', 'LineWidth',1.5);
xlabel('谐波次数 N'); ylabel('相对均方误差');
title('均方误差随谐波次数的变化');
grid on;