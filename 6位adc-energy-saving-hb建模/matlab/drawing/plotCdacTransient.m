function cdacFigure = plotCdacTransient( p, samples, conversionResult, switchPositionHistory, ...
    topPlateVoltage, energy, iSample )

  % Sampling precedes the first trial. Time spacing shows sequence only.
  trials = 1 : p.adcResolution;
  states = 0 : p.adcResolution;
  edges = -0.5 : 1 : p.adcResolution + 0.5;
  vTop = topPlateVoltage(iSample, :);
  % The comparator is idle during sampling. Trial 1 uses Vcm, then Vref.
  vCmp = [p.vcm, repmat( p.vref, 1, p.adcResolution - 1 )];
  stepFJ = energy.stepEnergy(iSample, :) * 1e15;
  finalCode = sprintf( '%d', conversionResult(iSample, :) );

  blue = [0.06 0.25 0.67];
  orange = [0.78 0.28 0.04];
  cdacFigure = figure( 'Name', 'Energy Saving CDAC switching', 'Color', 'w', 'Position', [120 65 960 750] );
  tiledlayout( 7, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );

  % Show the top plate from sampling and the positive input from trial 1.
  nexttile( [3 1] )
  hold on
  topLine = stairs( edges, [vTop vTop(end)], 'Color', blue, 'LineWidth', 2.5 );
  cmpLine = stairs( edges(2:end), [vCmp vCmp(end)], '--', 'Color', orange, 'LineWidth', 1.8 );
  plot( states, vTop, 'o', 'Color', blue, 'MarkerFaceColor', 'w', 'LineWidth', 1.5 );
  voltages = [vTop vCmp];
  span = max( max( voltages ) - min( voltages ), p.LSBIdeal );
  offset = 0.10 * span * [1, 2 * (vTop(2:end) >= vCmp) - 1];
  text( states, vTop + offset, compose( '%.5f', vTop ), 'Color', blue, ...
      'HorizontalAlignment', 'center', 'FontSize', 11 );
  xlim( edges([1 end]) );
  ylim( [min( voltages ) - 0.20 * span, max( voltages ) + 0.20 * span] );
  xticks( states );
  xticklabels( [{'Sample'}, compose( 'Trial %d', trials )] );
  ylabel( 'Voltage (V)' );
  title( 'Single-ended Energy Saving CDAC' );
  subtitle( sprintf( 'Sample %d     |     V_{in} = %.5f V     |     Output %s', ...
      iSample, samples.adcIn(iSample), finalCode ) );
  legend( [topLine cmpLine], {'Top plate (−)', 'Comparator reference (+)'}, ...
      'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off' );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

  % The dummy is grounded during conversion and has no switch index.
  nexttile( [2 1] )
  xlim( edges([1 end]) );
  ylim( [0.5 5.5] );
  axis off
  text( zeros( 1, 5 ), 5:-1:1, {'Reference', 'MSB (32C)', 'Split array', 'Lower bits', 'Decision'}, ...
      'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 11 );
  for iBit = trials
    switches = switchPositionHistory(:, iBit, iSample);
    if iBit == 1
      refName = 'V_{CM}';
    else
      refName = 'V_{REF}';
    end
    text( iBit, 5, sprintf( '%s  %.2f V', refName, vCmp(iBit) ), ...
        'HorizontalAlignment', 'center', 'Color', orange, 'FontSize', 11 );
    msb = sprintf( '%d', switches(1) );
    split = sprintf( '%d', switches(2:p.adcResolution) );
    lower = sprintf( '%d', switches(p.adcResolution+1:end) );
    text( [iBit iBit iBit], [4 3 2], {msb, split, lower}, 'HorizontalAlignment', 'center', ...
        'FontName', 'FixedWidth', 'FontSize', 12 );
    text( iBit, 1, num2str( conversionResult(iSample, iBit) ), ...
        'HorizontalAlignment', 'center', 'Color', blue, 'FontWeight', 'bold', 'FontSize', 12 );
  end

  % Each bar is the net energy drawn to reach that trial state.
  nexttile( [2 1] )
  bar( trials, stepFJ, 0.55, 'FaceColor', blue, 'EdgeColor', 'none' );
  scale = max( max( abs( stepFJ ) ), eps );
  text( trials, stepFJ + 0.05 * scale, compose( '%.4f', stepFJ ), ...
      'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 11 );
  xlim( edges([1 end]) );
  ylim( [min( [0 stepFJ] ) max( [0 stepFJ] ) + 0.35 * scale] );
  xticks( trials );
  xlabel( 'Trial number' );
  ylabel( 'Energy (fJ)' );
  title( sprintf( 'Reference switching energy     |     Total %.4f fJ', energy.totalEnergy(iSample) * 1e15 ) );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off', 'Box', 'off' );

end
