function f=plot_theoreticalYieldSurface(criteria,nucleation_criteria,grain_letter,save_name)

ind=1;

targets=1:length(nucleation_criteria);

for ii=1:length(targets);

	targ=targets(ii);

	nucleation_slip_ind=nucleation_criteria{targ,1};
	nucleation_criterion=nucleation_criteria{targ,2};

	if isempty(nucleation_criterion)
		continue
	end

	slip_system=criteria.slip_systems(nucleation_slip_ind,:);

	% build a function handle that reports if a particular stress state
	% would nucleate on the current fit
	yieldCriterion=@(ps) did_nucleate(...
		criteria.pid,ps,nucleation_criterion,slip_system,grain_letter);

	% find three points on the surface of each nucleation constraint. Do
	% this by searching in three different directions (if going forward on
	% one direction fails, then look backwards. One of the two should
	% always work)
	p1=getPrincipalsAndActivation(yieldCriterion,0,0);
	if any(isnan(p1))
		p1=getPrincipalsAndActivation(yieldCriterion,0,0+pi);
	end
	p2=getPrincipalsAndActivation(yieldCriterion,0,pi/2);
	if any(isnan(p2))
		p2=getPrincipalsAndActivation(yieldCriterion,0,pi/2+pi);
	end
	p3=getPrincipalsAndActivation(yieldCriterion,1,0);
	if any(isnan(p3))
		p3=getPrincipalsAndActivation(yieldCriterion,1e5,0+pi);
	end

	% build a matrix of three points lying on the surface of the current
	% nucleation criterion
	point_table=[p1';p2';p3'];

	% find the normal to the plane
	abc=fitNormal(point_table,false);

	% find the intercept of the plane
	d=dot(abc,p1);

	% solve for the plane equation. This represents an algebraic equation
	% of the current nucleation criterion
	planeeqs(ind,:)=[abc(:)' d];
	plane_colors(ind,:)=criteria.(['slip_colors_' grain_letter])(criteria.(['rel_slip_sys_inds_' grain_letter])==nucleation_slip_ind,:);
	ind=ind+1;
end

% see http://www.mathworks.com/matlabcentral/answers/82901-how-to-plot
% -feasible-space-in-3d-after-subtracting-multiple-inequalities
% answer by Steven Grob gathered on 2-May-2016

% density
n=0.25;
low=-50;
high=70;
vals=low:n:high;

% create coordinates
[xx,yy,zz] = meshgrid(vals,vals,vals);

region3=boolean(ones(size(xx)));
for ii=1:size(planeeqs,1)
	rr=planeeqs(ii,1)*xx+planeeqs(ii,2)*yy+planeeqs(ii,3)*zz;

	what_side=0<planeeqs(ii,4);

	if what_side
		reg{ii}=rr < planeeqs(ii,4);
		region3 = rr < planeeqs(ii,4) & region3;
	else
		reg{ii}=rr > planeeqs(ii,4);
		region3 = rr > planeeqs(ii,4) & region3;
	end
end

f=figure;
hold on
fv=isosurface(vals,vals,vals,region3,0.5);
for ii=1:length(reg)
	my_fv=isosurface(vals,vals,vals,reg{ii},0.5);
	points=intersect(my_fv.vertices,fv.vertices,'rows');

	if isempty(points)
		continue
	end

	conv_inds=convhull(points(:,1),points(:,2));
	h=patch(points(conv_inds,1),points(conv_inds,2),points(conv_inds,3),plane_colors(ii,:));
	set(h,'FaceAlpha',0.5)
end
hold off
xlim([-50 50])
ylim([-50 50])
zlim([-50 50])

% plot a line of hydrostatic stress
extreme_max=max([xlim ylim zlim]);
extrema=[0 extreme_max];
h=line(extrema,extrema,extrema);
set(h,'Color','k')
view(50,50)
xlabel('\sigma_x (GPa)')
ylabel('\sigma_y (GPa)')
zlabel('\sigma_z (GPa)')
hold off
grid on

% % print(f,['./figures/' save_name],'-dpng');
saveas(f,['./figures/' save_name]);

end

function [principals r]=getPrincipalsAndActivation(yield_criterion,pidist,theta)
% finds what principal stresses would cause nucleation to occur searching
% outwards from the piplane at particular pi coordinate (specified by
% pdist) and direction (specified by theta).
%
% This is a brute force model. There are many ways it could be improved
% including computational (use a binary search instead of searching
% outwards in increments) and analytical (algebraic intersection of the
% search direction with the yield criteria)

r=0;
ind=0;

rot2piSpace=[
	1        1      1
	1        -1     1
	1        0      -2
	];

while ind<1000

	principals=rot2piSpace*[pidist;r*sin(theta);r*cos(theta)];

	did_nucleate=yield_criterion(principals);
	if did_nucleate
		return
	end
	r=r+1e-1;
	ind=ind+1;
end

% nucleation did not occur. Return NaN values to communicate this
principals=NaN(3,1);

end

function bool_did_nuc=did_nucleate(pid,ps,nucleation_criterion,slip_system,grain_letter)

SIG_crystal=[ps(1) 0 0;0 ps(2) 0;0 0 ps(3)];

lab2grain=get_lab2grain_matrix(pid,grain_letter);
SIG_crystal=lab2grain*SIG_crystal*lab2grain';

[trss normal_stress cosl]=get_trss(SIG_crystal,slip_system);

try
	theory_trss=feval(nucleation_criterion,normal_stress,cosl);
catch %#ok<CTCH>
	theory_trss=feval(nucleation_criterion,normal_stress);
end

deviation=theory_trss-trss;

bool_did_nuc=deviation<0;

end
