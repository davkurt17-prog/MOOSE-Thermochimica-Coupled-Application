# ==============================================================================
# Radioactive Waste Treeatment Chamber -- Zircalloy-2 Tube 
# ==============================================================================
!include mat_zircaloy2.i
R_gas            = 8.314      # J/mol-K  (universal gas constant)
isotopic_fraction_Fe55       = 1.0e-6    # 
specific_activity_molar_Fe55 = 4.799e15  # Bq/mol  
mean_energy_per_decay_Fe55   = 0.0059    # MeV     
isotopic_fraction_Cr51       = 1.0e-6    # 
specific_activity_molar_Cr51 = 1.7443e17 # Bq/mol  
mean_energy_per_decay_Cr51   = 0.0325    # MeV     
isotopic_fraction_Sn121m       = 1.0e-6    # 
specific_activity_molar_Sn121m = 3.0128e14 # Bq/mol
mean_energy_per_decay_Sn121m   = 0.032     # MeV   
r_tube_inner     = 0.025      # m  
r_tube_outer     = 0.028      # m  
r_waste_orig     = 0.11       # m  
tube_y_offset    = ${fparse -(r_waste_orig - r_tube_outer)}   # rests at bottom

[Mesh]
  [disk]
    type = ConcentricCircleMeshGenerator
    num_sectors = 48
    radii = '0.11 0.12 0.13 0.20'
    rings = '15 1 1 4'
    has_outer_square = false
    preserve_volumes = true
    portion = full
    smoothing_max_it = 2
  []
  [rename_blocks]
    type = RenameBlockGenerator
    input = disk
    old_block = '1 2 3 4'
    new_block = 'waste inner_wall ceramic outer_wall'
  []
  [carve_waste]
    type = ParsedSubdomainMeshGenerator
    input = rename_blocks
    block = 'waste'
    combinatorial_geometry = 'x*x + (y-yoff)*(y-yoff) <= router*router & x*x + (y-yoff)*(y-yoff) > rinner*rinner'
    block_id = 10
    constant_names = 'yoff router rinner'
    constant_expressions = '${tube_y_offset} ${r_tube_outer} ${r_tube_inner}'
  []
  [rename_tube_temp]
    type = RenameBlockGenerator
    input = carve_waste
    old_block = '10'
    new_block = 'tube_temp'
  []
  [rename_leftover_to_void]
    type = RenameBlockGenerator
    input = rename_tube_temp
    old_block = 'waste'
    new_block = 'void'
  []
  [rename_tube]
    type = RenameBlockGenerator
    input = rename_leftover_to_void
    old_block = 'tube_temp'
    new_block = 'waste'
  []
  [waste_surface]
    type = SideSetsBetweenSubdomainsGenerator
    input = rename_tube
    primary_block = 'void'
    paired_block = 'inner_wall'
    new_boundary = 'waste_surface'
  []
  [tube_surface]
    type = SideSetsBetweenSubdomainsGenerator
    input = waste_surface
    primary_block = 'waste'
    paired_block = 'void'
    new_boundary = 'tube_surface'
  []
[]

[Variables]
  [T]
    initial_condition = ${T_lo}
  []
  [X_Ni]  block = 'waste'  initial_condition = 0.0  []
  [C_Ni]  block = 'waste'  initial_condition = 0.0  []
  [X_Sn]  block = 'waste'  initial_condition = 0.0  []
  [C_Sn]  block = 'waste'  initial_condition = 0.0  []
  [X_Fe]  block = 'waste'  initial_condition = 0.0  []
  [C_Fe]  block = 'waste'  initial_condition = 0.0  []
  [X_Cr]  block = 'waste'  initial_condition = 0.0  []
  [C_Cr]  block = 'waste'  initial_condition = 0.0  []
[]

