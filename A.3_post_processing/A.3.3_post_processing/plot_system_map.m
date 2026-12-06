function f=plot_system_map(simulations,grain_letter,property,title_str,doannotate,specify_color,name,include_colorbar)

if ~exist('doannotate','var')
	doannotate=true;
end

if ~exist('specify_color','var')
	specify_color=true;
end

if ~exist('include_colorbar','var')
	axis_offset=[0 0 0 0];
else
	axis_offset=[0 0.2 0 0];
end

bar2gpa=0.0001;

bads=[];
for ii=1:length(simulations)
	s=simulations{ii};

	label{ii}=s.folder_name;

	xset(ii)=s.setx*bar2gpa;
	yset(ii)=s.sety*bar2gpa;
	zset(ii)=s.setz*bar2gpa;

	try
		tmp=s.([property grain_letter]);
		if any(isnan(tmp))
			THROW_ERROR;
		end
		c(ii,:)=tmp;
	catch %#ok<CTCH>
		if specify_color
			c(ii,:)=[0.4 0.4 0.4];
		else
			c(ii,:)=0;
		end
		bads=[bads ii];
	end
end
xval=xset(:)/max(abs(xset));
yval=yset(:)/max(abs(yset));
zval=zset(:)/max(abs(zset));

figure_size=[3.25 2];
middle_x_offset=[figure_size(1)/2 0 0 0];

f=figure('Units','Inches','Resize','off','Position',[2 2 0 0]+[0 0 figure_size],'Color',[1 1 1]);

font_size=12
x_margin_offset=[(font_size+2)/72.272 0 0 0];
% % y_margin

outer_multiplier=1.2;
for isfront=[true false]

	good=xval>=0;
	if ~isfront
		good=~good;
	end

	curx=xval(good);
	cury=yval(good);
	curz=zval(good);
	curc=c(good,:);
	[cury,curz]=cart2stereo(cury,curz,abs(curx));

	dt=DelaunayTri([cury(:) curz(:)]);
	circumcenters=dt.circumcenters;
	ti=dt.vertexAttachments;

	if isfront
		axis_side=(figure_size(1)-9*x_margin_offset(1))/2;
		axes('Units','Inches','Position',axis_offset+4*x_margin_offset+[0 0 axis_side axis_side])
		scaling=1/(outer_multiplier*max(max(circumcenters)));
	else
		axes('Units','Inches','Position',axis_offset+9*x_margin_offset+[axis_side 0 0 0]+[0 0 axis_side axis_side])
		scaling=1/(outer_multiplier*max(max(circumcenters)));
	end

	adaptive_max=max(sqrt(cury.^2+curz.^2));

	hold on
	for ii=1:length(cury)

		cur_ti=ti{ii};

		x=circumcenters(cur_ti,1);
		y=circumcenters(cur_ti,2);
		if norm([cury(ii) curz(ii)])>0.95*adaptive_max
			[th,R]=cart2pol(x,y);
			[supx,supy]=pol2cart(th,outer_multiplier*R);

			x=[x ; supx];
			y=[y ; supy];

			K=convhull(x,y);
			x=x(K);
			y=y(K);

		end
		patch(scaling*x,scaling*y,curc(ii,:));

	end
	hold off

	if isfront
		title('Tensile \sigma_x','FontSize',font_size)
	else
		title('Compressive \sigma_x','FontSize',font_size)
	end
	xlabel('\lambda_y','FontSize',font_size)
	ylabel('\lambda_z','FontSize',font_size)
	xlim([-1 1])
	ylim([-1 1])
	axis square

end

saveas(f,['./figures/' name])

end
