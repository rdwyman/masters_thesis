function criteria=SetUp()

prefix='quad_s1';

criteria.pid=81;

criteria.folder_pattern=         ['/path/to/where/files/to/analyze/are/winning_slipMeasure_a/*'];
criteria.file_name_format=       ['/path/to/supercomputer/output/' prefix '/%s/dumps/dump.%i'];
criteria.thermoval_pattern=      ['/path/to/supercomputer/output/' prefix '/%s/thermovals/'];

criteria.orig_loc='/path/to/bicrystal/ni.81.thermo.0p1.size.1.dump';

criteria.dumpsteps=0:100:1000000;

criteria.rel_slip_sys_inds_a=[ 8 9 10 11 12];
criteria.rel_slip_sys_inds_b=[12 11 7 9 8           1];

% for full version
% % criteria.rel_slip_sys_inds_a=[criteria.rel_slip_sys_inds_a setdiff(1:12,criteria.rel_slip_sys_inds_a)];
% % criteria.rel_slip_sys_inds_b=[criteria.rel_slip_sys_inds_b setdiff(1:12,criteria.rel_slip_sys_inds_b)];

criteria=getStandard(criteria);

end
