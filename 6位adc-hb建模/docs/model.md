# 六位全差分 SAR ADC 的模型接口

[运行方法](../README.md) · [逐步验证](verification.md)

## 输入和器件

[配置](../matlab/simulation-configuration/configSwitchingTest.m)使用二进制、6 位分辨率，参考电压 1.2 V，共模电压 0.6 V。两侧输入各在 0 至 1.2 V 之间变化，差分输入为 `samples.vip - samples.vin`，范围为 −1.2 至 +1.2 V。理想差分步长为 2.4 V / 64 = 37.5 mV。

| 生成函数 | 输出与调用时机 |
| --- | --- |
| `samplesGenFreqCtrl( p )` | 选择固定频点或用 `genToneBin` 随机选频，记录 `samples.toneBin`。默认频率为 31 × 20 MHz / 1024 = 605468.75 Hz |
| `genSineWave` | 根据同一组时刻生成 `samples.vip`、`samples.vin` 两个列向量，分别为共模电压加、减半个 Vref 幅度的正弦信号 |
| `synthesizeCapArray( p )` | [顶层](../matlab/testbench/simConventionalSarADC.m)在样本循环前调用两次。每侧理想权重为 32、16、8、4、2、1、1，最后一项为 dummy。每个单位电容 1 fF，每侧总电容 64 fF |
| `calculateComparatorOffset( p )` | 在样本循环前产生一个失调电压，所有转换共用。比较器噪声在每次判决时重新生成 |

失配、比较器失调和噪声默认关闭。开启失配后，两个阵列分别生成，一次仿真内保持固定。默认单位电容相对失配标准差为 1%。

## 一次转换

[conventionalSarADC](../matlab/model/conventionalSarADC.m) 的电压实参按 **Vin 在前，Vip 在后** 排列。电容阵列和每一对极板电压均按 **P 在前，N 在后** 排列。

```matlab
[bits, switches, topP, topN, bottomP, bottomN] = ...
    conventionalSarADC( adcVin, adcVip, p, capArrayP, capArrayN, offsetVoltage );
```

1. 采样时两侧上极板接 Vcm。P 侧全部下极板接 Vip，N 侧全部下极板接 Vin，包括两个 dummy。
2. [conventionalSwitching](../matlab/function/switching-algorithms/conventionalSwitching.m) 保留已判决的位，把 P 侧当前试探位置 1，尚未试探的低位置 0。N 侧六个开关与 P 侧互补。转换时 P 侧 dummy 接地，N 侧 dummy 接 Vref。返回的 `trial` 含两侧的开关位置和下极板电压。
3. 对两侧分别调用 [cDAC](../matlab/function/cdac-topologies/cDAC.m)，按浮置上极板总电荷守恒求当前电压。每侧均使用 `Vtop = Vtop0 + sum(C .* (Vbottom - Vbottom0)) / sum(C)`。
4. 在判决前记录开关和两侧极板电压。[比较器](../matlab/function/comparator-sarlogic/comparator.m) 正端接 N 侧上极板，负端接 P 侧。当 `dacOutN - dacOutP - offsetVoltage - noiseVoltage >= 0` 时保留当前位。最终码按 MSB 至 LSB 排列。

## 顶层记录

令 N 为 `p.fftLen`。电压的第 1 列记录采样结束，第 2 至第 7 列记录六次判决前的状态。开关矩阵仅记录六次试探。

| 变量 | 维度 | 内容 |
| --- | --- | --- |
| `conversionResult` | N × 6 | 每行是一次转换的最终判决码 |
| `switchPositionHistory` | 6 × 6 × N | P 侧电容组 × 试探序号 × 样本，1 接 Vref，0 接地。可取逻辑反得到 N 侧六个开关 |
| `bottomPlateVoltageP`、`bottomPlateVoltageN` | 各 7 × 7 × N | 每侧含 dummy 的七组电容 × 七个状态 × 样本，单位 V |
| `topPlateVoltageP`、`topPlateVoltageN` | 各 N × 7 | 每个样本的七个上极板电压，单位 V |
| `adc.energy.stepEnergy`、`adc.energy.totalEnergy` | N × 6、N × 1 | 两侧合计的每步净供能和每次转换总能量，单位 J |
| `adc.energy.meanStepEnergy`、`adc.energy.meanEnergy` | 1 × 6、标量 | 在实际输入样本上按步、按整次转换求平均，单位 J |

## 能耗和性能

[processSimulationData](../matlab/function/data-processing/processSimulationData.m) 返回结构体 `adc`。[processSwitchingEnergy](../matlab/function/data-processing/processSwitchingEnergy.m) 对每个样本调用一次 [calculateSwitchingEnergy](../matlab/function/data-processing/calculateSwitchingEnergy.m)，依次传入 P、N 电容阵列，P、N 下极板电压和 P、N 上极板电压。

每一步对每个电容计算下极板电荷变化 `ΔQ = C × (ΔVbottom − ΔVtop)`，用该步结束时的下极板电压乘以 `ΔQ`，再对两侧全部电容求和。持续连接参考源的电容也计入，负值表示向参考源回送能量。单次函数已合计两侧能量，批量处理只需取前两个输出。

从采样结束统计到最低位试探建立。上一位撤回与下一位试探按同一步处理。最终判决只更新数字码，未计入采样、复位、比较器或数字逻辑功耗。如果某个开关方案在两次比较之间经历多个独立建立的状态，需分别记录每个状态。

- `adc.decimalCode` 取 0 至 63。`adc.vCdac = adc.decimalCode * p.LSBIdeal - p.vref` 按码区间下沿重建差分电压，码 32 对应 0 V。
- `adc.psd` 保存按差分峰值 Vref 归一化的复数 FFT。默认使用 Hann 窗，将基波和相邻两个频点合并，谐波计入 SNDR 的分母。频谱图按窗的等效噪声带宽换算为 dBFS/Hz。
- `adc.H` 是 64 个码的计数。`adc.V0_hat` 为估计偏移电压，单位 V。`adc.Vtrans` 包含 63 个内部转换点和上端点，以 Vref 归一化。`adc.DNL` 有 64 个码宽误差，`adc.INL` 有 63 个内部转换点误差，单位均为 LSB。
- [plotSimulationResults](../matlab/drawing/plotSimulationResults.m) 一次生成六个图窗，句柄保存在 `figures` 中。按码统计的 `processEnergyByCode`、`plotSwitchingEnergy` 暂不调用，未按电源拆分能量。
