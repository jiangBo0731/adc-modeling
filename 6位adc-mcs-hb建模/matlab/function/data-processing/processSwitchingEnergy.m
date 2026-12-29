function energy = processSwitchingEnergy( capArrayP, capArrayN, ...
    bottomPlateVoltageP, bottomPlateVoltageN, topPlateVoltageP, topPlateVoltageN )

  % Consecutive voltage states define the switching steps.
  nSamples = size( topPlateVoltageP, 1 );
  nSteps = size( topPlateVoltageP, 2 ) - 1;
  energy.stepEnergy = nan( nSamples, nSteps );
  energy.totalEnergy = nan( nSamples, 1 );

  % calculateSwitchingEnergy already sums both arrays for each step.
  for iSample = 1 : nSamples
    [energy.stepEnergy(iSample, :), energy.totalEnergy(iSample)] = ...
        calculateSwitchingEnergy( capArrayP, capArrayN, ...
            bottomPlateVoltageP(:, :, iSample), bottomPlateVoltageN(:, :, iSample), ...
            topPlateVoltageP(iSample, :), topPlateVoltageN(iSample, :) );
  end

  % Average each step and the conversion total over all samples (J).
  energy.meanStepEnergy = mean( energy.stepEnergy, 1 );
  energy.meanEnergy = mean( energy.totalEnergy );

end
