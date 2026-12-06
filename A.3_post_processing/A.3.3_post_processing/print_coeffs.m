function print_coeffs(fits_normAndCoslip,statistics,grain_letter,criteria,file_loc)

fid=fopen(file_loc,'w')

fprintf(fid,['Fitting parameters for Grain ' upper(grain_letter) ': (version 1)\n'])
for ii=1:size(fits_normAndCoslip,1)
	ss=criteria.slip_systems(fits_normAndCoslip{ii,1},:);
	try
		str=['   Slip System=(' num2str(ss(1:3)) ')<' num2str(ss(4:6)) '>\ttau_crss=' num2str(fits_normAndCoslip{ii,2}.p00) '\tsigma_crns=' num2str(-fits_normAndCoslip{ii,2}.p00/fits_normAndCoslip{ii,2}.p10) '\ttau_crcs=' num2str(-fits_normAndCoslip{ii,2}.p00/fits_normAndCoslip{ii,2}.p01) '\tR=' num2str(statistics(ii).R) '\tN=' num2str(statistics(ii).N) '\n'];
	catch %#ok<CTCH>
		str=['   Slip System=(' num2str(ss(1:3)) ')<' num2str(ss(4:6)) '>\tNO FIT POSSIBLE\t\n'];
	end
	fprintf(fid,str)
end
fprintf(fid,['Fitting parameters for Grain ' upper(grain_letter) ': (version 2)\n'])
for ii=1:size(fits_normAndCoslip,1)
	ss=criteria.slip_systems(fits_normAndCoslip{ii,1},:);
	try
		str=['   Slip System=(' num2str(ss(1:3)) ')<' num2str(ss(4:6)) '>\ttau_crss=' num2str(fits_normAndCoslip{ii,2}.p00)...
			'\ttau_crss/sigma_crns=' num2str(fits_normAndCoslip{ii,2}.p10) '\ttau_crss/tau_crcs=' num2str(fits_normAndCoslip{ii,2}.p01)...
			'\tR=' num2str(statistics(ii).R) '\tN=' num2str(statistics(ii).N) '\n'];
	catch %#ok<CTCH>
		str=['   Slip System=(' num2str(ss(1:3)) ')<' num2str(ss(4:6)) '>\tNO FIT POSSIBLE\t\n'];
	end
	fprintf(fid,str)
end

fclose(fid);

end
