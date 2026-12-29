function trial = imcsSwitching( p, iBit, conversionResult, switchPositionP, switchPositionN )

  % For bit 1, the initial ones connect all bottom plates to Vcm after sampling.
  trial.switchPositionP = switchPositionP;
  trial.switchPositionN = switchPositionN;

  % A 1 raises P and lowers N to reduce dacOutN - dacOutP. A 0 does the reverse.
  if iBit > 1
    if conversionResult(iBit-1) == 1
      trial.switchPositionP(iBit-1) = 2;
      trial.switchPositionN(iBit-1) = 0;
    else
      trial.switchPositionN(iBit-1) = 2;
      trial.switchPositionP(iBit-1) = 0;
    end
  end

  % With Vref = 2*Vcm, states 0, 1 and 2 select GND, Vcm and Vref.
  % Each dummy samples its input, then stays at Vcm during all comparisons.
  trial.bottomPlateVoltageP = [p.vcm * trial.switchPositionP; p.vcm];
  trial.bottomPlateVoltageN = [p.vcm * trial.switchPositionN; p.vcm];

end
