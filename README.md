# ADC 建模任务

用 MATLAB 逐个搭建 ADC 行为模型，记录从手算、仿真到核对结果的过程。当前用六位全差分模型比较开关算法，重点观察两侧 CDAC 电压和每一步的开关能耗。

## 从这里开始

| 想了解什么 | 入口 |
| --- | --- |
| 建模范围和测试任务 | [ADC 建模任务](<ADC 建模任务.pdf>) |
| 当前进度、六位建模顺序和论文图号 | [项目总记录](MEMORY.md) |
| 六位全差分模型的运行方法 | [6 位 ADC 行为级建模](6位adc-hb建模/README.md) |
| 六位全差分的约定和进度 | [六位项目记录](6位adc-hb建模/MEMORY.md) |
| 采样、CDAC 和能耗分析怎样衔接 | [模型接口](6位adc-hb建模/docs/model.md) |
| 如何核对一次转换 | [验证方法与手算例子](6位adc-hb建模/docs/verification.md) |
| 参数和建模过程的演示记录 | [3-Bit Conventional SAR ADC 建模记录](<3-Bit Conventional SAR ADC 建模记录.pptx>) |

在 [matlab/testbench](6位adc-hb建模/matlab/testbench/) 运行 [simConventionalSarADC.m](6位adc-hb建模/matlab/testbench/simConventionalSarADC.m)，查看双侧 CDAC 波形、开关能耗、频谱和正弦码密度分析结果。

## 项目和版本

整个建模任务共用一个 Git 仓库。六位模型沿用原来的工作目录，已改名为 `6位adc-hb建模/`。三位单端版本通过下面的标签查阅。

- 提交时写清改动内容，例如“单端 SAR 支持按位记录 CDAC 电压”。
- [`sar3-v0.1.0`](https://github.com/jiangBo0731/adc-modeling/tree/sar3-v0.1.0) 归档了三位单端 Conventional 的 29 个 MATLAB 文件及配套说明，已核对 4096 个正弦样本、八个量化区间中点和 0.40 V 单次转换。
- 复现实验时，从[实验记录](6位adc-hb建模/runs/README.md)查到代码提交和参数。需要并排比较旧版本时，可在仓库外检出单独的工作目录，避免 MATLAB 路径上出现重名函数。

## 结果怎么保存

每个项目的 `runs/` 存逐次仿真的配置、数据和波形，`local/` 存个人草稿和工具生成的中间文件。这些内容默认留在本机。值得长期保留的对照数据和结论整理到项目的 `docs/`，与对应代码一起提交。重要的本地原始数据需要另行备份。
