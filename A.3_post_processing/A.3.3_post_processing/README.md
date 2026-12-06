# A.3.3 Post Processing

This code will compute the nucleation slip system and resolved shear stresses needed for nucleation. It will produce many of the figures found through this thesis.

| File | Thesis description |
|---|---|
| `postprocess_main.m` | Main script (begins with the comment "main script"). Name chosen for this archive. |
| `get_trss.m` | This code will compute resolved shear, normal, and co-slip shear stresses on a submitted stress tensor for requested slip systems. |
| `cart2stereo.m` | Cartesian to stereographic projection, "original from Doctor Eric Homer". Printed twice in the thesis, identically; included once. |
| `GetAnswer.m` | This code analyzes each simulation after slip content and the primary nucleation slip system has been determined. It determines the resolved shear, normal, and co-slip stresses at the point of nucleation. |
| `plot_system_map.m` | This code plots a requested simulation property on a stereographic image as a function of λ vector components. It was used to generate Figures 3.2 and 4.8. |
| `PlotCriticalTauVsNormAndCoslip.m` | This code makes scatter plots of the resolved shear, normal, and co-slip stresses on each slip system at the point of nucleation. It fits a plane to the simulations that nucleated on each plot's slip system. It returns these fitting parameters for future use. It was used to generate the sub figures in Figure 3.4. |
| `print_coeffs.m` | This code prints the coefficients that are used in tables [?], [?], [?], and [?]. |
| `plot_theoreticalYieldSurface.m` | This code uses the fitting coefficients to build a yield surface in principal stress space (with the principal stresses oriented on x̂, ŷ, and ẑ). It was used to generate Figure 4.1. |

## Reconstruction notes

- `postprocess_main.m` has a bare `return` after the first plot, as printed.
- `GetAnswer.m`: one continuation line ends `...'` (stray quote, harmless in MATLAB), as printed.
- Paths such as `/home/rdw53/Documents/week_20160516/...` are as printed.
