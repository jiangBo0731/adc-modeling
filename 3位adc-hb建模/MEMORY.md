# 3 位 SAR ADC 项目记录

## 从哪里继续

本项目的首个归档版本为 `sar3-v0.1.0`。保留三位单端模型，作为后续改动的手算与回归基准。接下来先做六位全差分 Conventional，再依次比较其余五种算法，详见[项目总记录](../MEMORY.md)。

[顶层脚本](matlab/testbench/simConventionalSarADC.m)已完成单端转换、逐步能耗、FFT、正弦码密度分析和绘图。[接口说明](docs/model.md)记录了变量维度和能量统计范围，[验证记录](docs/verification.md)列出了手算与仿真对照。转换完成后，`processSimulationData` 统一返回 `adc`。码密度测试使用 `adc.decimalCode`。静态指标存入 `adc.DNL`、`adc.INL` 等字段，能耗存入 `adc.energy`。`plotSimulationResults` 从 `adc` 读取后处理结果，默认展示第一笔转换的 CDAC 波形。0.4 V 仅用于手算核对。

### MATLAB R2026b 模块验证

- 固定频点 571、采样频率 20 MHz、4096 点。返回 4096 × 1 的电压列向量，范围为 0 至 1.2 V，输入频率为 2.7880859375 MHz。逐点对照正弦公式通过。
- 本次测试在内存中启用随机选频，随机种子为 42。返回频点 641，采样数和波形均通过检查。配置文件保持固定频点模式。
- 理想步长为 0.15 V，理想阵列依次为 4、2、1、1 fF，总电容为 8 fF。失配分支通过一次输出形状、正值和有限性检查。
- 本地实验 `runs/20261227-204417_processing/` 中，0.4 V 输出 `010`，参考源供能 7.38 fJ。默认正弦输入平均 6.1798 fJ/次，八个码等权平均 6.30 fJ/次。两种平均值对应不同的输入分布。
- 绘图实验 `runs/20261227-205939_plots/` 中，七张正弦测试图在 `figures/`，其中 `CDAC.png` 用第 3771 个样本 0.39960 V。另用 0.40000 V 单独验证，图为 `CDAC_400mV.png`。采样结束与三次试探按步骤绘制，未引入建立时间。
- 实验 `runs/20261228-111238_conventional_switching/` 核对了开关函数和比较器极性。理想组 4096 个样本的最终码、试探码、极板电压与逐步能量均与拆分前一致。含失配、失调和噪声的 4096 个样本按新极性独立核算，逐位吻合。
- 实验 `runs/20261228-120554_matrix_outputs/` 恢复并验证了 `conventionalSarADC` 的四个独立输出。顶层用 `nan` 预分配四组数值数组，单次试探继续使用 `trial` 结构体。4096 个样本和第 1、100、4096 次转换的图形数据均与原版一致。
- 实验 `runs/20261228-121933_adc_results/` 验证了后处理单输出接口。4096 个样本的转换记录、`adc` 各项结果和七张图的数据均与上一版一致。
- 实验 `runs/20261228-154636_simple_switching_energy/` 核对了简化后的能耗统计和六张图。4096 次转换的逐步能耗和总能耗与上版一致，平均为 6.1798 fJ/次。
- 归档实验 `runs/20261228-161000_sar3_v0_1_0/` 从 Git 待提交内容提取全部 29 个 MATLAB 文件，独立运行顶层和 `testCdacHistory`。4096 个样本的数字码和三步能耗均符合手算预期，六个图窗和代码检查通过。0.40 V 输入得到 `010`，三步合计 7.38 fJ。正弦平均 6.1798 fJ/次，八个区间中点等权平均 6.30 fJ/次。

## 已确定的选择

| 事项 | 决定 | 原因 |
| --- | --- | --- |
| 首个模型 | 3 位、单端、Conventional 切换 | 一次转换只有三次判决，便于逐步手算 |
| 参考范围 | 单端输入 0 至 1.2 V，共模电压 0.6 V | 输入跨度为 1.2 V，理想步长为 0.15 V |
| 电容 | 直接使用单位电容 1 fF，先关闭失配 | 先检查理想权重和电荷守恒 |
| 输入 | 同一组正弦转换结果用于频谱和正弦码密度分析 | 避免两项分析使用不同的器件实例或输入条件 |
| 能耗 | 转换模型记录物理状态，后处理计算电荷变化与能量 | 后续可以用同一组状态复核不同统计方式 |

## 旧代码复用线索

| 参考版本 | 函数 | 整合时检查 |
| --- | --- | --- |
| SAR ADC 仿真 Version 4 | `genSineWave`、`genToneBin`、`samplesGenFreqCtrl` | 保持实际频点编号和采样列向量两个输出 |
| CR-SAR ADC 电容阵列 Version 3 | `synthesizeCapArray` | 使用 `enableMismatch` 的单阵列版本，末尾包含 dummy |
| CR-SAR ADC 电容阵列 Version 3 | `processAdcData`、`runCodeDensityTest` | 最高位在前，转换成十进制列向量后交给码密度分析。五个静态分析文件均原样复用 |
| CR-SAR ADC 电容阵列 Version 3 | `MakePlots`、`plotVcdac`、`plotCodeDensityTest` | 沿用调用方式，返回图窗句柄。重建电压和 `plotCdacTransient` 的逐步上极板电压分开显示 |

旧差分配置也可能算出 0.15 V 的步长。检查时要同时确认 `p.vref = 1.2`、`p.vcm = 0.6` 和单端满量程定义。建模演示稿中的正负侧表格仍是早期模板，本阶段只用一组电容。

## 后处理约定

1. `conventionalSarADC` 依次返回 `conversionResult`、`switchPositionHistory`、`topPlateVoltage` 和 `bottomPlateVoltage`。每次比较前，`conventionalSwitching` 返回本次的 `trial.switchPosition` 和 `trial.bottomPlateVoltage`。比较器正端接 Vcm，负端接 CDAC 上极板，判决值等于零时输出 1。输出位写入 `conversionResult(iBit)`。
2. `cDAC` 根据采样初态和当前下极板电压计算上极板电压。`processSwitchingEnergy` 逐样本调用 `calculateSwitchingEnergy`，按相邻两列计算每步净能量，统计到最低位比较前。保留逐步能耗、总能耗及各自的样本平均值，用同一组输入比较开关算法。不再分电源统计。保留 `processEnergyByCode` 和 `plotSwitchingEnergy`，暂不调用。
3. 旧版基线实验 `runs/20261227-204145_original_processing/` 复现了频点 2 被清零的问题。当前 `processAdcData` 在加窗前减均值，只清零直流点，已复查频点 2、3 和 571。
4. 频谱和 SNDR 直接使用 Delta Sigma Toolbox 的 `dbv`、`figureMagic`、`calculateSNR`。本机 Mixed-Signal Blockset 附带同版 `dbv` 和 `calculateSNR`，保留默认搜索顺序即可。

后续记录只在方案或验证结论变化时补充，附上版本、测试条件、结果位置和遗留问题。
