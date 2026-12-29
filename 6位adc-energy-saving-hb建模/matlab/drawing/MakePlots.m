function spectrumFigure = MakePlots( p, adc )

  % Convert the full-scale FFT to a one-sided density using the window bandwidth.
  bins = 1 : floor( p.fftLen / 2 );
  density = dbv( adc.psd( bins + 1 ) ) - 10 * log10( p.fs * adc.NBW );
  if mod( p.fftLen, 2 ) == 0
    density(end) = density(end) - 10 * log10( 2 );  % Nyquist has no mirror bin.
  end

  spectrumFigure = figure( 'Name', 'Output spectrum', 'Color', 'w', 'Position', [160 180 820 470] );
  plot( bins / p.fftLen, density, 'b', 'LineWidth', 1 );
  hold on
  plot( adc.fBin / p.fftLen, density(adc.fBin), 'o', 'MarkerFaceColor', [0.85 0.33 0.10], ...
    'MarkerEdgeColor', 'w', 'MarkerSize', 9 );

  % Use Delta Sigma Toolbox for the normalized frequency axis.
  upper = 20 * ceil( ( max( [density(:); -40] ) + 8 ) / 20 );
  figureMagic( [0 0.5], 0.05, 1, [upper-120 upper], 20, 1 );
  xlabel( 'Normalized frequency  (f / f_s)' );
  ylabel( 'Power spectral density  (dBFS/Hz)' );
  title( sprintf( 'SNDR = %.2f dB      ENOB = %.2f bits', adc.SNDR, adc.ENOB ) );
  fin = adc.fBin * p.fs / p.fftLen;
  subtitle( sprintf( 'Input %.5f MHz     |     f_s = %g MHz     |     Bin %d     |     %d samples', ...
    fin / 1e6, p.fs / 1e6, adc.fBin, p.fftLen ) );

end