[AuxVariables]
  [X_eq_Ni]  block = 'waste'  initial_condition = 0.0  []
  [X_src_aux_Ni]  block = 'waste'  family = MONOMIAL  order = CONSTANT  []
  [X_eq_Sn]  block = 'waste'  initial_condition = 0.0  []
  [X_src_aux_Sn]  block = 'waste'  family = MONOMIAL  order = CONSTANT  []
  [X_eq_Fe]  block = 'waste'  initial_condition = 0.0  []
  [X_src_aux_Fe]  block = 'waste'  family = MONOMIAL  order = CONSTANT  []
  [X_eq_Cr]  block = 'waste'  initial_condition = 0.0  []
  [X_src_aux_Cr]  block = 'waste'  family = MONOMIAL  order = CONSTANT  []
  [dose_field_4elem]
    block = 'waste'
    initial_condition = 0.0
  []
  [total_Ni]  block = 'waste'  initial_condition = 0.0  []
  [total_Sn]  block = 'waste'  initial_condition = 0.0  []
  [total_Fe]  block = 'waste'  initial_condition = 0.0  []
  [total_Cr]  block = 'waste'  initial_condition = 0.0  []
[]

[AuxKernels]
  [X_src_copy_Ni]  type = MaterialRealAux  variable = X_src_aux_Ni  property = X_src_Ni  block = 'waste'  []
  [X_src_copy_Sn]  type = MaterialRealAux  variable = X_src_aux_Sn  property = X_src_Sn  block = 'waste'  []
  [X_src_copy_Fe]  type = MaterialRealAux  variable = X_src_aux_Fe  property = X_src_Fe  block = 'waste'  []
  [X_src_copy_Cr]  type = MaterialRealAux  variable = X_src_aux_Cr  property = X_src_Cr  block = 'waste'  []

  [dose_field_4elem_def]
    type = ParsedAux
    variable = dose_field_4elem
    coupled_variables = 'C_Ni X_Ni C_Sn X_Sn C_Fe X_Fe C_Cr X_Cr'
    constant_names       = 'f59    f63    sa59 sa63 e59 e63 n0Ni  fSn   saSn  eSn   n0Sn  fFe   saFe  eFe   n0Fe  fCr   saCr  eCr   n0Cr'
    constant_expressions = '${isotopic_fraction_Ni59} ${isotopic_fraction_Ni63} ${specific_activity_molar_Ni59} ${specific_activity_molar_Ni63} ${mean_energy_per_decay_Ni59} ${mean_energy_per_decay_Ni63} ${n0_Ni} ${isotopic_fraction_Sn121m} ${specific_activity_molar_Sn121m} ${mean_energy_per_decay_Sn121m} ${n0_Sn} ${isotopic_fraction_Fe55} ${specific_activity_molar_Fe55} ${mean_energy_per_decay_Fe55} ${n0_Fe} ${isotopic_fraction_Cr51} ${specific_activity_molar_Cr51} ${mean_energy_per_decay_Cr51} ${n0_Cr}'
    expression = '(C_Ni + n0Ni*(1-X_Ni)) * (f59*sa59*e59 + f63*sa63*e63) + (C_Sn + n0Sn*(1-X_Sn)) * fSn*saSn*eSn + (C_Fe + n0Fe*(1-X_Fe)) * fFe*saFe*eFe + (C_Cr + n0Cr*(1-X_Cr)) * fCr*saCr*eCr'
    block = 'waste'
  []

  # ==========================================================================
  # HEATING-RATE STUDY -- per-element retained inventory fields
  # (mobile-in-domain + still-bound-solid, unweighted by isotope activity;
  # used to compute retained_frac_X in [Postprocessors] below)
  # ==========================================================================
  [total_Ni_def]  type = ParsedAux  variable = total_Ni  coupled_variables = 'C_Ni X_Ni'  constant_names = 'n0Ni'  constant_expressions = '${n0_Ni}'  expression = 'C_Ni + n0Ni*(1-X_Ni)'  block = 'waste'  []
  [total_Sn_def]  type = ParsedAux  variable = total_Sn  coupled_variables = 'C_Sn X_Sn'  constant_names = 'n0Sn'  constant_expressions = '${n0_Sn}'  expression = 'C_Sn + n0Sn*(1-X_Sn)'  block = 'waste'  []
  [total_Fe_def]  type = ParsedAux  variable = total_Fe  coupled_variables = 'C_Fe X_Fe'  constant_names = 'n0Fe'  constant_expressions = '${n0_Fe}'  expression = 'C_Fe + n0Fe*(1-X_Fe)'  block = 'waste'  []
  [total_Cr_def]  type = ParsedAux  variable = total_Cr  coupled_variables = 'C_Cr X_Cr'  constant_names = 'n0Cr'  constant_expressions = '${n0_Cr}'  expression = 'C_Cr + n0Cr*(1-X_Cr)'  block = 'waste'  []
