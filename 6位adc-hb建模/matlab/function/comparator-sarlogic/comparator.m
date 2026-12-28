function compOut = comparator( vip, vin, offsetVoltage, p )

  noiseVoltage = p.compNoiseSigma * randn;
  decisionValue = vip - vin - offsetVoltage - noiseVoltage;

  % Keep the trial bit when the decision is exactly at the threshold.
  compOut = decisionValue >= 0;

end
