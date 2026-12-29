function adc = processSimulationData( p, samples, capArrayP, capArrayN, conversionResult, ...
    bottomPlateVoltageP, bottomPlateVoltageN, topPlateVoltageP, topPlateVoltageN )

  %% dynamic performance and output codes
  adc = processAdcData( conversionResult, p, samples );

  %% top-plate common mode at sampling and before each comparison (V)
  adc.commonModeVoltage = ( topPlateVoltageP + topPlateVoltageN ) / 2;

  %% switching energy per conversion
  adc.energy = processSwitchingEnergy( capArrayP, capArrayN, ...
      bottomPlateVoltageP, bottomPlateVoltageN, topPlateVoltageP, topPlateVoltageN );
  fprintf( 'Mean switching energy = %.4f fJ/conversion\n', adc.energy.meanEnergy * 1e15 );

  %% static performance from the same output codes
  [adc.H, adc.V0_hat, adc.Vtrans, adc.DNL, adc.INL] = runCodeDensityTest( adc.decimalCode, p );
  fprintf( 'SNDR = %.3f dB, ENOB = %.3f bits\n', adc.SNDR, adc.ENOB );

end
