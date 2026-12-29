function capArray = synthesizeCapArray( p )

% Generate the nominal weights of one subarray
arrayExponent = [p.adcResolution - 2 : -1 : 0, 0];
subCapWeight = p.adcRadix .^ arrayExponent;

% Combine the MSB subarray and the original lower-bit subarray
capWeight = [subCapWeight, subCapWeight];

% Capacitor mismatch
if p.enableMismatch
    capWeightWithMismatch = normrnd( capWeight, p.mismatchStd .* sqrt( capWeight ) );
    capArray = p.unitCu * capWeightWithMismatch;
else
    capArray = p.unitCu * capWeight;
end

capArray = capArray(:);

end