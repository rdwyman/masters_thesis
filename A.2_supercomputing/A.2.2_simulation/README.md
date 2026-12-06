# A.2.2 Simulation

`launch.sh`: The following will submit jobs to run each simulation on the super computer. Serial or GPU accelerated submission scripts are possible.

`submit_serial.sh`: This submission script will run a single simulation serially (on a single processor). It can be used by setting the `exe_type` variable in `launch.sh` to `serial`.

`submit_gpu.sh`: This submission script will run a single simulation on GPU accelerated hardware. It can be used by setting the `exe_type` variable in `launch.sh` to `gpu`.

`script.in`: This LAMMPS input file instructs LAMMPS how to run a triaxial simulation. It calculates local stress and prints snap shots of the simulation periodically so we can later determine the slip system the GB nucleates on. It requires a LAMMPS executable with the optional VORONOI package and the custom `compute_slip_atom.h` and `compute_slip_atom.cpp` files (see A.2.3).

## Reconstruction notes

- `script.in` is named for what `launch.sh` copies (`script=./script.in`); the thesis listing is unnamed.
- `launch.sh`: the PDF showed `-output=` / `-job-name=` with the string quoting stripped. I wrote `--output=` / `--job-name=` and restored the awk string concatenation. The argument order matches the `submit_*.sh` scripts.
- `script.in`: the three `fix ... print` lines had lost their quotes and the argument after `title`; I restored the quotes and used `title ""`. The final `run ... every 1000` line was garbled in the PDF (`if 'nde f ect >nkill' then 'quit'`); it is reconstructed as `"if '${ndefect}>${nkill}' then 'quit'"`.
- Kept as printed: `DIRFILE=DIR/FILE` (no `$`) in both submit scripts, and `prefix=quad4_s1` here versus `quad_s1` in `SetUp.m`.
