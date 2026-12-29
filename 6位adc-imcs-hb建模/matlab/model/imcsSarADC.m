function [conversionResult, switchPositionHistoryP,switchPositionHistoryN, topPlateVoltageP,topPlateVoltageN, bottomPlateVoltageP,bottomPlateVoltageN] = imcsSarADC( adcVin,adcVip, p, capArrayP, capArrayN,offsetVoltage )

  % initialization
  conversionResult = zeros( p.adcResolution, 1 );

  switchPositionP = ones( p.nCap, 1 );
  switchPositionN = ones( p.nCap, 1 );

  % allocate storage for conversion data
  switchPositionHistoryP = nan( p.nCap, p.adcResolution );
  switchPositionHistoryN = nan( p.nCap, p.adcResolution );

  bottomPlateVoltageP = nan( numel( capArrayP ), p.adcResolution + 1 );
  topPlateVoltageP = nan( 1, p.adcResolution + 1 );

  bottomPlateVoltageN = nan( numel( capArrayN ), p.adcResolution + 1 );
  topPlateVoltageN = nan( 1, p.adcResolution + 1 );

  % Sample Vip and Vin on the bottom plates while both top plates are at Vcm.
  bottomPlateVoltageP(:, 1) = adcVip;
  bottomPlateVoltageN(:, 1) = adcVin;
  topPlateVoltageP(1) = p.vcm;
  topPlateVoltageN(1) = p.vcm;

  % successive approximation
  for iBit = 1 : p.adcResolution

    % Move all bottom plates to Vcm for bit 1, then switch one pair per comparison.
    trial = imcsSwitching( p, iBit, conversionResult, switchPositionP, switchPositionN );
    dacOutP = cDAC( capArrayP, bottomPlateVoltageP(:, 1), topPlateVoltageP(1), trial.bottomPlateVoltageP );
    dacOutN = cDAC( capArrayN, bottomPlateVoltageN(:, 1), topPlateVoltageN(1), trial.bottomPlateVoltageN );

    % Keep both arrays' switch positions for the next comparison.
    switchPositionP = trial.switchPositionP;
    switchPositionN = trial.switchPositionN;

    % Record the physical state before the comparator decision.
    switchPositionHistoryP(:, iBit) = switchPositionP;
    switchPositionHistoryN(:, iBit) = switchPositionN;

    bottomPlateVoltageP(:, iBit + 1) = trial.bottomPlateVoltageP;
    bottomPlateVoltageN(:, iBit + 1) = trial.bottomPlateVoltageN;
    topPlateVoltageP(iBit + 1) = dacOutP;
    topPlateVoltageN(iBit + 1) = dacOutN;

    % Bottom-plate sampling inverts polarity. Compare dacOutN (+) with dacOutP (-).
    conversionResult(iBit) = comparator( dacOutN, dacOutP, offsetVoltage, p );
  end

end
