# A.2.3 Slip Vector Compute Code

The following code implements a compute in LAMMPS to calculate the slip vector as proposed in [19]. It was emailed to me by Doctor Homer on 13-April-2015. For help compiling LAMMPS with a custom compute, see lammps.sandia.gov/doc/Section_modify.html (current as of 24-May-2016).

| File | Notes |
|---|---|
| `compute_slip_atom.h` | Header. |
| `compute_slip_atom.cpp` | Double quotes stripped by the typesetter were restored (`#include "..."`, error strings, `"STORE"`, `"_COMPUTE_STORE"`). |
