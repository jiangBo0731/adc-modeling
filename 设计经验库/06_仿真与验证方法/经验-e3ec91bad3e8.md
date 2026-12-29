---
id: e3ec91bad3e8
date: '2026-12-29'
title: 六位单端 Energy Saving 逐拍供能与图中比较门限验证
tags:
- Energy Saving
- MATLAB
- SAR ADC
- 单端
- 开关能耗
- 比较器门限
category: 仿真与验证方法
status: 已仿真
---

# 六位单端 Energy Saving 逐拍供能与图中比较门限验证

## 适用条件与边界

MATLAB R2026b，六位单端模型，Vref 1.2 V，Vcm 0.6 V，单位电容 1 fF，理想开关、比较器和电容。仅统计采样完成至最后一次试探的 CDAC 参考源净供能。

## 观察与结论

首拍 10 个开关全部接地，门限为 Vcm，随后门限为 Vref。0.4 V 得 010101，接高权重为 0、16、24、20、22、21，供能为 0、17.28、7.2、1.8、1.89、0.4725 fJ，共 28.6425 fJ。64 个码中心等权均值 26.1675 fJ。1024 点正弦均值 24.310546875 fJ，6144 步全部与独立公式相符。0.4 V 例的第三拍上极板为 1.25 V，理想模型没有输入钳位。

## 下次怎么做

参考线从首拍开始画，采样列仅表示上极板预置。开关分为编号 1、2 至 6、7 至 10，末端 dummy 不计入开关。核对图中试探电压、三组状态、判决和供能时统一使用相同的样本和切换序号。单端均值不能直接充当差分论文的总供能。

## 证据来源

前期推导 c6553eb378b1。6位adc-energy-saving-hb建模/matlab/tests/testCdacHistory.m 和 6位adc-energy-saving-hb建模/runs/20261229-195701_energy_saving_cdac_final/ 下的 verify.m、matlab.log、CDAC_0p4V.png。
