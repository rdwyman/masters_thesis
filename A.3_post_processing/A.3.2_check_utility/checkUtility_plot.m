function checkUtility_plot( ax,graphicStuff,criteria )

if ~isstruct(graphicStuff)
	return
end

atoms=graphicStuff.atoms;
colonies=graphicStuff.colonies;
colonyslipdirectionindicies=graphicStuff.colonyslipdirectionindicies;
colonyslipplaneindicies=graphicStuff.colonyslipplaneindicies;
slipdirectioninfo=graphicStuff.slipdirectioninfo;
slipplaneinfo=graphicStuff.slipplaneinfo;
planeStuff=graphicStuff.colony_slipplanes;
dirStuff=graphicStuff.colony_slipdirections;

cc=[
	31,120,180
	51,160,44
	227,26,28
	255,127,0
	106,61,154
	177,89,40
	166,206,227
	178,223,138
	251,154,153
	253,191,111
	202,178,214
	255,255,153
	]/256;

axes(ax) %#ok<MAXES>
hold on
for ii=1:length(colonies)

	slip_sys=[planeStuff(ii,:) dirStuff(ii,:)];

	[a,b]=ismember(slip_sys,criteria.slip_systems,'rows');
	if a==0
		color=[0.1 0.1 0.1];
	else
		color=cc(b,:);
	end

	cur=atoms(colonies{ii},1:3);

	center=mean(cur);

	uvw1=slipdirectioninfo(colonyslipdirectionindicies(ii)).lab;
	quiver3(center(1),center(2),center(3),uvw1(1),uvw1(2),uvw1(3));

	uvw2=slipplaneinfo(colonyslipplaneindicies(ii)).lab;
	quiver3(center(1),center(2),center(3),uvw2(1),uvw2(2),uvw2(3));

	scatter3(cur(:,1),cur(:,2),cur(:,3),40,color);
	view([0 -1 0])

end
hold off
axis equal
title(num2str(graphicStuff.dump_step))

end
