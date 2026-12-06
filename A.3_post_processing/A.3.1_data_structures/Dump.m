classdef Dump < handle
	%DUMP Summary of this class goes here
	%   Detailed explanation goes here

	properties (GetAccess = public, SetAccess = immutable)
		location
		timestep
		xmin
		xmax
		ymin
		ymax
		zmin
		zmax
		numatoms
		atomproperties

		% made public for HOPEFULLY rare cases that some one needs access
		% to this due to performance reasons.
		data_GENERALLY_PRIVATE
	end

	methods (Access = public)
		%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
		% constructors

		function [ this ] = Dump(location)
			if nargin==0
				warning('Warning:Ricky:no_params',['No parameters were passed to Dump constructor. '...
					'It must be passed a ''location'' parameter!']);
				return
			end

			this.location=location;

			d=readdump_all(location);

			temp=textscan(strrep(d.atomheader,'ITEM: ATOMS ',''),'%s');
			this.atomproperties=temp{1};

			this.timestep=d.timestep;
			this.numatoms=d.Natoms;
			this.xmin=d.x_bound(1);
			this.xmax=d.x_bound(2);
			this.ymin=d.y_bound(1);
			this.ymax=d.y_bound(2);
			this.zmin=d.z_bound(1);
			this.zmax=d.z_bound(2);

			this.data_GENERALLY_PRIVATE = d.atom_data;
		end

		%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
		% methods

		function [ output ] = select(this,opperandProperties,booleanTest,requestedProperties)
			% select - returns properties for rows that pass a boolean test
			%
			% opperandProperties - these are the names of properties that
			%   will be passed to the boolean test. They must be values
			%   that exist in the class's atomproperties property.
			%
			% booleanTest - this is a function handle that performs a
			%   boolean test on each row of atom data. It will be passed
			%   the each row's opperandProperties in an array. For
			%   instance, if the booleanTest was
			%        @(arg) arg(1)>5 && arg(2)<7
			%   and the opperandProperties were
			%        {'x' 'c_sym'}
			%   then the method call would
			%   return all requesetedProperties (see below) for rows that
			%   had an x value greater than 5 and a c_sym value less than 7
			%
			% requestedProperties - these are the names of properties that
			%   will be returned. A row will be returned with a column for
			%   each property
			%
			% output - an [N,M] array where N = the number of rows that
			%   passed the booleanTest and M = the number of requested
			%   properties

			% get the properties that are to be opperated on
			opperandInds=this.getColIndicies(opperandProperties);
			d=this.data_GENERALLY_PRIVATE(:,opperandInds);

			% get the row indicies that passed the function's test
			ind=pass~=0;

			% get the requested properties for each row
			requestedInds=this.getColIndicies(requestedProperties);
			output=this.data_GENERALLY_PRIVATE(ind,requestedInds);
		end

	end

	methods (Access=private)
		function [ indicies ] = getColIndicies(this,colnames)
			indicies = [];
			for index=1:length(this.atomproperties)
				[found,loc]=ismember(this.atomproperties(index),colnames);
				if found
					indicies(loc)=index; %#ok<AGROW>
				end
			end
			if length(indicies) ~= length(colnames)
				error('Cannot find one or more requested properties in dump file')
			end
		end
	end
end
