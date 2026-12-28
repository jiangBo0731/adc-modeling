function figures = plotSimulationResults( p, samples, adc, conversionResult, ...
    switchPositionHistory, topPlateVoltageP, topPlateVoltageN )

  figures.Spectrum = MakePlots( p, adc );
  figures.Reconstruction = plotVcdac( p, adc, samples );
  [figures.DNL, figures.INL, figures.Histogram] = plotCodeDensityTest( adc.DNL, adc.INL, adc.H, p.adcResolution );

  % Show the first conversion, including all trial states before comparison.
  figures.CDAC = plotCdacTransient( p, samples, conversionResult, switchPositionHistory, ...
      topPlateVoltageP, topPlateVoltageN, adc.energy, 1 );

end
