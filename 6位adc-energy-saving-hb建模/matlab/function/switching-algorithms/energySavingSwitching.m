function trial = energySavingSwitching( p, iBit, conversionResult, switchPosition )

% Define the switch indices of each capacitor group
msbSwitch = 1;
splitSwitch = 2 : 6;
lowerSwitch = 7 : 10;

% Keep the previous switch positions
trial.switchPosition = switchPosition;

if iBit == 1

    % Connect all bottom plates to ground
    trial.switchPosition(:) = 0;

elseif iBit == 2

    % Connect the split subarray to Vref
    trial.switchPosition(splitSwitch) = 1;

    % Set the MSB capacitor according to the first decision
    trial.switchPosition(msbSwitch) = conversionResult(1);

elseif conversionResult(iBit - 1) == 1

    % Up transition
    trial.switchPosition(lowerSwitch(iBit - 2)) = 1;

else

    % Down transition
    trial.switchPosition(splitSwitch(iBit - 2)) = 0;

end

% Calculate the bottom plate voltages and ground the dummy
trial.bottomPlateVoltage = [p.vref * trial.switchPosition; 0];

end