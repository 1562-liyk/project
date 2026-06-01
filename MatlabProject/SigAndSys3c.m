function signal_decompose_gui
% 周期信号的傅里叶分解与合成GUI
clear; clc; close all;

% 创建主窗口
fig = figure('Name','周期信号分解与合成',...
    'NumberTitle','off','Position',[100,100,900,600]);

% 信号类型选择
uicontrol('Style','text','String','信号类型:',...
    'Position',[30,550,80,25],'FontSize',10);
signal_type = uicontrol('Style','popupmenu',...
    'String',{'方波','三角波','自定义信号'},...
    'Position',[120,550,120,25],'FontSize',10);

% 谐波次数输入
uicontrol('Style','text','String','谐波次数N:',...
    'Position',[30,510,80,25],'FontSize',10);
N_edit = uicontrol('Style','edit','String','20',...
    'Position',[120,510,120,25],'FontSize',10);

% 周期输入
uicontrol('Style','text','String','周期T:',...
    'Position',[30,470,80,25],'FontSize',10);
T_edit = uicontrol('Style','edit','String','2',...
    'Position',[120,470,120,25],'FontSize',10);

% 绘制按钮
uicontrol('Style','pushbutton','String','绘制合成波形',...
    'Position',[30,420,210,30],'FontSize',11,...
    'Callback',@plot_callback);

% 坐标轴
ax1 = axes('Position',[0.35,0.1,0.6,0.8]);

    function plot_callback(~,~)
        T = str2double(get(T_edit,'String'));
        N = str2double(get(N_edit,'String'));
        type_idx = get(signal_type,'Value');
        t = linspace(-T, T, 1000);
        f0 = 1/T;
        A = 1;
        
        if type_idx == 1 % 方波
            x_true = A * square(2*pi*f0*t, 50)/2 + 0.5;
            x_hat = 0.5*A;
            for n = 1:N
                if mod(n,2)==1
                    An = 2*A/(n*pi);
                    x_hat = x_hat + An*sin(2*pi*n*f0*t);
                end
            end
        elseif type_idx == 2 % 三角波
            x_true = sawtooth(2*pi*f0*t, 1/2);
            x_true = (x_true + 1)/2;
            x_hat = 0.5*A;
            for n = 1:N
                if mod(n,2)==1
                    An = 4*A/(n^2*pi^2);
                    x_hat = x_hat + An*(-1)^((n-1)/2)*cos(2*pi*n*f0*t);
                end
            end
        else % 自定义信号：以锯齿波为例
            x_true = sawtooth(2*pi*f0*t);
            x_true = (x_true + 1)/2;
            x_hat = 0.5*A;
            for n = 1:N
                An = 2*A/(n*pi);
                x_hat = x_hat + An*(-1)^(n+1)*sin(2*pi*n*f0*t);
            end
        end
        
        % 绘图
        axes(ax1); cla;
        plot(t, x_true, 'k--', 'LineWidth',1); hold on;
        plot(t, x_hat, 'r', 'LineWidth',1.5);
        legend('原始信号',['合成信号 N=',num2str(N)],'Location','best');
        title('周期信号的傅里叶合成');
        grid on; axis([-T T -0.2 1.2]);
    end
end