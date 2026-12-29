function [conversionResult, switchPositionHistory, topPlateVoltage, bottomPlateVoltage] = energySavingSarADC( adcIn, p, capArray, offsetVoltage )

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
  topPlateVoltage(1) = p.vref;

  % successive approximation
  for iBit = 1 : p.adcResolution

    % Keep the updated switch positions for the next comparison.
    trial = energySavingSwitching( p, iBit, conversionResult, switchPosition );
    switchPosition = trial.switchPosition;
    dacOut = cDAC( capArray, bottomPlateVoltage(:, 1), topPlateVoltage(1), trial.bottomPlateVoltage );

    % Record the physical state before the comparator decision.
    switchPositionHistory(:, iBit) = switchPosition;
    bottomPlateVoltage(:, iBit + 1) = trial.bottomPlateVoltage;
    topPlateVoltage(iBit + 1) = dacOut;

    % Compare against Vcm for the first bit and Vref for the remaining bits.
    if iBit == 1
    conversionResult(iBit) = comparator( p.vcm, dacOut, offsetVoltage, p );
    else
    conversionResult(iBit) = comparator( p.vref, dacOut, offsetVoltage, p ); 
    end

  end

end
