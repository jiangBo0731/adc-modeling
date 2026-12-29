# ADC 开关算法建模进度

## 当前进度

已验证六位 [Split-Capacitor 单端模型](6位adc-split-hb建模/README.md) 和 [Conventional 全差分模型](6位adc-hb建模/README.md)。三位单端 Conventional 通过 [sar3-v0.1.0](https://github.com/jiangBo0731/adc-modeling/tree/sar3-v0.1.0) 查阅。个人建模 PPT 的只读约定见 [AGENTS.md](AGENTS.md)。

已验证 [六位单端 Energy Saving](https://github.com/jiangBo0731/adc-modeling/tree/sar6-energy-saving-single-ended)。在 Vref 为 1.2 V、单位电容为 1 fF 时，[0.4 V 单次转换](6位adc-energy-saving-hb建模/docs/figures/CDAC_single_0p4V.png) 输出 `010101`，首拍参考源净供能为 0，六步共 28.6425 fJ。64 个码中心等权均值为 26.1675 fJ/次，1024 个正弦样本均值为 24.310546875 fJ/次。

已验证[六位全差分 Monotonic](6位adc-monotonic-hb建模/docs/model.md)。图 5-8 的输入得到 `111100`。在 1.2 V 参考电压、1 fF 单位电容下，64 个码中心等权均值为 22.32 fJ/次，1024 个正弦样本均值为 20.463046875 fJ/次。见[逐拍共模与能耗核对](设计经验库/06_仿真与验证方法/经验-9031c7a8ccfe.md)。

Energy Saving 的差分改造暂时搁置。接下来按图 5-9 和图 5-10 讨论 MCS，先核对采样时下极板接 VCM 和首次比较后的双侧切换。

## 六种开关算法

依据 Albert Hsu Ting Chang 的 MIT 博士论文 *Low-Power High-Performance SAR ADC with Redundancy and Digital Background Calibration*，第 5.1.1 节，第 125–141 页。下表列出各方案的原理图与六位上极板波形。

| 方案 | 开关过程 | 上极板波形 | 先核对的动作 |
| --- | --- | --- | --- |
| Conventional | 图 5-2 | 图 5-3 | 两侧互补试探。撤回当前位和试探下一位按同一拍处理 |
| Split-Capacitor | 图 5-4 | 同图 5-3，见第 130 页 | 将 MSB 拆为可独立控制的子电容，核对相同电压轨迹下的能量差异 |
| Energy Saving | 图 5-5 | 图 5-6 | 上极板初始接参考电压，首次比较前下极板切地 |
| Monotonic | 图 5-7 | 图 5-8 | 上极板采样，首次直接比较，后续只切一侧 |
| MCS | 图 5-9 | 图 5-10 | 上极板采样，下极板初始接共模电压 |
| IMCS | 图 5-11 | 图 5-12 | 下极板采样，首次比较前切到共模电压 |

笔记中对应图 5-12 的 VCM-based 指 IMCS。桥接主子阵列和冗余分别见第 5.1.2、5.1.3 节，单独讨论。

## 验证进度与下一步

1. Conventional 已核对图 5-3。取正端输入 0.95 V、负端输入 0.05 V、参考电压 1 V，输出 `111100`。在单位电容 1 fF 下，六步合计 46.53125 fJ。见[两侧波形及逐步能耗](6位adc-hb建模/docs/verification.md)。
2. Split-Capacitor 单端模型在参考电压 1.2 V、单位电容 1 fF 时，0.4 V 输入得到 `010101`，六步合计 40.1625 fJ。64 个码中心等权均值为 37.6875 fJ/次，1024 个正弦样本均值为 35.830546875 fJ/次。见[单端验证记录](6位adc-split-hb建模/MEMORY.md)。
3. 每种方案都要记录采样初态和每次实际切换后的上下极板电压。差分模型分别记录两侧并合计净供能。若一个判决周期内有多个独立建立的状态，应分别记录。
4. 比较论文能耗时，建议遍历 64 个理想码区间的中点，按等概率取平均，统一单端或差分结构、单位电容、参考电压和计能范围。正弦输入用于动态和码密度测试，按实际样本得到的均值单独列出。
5. 图 5-15 提供六个方案的对比，表中未注明固定位数。保留论文值与六位仿真值两列。图 5-14 需要扫描位数，单个六位结果只能对应曲线上的一个点。

## MCS 能量差异待核对

按图 5-9 的三位 MCS 分支等权平均，结果为 7/8 个单位能量。式（5.7）代入三位得到 7/16。单位能量为 `C × Vref²`。实现时应核对两侧参考源的电荷变化和统计范围，保留两种结果的出处。
