function s=ParseSimulation(non_global_id,folder_name,criteria,letter)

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

figure
hold on
plot_index=maxima(inds(1));
plot(criteria.dumpsteps(1:length(vons)),vons)
plot(criteria.dumpsteps(max_von_ind),vons(plot_index),'*')
title(s.folder_name)
hold off

s.non_global_id=non_global_id;
s.(['nuc_content_' letter])=NaN;
s.(['primary_nucleation_system_ind_' letter])=NaN;
s.(['percent_content_on_primary_' letter])=NaN;
s.(['numatomsused_' letter])=0;
s.(['success_' letter])=false;

dump_loc=['winning_slipMeasure_' letter '/' folder_name];

tmp=SINGLE_ParseSimulation(criteria,dump_loc,letter);
primary_slip_system=tmp.primary_nucleation_system_ind;
percent_content_on_primary=tmp.percent_content_on_primary;
nuc_content=tmp.nucleation_content;
num_atoms_used=sum(nuc_content(:,end));

s.(['nuc_content_' letter])=nuc_content;
s.(['primary_nucleation_system_ind_' letter])=primary_slip_system;
s.(['percent_content_on_primary_' letter])=percent_content_on_primary;
s.(['numatomsused_' letter])=num_atoms_used;
s.(['success_' letter])=true;

end
