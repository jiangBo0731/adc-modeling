function adc = processAdcData( conversionResult, p, samples )

  adc.fBin = samples.toneBin;

  % Offset binary, MSB first. Code zero represents -Vref and midscale is 0 V.
  weights = 2 .^ ( p.adcResolution - 1 : -1 : 0 ).';
  adc.decimalCode = conversionResult * weights;
  adc.vCdac = adc.decimalCode * p.LSBIdeal - p.vref;

  % Remove DC before windowing so that low-frequency tones are preserved.
  vAc = adc.vCdac - mean( adc.vCdac );
  fullScale = p.vref;  % Peak amplitude of Vip - Vin (V).
  if p.isWindowOn
    adc.NBW = sum( p.windowHann.^2 ) / sum( p.windowHann )^2;
    adc.psd = fft( p.windowHann .* vAc ) / sum( p.windowHann ) * 2 / fullScale;
  else
    adc.NBW = 1 / p.fftLen;
    adc.psd = fft( vAc ) / p.fftLen * 2 / fullScale;
  end
  adc.psd(1) = 0;

  % Delta Sigma Toolbox expects bin zero at index 1. Keep all harmonics.
  inband = adc.psd( 1 : floor( p.fftLen / 2 ) + 1 );
  halfWidth = ( p.numberOfBin - 1 ) / 2;
  adc.SNDR = calculateSNR( inband, adc.fBin, halfWidth );
  adc.ENOB = ( adc.SNDR - 1.76 ) / 6.02;
end
