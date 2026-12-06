#!/bin/bash

# this string specifies what to name the root folder and sub folders for the simulations
prefix=quad4_s1

script=./script.in
data_in=./path/to/inputfile/ni.81.thermo.0p1.size.1.data

cp $script /path/to/compute/staging/scripts/$prefix.in
cp $data_in /path/to/compute/staging/datafiles/$prefix.data

mkdir /path/to/compute/output/$prefix

# 'serial' can be changed to 'gpu' to use GPU accelerated hardware
awk -v exe_type=serial -v prefix=$prefix -v stress=-1000000 '{
        vectx=$1*stress
        vecty=$2*stress
        vectz=$3*stress
        vectx_pos=-1*$1*stress
        vecty_pos=-1*$2*stress
        vectz_pos=-1*$3*stress
        name=prefix "_" vectx_pos "_" vecty_pos "_" vectz_pos
        cmd_line_args="--output=/path/to/comute/staging/slurms/" name ".slurm --job-name=" name " ./submit_" exe_type ".sh " name " " vecty " " vectz " " vectx " " prefix
        system("sbatch " cmd_line_args)
} ' /path/to/triaxial/stress/states/quadCubeSubdivide_4.txt
