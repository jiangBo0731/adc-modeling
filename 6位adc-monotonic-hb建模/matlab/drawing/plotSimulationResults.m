function figures = plotSimulationResults( p, samples, adc, conversionResult, ...
    switchPositionHistoryP, switchPositionHistoryN, topPlateVoltageP, topPlateVoltageN )

  figures.Spectrum = MakePlots( p, adc );
  figures.Reconstruction = plotVcdac( p, adc, samples );
  [figures.DNL, figures.INL, figures.Histogram] = plotCodeDensityTest( adc.DNL, adc.INL, adc.H, p.adcResolution );

  % Show both arrays for the first conversion.
  figures.CDAC = plotCdacTransient( p, samples, adc, conversionResult, ...
      switchPositionHistoryP, switchPositionHistoryN, topPlateVoltageP, topPlateVoltageN, 1 );

end
