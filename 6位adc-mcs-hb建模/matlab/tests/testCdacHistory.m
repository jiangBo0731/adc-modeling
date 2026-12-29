function testCdacHistory

  %% Matched six-bit MCS arrays with no comparator noise or offset
  p = configSwitchingTest;
  assert( p.adcResolution == 6 && p.nCap == 5, 'Expected 6 bits and 5 switches per side.' );
  assert( 2 * p.vcm == p.vref, 'The MCS switch encoding requires Vcm = Vref/2.' );
  p.enableMismatch = false;
  p.compNoiseSigma = 0;
  capArrayP = synthesizeCapArray( p );
  capArrayN = synthesizeCapArray( p );
  assert( isequal( capArrayP, p.unitCu * [16; 8; 4; 2; 1; 1] ) );
  assert( isequal( capArrayN, capArrayP ) );

  %% Chang, Fig. 5-10, with Vip = 0.95 V and Vin = 0.05 V
  example = p;
  example.vref = 1;
  example.vcm = example.vref / 2;
  example.LSBIdeal = 2 * example.vref / (2^example.adcResolution);
  energyUnit = example.unitCu * example.vref^2;
  % The function takes Vin first and Vip second. No switch moves for bit 1.
  [bits, switchesP, switchesN, topP, topN, bottomP, bottomN] = ...
      mcsSarADC( 0.05, 0.95, example, capArrayP, capArrayN, 0 );
  assert( isequal( bits, [1; 1; 1; 1; 0; 0] ) );

  % Rows follow 16C to 1C. Columns are the states before comparisons 1 to 6.
  expectedSwitchesP = [1 0 0 0 0 0
                       1 1 0 0 0 0
                       1 1 1 0 0 0
                       1 1 1 1 0 0
                       1 1 1 1 1 2];
  assert( isequal( switchesP, expectedSwitchesP ) );
  assert( isequal( switchesN, 2 - expectedSwitchesP ) );
  expectedP = [0.95 0.95 0.70 0.575 0.5125 0.48125 0.496875];
  expectedN = [0.05 0.05 0.30 0.425 0.4875 0.51875 0.503125];
  assert( max( abs( topP - expectedP ) ) < 1e-12 );
  assert( max( abs( topN - expectedN ) ) < 1e-12 );

  % Check charge conservation per array and net source energy in units of Cu*Vref^2.
  [steps, total, ~, ~, qP, qN] = calculateSwitchingEnergy( ...
      capArrayP, capArrayN, bottomP, bottomN, topP, topN );
  assert( max( abs( sum( qP, 1 ) ) ) < 1e-12 * p.unitCu );
  assert( max( abs( sum( qN, 1 ) ) ) < 1e-12 * p.unitCu );
  assert( max( abs( steps / energyUnit - [0 4 1 0.25 0.0625 0.953125] ) ) < 1e-12 );
  assert( abs( total / energyUnit - 6.265625 ) < 1e-12 );

  %% All 64 code centers at the configured reference voltage
  nCodes = 2^p.adcResolution;
  stepEnergy = nan( nCodes, p.adcResolution );
  rails = [0 p.vcm p.vref];
  for code = 0 : nCodes - 1
    vDiff = (code + 0.5) * p.LSBIdeal - p.vref;
    [bits, switchesP, switchesN, topP, topN, bottomP, bottomN] = mcsSarADC( ...
        p.vcm - vDiff / 2, p.vcm + vDiff / 2, p, capArrayP, capArrayN, 0 );
    assert( [32 16 8 4 2 1] * bits == code );

    % Bit 1 uses the sample. Each of the first five decisions moves one pair.
    assert( all( switchesP(:, 1) == 1 ) && all( switchesN(:, 1) == 1 ) );
    assert( all( switchesP + switchesN == 2, 'all' ) );
    assert( isequal( diff( switchesP, 1, 2 ), diag( 1 - 2 * bits(1:end-1) ) ) );
    assert( all( bottomP(:, 1:2) == p.vcm, 'all' ) && all( bottomN(:, 1:2) == p.vcm, 'all' ) );
    assert( all( bottomP(end, :) == p.vcm ) && all( bottomN(end, :) == p.vcm ) );
    assert( isequal( bottomP(1:p.nCap, 2:end), rails(switchesP + 1) ) );
    assert( isequal( bottomN(1:p.nCap, 2:end), rails(switchesN + 1) ) );
    assert( max( abs( (topP + topN) / 2 - p.vcm ) ) < 1e-12 );
    energy = processSwitchingEnergy( capArrayP, capArrayN, bottomP, bottomN, topP, topN );
    assert( energy.stepEnergy(1) == 0 );
    stepEnergy(code + 1, :) = energy.stepEnergy;
  end

  % Equal code probabilities. Include both arrays and stop at the last comparison.
  meanSteps = mean( stepEnergy, 1 ) / (p.unitCu * p.vref^2);
  assert( max( abs( meanSteps - [0 4 3 1.75 0.9375 0.484375] ) ) < 1e-12 );
  assert( abs( sum( meanSteps ) - 10.171875 ) < 1e-12 );
  fprintf( 'MCS passed Fig. 5-10 and all %d code centers. Mean net energy = %.6f fJ.\n', ...
      nCodes, sum( mean( stepEnergy, 1 ) ) * 1e15 );

end
