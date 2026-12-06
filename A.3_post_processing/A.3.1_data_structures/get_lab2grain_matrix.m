function [ lab2grain grain2lab ] = get_lab2grain_matrix( pid, crystal )

if pid~=81
	error('This code only works for PID=81')
end

grainB2lab=[0.8165    0.4082    0.4082
	0.5345   -0.2673 -0.8018
	-0.2182    0.8729   -0.4364];
lab2grainB=grainB2lab';

grainA2lab=[0.8165    0.4082    0.4082
	0.5345   -0.8018 -0.2673
	0.2182    0.4364   -0.8729];
lab2grainA=grainA2lab';

if strcmpi(crystal,'a')
	lab2grain=lab2grainA;
else
	lab2grain=lab2grainB;
end
grain2lab=lab2grain';

end
