%% 微波检波特性曲线 
% 原点：90.3 mm 
clear; clc; close all;

%% 1. 实验原始数据
l         = [ 101.3, 99.0, 97.7, 96.8, 96.1, 95.3, 94.5, 93.9, 93.0, 92.0, 90.3];
I         = [ 100.0, 94.7, 84.2, 73.7, 63.2, 52.6, 42.1, 31.6, 21.1, 10.5,  0.0];

%% 2. 相对坐标（原点 90.3 mm）
l0 = 90.3;
l_prime = l - l0;  

%% 3. 归一化电流 I/Im
Im = max(I);
I_Im = I / Im;

%% 4. 计算归一化电场 E/Em
lambda_g = 44.2;
beta = 2*pi/lambda_g;
E_Em = sin(beta * l_prime);

%% 5. 按 E/Em 从小到大排序
[E_sorted, idx] = sort(E_Em);
I_sorted = I_Im(idx);

%% 6. 非线性拟合：I = a * E^b
fit_fun = @(p, E) p(1) * E .^ p(2);
p0 = [1, 2];
options = optimoptions('lsqcurvefit','Display','off');
p_fit = lsqcurvefit(fit_fun, p0, E_sorted, I_sorted,[],[],options);
a = p_fit(1);
b = p_fit(2);

%% 7. 生成光滑曲线
E_fit = linspace(0, 1.05, 200);
I_fit = a * E_fit .^ b;        % 拟合曲线
I_theory = E_fit .^ 2;         % 理论平方律

%% 8. 绘图
figure('Color','w');
plot(E_sorted, I_sorted, 'ro', 'MarkerSize',7, 'DisplayName','实验数据'); hold on;
plot(E_fit, I_fit, 'b-', 'LineWidth',2, 'DisplayName',sprintf('拟合: I=%.2fE^{%.2f}',a,b));
plot(E_fit, I_theory, 'k--', 'LineWidth',2, 'DisplayName','理论: I=E^2');

xlabel('归一化电场 E/E_m','FontSize',12);
ylabel('归一化电流 I/I_m','FontSize',12);
title('检波二极管电流-电场响应曲线','FontSize',14);
grid on;
legend('Location','southeast');
xlim([0, 1.05]);
ylim([0, 1.05]);

%% 9. 输出拟合结果
fprintf('==================================\n');
fprintf('拟合参数：a = %.3f, b = %.3f\n', a, b);
fprintf('==================================\n');