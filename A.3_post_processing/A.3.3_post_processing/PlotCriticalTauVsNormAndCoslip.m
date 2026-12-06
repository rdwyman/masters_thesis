function [fits_normAndCoslip fig_handles statistics]=PlotCriticalTauVsNormAndCoslip(simulations,criteria,grain_letter,base_name)

target_slip_indicies=criteria.(['rel_slip_sys_inds_' grain_letter]);

for ii=1:length(target_slip_indicies)
	cur_slip_index=target_slip_indicies(ii);
	fits_normAndCoslip{ii,1}=cur_slip_index;
	[fits_normAndCoslip{ii,2} fig_handles(ii) statistics(ii)]=doPlotThing(criteria,simulations,grain_letter,ii,cur_slip_index,base_name);
end

end

function [fit_normAndCoslip fig_handle statistics]=doPlotThing(criteria,simulations,grainLetter,ind,cur_slip_index,base_name)

cur_slip_system=criteria.slip_systems(cur_slip_index,:);
cur_slip_system_printer=num2str(cur_slip_system,'%i');
cur_slip_system_latex=['(' num2str(cur_slip_system(1:3)) ')_{<' num2str(cur_slip_system(4:6)) '>}'];

cur_slip_system_color=criteria.(['slip_colors_' grainLetter])(ind,:);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% find out what simulations nucleated on what slip systems and group
% accordingly. Gather nucleation point information
xval=[];
yval=[];
zval=[];
for ii=1:length(simulations) %#ok<FORPF>

	s=simulations{ii};

	if cur_slip_index==s.(['primary_nucleation_system_ind_' grainLetter])
		good(ii)=true;
		nucleation_marker_size=600;
	else
		good(ii)=false;
		nucleation_marker_size=50;
	end

	trss=s.(['trss_' grainLetter])(:,ind);
	norms=s.(['norm_' grainLetter])(:,ind);
	cosls=s.(['cosl_' grainLetter])(:,ind);

	nuc_ind=s.(['nucInd_' grainLetter]);

	xval(ii)=norms(nuc_ind);
	yval(ii)=cosls(nuc_ind);
	zval(ii)=trss(nuc_ind);

	nucleation_marker_sizes(ii)=nucleation_marker_size;

	nuc_color(ii,:)=s.(['color_' grainLetter]);

	label{ii}=s.folder_name;
end

fig_handle=figure('Name',cur_slip_system_latex,'Position',100+[0 0 500 500],'Color',[1 1 1]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% plot and get fit for normal and coslip stress

hold on
scatter3(xval(~good),yval(~good),zval(~good),nucleation_marker_sizes(~good),nuc_color(~good,:),'*');
scatter3(xval(good),yval(good),zval(good),nucleation_marker_sizes(good),nuc_color(good,:),'.');

try
	[fit_normAndCoslip G]=fit([xval(good)' yval(good)'],zval(good)','poly11');
	h=plot(fit_normAndCoslip);
	set(h,'FaceAlpha',0.5,'FaceColor',0.5*cur_slip_system_color,'EdgeColor','None');
	title(sprintf([cur_slip_system_latex '\nR^2=' num2str(G.rsquare)]),'Color',cur_slip_system_color)
	statistics.R=G.rsquare;
catch %#ok<CTCH>
	title('Could not do a fit')
	fit_normAndCoslip=[];
	statistics.R=NaN;
end

statistics.N=sum(good);

xlabel('\sigma\prime_{rns} (GPa)')
ylabel('\tau\prime_{rco} (GPa)')
zlabel('\tau\prime_{rss} (GPa)')
set(gca,'XColor',cur_slip_system_color);
set(gca,'YColor',cur_slip_system_color);
set(gca,'ZColor',cur_slip_system_color);
view(115,10)
axis tight
zoom(0.8)

hold off

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

saveas(fig_handle,['./figures/' base_name '_' cur_slip_system_printer]);

end
