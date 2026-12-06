function s=checkUtility(folder_name,criteria,letter)

[~,~,m]=regexp(folder_name,'_(-?\d+)_(-?\d+)_(-?\d+)');
m=m{1};
s.setx=str2num(folder_name(m(1,1):m(1,2))); %#ok<*ST2NM>
s.sety=str2num(folder_name(m(2,1):m(2,2)));
s.setz=str2num(folder_name(m(3,1):m(3,2)));
s.folder_name=folder_name;
s.short_name=[num2str(s.setx/100) '|' num2str(s.sety/100) '|' num2str(s.setz/100)];

entry=['thermovals.' letter '.5'];

name=entry;
bads=entry=='.';
name(bads)='_';

cur=load([sprintf(criteria.thermoval_pattern,folder_name) entry]);
vons=1/sqrt(2)*((cur(:,2)-cur(:,3)).^2+(cur(:,2)-cur(:,4)).^2+(cur(:,3)-cur(:,4)).^2+3*(cur(:,5).^2+cur(:,6).^2+cur(:,7).^2));

rel=vons;
adaptive_cutoff=0.1*max(rel(1:end/2));
[maxima,prominence]=getprominence(rel);
inds=find(prominence>adaptive_cutoff);
max_von_ind=maxima(inds(1));

% % cases=[-50 -3 0 3 5 10 50 0.25 0.5 0.75];
cases=[0 3 5 0.125 0.25 0.5 0.75 0.85];

sims=cell(size(cases));
parfor ii=1:length(cases)
	try
		% get dislocation content

		if cases(ii)<1&&cases(ii)~=0
			nuc_ind=ceil(max_von_ind+(length(cur)-max_von_ind)*cases(ii));
		else

			nuc_ind=max_von_ind+cases(ii);
		end

		try
			dump_step=cur(nuc_ind,1);
		catch
			dump_step=cur(end);
		end

		dump_loc=sprintf(criteria.file_name_format,folder_name,dump_step);
		[tmp graphic_info{ii}]=SINGLE_ParseSimulation(criteria,dump_loc,letter,true);

		sims=s;
		sims.(['nucleation_content_' letter])=tmp.nucleation_content;
		sims.(['percent_content_on_primary_' letter])=tmp.percent_content_on_primary;
		sims.(['primary_nucleation_system_ind_' letter])=tmp.primary_nucleation_system_ind;
		sims.(['thermovals_' letter])=cur;
		sims.(['success_' letter])=true;
		graphic_info{ii}.dump_step=dump_step;

		dump_locs{ii}=dump_loc;

	catch err %#ok<NASGU>
		err
		sims=NaN;
		graphic_info{ii}=NaN;
		dump_locs{ii}=NaN;
	end

	if isstruct(sims)
		[~,slip_dat{ii}]=GetAnswer(sims,criteria,letter)
	else
		slip_dat{ii}=NaN;
	end

	mySims{ii}=sims;

end

f=figure('Name',folder_name,'Position',75+[0 0 1400 1400/2]);

ax1=subplot(2,8,1);
ax2=subplot(2,8,2);
ax3=subplot(2,8,3);
ax4=subplot(2,8,4);
ax5=subplot(2,8,5);
ax6=subplot(2,8,6);
ax7=subplot(2,8,7);
ax8=subplot(2,8,8);
ax9=subplot(2,8,9);
ax10=subplot(2,8,10);
ax11=subplot(2,8,11);
ax12=subplot(2,8,12);
ax13=subplot(2,8,13);
ax14=subplot(2,8,14);
ax15=subplot(2,8,15);
ax16=subplot(2,8,16);

checkUtility_plot(ax1,graphic_info{1},criteria);
checkUtility_plot(ax2,graphic_info{2},criteria);
checkUtility_plot(ax3,graphic_info{3},criteria);
checkUtility_plot(ax4,graphic_info{4},criteria);
checkUtility_plot(ax5,graphic_info{5},criteria);
checkUtility_plot(ax6,graphic_info{6},criteria);
checkUtility_plot(ax7,graphic_info{7},criteria);
checkUtility_plot(ax8,graphic_info{8},criteria);
checkUtility_graph(ax9,slip_dat{1},criteria);
checkUtility_graph(ax10,slip_dat{2},criteria);
checkUtility_graph(ax11,slip_dat{3},criteria);
checkUtility_graph(ax12,slip_dat{4},criteria);
checkUtility_graph(ax13,slip_dat{5},criteria);
checkUtility_graph(ax14,slip_dat{6},criteria);
checkUtility_graph(ax15,slip_dat{7},criteria);
checkUtility_graph(ax16,slip_dat{8},criteria);

num=inputdlg('GIVE NUMBER');
close(f);
try
	num=str2num(num{1});

	% copy correct snapshots to local storage
	system(['cp ' dump_locs{num(1)} ' ./winning_slipMeasure_' letter '/' folder_name])
	if length(num)>1
		system(['cp ' dump_locs{num(2)} ' ./secondary_slipMeasure_' letter '/' folder_name])
	end

catch %#ok<CTCH>

	% track failed attemtps
	system(['touch ./loser_slipMeasure_' letter '/' folder_name])
end

end
