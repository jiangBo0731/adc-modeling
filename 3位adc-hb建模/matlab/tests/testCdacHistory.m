function testCdacHistory

  % Ideal 3-bit conventional conversion at 0.4 V.
  p = configSwitchingTest;
  p.enableMismatch = false;
  p.compNoiseSigma = 0;
  capArray = synthesizeCapArray( p );
  [bits, switches, topPlateVoltage, bottomPlateVoltage] = conventionalSarADC( 0.4, p, capArray, 0 );

  assert( isequal( bits, [0; 1; 0] ) );
  assert( isequal( switches, [1 0 0; 0 1 1; 0 0 1] ) );
  assert( isequal( bottomPlateVoltage, [0.4 1.2 0 0; 0.4 0 1.2 1.2; 0.4 0 0 1.2; 0.4 0 0 0] ) );
  assert( max( abs( topPlateVoltage - [0.6 0.8 0.5 0.65] ) ) < 1e-12 );

  [stepEnergy, totalEnergy, capEnergy, deltaQ] = calculateSwitchingEnergy( capArray, bottomPlateVoltage, topPlateVoltage );
  assert( max( abs( sum( deltaQ, 1 ) ) ) < 1e-28 );
  assert( max( abs( stepEnergy * 1e15 - [2.88 3.60 0.90] ) ) < 1e-12 );
  assert( abs( totalEnergy * 1e15 - 7.38 ) < 1e-12 );
  assert( capEnergy(2, 3) < 0 );  % The 2C plate stays at Vref and returns charge.

  % At midscale a tie keeps the MSB. A positive offset raises the threshold.
  assert( comparator( p.vcm, p.vcm, 0, p ) == 1 );
  assert( isequal( conventionalSarADC( p.vref / 2, p, capArray, 0 ), [1; 0; 0] ) );
  assert( isequal( conventionalSarADC( p.vref / 2, p, capArray, 1e-3 ), [0; 1; 1] ) );

  % The first step stays unchanged. Only the second step contributes energy.
  capArray = [1; 1] * 1e-15;
  bottomPlateVoltage = [0.6 0.6 1.2; 0.6 0.6 0.6];
  dacOut = cDAC( capArray, bottomPlateVoltage(:, 1), 0.25, bottomPlateVoltage(:, 3) );
  topPlateVoltage = [0.25 0.25 dacOut];
  energy = processSwitchingEnergy( capArray, bottomPlateVoltage, topPlateVoltage );
  assert( abs( dacOut - 0.55 ) < 1e-12 );
  assert( max( abs( energy.stepEnergy * 1e15 - [0 0.18] ) ) < 1e-12 );
  assert( abs( energy.totalEnergy * 1e15 - 0.18 ) < 1e-12 );

end
