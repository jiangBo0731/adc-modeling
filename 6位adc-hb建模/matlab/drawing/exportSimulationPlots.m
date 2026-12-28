function plotDir = exportSimulationPlots( figures, runDir )

  % Keep each set of exported plots separate.
  plotDir = fullfile( runDir, 'figures' );
  mkdir( plotDir );

  names = fieldnames( figures );
  for iPlot = 1 : numel( names )
    name = names{iPlot};
    exportgraphics( figures.(name), fullfile( plotDir, [name '.png'] ), 'Resolution', 180, 'Padding', 20 );
  end
  fprintf( 'Plots saved to %s\n', plotDir );

end