[]

[Kernels]
  [T_time]  type = HeatConductionTimeDerivative  variable = T  []
  [T_conduction]  type = HeatConduction  variable = T  []
  [waste_volumetric_heat]
    type = BodyForce
    variable = T
    function = waste_induction_heat
    block = 'waste'
  []

  [X_time_Ni]  type = MassLumpedTimeDerivative  variable = X_Ni  block = 'waste'  []
  [X_release_Ni]  type = CoupledForce  variable = X_Ni  v = X_src_aux_Ni  coef = 1.0  block = 'waste'  []
  [C_time_Ni]  type = MassLumpedTimeDerivative  variable = C_Ni  block = 'waste'  []
  [C_diffusion_Ni]  type = MatDiffusion  variable = C_Ni  diffusivity = D_species_Ni  block = 'waste'  []
  [C_source_Ni]  type = CoupledForce  variable = C_Ni  v = X_src_aux_Ni  coef = ${n0_Ni}  block = 'waste'  []

  [X_time_Sn]  type = MassLumpedTimeDerivative  variable = X_Sn  block = 'waste'  []
  [X_release_Sn]  type = CoupledForce  variable = X_Sn  v = X_src_aux_Sn  coef = 1.0  block = 'waste'  []
  [C_time_Sn]  type = MassLumpedTimeDerivative  variable = C_Sn  block = 'waste'  []
  [C_diffusion_Sn]  type = MatDiffusion  variable = C_Sn  diffusivity = D_species_Sn  block = 'waste'  []
  [C_source_Sn]  type = CoupledForce  variable = C_Sn  v = X_src_aux_Sn  coef = ${n0_Sn}  block = 'waste'  []

  [X_time_Fe]  type = MassLumpedTimeDerivative  variable = X_Fe  block = 'waste'  []
  [X_release_Fe]  type = CoupledForce  variable = X_Fe  v = X_src_aux_Fe  coef = 1.0  block = 'waste'  []
  [C_time_Fe]  type = MassLumpedTimeDerivative  variable = C_Fe  block = 'waste'  []
  [C_diffusion_Fe]  type = MatDiffusion  variable = C_Fe  diffusivity = D_species_Fe  block = 'waste'  []
  [C_source_Fe]  type = CoupledForce  variable = C_Fe  v = X_src_aux_Fe  coef = ${n0_Fe}  block = 'waste'  []

  [X_time_Cr]  type = MassLumpedTimeDerivative  variable = X_Cr  block = 'waste'  []
  [X_release_Cr]  type = CoupledForce  variable = X_Cr  v = X_src_aux_Cr  coef = 1.0  block = 'waste'  []
  [C_time_Cr]  type = MassLumpedTimeDerivative  variable = C_Cr  block = 'waste'  []
  [C_diffusion_Cr]  type = MatDiffusion  variable = C_Cr  diffusivity = D_species_Cr  block = 'waste'  []
  [C_source_Cr]  type = CoupledForce  variable = C_Cr  v = X_src_aux_Cr  coef = ${n0_Cr}  block = 'waste'  []
[]

[ICs]
  [Zr_void]  type = ConstantIC  variable = Zr  value = 1.640e-4  block = 'void inner_wall ceramic outer_wall'  []
  [Sn_void]  type = ConstantIC  variable = Sn  value = 1.925e-6  block = 'void inner_wall ceramic outer_wall'  []
  [Fe_void]  type = ConstantIC  variable = Fe  value = 3.273e-7  block = 'void inner_wall ceramic outer_wall'  []
  [Cr_void]  type = ConstantIC  variable = Cr  value = 2.929e-7  block = 'void inner_wall ceramic outer_wall'  []
  [Ni_void]  type = ConstantIC  variable = Ni  value = 1.298e-7  block = 'void inner_wall ceramic outer_wall'  []
  [Nb_void]  type = ConstantIC  variable = Nb  value = 1.523e-7  block = 'void inner_wall ceramic outer_wall'  []
  [O_void]   type = ConstantIC  variable = O   value = 1.000e-3  block = 'void inner_wall ceramic outer_wall'  []
[]

