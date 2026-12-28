function cdacFigure = plotCdacTransient( p, samples, conversionResult, switchPositionHistory, topPlateVoltage, energy, iSample )

  % The sampled state precedes all trials. Each trial is recorded before its decision.
  trials = 1 : p.adcResolution;
  vTop = topPlateVoltage(iSample, :);
  stepFJ = energy.stepEnergy(iSample, :) * 1e15;
  finalCode = sprintf( '%d', conversionResult(iSample, :) );
  labels = cell( 1, p.adcResolution + 1 );
  labels{1} = 'Sample';
  for iBit = trials
    trialCode = sprintf( '%d', switchPositionHistory(:, iBit, iSample) );
    labels{iBit + 1} = sprintf( 'Trial %d   (%s)', iBit, trialCode );
  end

  cdacFigure = figure( 'Name', 'CDAC switching', 'Color', 'w', 'Position', [130 100 835 600] );
  tiledlayout( 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );

  % Equal-width states indicate order only. No settling time is assumed.
  nexttile
  edges = -0.5 : 1 : p.adcResolution + 0.5;
  stairs( edges, [vTop vTop(end)], 'b', 'LineWidth', 2.5 );
  hold on
  yline( p.vcm, '--', 'V_{CM}', 'Color', [0.66 0.23 0.04], 'LineWidth', 1.3 );
  plot( 0 : p.adcResolution, vTop, 'bo', 'MarkerFaceColor', 'w', 'LineWidth', 1.6 );
  span = max( max( vTop ) - min( vTop ), p.LSBIdeal );
  text( 0 : p.adcResolution, vTop + 0.08 * span, compose( '%.4f', vTop ), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 11 );
  xlim( edges([1 end]) );
  ylim( [min( vTop ) - 0.18 * span, max( vTop ) + 0.3 * span] );
  xticks( 0 : p.adcResolution );
  xticklabels( labels );
  ylabel( 'Top-plate voltage  (V)' );
  title( 'CDAC switching during one conversion' );
  subtitle( sprintf( 'Sample %d     |     V_{in} = %.5f V     |     Final code %s', iSample, samples.data(iSample), finalCode ) );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

  % The bar at each trial is the net energy drawn to enter that state.
  nexttile
  bars = bar( trials, stepFJ, 0.56, 'FaceColor', 'flat', 'EdgeColor', 'none' );
  bars.CData = [0.06 0.25 0.65; 0.10 0.65 0.69; 0.97 0.64 0.20];
  hold on
  yline( 0, 'k-' );
  scale = max( max( abs( stepFJ ) ), eps );
  text( trials, stepFJ + 0.04 * scale, compose( '%.3f', stepFJ ), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 11 );
  xlim( edges([1 end]) );
  ylim( [min( [0 stepFJ] ) max( [0 stepFJ] ) + 0.22 * scale] );
  xticks( 0 : p.adcResolution );
  xticklabels( labels );
  ylabel( 'Energy  (fJ)' );
  title( sprintf( 'Reference switching energy     |     Total %.3f fJ', energy.totalEnergy(iSample) * 1e15 ) );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

end
