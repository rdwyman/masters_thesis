% the grain to analyze
grain_letter='b';

% paths
folder_base='/path/to/supercomputer/output/';
winning_base=['winning_slipMeasure_' grain_letter '/'];
loser_base=['loser_slipMeasure_' grain_letter '/'];
twinned_base=['twinned_slipMeasure_' grain_letter '/'];
multi_base=['multi_slipMeasure_' grain_letter '/'];

% get folders
folders=dir(folder_base);
orig_loc='/path/to/bicrystal/ni.81.thermo.0p1.size.1.dump';
orig=Dump(orig_loc);

criteria=SetUp();

for ii=1:length(folders)

	folder=folders(ii);

	if strcmpi(folder.name,'.')||strcmpi(folder.name,'..')
		continue
	end

	checkUtility(folder.name,criteria,grain_letter);

end
