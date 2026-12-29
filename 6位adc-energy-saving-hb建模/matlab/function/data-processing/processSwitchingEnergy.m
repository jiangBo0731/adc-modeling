function energy = processSwitchingEnergy( capArray, bottomPlateVoltage, topPlateVoltage )

  % Consecutive voltage states define the switching steps.
  nSamples = size( topPlateVoltage, 1 );
  nSteps = size( topPlateVoltage, 2 ) - 1;
  energy.stepEnergy = nan( nSamples, nSteps );
  energy.totalEnergy = nan( nSamples, 1 );

  % Each row stores the step energies and total for one conversion.
  for iSample = 1 : nSamples
    [energy.stepEnergy(iSample, :), energy.totalEnergy(iSample)] = ...
        calculateSwitchingEnergy( capArray, bottomPlateVoltage(:, :, iSample), topPlateVoltage(iSample, :) );
  end

  % Average each step and the conversion total over all samples (J).
  energy.meanStepEnergy = mean( energy.stepEnergy, 1 );
  energy.meanEnergy = mean( energy.totalEnergy );

end