[Functions]
  [ss316_k_T]
    type = PiecewiseLinear
    x = '300   500   800   1000  1200  1673.15  2273.15'
    y = '13.4  15.5  19.0  21.5  23.5  25.0     28.0'
  []
  [ss316_cp_T]
    type = PiecewiseLinear
    x = '300   500   800   1000  1200  1673.15  2273.15'
    y = '468   515   580   620   660   700      750'
  []
  [ceramic_k_T]
    type = PiecewiseLinear
    x = '300  800  1500  2273.15'
    y = '2.0  1.7  1.4   1.2'
  []
  [ceramic_cp_T]
    type = PiecewiseLinear
    x = '300  800  1500  2273.15'
    y = '850  1000 1080  1120'
  []
  [sic_k_T]
    type = PiecewiseLinear
    x = '300  600  800  1200  1600  2000  2273.15'
    y = '120  65   48   32    24    20    18'
  []
  [sic_cp_T]
    type = PiecewiseLinear
    x = '300  600  800  1200  1600  2000  2273.15'
    y = '675  900  1000 1130  1200  1240  1260'
  []
[]

[Materials]
  [tube_thermal]
    type = HeatConductionMaterial
    block = 'waste'
    thermal_conductivity_temperature_function = zry_k_T
    temperature = T
    specific_heat_temperature_function = waste_cp_effective
  []
  [tube_density]
    type = GenericConstantMaterial
    block = 'waste'
    prop_names = 'density'
    prop_values = '${waste_rho}'
  []

  [void_thermal]
    type = HeatConductionMaterial
    block = 'void'
    thermal_conductivity_temperature_function = void_k_T
    temperature = T
    specific_heat_temperature_function = void_cp_T
  []
  [void_density]
    type = ParsedMaterial
    block = 'void'
    property_name = density
    coupled_variables = 'T'
    constant_names = 'Patm Mair Rg'
    constant_expressions = '${P_chamber} 0.0289647 ${R_gas}'
    expression = 'Patm*Mair/(Rg*T)'
  []

  [sic_inner_wall]
    type = HeatConductionMaterial
    block = 'inner_wall'
    thermal_conductivity_temperature_function = sic_k_T
    temperature = T
    specific_heat_temperature_function = sic_cp_T
  []
  [sic_inner_wall_density]
    type = GenericConstantMaterial
    block = 'inner_wall'
    prop_names = 'density'
    prop_values = '3210.0'
  []
  [ss316]
    type = HeatConductionMaterial
    block = 'outer_wall'
    thermal_conductivity_temperature_function = ss316_k_T
    temperature = T
    specific_heat_temperature_function = ss316_cp_T
  []
  [ss316_density]
    type = GenericConstantMaterial
    block = 'outer_wall'
    prop_names = 'density'
    prop_values = '7990.0'
  []
  [ceramic]
    type = HeatConductionMaterial
    block = 'ceramic'
    thermal_conductivity_temperature_function = ceramic_k_T
    temperature = T
    specific_heat_temperature_function = ceramic_cp_T
  []
  [ceramic_density]
    type = GenericConstantMaterial
    block = 'ceramic'
    prop_names = 'density'
    prop_values = '3000.0'
  []

  [X_src_mat_Ni]
    type = ParsedMaterial
    property_name = X_src_Ni
    block = 'waste'
    coupled_variables = 'T X_Ni X_eq_Ni'
    constant_names       = 'A     Ea       Rg'
    constant_expressions = '${A_kin_Ni} ${Ea_kin_Ni} ${R_gas}'
    expression = 'A * exp(-Ea / (Rg * T)) * max(X_eq_Ni - X_Ni, 0)'
  []
  [D_solid_mat_Ni]
    type = ParsedMaterial
    property_name = D_species_Ni
    block = 'waste'
    coupled_variables = 'T'
    constant_names       = 'D0        Qd        Rg'
    constant_expressions = '${D0_solid_Ni} ${Qd_solid_Ni} ${R_gas}'
    expression = 'D0 * exp(-Qd / (Rg * T))'
  []

  [X_src_mat_Sn]
    type = ParsedMaterial
    property_name = X_src_Sn
    block = 'waste'
    coupled_variables = 'T X_Sn X_eq_Sn'
    constant_names       = 'A     Ea       Rg'
    constant_expressions = '${A_kin_Sn} ${Ea_kin_Sn} ${R_gas}'
    expression = 'A * exp(-Ea / (Rg * T)) * max(X_eq_Sn - X_Sn, 0)'
  []
  [D_solid_mat_Sn]
    type = ParsedMaterial
    property_name = D_species_Sn
    block = 'waste'
    coupled_variables = 'T'
    constant_names       = 'D0        Qd        Rg'
    constant_expressions = '${D0_solid_Sn} ${Qd_solid_Sn} ${R_gas}'
    expression = 'D0 * exp(-Qd / (Rg * T))'
  []

  [X_src_mat_Fe]
    type = ParsedMaterial
    property_name = X_src_Fe
    block = 'waste'
    coupled_variables = 'T X_Fe X_eq_Fe'
    constant_names       = 'A     Ea       Rg'
    constant_expressions = '${A_kin_Fe} ${Ea_kin_Fe} ${R_gas}'
    expression = 'A * exp(-Ea / (Rg * T)) * max(X_eq_Fe - X_Fe, 0)'
  []
  [D_solid_mat_Fe]
    type = ParsedMaterial
    property_name = D_species_Fe
    block = 'waste'
    coupled_variables = 'T'
    constant_names       = 'D0        Qd        Rg'
    constant_expressions = '${D0_solid_Fe} ${Qd_solid_Fe} ${R_gas}'
    expression = 'D0 * exp(-Qd / (Rg * T))'
  []

  [X_src_mat_Cr]
    type = ParsedMaterial
    property_name = X_src_Cr
    block = 'waste'
    coupled_variables = 'T X_Cr X_eq_Cr'
    constant_names       = 'A     Ea       Rg'
    constant_expressions = '${A_kin_Cr} ${Ea_kin_Cr} ${R_gas}'
    expression = 'A * exp(-Ea / (Rg * T)) * max(X_eq_Cr - X_Cr, 0)'
  []
  [D_solid_mat_Cr]
    type = ParsedMaterial
    property_name = D_species_Cr
    block = 'waste'
    coupled_variables = 'T'
    constant_names       = 'D0        Qd        Rg'
    constant_expressions = '${D0_solid_Cr} ${Qd_solid_Cr} ${R_gas}'
    expression = 'D0 * exp(-Qd / (Rg * T))'
  []
