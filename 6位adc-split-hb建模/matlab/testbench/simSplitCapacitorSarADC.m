%% simulation preparation
clear
close all
clc
format long g
matlabDir = fileparts( fileparts( mfilename( 'fullpath' ) ) );
addpath( genpath( matlabDir ) );

%% load simulation configuration and parameters
p = configSwitchingTest;

%% generate samples
samples = samplesGenFreqCtrl( p );

%% ADC initialization
capArray = synthesizeCapArray( p ); % generate DAC
offsetVoltage = calculateComparatorOffset( p );

%% allocate storage for simulation data
conversionResult = nan( p.fftLen, p.adcResolution );
switchPositionHistory = nan( p.nCap, p.adcResolution, p.fftLen );
bottomPlateVoltage = nan( numel( capArray ), p.adcResolution + 1, p.fftLen ); % Bottom plate voltages (V)
topPlateVoltage = nan( p.fftLen, p.adcResolution + 1 ); % Top plate voltage (V)

%% run simulation
for iSample = 1 : p.fftLen
  adcIn = samples.adcIn(iSample);
  [bits, switches, vDac, vBottom] = splitCapacitorSarADC( adcIn, p, capArray, offsetVoltage );

  conversionResult(iSample, :) = bits.';
  switchPositionHistory(:, :, iSample) = switches;
  bottomPlateVoltage(:, :, iSample) = vBottom;
  topPlateVoltage(iSample, :) = vDac;
end

%% process simulation data
adc = processSimulationData( p, samples, capArray, conversionResult, bottomPlateVoltage, topPlateVoltage );

%% plot simulation results
figures = plotSimulationResults( p, samples, adc, conversionResult, switchPositionHistory, topPlateVoltage );
