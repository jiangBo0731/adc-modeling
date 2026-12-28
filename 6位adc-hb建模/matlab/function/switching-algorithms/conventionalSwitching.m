function trial = conventionalSwitching( p, iBit, conversionResult )

  % keep decided bits and try the current bit
  trial.switchPositionP = conversionResult;
  trial.switchPositionP(iBit) = 1;

  trial.switchPositionN = ~trial.switchPositionP;

  % The P-side dummy connects to ground and the N-side dummy to Vref.
  trial.bottomPlateVoltageP = [p.vref * trial.switchPositionP; 0];
  trial.bottomPlateVoltageN = [p.vref * trial.switchPositionN; p.vref];
end
