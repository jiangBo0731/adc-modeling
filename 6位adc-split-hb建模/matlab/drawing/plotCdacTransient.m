function cdacFigure = plotCdacTransient( p, samples, conversionResult, switchPositionHistory, ...
    topPlateVoltage, energy, iSample )

  % Sampling precedes the first trial. Time spacing shows sequence only.
  trials = 1 : p.adcResolution;
  states = 0 : p.adcResolution;
  edges = -0.5 : 1 : p.adcResolution + 0.5;
  vTop = topPlateVoltage(iSample, :);
  stepFJ = energy.stepEnergy(iSample, :) * 1e15;
  finalCode = sprintf( '%d', conversionResult(iSample, :) );

  blue = [0.06 0.25 0.67];
  orange = [0.78 0.28 0.04];
  cdacFigure = figure( 'Name', 'Split CDAC switching', 'Color', 'w', 'Position', [120 85 940 710] );
  tiledlayout( 5, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );

  % One floating top plate, measured against the comparator reference.
  nexttile( [2 1] )
  hold on
  yline( p.vcm, '--', 'V_{CM}', 'Color', orange, 'LineWidth', 1.4, ...
      'LabelHorizontalAlignment', 'left', 'LabelVerticalAlignment', 'bottom' );
  stairs( edges, [vTop vTop(end)], 'Color', blue, 'LineWidth', 2.5 );
  plot( states, vTop, 'o', 'Color', blue, 'MarkerFaceColor', 'w', 'LineWidth', 1.5 );
  span = max( max( vTop ) - min( vTop ), p.LSBIdeal );
  offset = 0.10 * span * ( 2 * (vTop >= p.vcm) - 1 );
  text( states, vTop + offset, compose( '%.5f', vTop ), 'Color', blue, ...
      'HorizontalAlignment', 'center', 'FontSize', 11 );
  xlim( edges([1 end]) );
  ylim( [min( vTop ) - 0.20 * span, max( vTop ) + 0.20 * span] );
  xticks( states );
  xticklabels( [{'Sample'}, compose( 'Trial %d', trials )] );
  ylabel( 'Top-plate voltage (V)' );
  title( 'Single-ended split-capacitor CDAC' );
  subtitle( sprintf( 'Sample %d     |     V_{in} = %.5f V     |     Output %s', ...
      iSample, samples.adcIn(iSample), finalCode ) );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

  % Align the two switch groups and the comparator decision with each trial.
  nexttile
  xlim( edges([1 end]) );
  ylim( [0.5 3.5] );
  axis off
  text( [0 0 0], [3 2 1], {'MSB array', 'Lower array', 'Decision'}, ...
      'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 11 );
  for iBit = trials
    switches = switchPositionHistory(:, iBit, iSample);
    msb = sprintf( '%d', switches(1:p.adcResolution) );
    lower = sprintf( '%d', switches(p.adcResolution+1:end) );
    text( [iBit iBit], [3 2], {msb, lower}, 'HorizontalAlignment', 'center', ...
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
  ylim( [min( [0 stepFJ] ) max( [0 stepFJ] ) + 0.18 * scale] );
  xticks( trials );
  xlabel( 'Trial number' );
  ylabel( 'Energy (fJ)' );
  title( sprintf( 'Reference switching energy     |     Total %.4f fJ', energy.totalEnergy(iSample) * 1e15 ) );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

end
