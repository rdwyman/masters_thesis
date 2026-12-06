function slip_systems=standardizeSlipSystem(slip_systems)

slipplanes=slip_systems(:,1:3);
slipdirections=slip_systems(:,4:6);

signThing=sign(slipplanes(:,1));
for ii=1:length(signThing)
	if signThing(ii)==0
		signThing(ii)=sign(slipplanes(ii,2));
	end
end
slipplanes=[signThing signThing signThing].*slipplanes;

signThing=sign(slipdirections(:,1));
for ii=1:length(signThing)
	if signThing(ii)==0
		signThing(ii)=sign(slipdirections(ii,2));
	end
end
slipdirections=[signThing signThing signThing].*slipdirections;

slip_systems=[slipplanes slipdirections];

for ii=1:size(slip_systems,1)
	if all(slip_systems(ii,4:6)==[2 1 -1])
		slip_systems(ii,4:6)=[-2 -1 1];
	end

	if all(slip_systems(ii,4:6)==[2 -1 1])
		slip_systems(ii,4:6)=[-2 1 -1];
	end

	if all(slip_systems(ii,4:6)==[1 1 -2])
		slip_systems(ii,4:6)=[-1 -1 2];
	end

	if all(slip_systems(ii,4:6)==[2 -1 -1])
		slip_systems(ii,4:6)=[-2 1 1];
	end
end

end
