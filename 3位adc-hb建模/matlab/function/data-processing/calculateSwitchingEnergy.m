function [stepEnergy, totalEnergy, capEnergy, deltaQ] = calculateSwitchingEnergy( capArray, bottomPlateVoltage, topPlateVoltage )

  % Column 1 is the sampled state. Each following column ends one step.
  deltaBottomPlateVoltage = diff( bottomPlateVoltage, 1, 2 );
  deltaTopPlateVoltage = diff( topPlateVoltage, 1, 2 );
  deltaQ = capArray .* ( deltaBottomPlateVoltage - deltaTopPlateVoltage );

  % Include plates that stay connected. Negative energy returns to the source.
  capEnergy = bottomPlateVoltage(:, 2:end) .* deltaQ;
  stepEnergy = sum( capEnergy, 1 );
  totalEnergy = sum( stepEnergy );

end
