function [ mydata colonyinfo fig graphic_info ]=get_activation_SYSTEMS(dump,dislocationids,referencedump,pid,grain_letter,doplot,criteria)

fig=[];

warning ('off','all');

[lab2grain grain2lab]=get_lab2grain_matrix(pid,grain_letter);

slipdirectioninfo_full=setup_slipdirectioninfo(grain2lab,true,true);
slipdirectioninfo_part=setup_slipdirectioninfo(grain2lab,false,true);

slipdirectioninfo=[slipdirectioninfo_full slipdirectioninfo_part];

slipplaneinfo=setup_slipplaneinfo(grain2lab);

dislocationids=sort(dislocationids);
atoms=dump.select({'id'},@(args) ismember(args(1),dislocationids),{'x','y','z','c_sv[1]','c_sv[2]','c_sv[3]','id'});

if ~isnumeric(referencedump)
	s=[(dump.xmax-dump.xmin)/(referencedump.xmax-referencedump.xmin) (dump.ymax-dump.ymin)/(referencedump.ymax-referencedump.ymin) (dump.zmax-dump.zmin)/(referencedump.zmax-referencedump.zmin)];
	for ii=1:size(atoms,1)
		aa=atoms(ii,:);
		atoms(ii,:)=[aa(1)*s(1) aa(2)*s(2) aa(3)*s(3) aa(4)*s(1) aa(5)*s(2) aa(6)*s(3) aa(7)];
	end
end

slipdirectionindicies=get_slipdirections(atoms(:,4:6),lab2grain,slipdirectioninfo);
% % if doplot
% %     fig=figure;
% %     [ax1 ax2]=show_slipdirections(atoms,slipdirectionindicies,slipdirectioninfo);
% % end

[colonies colonyslipdirectionindicies colonyatoms]=get_colonies(atoms,slipdirectionindicies,3,4);
% % if doplot
% %     disp(['NUM COLONIES ' num2str(numel(colonies))])
% %     ax3=show_colonies(colonyatoms,colonies);
% % end

colonyslipplaneindicies=get_colony_slipplanes(atoms,colonies,lab2grain,slipplaneinfo);

% % if doplot
% %     axs=[ax1,ax2,ax3,ax4];
% % % %         arrayfun(@(handle) view(handle,[0 -1 0]),axs);
% %     Link=linkprop(axs,{'CameraUpVector','CameraPosition','CameraTarget'});
% %     setappdata(gcf,'StoreTheLink',Link);
% % else
% %     fig=NaN;
% % end

% format data
colony_sizes=cellfun(@(args) length(args),colonies)';
colony_slipplanes=cell2mat(arrayfun(@(args) slipplaneinfo(args).grain.integer,colonyslipplaneindicies,'UniformOutput',false));
colony_slipdirections=cell2mat(arrayfun(@(args) slipdirectioninfo(args).grain.integer,colonyslipdirectionindicies,'UniformOutput',false));

val=standardizeSlipSystem([colony_slipplanes colony_slipdirections]);
colony_slipplanes=val(:,1:3);
colony_slipdirections=val(:,4:6);

graphic_info.atoms=atoms;
graphic_info.colonies=colonies;
graphic_info.colonyslipdirectionindicies=colonyslipdirectionindicies;
graphic_info.colonyslipplaneindicies=colonyslipplaneindicies;
graphic_info.slipdirectioninfo=slipdirectioninfo;
graphic_info.slipplaneinfo=slipplaneinfo;
graphic_info.colony_slipplanes=colony_slipplanes;
graphic_info.colony_slipdirections=colony_slipdirections;

figure
if doplot
	ax4=show_processeddata(atoms,colonies,colonyslipdirectionindicies,colonyslipplaneindicies,...
		slipdirectioninfo,slipplaneinfo,criteria,...
		colony_slipplanes,colony_slipdirections);
end

dat=[colony_slipplanes colony_slipdirections colony_sizes];
dat=sortrows(dat,7);

dat=[dat dot(dat(:,1:3),dat(:,4:6),2)];

% bin data into slip systems
mydata=containers.Map('KeyType','char','ValueType','double');
for ii=1:size(dat,1)
	slipsystem=num2str(dat(ii,1:6));
	if ~mydata.isKey(slipsystem)
		mydata(slipsystem)=0;
	end
	mydata(slipsystem)=mydata(slipsystem)+dat(ii,7);
