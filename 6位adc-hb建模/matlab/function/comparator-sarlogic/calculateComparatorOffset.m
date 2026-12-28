function offsetVoltage = calculateComparatorOffset( p )

offsetVoltage = p.compVosMean + p.compVosSigma * randn;

end