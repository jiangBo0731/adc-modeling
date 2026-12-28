# ADC 建模任务

用 MATLAB 逐个搭建 ADC 行为模型，记录从手算、仿真到核对结果的过程。三位单端 Conventional 已完成。下一阶段用六位全差分模型比较六种开关算法，重点观察逐次逼近时的 CDAC 电压变化与开关能耗。

## 从这里开始

| 想了解什么 | 入口 |
| --- | --- |
| 建模范围和测试任务 | [ADC 建模任务](<ADC 建模任务.pdf>) |
| 当前进度、六位建模顺序和论文图号 | [项目总记录](MEMORY.md) |
| 三位单端模型的进度和目录 | [3 位 ADC 行为级建模](3位adc-hb建模/README.md) |
| 三位单端的接口约定和验证结果 | [三位项目记录](3位adc-hb建模/MEMORY.md) |
| 采样、CDAC 和能耗分析怎样衔接 | [模型接口](3位adc-hb建模/docs/model.md) |
| 如何核对一次转换 | [验证计划与手算例子](3位adc-hb建模/docs/verification.md) |
| 参数和建模过程的演示记录 | [3-Bit Conventional SAR ADC 建模记录](<3-Bit Conventional SAR ADC 建模记录.pptx>) |

三位单端模型的[运行入口](3位adc-hb建模/matlab/testbench/simConventionalSarADC.m)已接入开关能耗、FFT 和正弦码密度分析。[验证记录](3位adc-hb建模/docs/verification.md)列出了手算和 MATLAB 结果。

## 项目和版本

整个建模任务共用一个 Git 仓库。每个独立模型在根目录下有自己的文件夹。不同模型可以并列保存，同一模型的修改历史由 Git 记录。

- 提交时写清改动内容，例如“单端 SAR 支持按位记录 CDAC 电压”。
- [`sar3-v0.1.0`](https://github.com/jiangBo0731/adc-modeling/tree/sar3-v0.1.0) 归档了三位单端 Conventional 的 29 个 MATLAB 文件及配套说明，已核对 4096 个正弦样本、八个量化区间中点和 0.40 V 单次转换。
- 复现实验时，从[实验记录](3位adc-hb建模/runs/README.md)查到代码提交和参数。需要并排比较旧版本时，可在仓库外检出单独的工作目录，避免 MATLAB 路径上出现重名函数。

## 结果怎么保存

每个项目的 `runs/` 存逐次仿真的配置、数据和波形，`local/` 存个人草稿和工具生成的中间文件。这些内容默认留在本机。值得长期保留的对照数据和结论整理到项目的 `docs/`，与对应代码一起提交。重要的本地原始数据需要另行备份。
