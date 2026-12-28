function figures = plotSimulationResults( p, samples, adc, conversionResult, switchPositionHistory, topPlateVoltage )

  figures.Spectrum = MakePlots( p, adc );
  figures.Reconstruction = plotVcdac( p, adc, samples );
  [figures.DNL, figures.INL, figures.Histogram] = plotCodeDensityTest( adc.DNL, adc.INL, adc.H, p.adcResolution );

  % Show the first conversion, including all trial states before comparison.
  figures.CDAC = plotCdacTransient( p, samples, conversionResult, switchPositionHistory, topPlateVoltage, adc.energy, 1 );

end
