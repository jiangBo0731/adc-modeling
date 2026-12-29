function toneBin = genToneBin(fftLen)

  toneBinPool = primes(fftLen/2);

  toneBin = datasample(toneBinPool, 1);

end