#!/bin/bash

#SBATCH --ntasks=24
#SBATCH --gres=gpu:4
#SBATCH --time=3:00:00   # walltime
#SBATCH --exclusive
#SBATCH --mem-per-cpu=2048M   # memory per CPU core

name=$1
vecty=$2
vectz=$3
vectx=$4
prefix=$5

module load cuda/6.5.14

mkdir /path/to/compute/output/$prefix/$name
mkdir /path/to/compute/output/$prefix/$name/dumps/
mkdir /path/to/compute/output/$prefix/$name/thermovals/
mkdir /path/to/compute/output/$prefix/$name/others/

DIR=$( cd $( dirname $BASH_SOURCE[0] ) && pwd )
FILE=`basename $0`
DIRFILE=DIR/FILE

echo Look Here
echo $DIR
echo $FILE

cp -a $DIRFILE /path/to/compute/output/$prefix/$name/others/submission_script.sh
cp -a /path/to/compute/staging/scripts/$prefix.in /path/to/compute/output/$prefix/$name/others/script.in
cp -a /path/to/compute/staging/datafiles/$prefix.data /path/to/compute/output/$prefix/$name/others/datafile.data

time mpirun /path/to/lammps/executable/lmp_gpu_exe \
        -log /path/to/compute/output/$prefix/$name/others/lammps.log \
        -in /path/to/compute/output/$prefix/$name/others/script.in \
        -sf gpu -pk gpu 4 \
        -var NAME $name \
        -var FORCE_X $vectx \
        -var FORCE_Y $vecty \
        -var FORCE_Z $vectz \
        -var PREFIX $prefix