end

colonyinfo.colony_sizes=colony_sizes;
colonyinfo.colony_slipplanes=colony_slipplanes;
colonyinfo.colony_slipdirections=colony_slipdirections;

% DO NOT RETURN THIS!!! THEY ARE INDEXES WITHOUT MEANING!!!
% % colonyinfo.colonies=colonies;

colony_ids=cell(1,length(colonies));
for ii=1:length(colonies)
	colony_ids{ii}=atoms(colonies{ii},7)';
end

colonyinfo.colony_ids=colony_ids;

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [colonies colonyslipdirectionindicies atoms]=get_colonies(atoms,slipdirectionindicies,minatomsperplane,shellsize)

ind=1;
activatedslipdirectionindicies=unique(slipdirectionindicies);

colonyslipdirectionindicies=[];
colonies=[];

for ii=1:length(activatedslipdirectionindicies)

	candidates=find(slipdirectionindicies==activatedslipdirectionindicies(ii))';
	% %     length(candidates)

	while ~isempty(candidates)
		target=candidates(1);
		[colony candidates]=findcolony(atoms,target,candidates,target,shellsize);

		if length(colony)>=minatomsperplane
			colonies{ind}=colony;
			colonyslipdirectionindicies(ind)=activatedslipdirectionindicies(ii);
			ind=ind+1;
		end
	end

end

colonyslipdirectionindicies=colonyslipdirectionindicies(:);

end

function [curcolony candidates]=findcolony(atoms,target,candidates,curcolony,shellsize)

shellindicies=findallinshell(atoms,target,candidates,shellsize);

curcolony=[curcolony shellindicies];
candidates=setdiff(candidates,shellindicies);

% recurse, break condition will be met when there are no shell indicies
for ii=1:length(shellindicies)
	[curcolony candidates]=findcolony(atoms,shellindicies(ii),candidates,curcolony,shellsize);
end

candidates=setdiff(candidates,curcolony);

curcolony=unique(curcolony);

end

function shellindicies=findallinshell(atoms,target,candidates,shellsize)
target_pos=atoms(target,1:3);

shellindicies=[];
for ii=1:length(candidates)
	if pdist([target_pos ; atoms(candidates(ii),1:3)])<shellsize
		shellindicies=[shellindicies candidates(ii)];
	end
end

end

function colony_slip_indices=get_colony_slipplanes(atoms,colonies,lab2grain,slipplaneinfo)

colony_slip_indices=zeros(length(colonies),1);
for ii=1:length(colonies)
	colonypositions=atoms(colonies{ii},1:3);
	slipplane=fitNormal(colonypositions,false);
	slipplane=lab2grain*slipplane(:);
	slipplane=slipplane/norm(slipplane);

	angs=zeros(1,length(slipplaneinfo));
	for jj=1:length(slipplaneinfo)
		slipplane2=slipplaneinfo(jj).grain.normalized;
		ang=acosd(dot(slipplane,slipplane2));
		ang=abs(ang);
		ang=min(abs([ang ang-180]));
		angs(jj)=ang;
	end
	[~,colony_slip_indices(ii)]=min(angs);
	% %     min(angs)
end

end

function [ slip_direction_indicies ] = get_slipdirections(atom_slip_directions_lab,lab2grain,slipdirectioninfo )

slip_direction_indicies=zeros(length(atom_slip_directions_lab),1);
for ii=1:length(atom_slip_directions_lab)

	slipdir=atom_slip_directions_lab(ii,:);
	slipdir=lab2grain*slipdir(:);
	slipdir=slipdir/norm(slipdir);

	angs=zeros(1,length(slipdirectioninfo));
	for jj=1:length(slipdirectioninfo)
		slipdir2=slipdirectioninfo(jj).grain.normalized;
		ang=acosd(dot(slipdir,slipdir2));
		ang=abs(ang);
		% %             ang=min(abs([ang ang-180]));
		angs(jj)=ang;
	end
	[~,slip_direction_indicies(ii)]=min(angs);
end

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% visualization functions

function [ax1 ax2]=show_slipdirections(atoms,slipdirectionindicies,slipdirectioninfo)

