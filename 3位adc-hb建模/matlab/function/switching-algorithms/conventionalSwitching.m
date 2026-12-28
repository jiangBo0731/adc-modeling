function trial = conventionalSwitching( p, iBit, conversionResult )

  % keep decided bits and try the current bit
  trial.switchPosition = conversionResult;
  trial.switchPosition(iBit) = 1;

  % connect the bit capacitors to Vref or ground and ground the dummy
  trial.bottomPlateVoltage = [p.vref * trial.switchPosition; 0];

end
