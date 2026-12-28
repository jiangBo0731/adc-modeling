function capArray = synthesizeCapArray(p)

 arrayExponent =  [p.nCap - 1 : -1 : 0, 0]; 
 capWeight =  p.adcRadix .^ arrayExponent;
 
 if p.enableMismatch
         capWeightWithMismatch = normrnd(capWeight, p.mismatchStd .* sqrt(capWeight));
         capArray = p.unitCu * capWeightWithMismatch ;     
 else       
         capArray = p.unitCu * capWeight;     
 end


    capArray = capArray(:);
end