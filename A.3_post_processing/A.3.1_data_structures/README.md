# A.3.1 Data Structures

The Dump class is used to parse and store a LAMMPS dump file. The SetUp and getStandard classes build a structure that specifies things such as color and data layout. Both files are used throughout the other code.

| File | Thesis description |
|---|---|
| `Dump.m` | Parses and stores a LAMMPS dump file. |
| `SINGLE_ParseSimulation.m` | This is a wrapper for the `get_activation_SYSTEMS.m` code. |
| `get_activation_SYSTEMS.m` | This code will analyze a submitted Dump file object and determine the slip systems that have been activated within it. The program groups atoms by the dislocation they are on and then fits a plane normal to them. This is the slip plane. It also analyzes the atom's slip vector's [19] to determine each dislocation's slip direction. The slip plane and slip direction together constitute a slip system. The code does not respect periodic boundaries; however, was sufficiently robust for the program's needs. |
| `standardizeSlipSystem.m` | This code changes slip systems into a standardized format. Specifically, it changes the slip direction in such a way that the slip system's that were nucleated on in this project would have a positive resolved shear stress. Slip systems that needed modification were determined by hand. |
| `SetUp.m`, `getStandard.m` | Build the `criteria` structure (paths, slip systems, colors, data layout). |
| `get_lab2grain_matrix.m` | This code specifies how the lab frame and each crystal frame relate to each other. It is specific to the bicrystal used in this project. |

## Reconstruction notes

- `Dump.m`, `select`: the line `ind=pass~=0;` uses `pass`, which is never defined. Kept as printed; as written it would error.
- `SetUp.m` uses `prefix='quad_s1'`; `launch.sh` uses `quad4_s1`.
