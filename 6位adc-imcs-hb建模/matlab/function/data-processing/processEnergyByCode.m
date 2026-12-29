function meanStepByCode = processEnergyByCode( codes, energy, p )

  % Row k+1 contains the mean trial energies for output code k, in joules.
  nCodes = 2^p.adcResolution;
  meanStepByCode = nan( nCodes, size( energy.stepEnergy, 2 ) );

  for iCode = 0 : nCodes - 1
    selected = codes == iCode;
    if any( selected )
      meanStepByCode( iCode + 1, : ) = mean( energy.stepEnergy( selected, : ), 1 );
    end
  end

end
