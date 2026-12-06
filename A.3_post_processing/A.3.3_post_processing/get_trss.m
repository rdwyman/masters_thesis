function [ resolvedTrss resolvedNorm resolvedCoslip ] = get_trss( SIG_crystal,slipsystems )
%GET_TRSS Summary of this function goes here
%   Detailed explanation goes here

% Archival code to derive sp13:
%{
syms dx dy dz yx yy yz nx ny nz
syms sxx sxy sxz syy syz szz
l=[dx dy dz;yx yy yz;nx ny nz]
s=[sxx sxy sxz;sxy syy syz;sxz syz szz]
lt=[dx yx nx;dy yy ny;dz yz nz]
sp=l*s*lt
sp(1,3)
sp(3,3)
%}

resolvedTrss=zeros(1,size(slipsystems,1));
resolvedNorm=zeros(1,size(slipsystems,1));
for slipsystemindex=1:size(slipsystems,1)

	slipsystem=slipsystems(slipsystemindex,:);

	n=[slipsystem(1) slipsystem(2) slipsystem(3)];
	n=n/norm(n);
	nx=n(1);
	ny=n(2);
	nz=n(3);

	d=[slipsystem(4) slipsystem(5) slipsystem(6)];
	d=d/norm(d);
	dx=d(1);
	dy=d(2);
	dz=d(3);

	y=cross(n,d);
	yx=y(1);
	yy=y(2);
	yz=y(3);

	sxx=SIG_crystal(1,1);
	sxy=SIG_crystal(2,1);   syy=SIG_crystal(2,2);
	sxz=SIG_crystal(3,1);   syz=SIG_crystal(3,2);     szz=SIG_crystal(3,3);

	%      sp13=abs(nx*(dx*sxx + dy*sxy + dz*sxz) + ny*(dx*sxy + dy*syy + dz*syz) + nz*(dx*sxz + dy*syz + dz*szz));
	sp13=nx*(dx*sxx + dy*sxy + dz*sxz) + ny*(dx*sxy + dy*syy + dz*syz) + nz*(dx*sxz + dy*syz + dz*szz);
	sp33=nx*(nx*sxx + ny*sxy + nz*sxz) + ny*(nx*sxy + ny*syy + nz*syz) + nz*(nx*sxz + ny*syz + nz*szz);
	sp23=nx*(sxx*yx + sxy*yy + sxz*yz) + ny*(sxy*yx + syy*yy + syz*yz) + nz*(sxz*yx + syz*yy + szz*yz);

	resolvedTrss(slipsystemindex)=sp13;
	resolvedNorm(slipsystemindex)=sp33;
	resolvedCoslip(slipsystemindex)=sp23;

end

end
