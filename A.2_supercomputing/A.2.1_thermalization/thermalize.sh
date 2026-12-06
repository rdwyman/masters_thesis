#!/bin/bash

JOB_MSG=`
sbatch <<SBATCH_EOF
#!/bin/bash

#SBATCH --ntasks=24
#SBATCH --time=10:00:00   # walltime
#SBATCH --mem-per-cpu=2048M   # memory per CPU core
#SBATCH --output=./tmp/thermalize.$1.slurm
#SBATCH --gres=gpu:4

time mpirun /path/to/lammps/executable/lmp_gpu_exe <<THERMALIZE_EOF -log ./tmp/thermalize.log -sf gpu -pk gpu 4 -nocite

units metal
boundary p p p
atom_style atomic
pair_style eam/alloy

read_data ./ni.81.data
pair_style eam/alloy
pair_coeff * * ./ni1.set Ni Ni Ni Ni Ni
neighbor 2 bin

replicate 1 $1 $1

velocity all create 0.2 54321 dist gaussian
fix ensemble all npt temp 0.1 0.1 0.3 x 0 0 5 y 0 0 5 z 0 0 5 nreset 1
run 100000

write_data ./thermalized/ni.81.thermo.0p1.size.$1.data
THERMALIZE_EOF

SBATCH_EOF
`

JOB_ID=${JOB_MSG##* }

sbatch <<SBATCH_EOF
#!/bin/bash

#SBATCH --ntasks=1
#SBATCH --time=10:00:00   # walltime
#SBATCH --mem-per-cpu=2048M   # memory per CPU core
#SBATCH --output=./tmp/orig.$1.slurm
#SBATCH --depend=afterok:$JOB_ID

time mpirun /path/to/lammps/executable/lmp_exe <<DUMP -log ./tmp/orig.$1.log

units metal
boundary p p p
atom_style atomic
pair_style eam/alloy

# set up stress calculations
read_data ./thermalized/ni.81.thermo.0p1.size.$1.data
pair_style eam/alloy
pair_coeff * * ./ni1.set Ni Ni Ni Ni Ni
neighbor 2 bin

compute sv all slip/atom 0.01 3.52
compute cna all cna/atom 3.0046
dump dump_dislocations all custom 500 ./thermalized/ni.81.thermo.0p1.size.$1.dump id type x y z c_sv[1] c_sv[2] c_sv[3] c_cna

run 0

DUMP_EOF

SBATCH_EOF
