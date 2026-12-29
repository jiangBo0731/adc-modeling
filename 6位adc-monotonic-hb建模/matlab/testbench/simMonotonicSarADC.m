%% simulation preparation
clear
close all
clc
format long g
addpath(genpath('../'));

%% load simulation configuration and parameters
p = configSwitchingTest;

%% generate samples
samples = samplesGenFreqCtrl( p );

%% ADC initialization
capArrayP = synthesizeCapArray( p ); % generate DAC
capArrayN = synthesizeCapArray( p ); % generate DAC
offsetVoltage = calculateComparatorOffset( p );

%% allocate storage for simulation data
conversionResult = nan( p.fftLen, p.adcResolution );

switchPositionHistoryP = nan( p.nCap, p.adcResolution, p.fftLen );
topPlateVoltageP = nan( p.fftLen, p.adcResolution + 1 ); % positive Top plate voltage (V) 
bottomPlateVoltageP = nan( numel( capArrayP ), p.adcResolution + 1, p.fftLen ); % positive Bottom plate voltages (V) 

switchPositionHistoryN = nan( p.nCap, p.adcResolution, p.fftLen );
topPlateVoltageN = nan( p.fftLen, p.adcResolution + 1 ); % negative Top plate voltage (V) 
bottomPlateVoltageN = nan( numel( capArrayN ), p.adcResolution + 1, p.fftLen ); % negative Bottom plate voltages (V)

%% run simulation
for iSample = 1 : p.fftLen
    adcVip=samples.vip(iSample);
    adcVin=samples.vin(iSample);

    
    [converResult, switchesP,switchesN, vDacP,vDacN, vBottomP,vBottomN] = monotonicSarADC( adcVin,adcVip, p, capArrayP, capArrayN,offsetVoltage );

    conversionResult(iSample, :) = converResult.';
    
    switchPositionHistoryP(:, :, iSample) = switchesP;
    bottomPlateVoltageP(:, :, iSample) = vBottomP;
    topPlateVoltageP(iSample, :) = vDacP;

    switchPositionHistoryN(:, :, iSample) = switchesN;
    bottomPlateVoltageN(:, :, iSample) = vBottomN;
    topPlateVoltageN(iSample, :) = vDacN;
end

%% process simulation data
adc = processSimulationData( p, samples, capArrayP, capArrayN, conversionResult, ...
    bottomPlateVoltageP, bottomPlateVoltageN, topPlateVoltageP, topPlateVoltageN );

%% plot simulation results
figures = plotSimulationResults( p, samples, adc, conversionResult, ...
    switchPositionHistoryP, switchPositionHistoryN, topPlateVoltageP, topPlateVoltageN );
