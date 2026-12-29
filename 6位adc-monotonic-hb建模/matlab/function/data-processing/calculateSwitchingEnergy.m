function [stepEnergy, totalEnergy, capEnergyP, capEnergyN,deltaQ_P,deltaQ_N] = calculateSwitchingEnergy( capArrayP, capArrayN,bottomPlateVoltageP, bottomPlateVoltageN,topPlateVoltageP,topPlateVoltageN )

  % Column 1 is the sampled state. Each following column ends one step.
  deltaBottomPlateVoltageP = diff( bottomPlateVoltageP, 1, 2 );
  deltaTopPlateVoltageP = diff( topPlateVoltageP, 1, 2 );
  deltaQ_P = capArrayP .* ( deltaBottomPlateVoltageP - deltaTopPlateVoltageP );

  deltaBottomPlateVoltageN = diff( bottomPlateVoltageN, 1, 2 );
  deltaTopPlateVoltageN = diff( topPlateVoltageN, 1, 2 );
  deltaQ_N = capArrayN .* ( deltaBottomPlateVoltageN - deltaTopPlateVoltageN );

  % Include plates that stay connected. Negative energy returns to the source.
  capEnergyP = bottomPlateVoltageP(:, 2:end) .* deltaQ_P;
  capEnergyN = bottomPlateVoltageN(:, 2:end) .* deltaQ_N;
  
  stepEnergyP = sum( capEnergyP, 1 );
  stepEnergyN = sum( capEnergyN, 1 );
  
  stepEnergy = stepEnergyP + stepEnergyN;
  totalEnergy = sum( stepEnergy );

end
