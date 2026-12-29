# ADC 建模任务

用 MATLAB 搭建 SAR ADC 行为模型，记录每次比较前的开关状态、CDAC 极板电压和参考源净供能。已验证六位全差分 Conventional、Monotonic、MCS 和 IMCS，以及六位单端 Split-Capacitor 和 Energy Saving。比较能耗前需统一单端或差分配置、输入分布和计能范围。

## 从这里开始

| 想了解什么 | 入口 |
| --- | --- |
| 建模范围和测试任务 | [ADC 建模任务](<ADC 建模任务.pdf>) |
| 当前进度、六位建模顺序和论文图号 | [项目总记录](MEMORY.md) |
| 六位全差分 IMCS | [仿真入口](6位adc-imcs-hb建模/matlab/testbench/simImcsSarADC.m) · [下极板采样与逐步供能](6位adc-imcs-hb建模/docs/model.md) · [图 5-12 输入的波形](6位adc-imcs-hb建模/docs/figures/CDAC_Fig5-12.png) |
| 六位全差分 MCS | [仿真入口](6位adc-mcs-hb建模/matlab/testbench/simMcsSarADC.m) · [三电平开关与逐步供能](6位adc-mcs-hb建模/docs/model.md) · [图 5-10 输入的波形](6位adc-mcs-hb建模/docs/figures/CDAC_Fig5-10.png) |
| 六位全差分 Monotonic | [仿真入口](6位adc-monotonic-hb建模/matlab/testbench/simMonotonicSarADC.m) · [逐拍数据与验证](6位adc-monotonic-hb建模/docs/model.md) · [图 5-8 输入的波形](6位adc-monotonic-hb建模/docs/figures/CDAC_Fig5-8.png) |
| 六位 Energy Saving | [仿真入口](6位adc-energy-saving-hb建模/matlab/testbench/simEnergySavingSarADC.m) · [自动验证](6位adc-energy-saving-hb建模/matlab/tests/testCdacHistory.m) · [单端 0.4 V 波形](6位adc-energy-saving-hb建模/docs/figures/CDAC_single_0p4V.png) |
| 六位单端 Split-Capacitor | [运行方法与 0.4 V 波形](6位adc-split-hb建模/README.md) · [验证进度](6位adc-split-hb建模/MEMORY.md) |
| 六位全差分 Conventional | [运行方法](6位adc-hb建模/README.md) · [验证进度](6位adc-hb建模/MEMORY.md) |
| 采样、CDAC 和能耗分析怎样衔接 | [模型接口](6位adc-hb建模/docs/model.md) |
| 如何核对一次转换 | [验证方法与手算例子](6位adc-hb建模/docs/verification.md) |
| 参数和建模过程的演示记录 | [3-Bit Conventional SAR ADC 建模记录](<3-Bit Conventional SAR ADC 建模记录.pptx>) |

在对应工程的 `matlab/testbench/` 中运行 [simImcsSarADC.m](6位adc-imcs-hb建模/matlab/testbench/simImcsSarADC.m)、[simMcsSarADC.m](6位adc-mcs-hb建模/matlab/testbench/simMcsSarADC.m)、[simMonotonicSarADC.m](6位adc-monotonic-hb建模/matlab/testbench/simMonotonicSarADC.m)、[simEnergySavingSarADC.m](6位adc-energy-saving-hb建模/matlab/testbench/simEnergySavingSarADC.m)、[simSplitCapacitorSarADC.m](6位adc-split-hb建模/matlab/testbench/simSplitCapacitorSarADC.m) 或 [simConventionalSarADC.m](6位adc-hb建模/matlab/testbench/simConventionalSarADC.m)。运行顶层后，在 MATLAB 命令窗口输入 `testCdacHistory` 可检查当前工程的逐拍结果。

## 项目和版本

整个建模任务共用一个 Git 仓库。每种开关方案使用独立的并列目录，各自保存 MATLAB 源码和实验数据。运行时只加载当前工程的 `matlab/` 子目录。历史版本通过下面的标签查阅。

- 提交时写清改动内容，例如“单端 SAR 支持按位记录 CDAC 电压”。
- [`sar6-energy-saving-single-ended`](https://github.com/jiangBo0731/adc-modeling/tree/sar6-energy-saving-single-ended) 保留六位单端 Energy Saving。后续差分开发沿用同一目录和 MATLAB 文件名。
- [`sar3-v0.1.0`](https://github.com/jiangBo0731/adc-modeling/tree/sar3-v0.1.0) 归档了三位单端 Conventional 的 29 个 MATLAB 文件及配套说明，已核对 4096 个正弦样本、八个量化区间中点和 0.40 V 单次转换。
- 复现实验时，从[实验记录](6位adc-hb建模/runs/README.md)查到代码提交和参数。需要并排比较旧版本时，可在仓库外检出单独的工作目录，避免 MATLAB 路径上出现重名函数。

## 结果怎么保存

每个项目的 `runs/` 存逐次仿真的配置、数据和波形，`local/` 存个人草稿和工具生成的中间文件。这些内容默认留在本机。值得长期保留的对照数据和结论整理到项目的 `docs/`，与对应代码一起提交。重要的本地原始数据需要另行备份。
