%================================================
%          模块1 构建连续信号
%================================================
%
% 基本参数
%
f0=10;   % 信号频率, 圆频率 ω0 = 2πf0  (rad/s)
TT=1;    % (s). 时长(Total Time).
fs=100; % Hz, 采样频率
Ts=1/fs; % (s), 采样间隔
ff=3000; % Hz, 仿真连续信号的采样频率 (ff 必须是 f0 与 fs 的公倍数)
f1=ceil(ff/(fs*f0));ff=f1*fs*f0; % 确保ff 是 f0 与 fs 的公倍数
Tf=1/ff; % 仿真连续信号的采样间隔
%
% 连续信号, 请任选两个完成
%
t=0:Tf:TT-Tf; % 时间向量
% x=cos(2*pi*f0*t);  % 余弦信号
% x=sin(2*pi*f0*t);  % 正弦信号
% x=square(2*pi*f0*t); % 方波信号
% x=sawtooth(2*pi*f0*t+pi/2,0.5); % 三角波信号
% x=exp(-10*t); % e指数信号:
Nx=length(x);

% 绘1a
%
figure(1), subplot(2,2,1), plot(t,x)
title(sprintf('%s%d', '原信号时域波形,频率=', f0))
xlabel('t/s'), ylabel('x(t)'), axis([0 TT -1.5 1.5])
%
% 频谱分析（1）
%
fftx=fft(x)/Nx; % 谱分析的幅度调整系数, CTFS与DFT定义式对比
df_f=1/TT;      % 频谱分辨率=采样频率/点数=采样频率/(总时长*采样频率)=1/总时长
%
% 绘图1b
%
fpmax=200;     % 频谱显示的最大值, 请确保其高于信号频率
freqs_f=-fpmax:df_f:fpmax-df_f; % 频率向量
Nf=length(freqs_f);
fftx_p=[fftx(1:Nf/2) fftx(Nx-Nf/2+1:Nx)];
subplot(2,2,3), stem(freqs_f, fftshift(abs(fftx_p)))
title('原信号频谱')
xlabel('f/Hz'), ylabel('|ak|')

%================================================
%          模块2 采样
%================================================
%
M=ff/fs; % 从“连续”信号中抽样的压缩比;
xs=downsample(x, M);
ts=0:Ts:TT-Ts;
Ns=length(xs); % 应该=length(ts)
%
% 绘图2a
%
subplot(2,2,2), stem(ts, xs)
title(sprintf('%s%d', '采样信号时域波形,采样频率=', fs))
xlabel('t/s'), ylabel('x(t)'), axis([0 TT -1.5 1.5])
%
% 频谱分析（2）
%
ffts=fft(xs)/Ns; % 谱分析的幅度调整系数, CTFS与DFT定义式对比
df_s=1/TT;       % 频谱分辨率=采样频率/点数=采样频率/(总时长*采样频率)=1/总时长
%
% 绘图2b
%
freqs_s=0:df_s:fs-df_s; % 频率向量, 因为可能发生混叠, 不宜使用fftshift()
Nfs=length(freqs_s);
% ffts_p=[ffts(1:Nfs/2) ffts(Ns-Nfs/2+1:Ns)];
subplot(2,2,4), stem(freqs_s, abs(ffts))
title('采样信号频谱')
xlabel('f/Hz'), ylabel('|ak|')

%================================================
%          模块3 重建信号
%================================================
%
% 构建xp
xp=upsample(xs, M);
fc=fs/2; % 求截止频率 fc (ωc/2π), ωc=ωs/2
% 构建 h(t)
nhp=10;  % sinc()周期数
Nh=Ts*ff*nhp*2; % h(t)长度, 整数周期可确保端点振幅为0。
TTh=Nh*Tf; % h(t) 总时长
th=-TTh/2:Tf:TTh/2; % h(t) 时间轴: sinc(x)=sin(πx)/(πx)
% h(t)=Ts sin(ωc*t)/(πt)=Ts sin(2π*fc*t)/(πt)=sinc(t/Ts)
ht=sinc(th/Ts);
xr0=conv(ht, xp); % 重建信号xr
figure(3), subplot(2,1,1), plot(th, ht), subplot(2,1,2), plot(xr0)
xr=xr0(Nh/2+1:Nh/2+Nx); % 截取中间部分
%
% 绘图3a
%
figure(2), subplot(2,1,1), plot(t, xr), axis([0 TT -1.5 1.5])
xlabel('t/s'), ylabel('restored signal'), title('重建信号的时域波形')
err=xr-x; % 比较原信号
%
% 绘图3b
%
subplot(2,1,2), plot(t, err)
xlabel('t/s'), ylabel('error'), title('重建信号与原信号的时域误差')