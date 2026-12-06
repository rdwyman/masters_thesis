function [simulation dataToPlot]=GetAnswer(simulation,criteria,letter)
	[simulation dataToPlot]=getAnswer(simulation,criteria,letter);
end

function [simulation dataToPlot]=getAnswer(simulation,criteria,grain_letter)

if ~simulation.(['success_' grain_letter]);
	nuc_ind=1;
	dataToPlot.rel=NaN;
	dataToPlot.nuc_ind=nuc_ind;
	return
end

lab2grain=get_lab2grain_matrix(criteria.pid,grain_letter);
primary_slipsys_ind=simulation.(['primary_nucleation_system_ind_' grain_letter]);
rel_slipsys_inds=criteria.(['rel_slip_sys_inds_' grain_letter]);

thermovals=simulation.(['thermovals_' grain_letter]);
for ii=1:size(thermovals,1)

	entry=thermovals(ii,2:7);

	STRESS_lab=[
		entry(1) entry(4) entry(5)
		entry(4) entry(2) entry(6)
		entry(5) entry(6) entry(3)
		];
	STRESS_grain{ii}=lab2grain*STRESS_lab*lab2grain';
	[sp13s(ii,:) sp33s(ii,:) sp23s(ii,:)]=get_trss(STRESS_grain{ii},criteria.slip_systems(rel_slipsys_inds,:));

	vonMises_stress(ii)=1/sqrt(2)*sqrt(...
		(entry(1)-entry(2))^2+...
		(entry(1)-entry(3))^2+...
		(entry(2)-entry(3))^2+...
		6*(entry(4)^2+entry(5)^2+entry(6)^2));

end

nucleation_system_index=rel_slipsys_inds==primary_slipsys_ind;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% change these if wanted

if all(nucleation_system_index==0)
	simulation.(['success_' grain_letter])=false;
	nuc_ind=1;
	dataToPlot.rel=NaN;
	dataToPlot.nuc_ind=nuc_ind;
else
	rel=sp13s(:,nucleation_system_index);
	adaptive_cutoff=0.2*max(rel(1:end/2));
	[maxima,prominence]=getprominence(rel);
	inds=find(prominence>adaptive_cutoff);
	nuc_ind=maxima(inds(1));

	dump_step=criteria.dumpsteps(nuc_ind);
	dump_loc=sprintf(criteria.file_name_format,simulation.folder_name,dump_step);
	system(['cp ' dump_loc ' nucleation_dump_' grain_letter '/' simulation.folder_name '__' num2str(dump_step)]);

	dataToPlot.rel=rel;
	dataToPlot.nuc_ind=nuc_ind;

end

simulation.(['nucInd_' grain_letter])=nuc_ind;
simulation.(['trss_dat_' grain_letter])=sp13s(:,nucleation_system_index);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
try
	setStressAtNuc_lab=350000*nuc_ind/numel(criteria.dumpsteps)*[simulation.setx 0 0;0 simulation.sety 0;0 0 simulation.setz];
catch
	setStressAtNuc_lab=350000*1/numel(criteria.dumpsteps)*[simulation.setx 0 0;0 simulation.sety 0;0 0 simulation.setz];
end
setStressAtNuc_grain=lab2grain*setStressAtNuc_lab*lab2grain';
actual=get_trss(setStressAtNuc_grain,criteria.slip_systems(rel_slipsys_inds,:));
[~,tmp]=max(abs(actual));
simulation.(['theoreticalSystemBasedOffOf'...
'MaxSchmidFactor_color_setStress_' grain_letter])=criteria.(['slip_colors_' grain_letter])(tmp,:);

try
	stressAtNuc_grain=STRESS_grain{nuc_ind};
	actual=get_trss(stressAtNuc_grain,criteria.slip_systems(rel_slipsys_inds,:));

	[~,tmp]=max(abs(actual));
	simulation.(['theoreticalSystemBasedOffOf'...
'MaxSchmidFactor_color_actualStress_' grain_letter])=criteria.(['slip_colors_' grain_letter])(tmp,:);
catch
	simulation.(['theoreticalSystemBasedOffOf'...'
'MaxSchmidFactor_color_actualStress_' grain_letter])=NaN;
end

simulation.(['trss_' grain_letter])=sp13s;
simulation.(['norm_' grain_letter])=sp33s;
simulation.(['cosl_' grain_letter])=sp23s;

simulation.(['trssAtNuc_' grain_letter])=sp13s(nuc_ind,nucleation_system_index);

color=criteria.(['slip_colors_' grain_letter])(primary_slipsys_ind==rel_slipsys_inds,:);
if isempty(color)
	color=[NaN NaN NaN];
end
simulation.(['color_' grain_letter])=color;

end
