function criteria=getStandard(criteria)

PROPS=containers.Map;
PROPS('id')=1;
PROPS('type')=2;
PROPS('x')=3;
PROPS('y')=4;
PROPS('z')=5;
PROPS('c_sv[1]')=6;
PROPS('c_sv[2]')=7;
PROPS('c_sv[3]')=8;

criteria.PROPS=PROPS;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

orig=Dump(criteria.orig_loc);
criteria.orig=orig;
orig_dat=orig.data_GENERALLY_PRIVATE;
criteria.orig_dat=orig_dat;

gb_midpoint=63;

measure_system_x_bounds=[7 11];

criteria.measureSlipSystemIds_b=sort(orig_dat(...
	orig_dat(:,PROPS('x'))<gb_midpoint-measure_system_x_bounds(1)&...
	orig_dat(:,PROPS('x'))>gb_midpoint-measure_system_x_bounds(2),...
	PROPS('id')));
criteria.isTimeToMeasureSlipSystem_b=sort(orig_dat(...
	orig_dat(:,PROPS('x'))<gb_midpoint-measure_system_x_bounds(2)&...
	orig_dat(:,PROPS('x'))>gb_midpoint-measure_system_x_bounds(2)-5,...
	PROPS('id')));

criteria.measureSlipSystemIds_a=sort(orig_dat(...
	orig_dat(:,PROPS('x'))>gb_midpoint+measure_system_x_bounds(1)&...
	orig_dat(:,PROPS('x'))<gb_midpoint+measure_system_x_bounds(2),...
	PROPS('id')));
criteria.isTimeToMeasureSlipSystem_a=sort(orig_dat(...
	orig_dat(:,PROPS('x'))>gb_midpoint+measure_system_x_bounds(2)&...
	orig_dat(:,PROPS('x'))<gb_midpoint+measure_system_x_bounds(2)+5,...
	PROPS('id')));

criteria.slip_systems=[
	1     1     1     2    -1      -1       % 1
	1     1     1     1    -2           1   % 2
	1     1     1     1     1      -2       % 3
	1    -1    -1     2     1           1   % 4
	1    -1    -1     1     2      -1       % 5
	1    -1    -1     1    -1               2      % 6
	1    -1     1     -2      -1            1      % 7
	1    -1     1     1     2       1       % 8
	1    -1     1     1    -1      -2       % 9
	1     1    -1     -2    1       -1      % 10
	1     1    -1     1    -2      -1       % 11
	1     1    -1     1     1     2         % 12
	];
criteria.slip_systems=standardizeSlipSystem(criteria.slip_systems);

% Color scheme from: http://colorbrewer2.org/
% see http://colorbrewer2.org/?type=qualitative&scheme=Paired&n=12
% gathered 16-May-2016

criteria.slip_colors_a=[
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
criteria.slip_colors_b=criteria.slip_colors_a;

end
