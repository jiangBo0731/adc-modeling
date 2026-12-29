function p = configSwitchingTest

  % ADC parameter definition
  p.adcRadix = 2;             % adc的进制
  p.adcResolution = 6;        % adc的标称分辨率（bit）
  p.vref = 1.2;               % adc参考电压（V）
  p.vcm = 0.6;                % adc的共模电平（V）
  p.LSBIdeal = p.vref / (2^p.adcResolution);    % 单端 ADC 理想量化步长（V）

  % Capacitor Array Configuration
  p.unitCu = 1e-15;	        % 单位电容值（F）
  p.nCap = 11;	                % 参与逐次逼近的电容数量（不含 dummy）
  p.enableMismatch = false;	% 是否考虑电容失配
  p.mismatchStd = 0.01;	    % 单位电容的相对失配标准差（1%）

  % Signal Configuration
  p.fs = 20e6;	            % ADC 采样频率（Hz）
  p.fbin = 31;	            % 输入信号的 FFT 频点序号
  p.fftLen = 1024;	        % 正弦测试的采样点数及 FFT 点数
  p.randomFreqOn = false;	    % 是否随机选择输入信号频点

  % Comparator configuration
  p.compNoiseSigma = 0;     %比较器输入等效噪声 RMS（V）
  p.compVosSigma = 0; 	    %比较器输入失调电压标准差（V）
  p.compVosMean = 0;	    % 比较器输入失调电压均值（V）

  % FFT Configuration
  p.windowHann = hann(p.fftLen);	% 汉宁窗系数
  p.isWindowOn = true;	            % 是否启用汉宁窗
  p.numberOfBin = 3;	            % 计算信号功率时合并的频点数

end