[]

[BCs]
  [swing_bc]
    type = FunctionDirichletBC
    variable = T
    boundary = 'waste_surface'
    function = swing
  []
  [outer_convection]
    type = ConvectiveHeatFluxBC
    variable = T
    boundary = 'outer'
    T_infinity = ${T_ambient}
    heat_transfer_coefficient = ${h_conv}
  []
  [vent_Ni]  type = DirichletBC  variable = C_Ni  boundary = 'tube_surface'  value = 0.0  []
  [vent_Sn]  type = DirichletBC  variable = C_Sn  boundary = 'tube_surface'  value = 0.0  []
  [vent_Fe]  type = DirichletBC  variable = C_Fe  boundary = 'tube_surface'  value = 0.0  []
  [vent_Cr]  type = DirichletBC  variable = C_Cr  boundary = 'tube_surface'  value = 0.0  []
[]

[Executioner]
  type = Transient
  solve_type = NEWTON
  petsc_options_iname = '-pc_type -pc_hypre_type'
  petsc_options_value = 'hypre boomeramg'
  automatic_scaling = true

  start_time = 0.0
  end_time   = ${end_time_calc}
  dtmin = 0.01
  dtmax = ${fparse end_time_calc / n_swing_steps}

  [TimeStepper]
    type = IterationAdaptiveDT
    dt = ${fparse end_time_calc / n_swing_steps}
    growth_factor = 1.5
    cutback_factor = 0.5
    optimal_iterations = 8
  []

  nl_abs_tol = 1e-5
  nl_rel_tol = 1e-4
  nl_max_its = 15
[]

