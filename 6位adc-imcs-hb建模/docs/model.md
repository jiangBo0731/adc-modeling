# 六位全差分 IMCS SAR ADC

在 [matlab/testbench](../matlab/testbench/) 目录运行以下命令。顶层默认显示第一个正弦样本的转换过程。[测试函数](../matlab/tests/testCdacHistory.m) 另用 Chang 论文图 5-12 的输入和 64 个理想码区间的中点核对结果。

```matlab
simImcsSarADC
testCdacHistory
```

## 从采样到首次判决

采样时，两侧上极板均接 Vcm，所有下极板分别接 Vip 和 Vin，包括 dummy。上极板浮空后，两侧下极板全部切到 Vcm。理想阵列中每侧的上下极板同步移动相同的电压，电容两端电压不变，所以这一步虽然有开关动作，参考源净供能为零。

| 时刻 | P 侧上极板 | N 侧上极板 |
| --- | --- | --- |
| 采样结束 | Vcm | Vcm |
| 首次比较前 | 2Vcm − Vip | 2Vcm − Vin |

此时 N 侧上极板减 P 侧上极板等于 Vip − Vin。因此 [imcsSarADC](../matlab/model/imcsSarADC.m) 将 N 侧接比较器正端，P 侧接负端。[imcsSwitching](../matlab/function/switching-algorithms/imcsSwitching.m) 在判为 1 后将下一对电容的 P 侧切到 Vref、N 侧切到地，判为 0 时反向切换。最后一位只判决，不追加切换。

## 图 5-12 的六次比较

![IMCS 两侧上极板波形、开关状态、逐位判决与参考源净供能](figures/CDAC_Fig5-12.png)

取 Vip = 0.95 V、Vin = 0.05 V、Vref = 1 V、Vcm = 0.5 V、Cu = 1 fF。首次比较前 P 侧为 0.05 V，N 侧为 0.95 V。第一位判为 1 后，第二次比较前两侧分别为 0.30 V 和 0.70 V。最终输出 `111100`，六步净供能为 0、4、1、0.25、0.0625、0.953125 fJ，合计 6.265625 fJ。

开关状态按 16C、8C、4C、2C、1C 排列。0、1、2 分别接地、Vcm 和 Vref，要求 Vref = 2Vcm。dummy 在比较期间保持接 Vcm。第 i 次比较对应开关记录的第 i 列和极板电压记录的第 i+1 列，电压第 1 列单独保存采样态。

## 默认配置下的平均净供能

用 1.2 V 参考电压、0.6 V 共模电压、1 fF 单位电容，关闭失配、失调和噪声。从采样结束到最后一次比较，[能量函数](../matlab/function/data-processing/calculateSwitchingEnergy.m) 合计两侧每颗电容下极板末态电压乘以该极板的电荷变化，不含下一次采样复位。

| 输入分布 | 平均净供能 |
| --- | ---: |
| 64 个码中心等概率 | 14.6475 fJ/次 |
| 1024 个正弦采样点，FFT 频点 31 | 12.790546875 fJ/次 |

对相同的理想差分正弦输入，IMCS 在比较时的 P、N 两侧电压轨迹与 [MCS](../../6位adc-mcs-hb建模/docs/model.md) 的 N、P 两侧对应。两侧合计的逐步净供能相同。
