function [conversionResult, switchPositionHistoryP,switchPositionHistoryN, topPlateVoltageP,topPlateVoltageN, bottomPlateVoltageP,bottomPlateVoltageN] = mcsSarADC( adcVin,adcVip, p, capArrayP, capArrayN,offsetVoltage )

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

  % Sample Vip and Vin on the top plates with all bottom plates at Vcm.
  bottomPlateVoltageP(:, 1) = p.vcm;
  bottomPlateVoltageN(:, 1) = p.vcm;
  topPlateVoltageP(1) = adcVip;
  topPlateVoltageN(1) = adcVin;

  % successive approximation
  for iBit = 1 : p.adcResolution

    % Compare the sample first. Then switch one capacitor per side before each comparison.
    trial = mcsSwitching( p, iBit, conversionResult, switchPositionP, switchPositionN );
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

    % Top-plate sampling preserves polarity. Compare dacOutP (+) with dacOutN (-).
    conversionResult(iBit) = comparator( dacOutP, dacOutN, offsetVoltage, p );

  end

end
