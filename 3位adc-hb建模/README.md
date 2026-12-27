# 3 位单端 Conventional SAR ADC 行为级建模

这个 MATLAB 项目研究一次逐次逼近转换中，电容阵列怎样切换、CDAC 上极板电压怎样变化，以及每次切换时参考源提供多少能量。

**当前进度**　已整理模型接口和验证计划。首版尚未提供可运行的 MATLAB 模型或仿真结果。

[回到建模任务](../README.md) · [上次进度和下一步](MEMORY.md) · [实验记录模板](runs/README.md)

## 第一个验证目标

给定一组理想电容和一个输入电压，先手算三次试探的开关状态、上极板电压和最终输出码。模型跑通后，逐步对照手算值，再核算参考源的电荷变化与能耗。

[模型参数和函数接口](docs/model.md) 说明信号如何进入 ADC、每次转换要记录什么。[验证计划](docs/verification.md) 给出一个可手算的例子和后续检查方法。

## 目录

| 路径 | 用途 |
| --- | --- |
| [matlab/simulation-configuration/](matlab/simulation-configuration/) | 集中定义参数，配置入口为 `configSwitchingTest.m` |
| [matlab/testbench/](matlab/testbench/) | 组织输入、阵列生成、逐样本转换、结果处理和绘图 |
| [matlab/function/](matlab/function/) | 信号生成、CDAC、比较与 SAR 逻辑、数据处理 |
| [matlab/model/](matlab/model/) | 将各模块组合成一次完整的 SAR 转换 |
| [matlab/drawing/](matlab/drawing/) | 绘制电压、开关能耗和性能曲线 |
| [matlab/tests/](matlab/tests/) | 检查单次转换和基本边界条件 |
| [docs/](docs/) | 模型说明、验证方法和选定的结果图 |

## 版本和实验

每项可独立验证的改动提交一次。需要复现的里程碑用 Git 标签标记，例如首个通过理想转换检查的版本可标为 `sar3-v0.1.0`。日常开发只保留一套 MATLAB 工作目录，避免多个版本的同名函数互相遮蔽。

每次实验的配置、原始数据和图放在本地 `runs/` 下的独立目录，记录对应提交、输入条件和随机状态。适合公开的结果图经检查后放入 `docs/figures/`，同时注明测试条件与对应版本。
