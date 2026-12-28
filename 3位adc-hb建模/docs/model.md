# 三位单端 SAR ADC 的模型接口

[项目说明](../README.md) · [验证计划](verification.md)

## 参数约定

| 分组 | 配置项 | 首轮取值 | 含义 |
| --- | --- | --- | --- |
| ADC | `adcRadix`、`adcResolution` | 2、3 | 二进制，标称分辨率为 3 bit |
| 输入 | `vref`、`vcm` | 1.2 V、0.6 V | 下极板切换参考电压和采样共模电压 |
| 量化 | `LSBIdeal` | 0.15 V | 单端输入跨度除以 8 个量化区间 |
| 电容 | `unitCu`、`nCap` | 1 fF、3 | 三个参与试探的电容，另加一个单位 dummy 电容 |
| 失配 | `enableMismatch`、`mismatchStd` | 关闭、0.01 | 先使用理想电容，预留 1% 的单位电容相对失配标准差 |
| 正弦信号 | `fs`、`fftLen` | 20 MHz、4096 | 采样周期为 50 ns，一组有 4096 个样本 |
| 选频 | `randomFreqOn`、`fbin` | 关闭、571 | 初始输入频率为 571 × 20 MHz / 4096，约 2.788 MHz |
| 比较器 | `compVosMean`、`compVosSigma`、`compNoiseSigma` | 均为 0 V | 失调均值、失调标准差、每次比较的输入等效噪声 RMS |
| 频谱 | `isWindowOn`、`windowHann`、`numberOfBin` | 开启、4096 点 Hann 窗、3 | 计算信号功率时合并中心频点及其两侧各一个频点 |

MATLAB 中电压用 V，电容用 F，能量用 J。显示时可换算为 fF、fJ。改变分辨率或采样点数后，重新计算对应的理想步长和窗系数。

## 模块分工

| 模块 | 输入 | 输出及用途 |
| --- | --- | --- |
| `configSwitchingTest` | 无 | 参数结构体 `p` |
| `genToneBin` | `fftLen` | 随机选择一个不超过 `fftLen / 2` 的素数作为频点编号 |
| `genSineWave` | `fftLen, fs, toneBin, vref, vcm` | 电压列向量 `adcIn`，长度为 `fftLen` |
| `samplesGenFreqCtrl` | `p` | `samples.toneBin` 保存实际频点编号，`samples.data` 保存采样电压列向量 |
| `synthesizeCapArray` | `p` | 电容列向量 `capArray`，依次为 4C、2C、C、dummy |
| `calculateComparatorOffset` | `p` | 每组测试生成一次比较器失调电压 `offsetVoltage` |
| [`conventionalSarADC`](../matlab/model/conventionalSarADC.m) | `adcIn, p, capArray, offsetVoltage` | 一次转换依次返回 `conversionResult`、`switchPositionHistory`、`topPlateVoltage` 和 `bottomPlateVoltage` |
| [`conventionalSwitching`](../matlab/function/switching-algorithms/conventionalSwitching.m) | `p, iBit, conversionResult` | 返回本次试探的结构体 `trial`。`trial.switchPosition` 为试探码（3 × 1），`trial.bottomPlateVoltage` 为包含 dummy 的下极板电压（4 × 1，V） |
| [`cDAC`](../matlab/function/cdac-topologies/cDAC.m) | `capArray, vA0, vX0, vA` | 由采样结束的电压和当前下极板电压计算当前浮置上极板电压 |
| [`comparator`](../matlab/function/comparator-sarlogic/comparator.m) | `vip, vin, offsetVoltage, p` | 正端接 `p.vcm`，负端接 `dacOut`，返回当前位的判决结果 |
| [`processSimulationData`](../matlab/function/data-processing/processSimulationData.m) | `p, samples, capArray, conversionResult, bottomPlateVoltage, topPlateVoltage` | 返回单个结构体 `adc`，包含十进制输出码、动态性能、码密度结果和开关能耗 |
| [`calculateSwitchingEnergy`](../matlab/function/data-processing/calculateSwitchingEnergy.m) | `capArray, bottomPlateVoltage, topPlateVoltage` | 读取一次转换的下极板电压（4 × 4）和上极板电压（1 × 4），依次返回各步能量、总能量、各电容逐步供能和下极板电荷变化 |
| [`processSwitchingEnergy`](../matlab/function/data-processing/processSwitchingEnergy.m) | `capArray, bottomPlateVoltage, topPlateVoltage` | 逐样本调用 `calculateSwitchingEnergy`，保存每次转换的逐步能量和总能量，再对所有样本求平均 |
| `processAdcData` | `conversionResult, p, samples` | `adc.decimalCode`、理想重建电压、频谱、SNDR 和 ENOB |
| `runCodeDensityTest` | `codes, p` | 用 `adc.decimalCode` 计算码密度结果，依次存入 `adc.H`、`adc.V0_hat`、`adc.Vtrans`、`adc.DNL` 和 `adc.INL` |

每次运行 [simConventionalSarADC.m](../matlab/testbench/simConventionalSarADC.m) 时，所有样本共用同一组实际电容和同一个比较器失调。每次比较独立生成噪声。转换结束后，三项分析共用同一批数据。

每次转换开始时，`conversionResult` 为全零的 3 × 1 列向量。`conventionalSwitching` 复制已判决的位，将本次试探位置 1，未判决的低位保持为 0。`conventionalSarADC` 先记录试探状态，再将比较器输出写入 `conversionResult(iBit)`。例如输入 0.40 V 时，第三次试探码为 `011`，最终码为 `010`。

