function trial = splitCapacitorSwitching( p, iBit, conversionResult, switchPosition )

% Keep the previous switch positions
trial.switchPosition = switchPosition;

if iBit == 1

    % Connect the MSB subarray to Vref
    trial.switchPosition(1:p.adcResolution) = 1;

else

    % Update the switches based on the previous decision
    if conversionResult(iBit - 1) == 1

        % Up transition
        trial.switchPosition(iBit - 1 + p.adcResolution) = 1;

    else

        % Down transition
        trial.switchPosition(iBit - 1) = 0;

    end

end

% Calculate the bottom plate voltages and ground the dummy
trial.bottomPlateVoltage = [p.vref * trial.switchPosition; 0];

end