function cdacFigure = plotCdacTransient( p, samples, conversionResult, switchPositionHistory, ...
    topPlateVoltageP, topPlateVoltageN, energy, iSample )

  % The sampled state precedes all trials. Each trial is recorded before its decision.
  trials = 1 : p.adcResolution;
  states = 0 : p.adcResolution;
  vTopP = topPlateVoltageP(iSample, :);
  vTopN = topPlateVoltageN(iSample, :);
  stepFJ = energy.stepEnergy(iSample, :) * 1e15;
  finalCode = sprintf( '%d', conversionResult(iSample, :) );
  labels = cell( 1, p.adcResolution + 1 );
  labels{1} = 'Sample';
  for iBit = trials
    labels{iBit + 1} = sprintf( '%d', switchPositionHistory(:, iBit, iSample) );
  end

  colorP = [0.06 0.25 0.67];
  colorN = [0.81 0.28 0.05];
  cdacFigure = figure( 'Name', 'CDAC switching', 'Color', 'w', 'Position', [130 100 945 690] );
  tiledlayout( 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );

  % Equal-width states indicate order only. No settling time is assumed.
  nexttile
  edges = -0.5 : 1 : p.adcResolution + 0.5;
  lineP = stairs( edges, [vTopP vTopP(end)], 'Color', colorP, 'LineWidth', 2.5 );
  hold on
  lineN = stairs( edges, [vTopN vTopN(end)], '--', 'Color', colorN, 'LineWidth', 2.2 );
  lineCM = yline( p.vcm, ':', 'Color', [0.32 0.34 0.38], 'LineWidth', 1.3 );

  % Keep the two labels apart even when both plates settle close to Vcm.
  vRange = [vTopP vTopN];
  span = max( max( vRange ) - min( vRange ), p.LSBIdeal );
  offset = 0.08 * span * ( 2 * (vTopP >= vTopN) - 1 );
  text( states, vTopP + offset, compose( '%.4f', vTopP ), 'Color', colorP, ...
      'HorizontalAlignment', 'center', 'FontSize', 10 );
  text( states, vTopN - offset, compose( '%.4f', vTopN ), 'Color', colorN, ...
      'HorizontalAlignment', 'center', 'FontSize', 10 );
  xlim( edges([1 end]) );
  ylim( [min( vRange ) - 0.17 * span, max( vRange ) + 0.17 * span] );
  xticks( states );
  xticklabels( labels );
  xlabel( 'P-side trial code' );
  ylabel( 'Top-plate voltage  (V)' );
  title( 'Differential CDAC switching' );
  subtitle( sprintf( 'Sample %d     |     V_{ip} = %.5f V     V_{in} = %.5f V     |     Final code %s', ...
      iSample, samples.vip(iSample), samples.vin(iSample), finalCode ) );
  legend( [lineP lineN lineCM], {'P side', 'N side', 'V_{CM}'}, ...
      'Orientation', 'horizontal', 'Location', 'northoutside', 'Box', 'off' );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

  % The bar at each trial includes the net energy of both arrays.
  nexttile
  bar( trials, stepFJ, 0.56, 'FaceColor', colorP, 'EdgeColor', 'none' );
  hold on
  yline( 0, 'k-' );
  scale = max( max( abs( stepFJ ) ), eps );
  text( trials, stepFJ + 0.04 * scale, compose( '%.3f', stepFJ ), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 11 );
  xlim( edges([1 end]) );
  ylim( [min( [0 stepFJ] ) max( [0 stepFJ] ) + 0.18 * scale] );
  xticks( trials );
  xlabel( 'Trial number' );
  ylabel( 'Energy  (fJ)' );
  title( sprintf( 'Reference switching energy     |     Total %.3f fJ', energy.totalEnergy(iSample) * 1e15 ) );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

end
