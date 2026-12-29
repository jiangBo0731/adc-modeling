function cdacFigure = plotCdacTransient( p, samples, adc, conversionResult, ...
    switchPositionHistoryP, switchPositionHistoryN, topPlateVoltageP, topPlateVoltageN, iSample )

  % State 0 samples the inputs. State 1 moves all bottom plates to Vcm.
  trials = 1 : p.adcResolution;
  states = 0 : p.adcResolution;
  edges = -0.5 : 1 : p.adcResolution + 0.5;
  vTopP = topPlateVoltageP(iSample, :);
  vTopN = topPlateVoltageN(iSample, :);
  vCM = adc.commonModeVoltage(iSample, :);
  stepFJ = adc.energy.stepEnergy(iSample, :) * 1e15;
  finalCode = sprintf( '%d', conversionResult(iSample, :) );

  colorP = [0.06 0.25 0.67];
  colorN = [0.81 0.28 0.05];
  colorCM = [0.02 0.43 0.35];
  cdacFigure = figure( 'Name', 'IMCS CDAC switching', 'Color', 'w', 'Position', [110 60 960 780] );
  tiledlayout( 9, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );

  % The horizontal axis shows the order of comparisons, not settling time.
  nexttile( [4 1] )
  lineP = stairs( edges, [vTopP vTopP(end)], 'Color', colorP, 'LineWidth', 2.5 );
  hold on
  lineN = stairs( edges, [vTopN vTopN(end)], '--', 'Color', colorN, 'LineWidth', 2.2 );
  lineCM = stairs( edges, [vCM vCM(end)], ':', 'Color', colorCM, 'LineWidth', 2.4 );
  plot( states, vCM, 'o', 'Color', colorCM, 'MarkerFaceColor', 'w', 'LineWidth', 1.4 );
  xlim( edges([1 end]) );
  span = max( max( [vTopP vTopN] ) - min( [vTopP vTopN] ), p.LSBIdeal );
  ylim( [min( [vTopP vTopN] ) - 0.07 * span, max( [vTopP vTopN] ) + 0.10 * span] );
  xticks( states );
  xticklabels( [{'Sample'}, compose( 'Bit %d', trials )] );
  ylabel( 'Top-plate voltage (V)' );
  title( sprintf( '%d-bit differential IMCS SAR ADC', p.adcResolution ) );
  subtitle( sprintf( 'Sample %d     |     V_{ip} = %.5f V     |     V_{in} = %.5f V     |     Output %s', ...
      iSample, samples.vip(iSample), samples.vin(iSample), finalCode ) );
  legend( [lineP lineN lineCM], {'P side (CMP -)', 'N side (CMP +)', 'Common mode'}, ...
      'Location', 'northoutside', 'Orientation', 'horizontal', 'Box', 'off' );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off', 'Box', 'off' );

  % Voltage column iBit+1 and switch column iBit describe the same comparison.
  nexttile( [3 1] )
  xlim( edges([1 end]) );
  ylim( [-0.6 6.5] );
  axis off
  text( zeros( 1, 6 ), 6:-1:1, {'P (V)', 'N (V)', 'V_{CM} (V)', 'P switches', 'N switches', 'Decision'}, ...
      'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 11 );
  line( edges([1 end]), [3.5 3.5], 'Color', [0.82 0.85 0.89] );
  for iBit = trials
    % Display 16C through 1C. The dummies stay at Vcm during comparison.
    wordP = sprintf( '%d', switchPositionHistoryP(:, iBit, iSample) );
    wordN = sprintf( '%d', switchPositionHistoryN(:, iBit, iSample) );
    text( [iBit iBit], [6 3], {sprintf( '%.6f', vTopP(iBit+1) ), wordP}, ...
        'HorizontalAlignment', 'center', 'Color', colorP, 'FontName', 'FixedWidth', 'FontSize', 11 );
    text( [iBit iBit], [5 2], {sprintf( '%.6f', vTopN(iBit+1) ), wordN}, ...
        'HorizontalAlignment', 'center', 'Color', colorN, 'FontName', 'FixedWidth', 'FontSize', 11 );
    text( iBit, 4, sprintf( '%.6f', vCM(iBit+1) ), ...
        'HorizontalAlignment', 'center', 'Color', colorCM, 'FontName', 'FixedWidth', 'FontSize', 11 );
    text( iBit, 1, num2str( conversionResult(iSample, iBit) ), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 12 );
  end
  text( mean( states ), 0, ...
      'Switches (16C to 1C)     0 = GND     1 = V_{CM}     2 = V_{REF}     |     Dummy = V_{CM} during conversion', ...
      'HorizontalAlignment', 'center', 'FontSize', 11, 'Color', [0.24 0.29 0.36] );

  % Each bar includes the net energy supplied to both arrays before the decision.
  nexttile( [2 1] )
  bar( trials, stepFJ, 0.55, 'FaceColor', [0.20 0.32 0.46], 'EdgeColor', 'none' );
  scale = max( max( abs( stepFJ ) ), eps );
  % Suppress numerical roundoff in the first label only. Keep the stored energy intact.
  labels = compose( '%.7g', stepFJ );
  if abs( stepFJ(1) ) < 1e-12 * p.unitCu * p.vref^2 * 1e15
    labels{1} = '0';
  end
  text( trials, stepFJ + 0.04 * scale, labels, ...
      'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 11 );
  xlim( edges([1 end]) );
  ylim( [min( [0 stepFJ] ) max( [0 stepFJ] ) + 0.35 * scale] );
  xticks( trials );
  xlabel( 'Comparison number' );
  ylabel( 'Energy (fJ)' );
  title( sprintf( 'Net energy from reference sources (P + N)     |     Total %.7g fJ', adc.energy.totalEnergy(iSample) * 1e15 ) );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off', 'Box', 'off', 'TickDir', 'out' );

end
