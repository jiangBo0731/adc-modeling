function [H, V0_hat, Vtrans, DNL, INL] = runCodeDensityTest(codes, p)
   

    H           = buildHistogram(codes, p.adcResolution);
    V0_hat      = calcOffset(H, p.adcResolution, p.vcm);
    Vtrans      = calcVtrans(H);
    [DNL, INL]  = calcNonlinearity(Vtrans, p.adcResolution);
end