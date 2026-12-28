function [conversionResult, switchPositionHistory, topPlateVoltageP,topPlateVoltageN, bottomPlateVoltageP,bottomPlateVoltageN] = conventionalSarADC( adcVin,adcVip, p, capArrayP, capArrayN,offsetVoltage )

  % initialization
  conversionResult = zeros( p.adcResolution, 1 );

  % allocate storage for conversion data
  switchPositionHistory = nan( p.nCap, p.adcResolution );

  bottomPlateVoltageP = nan( numel( capArrayP ), p.adcResolution + 1 );
  topPlateVoltageP = nan( 1, p.adcResolution + 1 );

  bottomPlateVoltageN = nan( numel( capArrayN ), p.adcResolution + 1 );
  topPlateVoltageN = nan( 1, p.adcResolution + 1 );

  % sampling
  bottomPlateVoltageP(:, 1) = adcVip;
  bottomPlateVoltageN(:, 1) = adcVin;
  topPlateVoltageP(1) = p.vcm;
  topPlateVoltageN(1) = p.vcm;

% successive approximation
  for iBit = 1 : p.adcResolution

    % Set the trial switches and calculate the CDAC output.
    trial = conventionalSwitching( p, iBit, conversionResult );
    dacOutP = cDAC( capArrayP, bottomPlateVoltageP(:, 1), topPlateVoltageP(1), trial.bottomPlateVoltageP );
    dacOutN = cDAC( capArrayN, bottomPlateVoltageN(:, 1), topPlateVoltageN(1), trial.bottomPlateVoltageN );


    % Record the physical state before the comparator decision.
    switchPositionHistory(:, iBit) = trial.switchPositionP;
    bottomPlateVoltageP(:, iBit + 1) = trial.bottomPlateVoltageP;
    bottomPlateVoltageN(:, iBit + 1) = trial.bottomPlateVoltageN;
    topPlateVoltageP(iBit + 1) = dacOutP;
    topPlateVoltageN(iBit + 1) = dacOutN;

    % Bottom-plate sampling inverts the input polarity, so compare dacOutN (+) with dacOutP (-).
    conversionResult(iBit) = comparator( dacOutN, dacOutP, offsetVoltage, p );

  end

end
