# 六位单端 Split-Capacitor SAR ADC

本工程独立于[六位全差分 Conventional](../6位adc-hb建模/README.md)。单端输入为 0～1.2 V，理想步长 18.75 mV。MSB 拆成六组，原低位阵列有五组，另有一个 dummy。每次转换记录 11 个开关、12 组电容的下极板电压和公共上极板电压。

## 修改入口

| 模块 | 工作副本 |
| --- | --- |
| 顶层 | [simSplitCapacitorSarADC.m](matlab/testbench/simSplitCapacitorSarADC.m) |
| 电容阵列生成 | [synthesizeCapArray.m](matlab/function/cdac-topologies/synthesizeCapArray.m) |
| 开关策略 | [splitCapacitorSwitching.m](matlab/function/switching-algorithms/splitCapacitorSwitching.m) |
| 单次转换 | [splitCapacitorSarADC.m](matlab/model/splitCapacitorSarADC.m) |
| 数据处理 | [processSimulationData.m](matlab/function/data-processing/processSimulationData.m) |
| 开关能耗 | [processSwitchingEnergy.m](matlab/function/data-processing/processSwitchingEnergy.m) |
| 绘图 | [plotSimulationResults.m](matlab/drawing/plotSimulationResults.m) |
| 0.4 V 和全部码中心测试 | [testCdacHistory.m](matlab/tests/testCdacHistory.m) |

## 运行和检查

在 MATLAB 中将当前文件夹切换到本工程的 [matlab/testbench/](matlab/testbench/)，运行顶层。脚本会清空工作区并关闭图窗。可用 `which` 检查函数来源。

```matlab
simSplitCapacitorSarADC
which synthesizeCapArray
which splitCapacitorSwitching
testCdacHistory
```

默认使用 MATLAB 的 `hann` 及 Delta Sigma Toolbox 的 `calculateSNR`、`dbv` 和 `figureMagic`。默认配置生成 1024 个正弦采样点，采样率 20 MHz，FFT 频点 31。顶层生成频谱、输入与重建电压、DNL、INL、码直方图和 CDAC 逐次逼近六个图窗。

## 结果怎么读

- `samples.adcIn` 存储单端输入。`adc.vCdac` 取输出码区间的下沿，等于 `adc.decimalCode * p.LSBIdeal`。`adc.Vtrans` 按正弦峰值归一化，共模位置为零。DNL 对应 64 个码宽，INL 对应 63 个内部转换点。
- `switchPositionHistory(:, k, i)` 是样本 i 在第 k 次判决前的开关状态。第 1 列极板电压记录采样结束状态，第 k+1 列记录这次试探。末位判决后不额外切换。
- `adc.energy.stepEnergy(i, k)` 为进入第 k 次试探时参考源的净供能，单位 J。`totalEnergy(i)` 是该次转换的总能量，`meanStepEnergy` 和 `meanEnergy` 对当前输入样本取平均。统计包含回馈电荷，不含下次采样复位。

CDAC 图默认显示第一个采样点。运行顶层后，可在命令窗口选择其他采样点，例如第 100 点。

```matlab
plotCdacTransient( p, samples, conversionResult, switchPositionHistory, topPlateVoltage, adc.energy, 100 );
```

## 0.4 V 单次转换

单位电容为 1 fF，Vref 为 1.2 V，Vcm 为 0.6 V，关闭失配、失调和噪声。采样结束时全部下极板接 0.4 V，上极板为 0.6 V。六次判决得到 `010101`，参考源净供能合计 **40.1625 fJ**。

| 试探顺序 | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 接 Vref 的总电容（fF） | 32 | 16 | 24 | 20 | 22 | 21 |
| 上极板电压（V） | 0.8 | 0.5 | 0.65 | 0.575 | 0.6125 | 0.59375 |
| 判决结果 | 0 | 1 | 0 | 1 | 0 | 1 |
| 本步净供能（fJ） | 23.04 | 5.76 | 7.2 | 1.8 | 1.89 | 0.4725 |

![0.4 V 输入时的开关状态、上极板电压和每步净供能](docs/figures/CDAC_0p4V.png)

[工程进度](MEMORY.md) · [实验目录说明](runs/README.md) · [建模任务](../README.md)