[Postprocessors]
  [T_surface]  type = PointValue  variable = T  point = '0.11 0 0'  []
  [T_tube]  type = ElementAverageValue  variable = T  block = 'waste'  []

  [X_avg_Ni]  type = ElementAverageValue  variable = X_Ni  block = 'waste'  []
  [X_eq_avg_Ni]  type = ElementAverageValue  variable = X_eq_Ni  block = 'waste'  []
  [C_solid_total_Ni]  type = ElementIntegralVariablePostprocessor  variable = C_Ni  block = 'waste'  []

  [X_avg_Sn]  type = ElementAverageValue  variable = X_Sn  block = 'waste'  []
  [X_eq_avg_Sn]  type = ElementAverageValue  variable = X_eq_Sn  block = 'waste'  []
  [C_solid_total_Sn]  type = ElementIntegralVariablePostprocessor  variable = C_Sn  block = 'waste'  []

  [X_avg_Fe]  type = ElementAverageValue  variable = X_Fe  block = 'waste'  []
  [X_eq_avg_Fe]  type = ElementAverageValue  variable = X_eq_Fe  block = 'waste'  []
  [C_solid_total_Fe]  type = ElementIntegralVariablePostprocessor  variable = C_Fe  block = 'waste'  []

  [X_avg_Cr]  type = ElementAverageValue  variable = X_Cr  block = 'waste'  []
  [X_eq_avg_Cr]  type = ElementAverageValue  variable = X_eq_Cr  block = 'waste'  []
  [C_solid_total_Cr]  type = ElementIntegralVariablePostprocessor  variable = C_Cr  block = 'waste'  []

  [dose_field_4elem_max]
    type = ElementExtremeValue
    variable = dose_field_4elem
    value_type = max
    execute_on = 'INITIAL TIMESTEP_END'
    block = 'waste'
  []

  # ==========================================================================
  # EXTERNAL DOSE RATE (mSv/h at 1 m) -- point-source, unshielded, air,
  # ==========================================================================
  [dose_field_4elem_total]
    type = ElementIntegralVariablePostprocessor
    variable = dose_field_4elem
    block = 'waste'
  []
  [dose_rate_mSv_h_at_1m]
    type = ParsedPostprocessor
    pp_names = 'dose_field_4elem_total'
    constant_names = 'k R'
    constant_expressions = '1.2850e-10 1.0'
    expression = 'k * dose_field_4elem_total / (R*R)'
  []

  # ==========================================================================
  # HEATING-RATE STUDY -- retained fraction of initial inventory per element.
  # retained_frac_X = (mobile-in-domain + still-bound-solid X) / (initial X).
  # Tests the hypothesis that faster ramp_rate traps more mass in the matrix
  # (less time for diffusion to reach the vented tube_surface before the
  # equilibrium chemistry moves on).
  # ==========================================================================
  [waste_volume]  type = VolumePostprocessor  block = 'waste'  []

  [total_Ni_remaining]  type = ElementIntegralVariablePostprocessor  variable = total_Ni  block = 'waste'  []
  [total_Sn_remaining]  type = ElementIntegralVariablePostprocessor  variable = total_Sn  block = 'waste'  []
  [total_Fe_remaining]  type = ElementIntegralVariablePostprocessor  variable = total_Fe  block = 'waste'  []
  [total_Cr_remaining]  type = ElementIntegralVariablePostprocessor  variable = total_Cr  block = 'waste'  []

  [retained_frac_Ni]  type = ParsedPostprocessor  pp_names = 'total_Ni_remaining waste_volume'  constant_names = 'n0Ni'  constant_expressions = '${n0_Ni}'  expression = 'total_Ni_remaining / (n0Ni * waste_volume)'  []
  [retained_frac_Sn]  type = ParsedPostprocessor  pp_names = 'total_Sn_remaining waste_volume'  constant_names = 'n0Sn'  constant_expressions = '${n0_Sn}'  expression = 'total_Sn_remaining / (n0Sn * waste_volume)'  []
  [retained_frac_Fe]  type = ParsedPostprocessor  pp_names = 'total_Fe_remaining waste_volume'  constant_names = 'n0Fe'  constant_expressions = '${n0_Fe}'  expression = 'total_Fe_remaining / (n0Fe * waste_volume)'  []
  [retained_frac_Cr]  type = ParsedPostprocessor  pp_names = 'total_Cr_remaining waste_volume'  constant_names = 'n0Cr'  constant_expressions = '${n0_Cr}'  expression = 'total_Cr_remaining / (n0Cr * waste_volume)'  []
[]

[Outputs]
  csv = true
  [exodus]
    type = Exodus
  []
[]
