function capArray = synthesizeCapArray( p )

% Generate the nominal weights of one subarray
arrayExponent = [p.adcResolution - 3 : -1 : 0, 0];
subCapWeight = p.adcRadix .^ arrayExponent;

% Combine the MSB subarray and the original lower-bit subarray
capWeight = [p.adcRadix^(p.adcResolution - 1), subCapWeight, subCapWeight];

% Capacitor mismatch
if p.enableMismatch
    capWeightWithMismatch = normrnd( capWeight, p.mismatchStd .* sqrt( capWeight ) );
    capArray = p.unitCu * capWeightWithMismatch;
else
    capArray = p.unitCu * capWeight;
end

capArray = capArray(:);

end