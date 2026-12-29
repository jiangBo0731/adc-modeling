function [conversionResult, switchPositionHistory, topPlateVoltage, bottomPlateVoltage] = splitCapacitorSarADC( adcIn, p, capArray, offsetVoltage )

  % initialization
  conversionResult = zeros( p.adcResolution, 1 );

  % allocate storage for conversion data
  switchPositionHistory = nan( p.nCap, p.adcResolution );
  bottomPlateVoltage = nan( numel( capArray ), p.adcResolution + 1 );
  topPlateVoltage = nan( 1, p.adcResolution + 1 );

  % Initialize the switch positions
  switchPosition = zeros( p.nCap, 1 );

  % sampling
  bottomPlateVoltage(:, 1) = adcIn;
  topPlateVoltage(1) = p.vcm;

  % successive approximation
  for iBit = 1 : p.adcResolution

    % Keep the updated switch positions for the next comparison.
    trial = splitCapacitorSwitching( p, iBit, conversionResult, switchPosition );
    switchPosition = trial.switchPosition;
    dacOut = cDAC( capArray, bottomPlateVoltage(:, 1), topPlateVoltage(1), trial.bottomPlateVoltage );

    % Record the physical state before the comparator decision.
    switchPositionHistory(:, iBit) = switchPosition;
    bottomPlateVoltage(:, iBit + 1) = trial.bottomPlateVoltage;
    topPlateVoltage(iBit + 1) = dacOut;

    % With Vcm on the positive input, the decision is the output bit.
    conversionResult(iBit) = comparator( p.vcm, dacOut, offsetVoltage, p );

  end

end
