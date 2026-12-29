function trial = monotonicSwitching( p, iBit, conversionResult,switchPositionP,switchPositionN )
  
  trial.switchPositionP = switchPositionP;
  trial.switchPositionN = switchPositionN ;
 
  if iBit > 1
    if conversionResult(iBit-1) == 1
        trial.switchPositionP(iBit-1) = 0;      
    else
        trial.switchPositionN(iBit-1) = 0;
    end
  end

    % Both dummy capacitors remain connected to Vref.
    trial.bottomPlateVoltageP = [p.vref * trial.switchPositionP; p.vref];
    trial.bottomPlateVoltageN = [p.vref * trial.switchPositionN; p.vref];
 
end
