function voltageFigure = plotVcdac( p, adc, samples )

  vDiff = samples.vip - samples.vin;
  n = ( 0 : numel( vDiff ) - 1 ).';
  t_us = n / p.fs * 1e6;

  % Display the sampled input and the ideal voltage reconstructed from the final code.
  voltageFigure = figure( 'Name', 'ADC reconstruction', 'Color', 'w', 'Position', [185 155 820 470] );
  inputLine = plot( t_us, vDiff, '-o', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.6, 'MarkerSize', 4 );
  hold on
  stairs( t_us, adc.vCdac, 'b', 'LineWidth', 2 );
  grid on
  xlabel( 'Time  (\mus)' );
  ylabel( 'Differential voltage  (V)' );
  title( 'Differential input and reconstructed ADC output' );
  legend( 'V_{ip} - V_{in}', 'Code \times LSB - V_{ref}', 'Location', 'southoutside', ...
    'Orientation', 'horizontal', 'Box', 'off' );
  set( gca, 'FontSize', 12, 'LineWidth', 1 );

  % Zoom to the first three periods while keeping all samples available.
  nShow = min( numel( n ), max( 16, ceil( 3 * p.fftLen / samples.toneBin ) + 1 ) );
  inputLine.MarkerIndices = 1 : ceil( nShow / 48 ) : numel( n );
  xlim( [0 t_us(nShow)] );
  ylim( [-1.1 1.1] * p.vref );

end
