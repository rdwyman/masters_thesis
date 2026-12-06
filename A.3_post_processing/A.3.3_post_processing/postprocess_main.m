
% main script

close all
drawnow
clearvars -except simulations_1 b_sims a_sims b_fits
clc

font_name='arial';

set(0,'DefaultAxesFontSize',18);
set(0,'defaultUicontrolFontName',font_name)
set(0,'defaultUitableFontName',font_name)
set(0,'defaultAxesFontName',font_name)
set(0,'defaultTextFontName',font_name)
set(0,'defaultUipanelFontName',font_name)

% the grain to analyze. This can be changed to 'b'
letter='a';

criteria=SetUp();

system(['rm slipMeasure_dump_' letter '/*']);
system(['rm nucleation_dump_' letter '/*']);

winning_folder_pattern=['/home/rdw53/Documents/week_20160516/winning_slipMeasure_' letter '/*'];
loser_folder_pattern=['/home/rdw53/Documents/week_20160516/loser_slipMeasure_' letter '/*'];
anomolous_folder_pattern=['/home/rdw53/Documents/week_20160516/anomolous_slipMeasure_' letter '/*'];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% find slip systems
if ~exist('simulations_1','var')
	winning_folders=dir(winning_folder_pattern);
	winning_folders=winning_folders(3:end);

	parfor ii=1:length(winning_folders)
		folder_name=winning_folders(ii).name;
		fprintf(['1 Working on: ' folder_name '\n'])

		% %             simulations_1{ii}=ParseSimulation(ii,folder_name,criteria);
		simulations_1{ii}=ParseSimulation_vetted(ii,folder_name,criteria,letter);

		fprintf(['\tFinished: ' folder_name '\n'])
	end

	loser_folders=dir(loser_folder_pattern);
	loser_folders=loser_folders(3:end);
	anomolous_folders=dir(anomolous_folder_pattern);
	anomolous_folders=anomolous_folders(3:end);
	bad_folders=[loser_folders anomolous_folders];
	for ii=1:length(bad_folders)

		folder_name=bad_folders(ii).name;

		[~,~,m]=regexp(folder_name,'_(-?\d+)_(-?\d+)_(-?\d+)');
		m=m{1};

		s_bad.folder_name=folder_name;

		s_bad.setx=str2num(folder_name(m(1,1):m(1,2))); %#ok<*ST2NM>
		s_bad.sety=str2num(folder_name(m(2,1):m(2,2)));
		s_bad.setz=str2num(folder_name(m(3,1):m(3,2)));
		s_bad.(['success_' letter])=false;

		simulations_1{end+1}=s_bad;
	end

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% load thermoval data
if ~exist('simulations_2','var')
	simulations_2=simulations_1;
	thermoval_pattern=criteria.thermoval_pattern;
	parfor ii=1:length(simulations_2)
		s=simulations_2{ii};
		fprintf(['2 Working on: ' s.folder_name '\n'])
		s.thermovals_a=load([sprintf(thermoval_pattern,s.folder_name) 'thermovals.a.5']);
		s.thermovals_b=load([sprintf(thermoval_pattern,s.folder_name) 'thermovals.b.5']);
		fprintf(['\tFinished: ' s.folder_name '\n'])
		simulations_2{ii}=s;
	end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% load thermoval data
if ~exist('simulations_3','var')
	simulations_3=simulations_2;
	% %     for ii=26%length(simulations_3)
	parfor ii=1:length(simulations_3)
		s=simulations_3{ii};
		fprintf(['3 Working on: ' s.folder_name '\n'])
		s=GetAnswer(s,criteria,letter);
		fprintf(['\tFinished: ' s.folder_name '\n'])
		simulations_3{ii}=s;
	end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

simulations=simulations_3;
f_nucSystem=plot_system_map(simulations,letter,'color_',['Nucleation System in grain ' upper(letter)],false,false,['nucSystem_' upper(letter)]);
return
f_trssAtNuc=plot_system_map(simulations,letter,'trssAtNuc_',['*\tau_{rss}^'' in grain ' upper(letter)],false,false,['trss_' letter],'GPa');

good_simulations=simulations(cellfun(@(s) s.(['success_' letter])&&ismember(s.(['primary_nucleation_system_ind_' letter]),criteria.(['rel_slip_sys_inds_' letter])),simulations));
[fits_normAndCoslip fig_handles statistics]=PlotCriticalTauVsNormAndCoslip(good_simulations,criteria,letter,['slipFits_' letter]);

print_coeffs(fits_normAndCoslip,statistics,letter,criteria,['./figures/params_' letter '.txt'])

f_yield=plot_theoreticalYieldSurface(criteria,fits_normAndCoslip,letter,['yield_' letter]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% these lines compare actual nucleation against theoretical nucleation
% based on all slip systems. To use them, SetUp.m should be modified to
% consider all 12 slip systems instead of just the ones known to nucleate.
% getStandard.m should also be modified to have more colors for each slip
% system
simulations=simulations_3;
f_actual=plot_system_map(simulations,letter,'color_',['Actual Slip System in Grain ' upper(letter)],false,false,['schmidIsBad1_' letter]);
f_schmidTheory=plot_system_map(simulations,letter,'theoreticalSystemBasedOffOfMaxSchmidFactor_color_setStress_',sprintf(['Slip System according to Max Schmid Factor in Grain ' upper(letter)]),false,false,['schmidIsBad2_' letter]);
