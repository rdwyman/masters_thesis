function [s graphic_info]=SINGLE_ParseSimulation(criteria,dump_loc,letter,do_show)

if ~exist('do_show')
	do_show=false;
end

snap_shot_dump=Dump(dump_loc);
s=[];
[s graphic_info]=ParseGrainLetter(s,criteria,letter,snap_shot_dump,do_show);

end

function [s graphic_info]=ParseGrainLetter(s,criteria,grainLetter,snap_shot_dump,do_show)

% determine the dislocation content of the simulation after it nucleated
% Only use atoms within user defined ranges

if grainLetter=='a'
	evaluation_ids=criteria.orig.select({'x'},@(args) args(1) < 60 && args(1) > 50,{'id'});
else
	evaluation_ids=criteria.orig.select({'x'},@(args) args(1) > 66 && args(1) < 76,{'id'});
end

[mymap,~,~,graphic_info]=get_activation_SYSTEMS(snap_shot_dump,evaluation_ids,criteria.orig,criteria.pid,grainLetter,do_show,criteria);

% format mymap for better consumption
keys=mymap.keys;
for ii=1:length(mymap.keys)
	key=keys{ii};
	val=mymap(key);
	entries(ii,:)=[str2num(key) val]; %#ok<ST2NM>
end
entries=sortrows(entries,-7);
entries=[standardizeSlipSystem(entries(:,1:6)) entries(:,7)];

tmp=NaN;
primary_slip_sys=entries(1,1:6);
percent_primary=100*entries(1,7)/sum(entries(:,7));
for kk=1:size(criteria.slip_systems,1)
	if all(criteria.slip_systems(kk,:)==primary_slip_sys)
		tmp=kk;
		break
	end
end
if isnan(tmp)
	warning('WARNING:RICKY:UNKNOWN_SLIP_SYSTEM',['UNKNOWN SLIP SYSTEM ENCOUNTERED! ' num2str(primary_slip_sys) ' PLEASE ADD IT TO THE SetUp.m FILE!'])
	tmp=-1;
end
primary_nucleation_system_ind=tmp;

s.nucleation_content=entries;
s.primary_nucleation_system_ind=primary_nucleation_system_ind;
s.percent_content_on_primary=percent_primary;

end
