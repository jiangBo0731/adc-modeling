# 6 位全差分 Conventional SAR ADC 行为级建模

这个模型记录一次转换中 P、N 两侧的极板电压和六次试探的开关状态，据此计算每步参考源净供能。三位单端模型可从 [sar3-v0.1.0](https://github.com/jiangBo0731/adc-modeling/tree/sar3-v0.1.0) 查阅。

## 运行

在 MATLAB 中将当前文件夹切换到 [matlab/testbench](matlab/testbench/)，运行 [simConventionalSarADC.m](matlab/testbench/simConventionalSarADC.m)。脚本会清空当前工作区、关闭图窗，再从当前模型的 `matlab/` 加载函数。请勿同时加载其他版本的同名函数。

```matlab
simConventionalSarADC
testCdacHistory
```

顶层按[配置文件](matlab/simulation-configuration/configSwitchingTest.m)产生 1024 对正弦采样点，分两次生成 P、N 电容阵列，每个样本完成一次转换。之后各调用一次 `processSimulationData` 和 `plotSimulationResults`。第二行单独验证论文图 5-3 的例子和 64 个码区间中点，不更改顶层配置。

已在 MATLAB R2026b 验证。默认需要 Signal Processing Toolbox 的 `hann`，以及 Delta Sigma Toolbox 中的 `dbv`、`calculateSNR` 和 `figureMagic`。随机选频与电容失配还分别用到 `datasample`、`normrnd`。

## 看一次转换

[CDAC 图](matlab/drawing/plotCdacTransient.m)默认展示第一个样本。上图按顺序标出采样状态、P 侧试探码和两侧上极板电压，下图给出进入每个试探状态时 P、N 两侧合计的能量。横轴表示先后顺序，未建模电路建立时间。

在顶层运行后，用以下命令查看第 100 次转换。把 `k` 改为 1 至 `p.fftLen` 之间的任意整数即可查看其他样本。

```matlab
k = 100;
[samples.vip(k), samples.vin(k)]
conversionResult(k, :)
switchPositionHistory(:, :, k)
bottomPlateVoltageP(:, :, k)
bottomPlateVoltageN(:, :, k)
[topPlateVoltageP(k, :); topPlateVoltageN(k, :)]
adc.energy.stepEnergy(k, :) * 1e15    % fJ per trial
adc.energy.totalEnergy(k) * 1e15      % fJ per conversion
figures.CDAC = plotCdacTransient( p, samples, conversionResult, ...
    switchPositionHistory, topPlateVoltageP, topPlateVoltageN, adc.energy, k );
```

`adc.energy.meanEnergy * 1e15` 给出实际输入样本的平均能耗，单位为 fJ/次。其余五张图展示差分输入与重建电压、频谱、DNL、INL、输出码直方图。需要保存全部图时可调用 `exportSimulationPlots( figures, runDir )`，其中 `runDir` 为本次实验的独立目录。

## 继续查阅

- [模型接口](docs/model.md)列出函数分工、数组维度、比较器极性与计能范围。
- [验证记录](docs/verification.md)逐步核对 `111100`，并区分正弦样本平均值与各码等权平均值。
- [项目进度](MEMORY.md)和[实验记录模板](runs/README.md)用于继续建模。所有历史运行保留在本地 `runs/`，每次实验按实际运行的源码和配置识别版本。
- [回到建模任务](../README.md)
