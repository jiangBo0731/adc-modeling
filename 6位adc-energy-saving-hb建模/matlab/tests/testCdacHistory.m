function testCdacHistory

  % Six-bit single-ended Energy Saving CDAC with ideal capacitors and comparator.
  p = configSwitchingTest;
  assert( p.adcResolution == 6 && p.nCap == 10, 'Expected 6 bits and 10 switches.' );
  p.vref = 1.2;
  p.vcm = 0.6;
  p.LSBIdeal = p.vref / 2^p.adcResolution;
  p.enableMismatch = false;
  p.compNoiseSigma = 0;
  capArray = synthesizeCapArray( p );
  % 32C MSB, split 16C, lower bits. The last 1C dummy is separate.
  capWeights = [32 8 4 2 1 1 8 4 2 1];
  bitWeights = [32 16 8 4 2 1];
  energyUnit = p.unitCu * p.vref^2;
  assert( isequal( capArray, p.unitCu * [capWeights 1].' ) );

  % At 0.4 V, ground all bottom plates first, then connect 16C and add 8C.
  [bits, switches, top, bottom] = energySavingSarADC( 0.4, p, capArray, 0 );
  assert( isequal( bits, [0; 1; 0; 1; 0; 1] ) );
  assert( isequal( capWeights * switches, [0 16 24 20 22 21] ) );
  assert( all( bottom(:, 1) == 0.4 ) );
  assert( isequal( bottom(:, 2:end), [p.vref * switches; zeros( 1, 6 )] ) );
  expectedTop = [1.2 0.8 1.1 1.25 1.175 1.2125 1.19375];
  assert( max( abs( top - expectedTop ) ) < 1e-12 );

  % Include charge returned by plates that remain connected to Vref.
  [steps, total, capEnergy, deltaQ] = calculateSwitchingEnergy( capArray, bottom, top );
  assert( max( abs( sum( deltaQ, 1 ) ) ) < 1e-12 * p.unitCu * p.vref );
  assert( any( capEnergy(:) < 0 ) );
  expectedSteps = [0 12 5 1.25 1.3125 0.328125];
  assert( max( abs( steps / energyUnit - expectedSteps ) ) < 1e-12 );
  assert( abs( total / energyUnit - sum( expectedSteps ) ) < 1e-12 );

  % Each code center gets equal weight, independent of the sine distribution.
  nCodes = 2^p.adcResolution;
  topHistory = nan( nCodes, p.adcResolution + 1 );
  bottomHistory = nan( numel( capArray ), p.adcResolution + 1, nCodes );
  expectedEnergy = nan( nCodes, p.adcResolution );
  intervalWidth = [32 16 8 4 2];  % Remaining code interval before trials 2 to 6.
  for code = 0 : nCodes - 1
    adcIn = (code + 0.5) * p.LSBIdeal;
    [bits, switches, top, bottom] = energySavingSarADC( adcIn, p, capArray, 0 );
    assert( bitWeights * bits == code, 'Wrong output at code center %d.', code );
    assert( all( bottom(:, 1) == adcIn ) && top(1) == p.vref );
    assert( isequal( bottom(:, 2:end), [p.vref * switches; zeros( 1, 6 )] ) );

    % Trial 1 uses Vcm. Trial 2 connects 16C or 48C according to the MSB.
    assert( all( switches(:, 1) == 0 ) );
    assert( isequal( switches(:, 2), [bits(1); ones( 5, 1 ); zeros( 4, 1 )] ) );
    for iBit = 3 : p.adcResolution
      % Switches 2:5 go to ground on a zero. Their partners 7:10 go to Vref on a one.
      changed = find( switches(:, iBit) ~= switches(:, iBit - 1) );
      expectedIndex = iBit - 1 + 5 * bits(iBit - 1);
      assert( isequal( changed, expectedIndex ), 'Wrong switch at code %d, trial %d.', code, iBit );
    end

    % Derive the trial levels from the ideal code intervals, independently of the switches.
    midpoints = floor( code ./ intervalWidth ) .* intervalWidth + intervalWidth / 2;
    weight = [0 midpoints];
    assert( isequal( capWeights * switches, weight ) );
    expectedTop = p.vref - adcIn + weight * p.LSBIdeal;
    assert( max( abs( top(2:end) - expectedTop ) ) < 1e-12 );

    % In units of Cu*Vref^2, include both new and retained connections to Vref.
    deltaWeight = diff( [0 weight] );
    expectedEnergy(code + 1, :) = max( deltaWeight, 0 ) - weight .* deltaWeight / 64;
    topHistory(code + 1, :) = top;
    bottomHistory(:, :, code + 1) = bottom;
  end

  energy = processSwitchingEnergy( capArray, bottomHistory, topHistory );
  assert( max( abs( energy.stepEnergy(:) / energyUnit - expectedEnergy(:) ) ) < 1e-12 );
  assert( max( abs( energy.totalEnergy / energyUnit - sum( expectedEnergy, 2 ) ) ) < 1e-12 );
  meanSteps = energy.meanStepEnergy / energyUnit;
  assert( max( abs( meanSteps - [0 12 3 1.75 0.9375 0.484375] ) ) < 1e-12 );
  assert( abs( energy.meanEnergy / energyUnit - 18.171875 ) < 1e-12 );

end
