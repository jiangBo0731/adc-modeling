function [H, V0_hat, Vtrans, DNL, INL] = runCodeDensityTest( codes, p )

  H = buildHistogram( codes, p.adcResolution );
  V0_hat = calcOffset( H, p.adcResolution, p.vref / 2 ); % Single-ended sine amplitude (V)

  % Transition levels are normalized to the sine amplitude about Vcm.
  Vtrans = calcVtrans( H );
  [DNL, INL] = calcNonlinearity( Vtrans, p.adcResolution );

end
