function energyFigure = plotSwitchingEnergy( energy )

  % Each row contains mean switching energy for a single output code.
  stepFJ = energy.meanStepByCode * 1e15;
  codes = 0 : size( stepFJ, 1 ) - 1;
  totalFJ = sum( stepFJ, 2 );
  meanFJ = energy.meanEnergy * 1e15;

  energyFigure = figure( 'Name', 'Energy by code', 'Color', 'w', 'Position', [145 165 820 475] );
  colororder( [0.06 0.25 0.65; 0.10 0.65 0.69; 0.97 0.64 0.20] );
  bars = bar( codes, stepFJ, 0.70, 'stacked', 'EdgeColor', 'none' );
  hold on
  limits = [-0.65 codes(end) + 0.65];
  average = plot( limits, [meanFJ meanFJ], '--', 'Color', [0.2 0.2 0.2], 'LineWidth', 1.5 );
  present = isfinite( totalFJ );
  text( codes(present), totalFJ(present), compose( '%.2f', totalFJ(present) ), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 11, ...
    'BackgroundColor', 'w', 'Margin', 0.5 );

  xlim( limits );
  xticks( codes );
  xticklabels( cellstr( dec2bin( codes, size( stepFJ, 2 ) ) ) );
  ylim( [0 1.16 * max( [totalFJ(present); eps] )] );
  xlabel( 'Output code  (MSB first)' );
  ylabel( 'Energy per conversion  (fJ)' );
  title( 'Mean switching energy by output code' );
  names = compose( 'Trial %d', 1 : size( stepFJ, 2 ) );
  names{end + 1} = sprintf( 'Sample mean %.4f fJ', meanFJ );
  legend( [bars(:); average], names, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off' );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

end
