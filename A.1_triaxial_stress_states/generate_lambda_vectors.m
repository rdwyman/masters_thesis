close all
clear all
clc

addpath('./S2 Sampling Toolbox/')

% Generate a quad cube mesh
fv=QuadCubeMesh;
for i=2:4
    fv=SubdivideSphericalMesh(fv,1);
end

% print the verticies that will be the Lambda vectors
fv.vertices