判决条件为 `p.vcm - dacOut - offsetVoltage - noiseVoltage >= 0`。理想情况下，输入恰好等于试探电压时保留该位。按此接法，正失调使 ADC 的判决门限升高。

## 顶层记录与后处理

令 N 为 `p.fftLen`。顶层用 `nan` 预分配四组数值数组。两组电压历史的第 1 列为采样结束时的状态，第 iBit+1 列为第 iBit 次比较前的状态。

| 变量 | 三位模型维度 | 含义 |
| --- | --- | --- |
| `conversionResult` | N × 3 | 每行是一次转换的最终数字码，最高位在左 |
| `switchPositionHistory` | 3 × 3 × N | 行对应 4C、2C、C，列对应试探次序，第三维对应样本。1 接 Vref，0 接地 |
| `bottomPlateVoltage` | 4 × 4 × N | 行依次为 4C、2C、C、dummy，列按采样结束及三次试探排列，第三维对应样本，单位 V |
| `topPlateVoltage` | N × 4 | 每行是采样结束及三次比较前的上极板电压，单位 V |
| `adc.decimalCode` | N × 1 | 由二进制码换算得到的十进制输出码，用于码密度测试 |
| `adc.energy.stepEnergy`、`adc.energy.totalEnergy` | N × 3、N × 1 | 每次试探的参考源能量和每次转换的能量总和，单位 J |
| `adc.energy.meanStepEnergy`、`adc.energy.meanEnergy` | 1 × 3、标量 | 按实际样本分别求各步平均值与每次转换平均值，单位 J |

当前 Conventional 模型在采样结束时把上极板置为 `p.vcm`，所有下极板接该样本输入。试探期间 dummy 下极板接地。`cDAC` 以上极板总电荷守恒为依据，按 `vX = vX0 + sum(capArray .* (vA - vA0)) / sum(capArray)` 计算试探电压。

能耗按相邻状态计算。每个电容的下极板电荷变化为 `C × (ΔvA − ΔvX)`，乘以切换后的下极板电压得到该电容对应的能量。仍接在原电源的电容也参与计算，负值表示能量回流。将各电容的贡献相加，得到该步净能量。

上一步撤位和下一步置位合并计算，统计截至最低位比较前，不计采样、末次判决后的复位或比较器功耗。若将来两步之间有独立切换，需要在两组电压历史中同步保留中间状态。

`processSimulationData` 使用 `conversionResult` 做 FFT 和码密度分析，将两组极板电压交给 `processSwitchingEnergy` 计算逐步能量。

顶层统一使用 `samplesGenFreqCtrl` 生成的正弦输入。`adc.vCdac` 是最终十进制码乘以 `p.LSBIdeal` 得到的重建电压。观察第 k 次逐次试探波形用 `topPlateVoltage(k, :)`。`adc.psd` 沿用旧名称，保存归一化复数频谱。

`adc.H` 统计 0 至 7 码的出现次数。`adc.V0_hat` 是直方图估计的偏移电压，单位 V。`adc.Vtrans` 在 −1 至 1 范围内归一化，包含 7 个内部转换点和上端点。`adc.DNL` 对应 8 个码宽，`adc.INL` 对应 7 个内部转换点，单位均为 LSB。

只有阶段编号时，横轴标为转换步骤。建立时间模型确定后，再按实际时间画瞬态波形。

## 绘图与导出

顶层通过 `plotSimulationResults( p, samples, adc, conversionResult, switchPositionHistory, topPlateVoltage )` 统一调用绘图函数。CDAC 图默认显示第一次转换。调用 `plotCdacTransient( p, samples, conversionResult, switchPositionHistory, topPlateVoltage, adc.energy, k )` 可以查看第 k 次转换。

| 函数 | 图窗句柄 | 读图方法 |
| --- | --- | --- |
| `plotCdacTransient` | `figures.CDAC` | 采样结束时上极板为 Vcm。随后每个台阶下方标出本次试探码，下图对应进入该状态的能量。副标题给出最终码 |
| `plotVcdac` | `figures.Reconstruction` | 输入样本与最终输出码重建电压，横轴为采样时间。初始视窗约为三个输入周期 |
| `MakePlots` | `figures.Spectrum` | 单边功率谱密度，横轴为 f/fs，纵轴为 dBFS/Hz。橙点标出实际输入频点 |
| `plotCodeDensityTest` | `figures.DNL`、`figures.INL`、`figures.Histogram` | 三张图分别标示各码宽误差、内部转变电平误差和各码计数 |

`calculateSNR` 的输入从已清零的直流频点开始，保留奈奎斯特频点。基波以外的谐波仍计入分母，所以这里报告 SNDR。图上用 `dbv` 将归一化 FFT 幅度换算成 dB，再按窗的等效噪声带宽 `p.fs * adc.NBW` 换算至每 Hz。偶数点 FFT 的奈奎斯特频点只有一份，单独修正功率。功率参考为峰值 `p.vref / 2` 的满量程正弦。

顶层运行后绘制六张图。`exportSimulationPlots( figures, runDir )` 按句柄名称导出，返回本次 PNG 目录。

按最终输出码统计各步平均能耗的 `processEnergyByCode` 和配套的 `plotSwitchingEnergy` 均保留，当前流程暂不调用，也不生成 `adc.energy.meanStepByCode`。
