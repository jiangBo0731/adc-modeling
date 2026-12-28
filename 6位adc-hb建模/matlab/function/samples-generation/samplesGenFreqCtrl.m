function samples = samplesGenFreqCtrl( p )
  
  % Select a fixed or random FFT bin to set fin 
  if(p.randomFreqOn)
      samples.toneBin = genToneBin(p.fftLen);
  else
      samples.toneBin = p.fbin;
  end

  % Generate all p.fftLen samples of the input sine wave at sampling rate p.fs.
  [samples.vip,samples.vin] = genSineWave(p.fftLen, p.fs, samples.toneBin, p.vref, p.vcm);
  
end