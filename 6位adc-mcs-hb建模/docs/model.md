# 六位全差分 MCS SAR ADC

在本工程的 [matlab/testbench](../matlab/testbench/) 目录运行以下两条 MATLAB 命令。顶层显示正弦输入的第一次转换，测试单独检查 Chang 论文图 5-10 的输入和全部 64 个码中心。

```matlab
simMcsSarADC
testCdacHistory
```

## 怎样读一次转换

![图 5-10 输入下的 MCS 上极板电压、开关状态、判决与双侧净供能](figures/CDAC_Fig5-10.png)

图中取 Vip = 0.95 V、Vin = 0.05 V、Vref = 1 V、Vcm = 0.5 V、Cu = 1 fF。输出为 `111100`，六次比较前的参考源净供能依次为 0、4、1、0.25、0.0625、0.953125 fJ，合计 6.265625 fJ。

每侧五位开关状态按 16C、8C、4C、2C、1C 排列。0 接地，1 接 Vcm，2 接 Vref，编码要求 Vref = 2 Vcm。额外的 1C dummy 始终接 Vcm。

采样时上极板接输入，下极板全接 Vcm。第一次直接比较。图中第一位判为 1，因此第二次比较前 P 侧的 16C 切地，N 侧的 16C 切到 Vref。P 侧上极板从 0.95 V 降到 0.70 V，N 侧从 0.05 V 升到 0.30 V。第五位判为 0，因此第六次比较前反向切换 1C。末位判决后结束计能。

| 第 k 个样本、第 i 次比较 | MATLAB 变量 |
| --- | --- |
| 比较前的开关状态 | `switchPositionHistoryP(:,i,k)`、`switchPositionHistoryN(:,i,k)` |
| 下极板电压，末行是 dummy | `bottomPlateVoltageP(:,i+1,k)`、`bottomPlateVoltageN(:,i+1,k)` |
| 上极板电压 | `topPlateVoltageP(k,i+1)`、`topPlateVoltageN(k,i+1)` |
| 共模电压与判决 | `adc.commonModeVoltage(k,i+1)`、`conversionResult(k,i)` |
| 本步和整次净供能，单位 J | `adc.energy.stepEnergy(k,i)`、`adc.energy.totalEnergy(k)` |

## 参考源净供能

[能量函数](../matlab/function/data-processing/calculateSwitchingEnergy.m) 对每颗电容计算 `ΔQ = C × (ΔV下 − ΔV上)`，再用切换后的下极板电压乘以 ΔQ，合计两侧所有电容。原来已经接在参考源上的电容同样参与计算。储存在电容中的能量计入供能，回流到电源的能量按负值计入。时间范围从采样结束到第六次比较，不含复位。

默认 Vref 为 1.2 V，Vcm 为 0.6 V，Cu 为 1 fF。关闭失配、噪声和失调时，[64 个码中心等权测试](../matlab/tests/testCdacHistory.m) 得到平均净供能 14.6475 fJ/次。顶层按 1024 个正弦样本取平均，得到 12.790546875 fJ/次。正弦样本分布在两端的比例更高。

Chang 论文第 126 页式（5.1）和（5.2）给出的单步电源供能与上述算法等价。按第 136 页图 5-9，三位 MCS 首步为零，第二步为 1/2，第三步等概率为 1/8 或 5/8，合计平均 7/8。式（5.7）代入三位为 7/16。以上单位为 Cu × Vref²。原文没有解释两者的差异。
