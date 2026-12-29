function testCdacHistory

  % Six-bit differential Monotonic example from Chang, Figs. 5-7 and 5-8.
  p = configSwitchingTest;
  assert( p.adcResolution == 6 && p.nCap == 5, 'Expected 6 bits and 5 switches per side.' );
  p.vref = 1;
  p.vcm = 0.5;
  p.LSBIdeal = 2 * p.vref / (2^p.adcResolution);
  p.enableMismatch = false;
  p.compNoiseSigma = 0;
  capArrayP = synthesizeCapArray( p );
  capArrayN = synthesizeCapArray( p );
  assert( isequal( capArrayP, p.unitCu * [16; 8; 4; 2; 1; 1] ) );
  assert( isequal( capArrayN, capArrayP ) );
  energyUnit = p.unitCu * p.vref^2;

  % The function takes Vin first and Vip second. No switch moves for bit 1.
  [bits, switchesP, switchesN, topP, topN, bottomP, bottomN] = ...
      monotonicSarADC( 0.05, 0.95, p, capArrayP, capArrayN, 0 );
  assert( isequal( bits, [1; 1; 1; 1; 0; 0] ) );
  weights = [16 8 4 2 1];
  assert( isequal( weights * switchesP, [31 15 7 3 1 1] ) );
  assert( isequal( weights * switchesN, [31 31 31 31 31 30] ) );
  assert( all( bottomP(:, 1) == p.vref ) && all( bottomN(:, 1) == p.vref ) );
  assert( isequal( bottomP(:, 2:end), p.vref * [switchesP; ones(1, 6)] ) );
  assert( isequal( bottomN(:, 2:end), p.vref * [switchesN; ones(1, 6)] ) );
  expectedP = [0.95 0.95 0.45 0.20 0.075 0.0125 0.0125];
  expectedN = [0.05 0.05 0.05 0.05 0.05 0.05 0.01875];
  assert( max( abs( topP - expectedP ) ) < 1e-12 );
  assert( max( abs( topN - expectedN ) ) < 1e-12 );

  % Check charge conservation and energy drawn from both arrays' reference.
  [steps, total, ~, ~, qP, qN] = calculateSwitchingEnergy( ...
      capArrayP, capArrayN, bottomP, bottomN, topP, topN );
  assert( max( abs( sum( qP, 1 ) ) ) < 1e-12 * p.unitCu );
  assert( max( abs( sum( qN, 1 ) ) ) < 1e-12 * p.unitCu );
  assert( max( abs( steps / energyUnit - [0 8 2 0.5 0.125 0.96875] ) ) < 1e-12 );
  assert( abs( total / energyUnit - 11.59375 ) < 1e-12 );

  % At each code center, exactly one switch falls between comparison states.
  nCodes = 2^p.adcResolution;
  stepEnergy = nan( nCodes, p.adcResolution );
  expectedCM = [0.5 0.5 0.25 0.125 0.0625 0.03125 0.015625];
  for code = 0 : nCodes - 1
    vDiff = (code + 0.5) * p.LSBIdeal - p.vref;
    [bits, switchesP, switchesN, topP, topN, bottomP, bottomN] = monotonicSarADC( ...
        p.vcm - vDiff / 2, p.vcm + vDiff / 2, p, capArrayP, capArrayN, 0 );
    assert( [32 16 8 4 2 1] * bits == code );
    changes = diff( [switchesP; switchesN], 1, 2 );
    assert( all( changes <= 0, 'all' ) && all( sum( changes, 1 ) == -1 ) );
    assert( max( abs( (topP + topN) / 2 - expectedCM ) ) < 1e-12 );
    energy = processSwitchingEnergy( capArrayP, capArrayN, bottomP, bottomN, topP, topN );
    stepEnergy(code + 1, :) = energy.stepEnergy;
  end
  meanSteps = mean( stepEnergy, 1 ) / energyUnit;
  assert( max( abs( meanSteps - [0 8 4 2 1 0.5] ) ) < 1e-12 );
  assert( abs( sum( meanSteps ) - 15.5 ) < 1e-12 );

end
