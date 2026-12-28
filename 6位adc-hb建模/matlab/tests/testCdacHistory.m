function testCdacHistory

  % Six-bit differential Conventional example from Chang, Fig. 5-3.
  p = configSwitchingTest;
  p.vref = 1;
  p.vcm = 0.5;
  p.LSBIdeal = 2 * p.vref / (2^p.adcResolution);
  p.enableMismatch = false;
  p.compNoiseSigma = 0;
  capArrayP = synthesizeCapArray( p );
  capArrayN = synthesizeCapArray( p );
  weights = [32 16 8 4 2 1];
  energyUnit = p.unitCu * p.vref^2;

  % The function takes Vin first and Vip second.
  [bits, switches, topP, topN, bottomP, bottomN] = ...
      conventionalSarADC( 0.05, 0.95, p, capArrayP, capArrayN, 0 );
  assert( isequal( bits, [1; 1; 1; 1; 0; 0] ) );
  assert( isequal( weights * switches, [32 48 56 60 62 61] ) );
  assert( all( bottomP(:, 1) == 0.95 ) && all( bottomN(:, 1) == 0.05 ) );
  assert( isequal( bottomP(:, 2:end), [switches; zeros(1, 6)] ) );
  assert( isequal( bottomN(:, 2:end), 1 - bottomP(:, 2:end) ) );
  expectedP = [0.5 0.05 0.30 0.425 0.4875 0.51875 0.503125];
  assert( max( abs( topP - expectedP ) ) < 1e-12 );
  assert( max( abs( topN - (1 - expectedP) ) ) < 1e-12 );

  % Check charge conservation on each side and the combined reference energy.
  [steps, total, capP, capN, qP, qN] = calculateSwitchingEnergy( ...
      capArrayP, capArrayN, bottomP, bottomN, topP, topN );
  assert( max( abs( sum( qP, 1 ) ) ) < 1e-12 * p.unitCu * p.vref );
  assert( max( abs( sum( qN, 1 ) ) ) < 1e-12 * p.unitCu * p.vref );
  assert( any( capP(:) < 0 ) && any( capN(:) < 0 ) );
  assert( max( abs( steps / energyUnit - [32 8 2 0.5 0.125 3.90625] ) ) < 1e-12 );
  assert( abs( total / energyUnit - 46.53125 ) < 1e-12 );

  % Test all 64 code centers once each, independent of the sine distribution.
  nCodes = 2^p.adcResolution;
  stepEnergy = nan( nCodes, p.adcResolution );
  for code = 0 : nCodes - 1
    vDiff = (code + 0.5) * p.LSBIdeal - p.vref;
    [bits, ~, topP, topN, bottomP, bottomN] = conventionalSarADC( ...
        p.vcm - vDiff / 2, p.vcm + vDiff / 2, p, capArrayP, capArrayN, 0 );
    assert( weights * bits == code );
    energy = processSwitchingEnergy( capArrayP, capArrayN, bottomP, bottomN, topP, topN );
    stepEnergy(code + 1, :) = energy.stepEnergy;
  end
  meanSteps = mean( stepEnergy, 1 ) / energyUnit;
  assert( max( abs( meanSteps - [32 24 14 7.5 3.875 1.96875] ) ) < 1e-12 );
  assert( abs( sum( meanSteps ) - 83.34375 ) < 1e-12 );

end
