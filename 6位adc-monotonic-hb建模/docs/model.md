# 六位全差分 Monotonic CDAC 的逐拍数据

在本工程的 [matlab/testbench](../matlab/testbench/) 目录运行 [simMonotonicSarADC](../matlab/testbench/simMonotonicSarADC.m)。顶层默认显示第一个采样点。要看同一次仿真中任一采样点，可在运行后修改下面的 `k`，取值从 1 到 `p.fftLen`。

```matlab
k = 100;
figures.CDAC = plotCdacTransient( p, samples, adc, conversionResult, ...
    switchPositionHistoryP, switchPositionHistoryN, topPlateVoltageP, topPlateVoltageN, k );
```

## 第 k 次转换、第 i 次比较

| 物理量 | MATLAB 变量 | 单位或顺序 |
| --- | --- | --- |
| 两侧的开关位置 | `switchPositionHistoryP(:,i,k)`、`switchPositionHistoryN(:,i,k)` | 16C、8C、4C、2C、1C，1 接 Vref，0 接地 |
| 下极板电压 | `bottomPlateVoltageP(:,i+1,k)`、`bottomPlateVoltageN(:,i+1,k)` | V，末行是保持接 Vref 的 dummy |
| 上极板电压 | `topPlateVoltageP(k,i+1)`、`topPlateVoltageN(k,i+1)` | V，分别是比较器正、负端 |
| 共模电压 | `adc.commonModeVoltage(k,i+1)` | V，等于两侧上极板电压的平均值 |
| 比较结果 | `conversionResult(k,i)` | 从 MSB 到 LSB |
| 进入本次比较前的参考源净供能 | `adc.energy.stepEnergy(k,i)` | J，P、N 两侧合计 |
| 整次转换的参考源净供能 | `adc.energy.totalEnergy(k)` | J，不计复位 |

[processSimulationData](../matlab/function/data-processing/processSimulationData.m) 保存采样态和六次比较前的实际共模。电压矩阵第 1 列是采样态，第 2 列是第一次比较前的状态。第一次直接比较，电压保持不变，首步能量为零。图中的开关位置对应本次判决之前，判决结果决定下一列哪个开关切地。第六次判决结束后没有额外切换。

## MATLAB 验证

- [testCdacHistory](../matlab/tests/testCdacHistory.m) 检查论文图 5-8 的输入和 64 个码中心。参考电压 1 V、单位电容 1 fF 时，[论文输入的波形](figures/CDAC_Fig5-8.png) 对应输出 `111100`，总能量 11.59375 fJ。
- 默认 1.2 V 参考、1 fF 单位电容下，1024 次正弦采样的平均能量为 20.463046875 fJ/次。64 个码中心按等概率加权为 15.5 × Cu × Vref²，换算为 22.32 fJ/次。两者使用不同的输入分布。
- [1% 电容失配示例](figures/CDAC_mismatch_100.png) 显示第 100 个样本。验证仅在脚本内打开失配，未改默认配置。

本地验证编号为 `20261229-222845_monotonic_plot` 和 `20261229-223019_monotonic_paper_mismatch`，各自的 `runs/` 子目录保存当次源码、参数、数据和日志。
