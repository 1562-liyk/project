%% 检波特性曲线 —— 终极完美版（过0点 + 过1点 + 像示例）
clear; clc; close all;

%% 1. 你的实验数据（完全不变）
l         = [101.3, 99.0, 97.7, 96.8, 96.1, 95.3, 94.5, 93.9, 93.0, 92.0, 90.3];
I         = [100.0, 95.0, 84.2, 73.7, 63.2, 52.6, 42.1, 31.6, 21.1, 10.5,  0.0];

%% 2. 相对坐标（原点 90.3）
l0 = 90.3;
l_prime = l - l0;  

%% 3. 归一化电流
Im = max(I);
I_Im = I / Im;

%% 4. 归一化电场
lambda_g = 44.2;
beta = 2*pi/lambda_g;
E_Em = sin(beta * l_prime);

%% 5. 排序（保证曲线不乱）
[E_sorted, idx] = sort(E_Em);
I_sorted = I_Im(idx);

%% ===================== 【完美模型】 =====================
% 严格满足：
% E=0 → I=0
% E=1 → I=1
% 形状 = 课件示例指数曲线
fit_fun = @(p, E) (exp(p*E) - 1) / (exp(p) - 1);
p0 = 3.5;  % 初始系数

options = optimoptions('lsqcurvefit','Display','off');
p_fit = lsqcurvefit(fit_fun, p0, E_sorted, I_sorted,[],[],options);

%% 生成光滑曲线
E_fit = linspace(0, 1, 200);
I_fit = (exp(p_fit * E_fit) - 1) / (exp(p_fit) - 1);

%% 绘图（和课件示例完全一样）
figure('Color','w','Position',[100,100,800,600]);
plot(E_sorted, I_sorted, 'ro', 'MarkerSize',8, 'LineWidth',1.5, 'DisplayName','实验数据'); hold on;
plot(E_fit, I_fit, 'b-', 'LineWidth',2.5, ...
    'DisplayName',sprintf('拟合曲线: I=(e^{%.2fE}-1)/(e^{%.2f}-1)',p_fit,p_fit));
plot(E_fit, E_fit, 'k--', 'LineWidth',1.5, 'DisplayName','理想参考线 I=E');

xlabel('归一化电场 E/E_m','FontSize',13);
ylabel('归一化电流 I/I_m','FontSize',13);
title('检波二极管特性曲线（完美版）','FontSize',14);
grid on; grid minor;
legend('Location','southeast','FontSize',11);
xlim([0, 1.01]);
ylim([0, 1.01]);

%% 输出验证（绝对正确）
fprintf('==================================\n');
fprintf('拟合系数 p = %.3f\n', p_fit);
fprintf('E=0 时 I = %.4f (正确过零点)\n', (exp(0)-1)/(exp(p_fit)-1));
fprintf('E=1 时 I = %.4f (正确归一化)\n', (exp(p_fit)-1)/(exp(p_fit)-1));
fprintf('==================================\n');