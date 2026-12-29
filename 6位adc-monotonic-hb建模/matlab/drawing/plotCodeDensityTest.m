function [dnlFigure, inlFigure, histogramFigure] = plotCodeDensityTest( DNL, INL, H, Nbit )

  nCode = 2^Nbit;
  codeAxis = 0 : nCode - 1;
  transitionAxis = 1 : nCode - 1;
  % Label a subset of codes while displaying all bins and transitions.
  tickStep = max( 1, nCode / 8 );
  codeTicks = unique( [0 : tickStep : nCode - 1, nCode - 1] );

  % DNL uses all code widths, including the first and last bins.
  dnlFigure = figure( 'Name', 'DNL', 'Color', 'w', 'Position', [210 145 740 445] );
  plot( codeAxis, DNL, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 4, 'MarkerFaceColor', 'w' );
  hold on
  yline( 0, 'k--' );
  scatter( codeAxis([1 end]), DNL([1 end]), 46, [0.85 0.33 0.10], 'filled' );
  xlabel( '输出码' );
  ylabel( 'DNL (LSB)' );
  title( '微分非线性 DNL' );
  subtitle( sprintf( '最大绝对值 %.5f LSB', max( abs( DNL ) ) ) );
  xlim( [-0.25 nCode - 0.75] );
  xticks( codeTicks );
  ylim( [-1 1] * 1.25 * max( [abs( DNL(:) ); 0.001] ) );
  grid on
  set( gca, 'FontSize', 12 );

  % Transition k separates output codes k-1 and k.
  inlFigure = figure( 'Name', 'INL', 'Color', 'w', 'Position', [235 130 740 445] );
  plot( transitionAxis, INL, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 4, 'MarkerFaceColor', 'w' );
  yline( 0, 'k--' );
  xlabel( '转换点编号 k' );
  ylabel( 'INL (LSB)' );
  title( '积分非线性 INL' );
  subtitle( sprintf( '最大绝对值 %.5f LSB', max( abs( INL ) ) ) );
  xlim( [0.75 nCode - 0.75] );
  xticks( unique( [1 codeTicks(2:end)] ) );
  ylim( [-1 1] * 1.25 * max( [abs( INL(:) ); 0.001] ) );
  grid on
  set( gca, 'FontSize', 12 );

  % Sine-wave code histogram
  histogramFigure = figure( 'Name', 'Code histogram', 'Color', 'w', 'Position', [260 115 740 445] );
  bar( codeAxis, H, 0.72, 'FaceColor', [0.07 0.32 0.78], 'EdgeColor', 'none' );
  xlabel( '输出码' );
  ylabel( '采样点数' );
  title( '输出码直方图' );
  subtitle( sprintf( '正弦输入      %d 个采样点', sum( H ) ) );
  xlim( [-0.6 nCode - 0.4] );
  xticks( codeTicks );
  ylim( [0 max( H ) * 1.14] );
  grid on
  set( gca, 'FontSize', 12, 'XGrid', 'off' );

end
