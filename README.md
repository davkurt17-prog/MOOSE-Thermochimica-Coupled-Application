# SMR Waste Chamber Model

![Chamber geometry](chamber_geometry.png)

A coupled [MOOSE](https://mooseframework.inl.gov/) / [Thermochimica](https://github.com/ORNL-CEES/thermochimica) multiphysics model of radionuclide release and retention during thermal treatment of small modular reactor (SMR) waste forms.

Developed as part of ongoing research with Dr. Gabbar's group at Ontario Tech University. Presented at the IEEE SEGE Conference Student Innovation Competition.

## What it does

The model simulates a Zircaloy-2 waste tube undergoing a prescribed heating–dwell–cooling cycle inside a plasma treatment chamber, tracking how four radionuclide-bearing elements (Ni, Sn, Fe, Cr) redistribute between the solid waste matrix and a mobile, vented phase.

It couples two solvers at every timestep:

- **MOOSE** solves the transient heat conduction PDE across the waste tube and its surrounding wall layers (SiC inner wall, ceramic insulation, SS316 outer wall), plus the mobile-species diffusion/transport PDE.
- **Thermochimica** performs a Gibbs-free-energy minimization at every node to determine the thermodynamically preferred phase distribution (oxide, metallic, liquid, or gas) of each tracked element at the local temperature and bulk composition.

The two solvers exchange information through a local equilibrium mobile fraction (`X_eq`), computed by Thermochimica from its phase output and used by MOOSE as the driving target for an Arrhenius bound→mobile conversion kinetics law. Once converted, each species diffuses through the waste matrix with its own Arrhenius diffusivity and is removed (vented) at the tube surface.

Governing equations, full parameter tables, and derivations are documented in the paper this model supports (linked below, if available).

## Files

| File | Description |
|---|---|
| `chamber_final_zircaloy2.i` | Main MOOSE input file — mesh, kernels, materials, boundary conditions, solver settings |
| `mat_zircaloy2.i` | Included material/kinetics parameter file — per-element Arrhenius kinetics and diffusivity, bulk composition, isotope/dose data |
| `ZIRC-noSUBI.dat` | Thermochimica thermodynamic database (Zircaloy system) required to run the model |
| `chamber_final_zircaloy2_out.csv` | Full timestep-by-timestep output from the reference production run |
| `chamber_final_zircaloy2_summary.csv` / `.xlsx` | Summarized results from the same run |

## Running it

Requires a working [MOOSE](https://mooseframework.inl.gov/getting_started/index.html) installation with the Thermochimica-coupled `ChemicalComposition` action available.

```bash
mpirun -n 4 ./your-app-opt -i chamber_final_zircaloy2.i
```

Key parameters (heating rate, chamber geometry, per-element kinetics) are set in `mat_zircaloy2.i` and can be overridden from the command line, e.g.:

```bash
./your-app-opt -i chamber_final_zircaloy2.i ramp_rate=20.0
```

## Status

This model is under active development. Some results (notably fast-heating-rate retention behavior) are still undergoing verification against finer time-resolution runs — see commit history / paper for current status.
