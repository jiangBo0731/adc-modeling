# 3 位单端 Conventional SAR ADC 行为级建模

这个 MATLAB 项目研究一次逐次逼近转换中，电容阵列怎样切换、CDAC 上极板电压怎样变化，以及每次切换时参考源提供多少能量。

**运行入口**　在 MATLAB 中将当前文件夹切换到 [matlab/testbench](matlab/testbench/)，运行 [simConventionalSarADC.m](matlab/testbench/simConventionalSarADC.m)。脚本会清空当前工作区并关闭图窗。默认使用 4096 点正弦输入，结果保留在工作区。

归档测试使用 MATLAB R2026b。默认配置需要 `hann`、`dbv`、`calculateSNR` 和 `figureMagic` 可用，运行前请检查 Signal Processing Toolbox 和 Delta Sigma Toolbox 的路径。随机选频与电容失配分支还会调用 `datasample` 和 `normrnd`。

后处理结果统一保存在 `adc`。用 `adc.decimalCode` 查看十进制输出码，用 `adc.SNDR` 和 `adc.ENOB` 查看动态指标，用 `adc.DNL` 和 `adc.INL` 查看静态指标。开关能耗保存在 `adc.energy` 中，单位为 J。详见[结果与手算对照](docs/verification.md)。

顶层用 `nan` 预分配四个数值数组，按采样顺序保存转换结果。运行后可在命令窗口查看第 100 次转换。

```matlab
conversionResult(100, :)
switchPositionHistory(:, :, 100)
bottomPlateVoltage(:, :, 100)
topPlateVoltage(100, :)
adc.decimalCode(100)
adc.energy.stepEnergy(100, :) * 1e15  % fJ per trial
adc.energy.totalEnergy(100) * 1e15    % fJ per conversion
```

两组电压的第 1 列对应采样结束，第 2 至 4 列对应三次试探。开关状态只记录三次比较前的试探码。执行 [`testCdacHistory`](matlab/tests/testCdacHistory.m) 可核对 0.4 V 例子和各步净能量。

`adc.energy.meanStepEnergy` 给出每一步在全部样本上的平均能耗。`adc.energy.meanEnergy` 是每次转换总能耗的平均值，便于用同一组输入比较不同开关算法。

## 查看图形

顶层调用一次 [plotSimulationResults](matlab/drawing/plotSimulationResults.m) 生成六张图。`figures.CDAC` 默认展示第一次转换，上图是每次比较前的上极板电压，下图是进入各试探状态时参考源提供的净能量。要查看其他转换，运行顶层后将下方的样本编号设为 1 至 `p.fftLen` 中的任意整数。

```matlab
iSample = 100;
figures.CDAC = plotCdacTransient( p, samples, conversionResult, switchPositionHistory, topPlateVoltage, adc.energy, iSample );
```

[绘图函数](matlab/drawing/)返回图窗句柄。需要保存 PNG 时，运行顶层后手动调用 `exportSimulationPlots( figures, runDir )`，其中 `runDir` 为本次实验目录。频谱和动态分析使用 Delta Sigma Toolbox 的 `figureMagic`、`dbv` 和 `calculateSNR`。

[回到建模任务](../README.md) · [上次进度和下一步](MEMORY.md) · [实验记录模板](runs/README.md)

## 第一个验证目标

给定一组理想电容和一个输入电压，先手算三次试探的开关状态、上极板电压和最终输出码。模型跑通后，逐步对照手算值，再核算参考源的电荷变化与能耗。

[模型参数和函数接口](docs/model.md) 说明信号如何进入 ADC、每次转换要记录什么。[验证计划](docs/verification.md) 给出一个可手算的例子和后续检查方法。

## 目录

| 路径 | 用途 |
| --- | --- |
| [matlab/simulation-configuration/](matlab/simulation-configuration/) | 集中定义参数，配置入口为 `configSwitchingTest.m` |
| [matlab/testbench/](matlab/testbench/) | 组织输入、阵列生成、逐样本转换、结果处理和绘图 |
| [matlab/function/](matlab/function/) | 信号生成、[Conventional 开关策略](matlab/function/switching-algorithms/conventionalSwitching.m)、CDAC、比较器和数据处理 |
| [matlab/model/](matlab/model/) | 将各模块组合成一次完整的 SAR 转换 |
| [matlab/drawing/](matlab/drawing/) | 绘制电压、开关能耗和性能曲线 |
| [matlab/tests/](matlab/tests/) | 检查单次转换和基本边界条件 |
| [docs/](docs/) | 模型说明、验证方法和选定的结果图 |

## 版本和实验

首个归档标签为 `sar3-v0.1.0`。在 `matlab/testbench` 中依次执行 `simConventionalSarADC` 和 `testCdacHistory`，可复查默认正弦仿真和 0.40 V 手算例子。只将当前模型的 MATLAB 目录加入搜索路径，避免不同版本的同名函数互相遮蔽。

每次实验的配置、原始数据和图放在本地 `runs/` 下的独立目录，记录对应提交、输入条件和随机状态。适合公开的结果图经检查后放入 `docs/figures/`，同时注明测试条件与对应版本。