% plot the raw data
ax1=subplot(2,2,1);
hold on
scatter3(atoms(:,1),atoms(:,2),atoms(:,3));
quiver3(atoms(:,1),atoms(:,2),atoms(:,3),atoms(:,4),atoms(:,5),atoms(:,6));
hold off
axis equal

% plot the data with standardized slip directions
ax2=subplot(2,2,2);
uu=unique(slipdirectionindicies);
cc=jet(length(uu));
hold on
for ii=1:length(uu)
	goodindicies=find(slipdirectionindicies==uu(ii));

	scatter3(atoms(goodindicies,1),atoms(goodindicies,2),atoms(goodindicies,3),40,cc(ii,:));
	slipdirectionlab=slipdirectioninfo(uu(ii)).lab;
	slipdirs=[ones(length(goodindicies),1)*slipdirectionlab(1) ones(length(goodindicies),1)*slipdirectionlab(2) ones(length(goodindicies),1)*slipdirectionlab(3)];
	quiver3(atoms(goodindicies,1),atoms(goodindicies,2),atoms(goodindicies,3),slipdirs(:,1),slipdirs(:,2),slipdirs(:,3));
end
hold off
axis equal

end

function [ ax1 ]=show_colonies(atoms,colonies)

figure
cc=hsv(length(colonies));
for ii=1:length(colonies)
	subplot(4,4,ii)
	scatter3(atoms(colonies{ii},1),atoms(colonies{ii},2),atoms(colonies{ii},3),40,cc(ii,:));
	view([0 -1 0])
end
ax1=123;

end

function [ax1]=show_processeddata( atoms,colonies,colonyslipdirectionindicies,...
	colonyslipplaneindicies,slipdirectioninfo,slipplaneinfo,criteria,planeStuff,dirStuff )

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

ax1=figure('Position',[100 100 600 600]);
hold on
for ii=1:length(colonies)

	slip_sys=[planeStuff(ii,:) dirStuff(ii,:)];

	[a,b]=ismember(slip_sys,criteria.slip_systems,'rows');
	if a==0
		continue
	end

	cur=atoms(colonies{ii},1:3);



	center=mean(cur);

	uvw1=slipdirectioninfo(colonyslipdirectionindicies(ii)).lab;
	quiver3(center(1),center(2),center(3),uvw1(1),uvw1(2),uvw1(3));

	uvw2=slipplaneinfo(colonyslipplaneindicies(ii)).lab;
	quiver3(center(1),center(2),center(3),uvw2(1),uvw2(2),uvw2(3));

	scatter3(cur(:,1),cur(:,2),cur(:,3),40,cc(b,:));
	view([0 -1 0])

end
hold off
axis equal

end

function [ slipdirectioninfo ] = setup_slipdirectioninfo(grain2lab,full,keepsign)
%SETUP_SLIPDIRECTIONINFO Summary of this function goes here
%   Detailed explanation goes here
if full
	rawslipdirections=[
		0 1 1
		0 1 -1
		1 0 1
		1 0 -1
		1 1 0
		1 -1 0
		];
else
	rawslipdirections=[
		2 1 1
		2 -1 1
		2 1 -1
		1 2 1
		-1 2 1
		1 2 -1
		1 1 2
		-1 1 2
		1 -1 2
		-2 1 1
		-2 -1 1
		-2 1 -1
		1 -2 1
		-1 -2 1
		1 -2 -1
		1 1 -2
		-1 1 -2
		1 -1 -2
		];

end

if keepsign
	rawslipdirections=[rawslipdirections ; -rawslipdirections];
end

for ii=1:length(rawslipdirections)
	curdir=rawslipdirections(ii,:);
	slipdirectioninfo(ii).grain.integer=curdir;
	slipdirectioninfo(ii).grain.normalized=curdir/norm(curdir);
	slipdirectioninfo(ii).lab=(grain2lab*slipdirectioninfo(ii).grain.normalized(:))';
end

end

function slipplaneinfo=setup_slipplaneinfo(grain2lab)

rawslipplanes=[
	1 1 1
	-1 1 1
	1 -1 1
	1 1 -1
	];

for ii=1:length(rawslipplanes)
	curdir=rawslipplanes(ii,:);
	slipplaneinfo(ii).grain.integer=curdir;
	slipplaneinfo(ii).grain.normalized=curdir/norm(curdir);
	slipplaneinfo(ii).lab=(grain2lab*slipplaneinfo(ii).grain.normalized(:))';
end
end
