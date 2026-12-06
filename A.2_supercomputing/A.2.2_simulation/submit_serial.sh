#!/bin/bash

#SBATCH --ntasks=1
#SBATCH --time=48:00:00   # walltime
#SBATCH --nodes=1
#SBATCH --mem-per-cpu=2048M   # memory per CPU core

name=$1
vecty=$2
vectz=$3
vectx=$4
prefix=$5

mkdir /path/to/compute/output/$prefix/$name
mkdir /path/to/compute/output/$prefix/$name/dumps/
mkdir /path/to/compute/output/$prefix/$name/thermovals/
mkdir /path/to/compute/output/$prefix/$name/others/

DIR=$( cd $( dirname $BASH_SOURCE[0] ) && pwd )
FILE=`basename $0`
DIRFILE=DIR/FILE
cp -a $DIRFILE /path/to/compute/output/$prefix/$name/others/submission_script.sh
cp -a /path/to/compute/staging/scripts/$prefix.in /path/to/compute/output/$prefix/$name/others/script.in
cp -a /path/to/compute/staging/datafiles/$prefix.data /path/to/compute/output/$prefix/$name/others/datafile.data

time /path/to/lammps/executable/lmp_exe \
        -log /path/to/compute/output/$prefix/$name/others/lammps.log \
        -in /path/to/compute/output/$prefix/$name/others/script.in \
        -var NAME $name \
        -var FORCE_X $vectx \
        -var FORCE_Y $vecty \
        -var FORCE_Z $vectz \
        -var PREFIX $prefix
