function trial = mcsSwitching( p, iBit, conversionResult, switchPositionP, switchPositionN )

  % The first comparison keeps all bottom plates at Vcm.
  trial.switchPositionP = switchPositionP;
  trial.switchPositionN = switchPositionN;

  % The previous decision moves one matched pair from Vcm to opposite rails.
  if iBit > 1
    if conversionResult(iBit-1) == 1
      trial.switchPositionP(iBit-1) = 0;
      trial.switchPositionN(iBit-1) = 2;
    else
      trial.switchPositionN(iBit-1) = 0;
      trial.switchPositionP(iBit-1) = 2;
    end
  end

  % With Vref = 2*Vcm, states 0, 1 and 2 select GND, Vcm and Vref.
  % The last entry is the dummy capacitor, which stays at Vcm on both sides.
  trial.bottomPlateVoltageP = [p.vcm * trial.switchPositionP; p.vcm];
  trial.bottomPlateVoltageN = [p.vcm * trial.switchPositionN; p.vcm];

end
