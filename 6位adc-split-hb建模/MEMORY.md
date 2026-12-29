# Split-Capacitor 建模进度

本工程使用独立目录 `6位adc-split-hb建模/`。同级的 `6位adc-hb建模/` 是已经验证的 Conventional 模型。两套工程共用建模任务的 Git 仓库，分别维护各自的文件。

## 当前状态

当前为六位单端 Split-Capacitor。保留用户写的 `synthesizeCapArray`、`splitCapacitorSwitching`、`calculateSwitchingEnergy` 和通用的 `cDAC`。单次转换入口是 `splitCapacitorSarADC(adcIn, p, capArray, offsetVoltage)`，返回数字位、开关历史、上极板电压和下极板电压。

逐位循环外初始化开关向量。第一拍接高 MSB 六组，接低五组和 dummy。后五拍沿用上一拍的状态，每次只切一组。比较器正端接 Vcm。开关矩阵为 11×6，电压矩阵包括采样列。第六次判决只写输出码。0.4 V 输入的输出码为 `010101`，六步合计 40.1625 fJ。

顶层通过 `processSimulationData` 返回 `adc`，通过 `plotSimulationResults` 返回六个图窗。输入用 `samples.adcIn`。按输出码分组的函数暂不调用。单端重建电压取码区间下沿，频谱和正弦码密度的峰值取 Vref/2。

已在 MATLAB R2026b 完成顶层验证。1024 个正弦样本的能量均值为 35.830546875 fJ/次，64 个码中心等权均值为 37.6875 fJ/次。前者随输入分布变化。详见本机 `runs/20261229-172521_split_single_complete/run.md` 和[模型说明](README.md)。

## 历史基线

最初复制 Conventional 版本 `1179abd` 的 29 个 MATLAB 文件。本工程的实验放在自己的 `runs/` 下。

本地实验 `runs/20261229-104535_conventional_baseline/` 已验证完整副本。29 个文件均解析到本工程，代码检查与 `testCdacHistory` 通过。1024 次转换的数字码、电压、开关记录和 6144 步能耗均与原 Conventional 记录一致，六个图窗均能生成。
