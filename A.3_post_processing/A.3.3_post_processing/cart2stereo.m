function [X,Y]=cart2stereo(x,y,z,plane)
% original from Doctor Eric Homer, sent to Ricky Wyman in an email on 20160516

% cartesian to stereographic
%assuming x,y,z input is already normalized
if nargin < 4
	plane=3;
end
if plane==1 %projection of the y-z plane at x=0
	X=y.*(1./(x+1));
	Y=z.*(1./(x+1));
elseif plane==2 %projection of the x-z plane at y=0
	Y=x.*(1./(y+1));
	X=z.*(1./(y+1));
elseif plane==3 %projection of the x-y plane at z=0
	X=x.*(1./(z+1));
	Y=y.*(1./(z+1));
else
	error('plane must be equal to 1,2,3')
end
end
