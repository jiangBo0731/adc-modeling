function dacOut = cDAC( capArray, vA0, vX0, vA )

  % Conserve charge on the floating top plate relative to the sampled state.
  deltaVA = vA - vA0;
  deltaVX = sum( capArray .* deltaVA ) / sum( capArray );
  dacOut = vX0 + deltaVX;

end
