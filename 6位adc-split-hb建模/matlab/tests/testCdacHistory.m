function testCdacHistory

  % Six-bit single-ended Split CDAC, with the ideal array and comparator.
  p = configSwitchingTest;
  p.vref = 1.2;
  p.vcm = 0.6;
  p.LSBIdeal = p.vref / 2^p.adcResolution;
  p.enableMismatch = false;
  p.compNoiseSigma = 0;
  capArray = synthesizeCapArray( p );
  capWeights = [16 8 4 2 1 1 16 8 4 2 1];
  bitWeights = [32 16 8 4 2 1];
  energyUnit = p.unitCu * p.vref^2;
  assert( isequal( capArray, p.unitCu * [capWeights 1].' ) );

  % At 0.4 V the first decision switches down 16C, then the second switches up 8C.
  [bits, switches, top, bottom] = splitCapacitorSarADC( 0.4, p, capArray, 0 );
  assert( isequal( bits, [0; 1; 0; 1; 0; 1] ) );
  assert( isequal( capWeights * switches, [32 16 24 20 22 21] ) );
  assert( all( bottom(:, 1) == 0.4 ) );
  assert( isequal( bottom(:, 2:end), [p.vref * switches; zeros( 1, 6 )] ) );
  expectedTop = [0.6 0.8 0.5 0.65 0.575 0.6125 0.59375];
  assert( max( abs( top - expectedTop ) ) < 1e-12 );

  % Include charge returned by plates that remain connected to Vref.
  [steps, total, capEnergy, deltaQ] = calculateSwitchingEnergy( capArray, bottom, top );
  assert( max( abs( sum( deltaQ, 1 ) ) ) < 1e-12 * p.unitCu * p.vref );
  assert( any( capEnergy(:) < 0 ) );
  expectedSteps = [16 4 5 1.25 1.3125 0.328125];
  assert( max( abs( steps / energyUnit - expectedSteps ) ) < 1e-12 );
  assert( abs( total / energyUnit - sum( expectedSteps ) ) < 1e-12 );

  % Each code center gets equal weight, independent of the sine distribution.
  nCodes = 2^p.adcResolution;
  topHistory = nan( nCodes, p.adcResolution + 1 );
  bottomHistory = nan( numel( capArray ), p.adcResolution + 1, nCodes );
  for code = 0 : nCodes - 1
    adcIn = (code + 0.5) * p.LSBIdeal;
    [bits, switches, top, bottom] = splitCapacitorSarADC( adcIn, p, capArray, 0 );
    assert( bitWeights * bits == code );
    assert( isequal( switches(:, 1), [ones( 6, 1 ); zeros( 5, 1 )] ) );
    for iBit = 1 : p.adcResolution - 1
      changed = find( switches(:, iBit + 1) ~= switches(:, iBit) );
      assert( isequal( changed, iBit + p.adcResolution * bits(iBit) ) );
    end
    topHistory(code + 1, :) = top;
    bottomHistory(:, :, code + 1) = bottom;
  end

  energy = processSwitchingEnergy( capArray, bottomHistory, topHistory );
  meanSteps = energy.meanStepEnergy / energyUnit;
  assert( max( abs( meanSteps - [16 4 3 1.75 0.9375 0.484375] ) ) < 1e-12 );
  assert( abs( energy.meanEnergy / energyUnit - 26.171875 ) < 1e-12 );

end
