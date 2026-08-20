# ==============================================================================
# MATERIAL FILE — ZIRCALOY-2, TRACKED SPECIES: Ni, Sn, Fe, Cr
# ------------------------------------------------------------------------------
# Instructions -- 6 steps, in file order:
#   STEP 1  Chamber conditions      -- heating schedule (ramp/hold/cool), ambient T
#   STEP 2  Waste physical properties -- density, chamber pressure
#   STEP 3  Functions               -- thermal conductivity/specific heat vs. T
#   STEP 4  Per-element kinetics    -- ONE block per tracked element, same
#                                       6 lines each -- copy/paste to add more
#   STEP 5  Thermochimica setup     -- element list + thermodynamic database file
#   STEP 6  Composition + isotopes  -- bulk element amounts + radioactivity data
# ==============================================================================

# ---- STEP 1: chamber conditions / temperature sweep --------------------------
ramp_rate        = 2.0        # K/s  heating/cooling rate — study variable
n_swing_steps    = 150        # time resolution of the swing. For a quick check:
                              #   ... n_swing_steps=8
T_lo             = 873.15     # K   swing bottom = initial condition
T_hi             = 2273.15    # K   swing top
t_dwell          = 900.0      # s   hold time at T_hi before cooling back down
t_peak_start     = ${fparse (T_hi - T_lo) / ramp_rate}   # ramp-up ends / dwell begins
t_peak_end       = ${fparse t_peak_start + t_dwell}      # dwell ends / ramp-down begins
end_time_calc    = ${fparse t_peak_end + (T_hi - T_lo) / ramp_rate}
T_ambient        = 293.15     # K
h_conv           = 10.0       # W/m^2-K

# ---- STEP 2: waste physical properties ----------------------------------------
waste_rho = 6550.0       # kg/m^3
P_chamber = 101325.0    # Pa, chamber fill-gas pressure (1 atm here)

# ---- STEP 3: Functions -- thermal conductivity (k) and specific heat (cp) vs T
[Functions]
  [swing]
    type = ParsedFunction
    symbol_names  = 'Tlo Thi rate tpks tpke'
    symbol_values = '${T_lo} ${T_hi} ${ramp_rate} ${t_peak_start} ${t_peak_end}'
    expression = 'if(t <= tpks, Tlo + rate*t, if(t <= tpke, Thi, Thi - rate*(t - tpke)))'
  []
  [waste_induction_heat]
    type = ConstantFunction
    value = 0.0
  []
  [waste_cp_effective]           # waste specific heat vs. temperature
    type = PiecewiseLinear
    x = '300      600      800      1073.15  1273.15  1600     2128.15  2273.15'
    y = '281      302      318      355      375      420      460      470'
  []
  [zry_k_T]                      # waste thermal conductivity vs. temperature
    type = PiecewiseLinear
    x = '300      600      800      1073.15  1273.15  1600     2128.15  2273.15'
    y = '12.8     15.5     17.0     18.5     21.0     24.0     27.0     30.0'
  []
  [void_k_T]                     # chamber atmosphere -- leave as-is (it's air)
    type = PiecewiseLinear
    x = '300      600      800      1000     1500     2273.15'
    y = '0.0263   0.0469   0.0573   0.0670   0.0870   0.1150'
  []
  [void_cp_T]                    # chamber atmosphere -- leave as-is (it's air)
    type = PiecewiseLinear
    x = '300      600      800      1000     1500     2273.15'
    y = '1007     1051     1099     1141     1210     1260'
  []
[]

# ==============================================================================
# STEP 4: per-element kinetics + diffusivity.
#   A_kin_X, Ea_kin_X   -- Arrhenius rate constant for bound -> mobile conversion
#   D0_solid_X, Qd_solid_X -- Arrhenius diffusivity once mobile
#   X_per_100g          -- how many moles of X per 100 g of the alloy
#   n0_X                -- converts that to mol/m^3 
# ==============================================================================
A_kin_Ni  = 1.4e2          # 1/s     [PLACEHOLDER, numerically recalibrated]
Ea_kin_Ni = 150.0e3        # J/mol   [PLACEHOLDER, numerically recalibrated]
D0_solid_Ni = 1.6e-4       # m^2/s   [LITERATURE-DERIVED, oxide-limited]
Qd_solid_Ni = 482.4e3      # J/mol   [LITERATURE-DERIVED, Q = 5 eV]
Ni_per_100g = 0.000852     # mol Ni per 100 g alloy
n0_Ni       = ${fparse Ni_per_100g * waste_rho * 10.0}   # ~55.8 mol/m^3

A_kin_Sn  = 1.4e2          # 1/s     [PLACEHOLDER, numerically recalibrated]
Ea_kin_Sn = 91.4e3         # J/mol   [LITERATURE, Grosse & Simon 2009]
D0_solid_Sn = 1.0e-6       # m^2/s   [PLACEHOLDER]
Qd_solid_Sn = 138.0e3      # J/mol   [LITERATURE, Grosse & Simon 2009]
Sn_per_100g = 0.012636     # mol Sn per 100 g alloy
n0_Sn       = ${fparse Sn_per_100g * waste_rho * 10.0}   # ~827.7 mol/m^3

A_kin_Fe  = 1.4e2          # 1/s     [PLACEHOLDER, numerically recalibrated]
Ea_kin_Fe = 132.4e3        # J/mol   [LITERATURE-DERIVED, (Fe+Cr) in Zircaloy]
D0_solid_Fe = 1.473e-6     # m^2/s   [LITERATURE-DERIVED, same source]
Qd_solid_Fe = 132.4e3      # J/mol   [LITERATURE-DERIVED, same source]
Fe_per_100g = 0.002149     # mol Fe per 100 g alloy
n0_Fe       = ${fparse Fe_per_100g * waste_rho * 10.0}   # ~140.8 mol/m^3

A_kin_Cr  = 1.4e2          # 1/s     [PLACEHOLDER, numerically recalibrated]
Ea_kin_Cr = 132.4e3        # J/mol   [LITERATURE-DERIVED, (Fe+Cr) in Zircaloy]
D0_solid_Cr = 1.473e-6     # m^2/s   [LITERATURE-DERIVED, same source]
Qd_solid_Cr = 132.4e3      # J/mol   [LITERATURE-DERIVED, same source]
Cr_per_100g = 0.001923     # mol Cr per 100 g alloy
n0_Cr       = ${fparse Cr_per_100g * waste_rho * 10.0}   # ~126.0 mol/m^3

# ==============================================================================
# STEP 5: Thermochimica setup 
# ==============================================================================
[ChemicalComposition]
  tunit = K
  punit = atm
  munit = moles
  temperature = T
  [waste]
    block = 'waste'
    elements = 'Zr Sn Fe Cr Ni Nb O'
    thermofile = ZIRC-noSUBI.dat
    output_phases = 'GAS BCC_A2 HCP_A3 ZRO2_MONO ZRO2_TETR O2SN NIO NIO_S2 NB2O5 LIQUID'
    output_element_potentials = 'mu:Zr mu:Nb mu:Ni mu:O mu:Fe mu:Cr'
    output_element_phases = 'ep:BCC_A2:Fe ep:BCC_A2:Cr ep:LIQUID:Fe ep:LIQUID:Cr ep:GAS:Ni ep:GAS:Sn ep:GAS:Fe ep:GAS:Cr'
    output_species_unit = moles
    reinitialization_type = none
  []
[]

# ==============================================================================
# STEP 6a: bulk composition -- one ConstantIC per element in the alloy,
# value = moles per 100 g (same numbers as elements= above).
# ==============================================================================
[ICs]
  [Zr]  type = ConstantIC  variable = Zr  value = 1.076780  block = 'waste'  []
  [Sn]  type = ConstantIC  variable = Sn  value = 0.012636  block = 'waste'  []
  [Fe]  type = ConstantIC  variable = Fe  value = 0.002149  block = 'waste'  []
  [Cr]  type = ConstantIC  variable = Cr  value = 0.001923  block = 'waste'  []
  [Ni]  type = ConstantIC  variable = Ni  value = 0.000852  block = 'waste'  []
  [Nb]  type = ConstantIC  variable = Nb  value = 0.001000  block = 'waste'  []
  [O]   type = ConstantIC  variable = O   value = 6.564876  block = 'waste'  []
[]

# ==============================================================================
# X_eq per tracked element = equilibrium mobile fraction
# Copy this AuxVariable + copy-AuxKernel + X_eq_def pattern per element 
# ==============================================================================
[AuxVariables]
  [BCC_A2_Fe]  block = 'waste'  []
  [BCC_A2_Cr]  block = 'waste'  []
  [LIQUID_Fe]  block = 'waste'  []
  [LIQUID_Cr]  block = 'waste'  []
  [GAS_Ni]     block = 'waste'  []
  [GAS_Sn]     block = 'waste'  []
  [GAS_Fe]     block = 'waste'  []
  [GAS_Cr]     block = 'waste'  []
[]

[AuxKernels]
  [BCC_A2_Fe_copy]  type = CopyValueAux  variable = BCC_A2_Fe  source = 'ep:BCC_A2:Fe'  block = 'waste'  []
  [BCC_A2_Cr_copy]  type = CopyValueAux  variable = BCC_A2_Cr  source = 'ep:BCC_A2:Cr'  block = 'waste'  []
  [LIQUID_Fe_copy]  type = CopyValueAux  variable = LIQUID_Fe  source = 'ep:LIQUID:Fe'  block = 'waste'  []
  [LIQUID_Cr_copy]  type = CopyValueAux  variable = LIQUID_Cr  source = 'ep:LIQUID:Cr'  block = 'waste'  []
  [GAS_Ni_copy]     type = CopyValueAux  variable = GAS_Ni     source = 'ep:GAS:Ni'     block = 'waste'  []
  [GAS_Sn_copy]     type = CopyValueAux  variable = GAS_Sn     source = 'ep:GAS:Sn'     block = 'waste'  []
  [GAS_Fe_copy]     type = CopyValueAux  variable = GAS_Fe     source = 'ep:GAS:Fe'     block = 'waste'  []
  [GAS_Cr_copy]     type = CopyValueAux  variable = GAS_Cr     source = 'ep:GAS:Cr'     block = 'waste'  []

  [X_eq_Ni_def]
    type = ParsedAux
    variable = X_eq_Ni
    coupled_variables = 'NIO NIO_S2'
    expression = 'max(0, min(1, 1 - (NIO + NIO_S2) / 0.000852))'
    block = 'waste'
  []
  [X_eq_Sn_def]
    type = ParsedAux
    variable = X_eq_Sn
    coupled_variables = 'O2SN'
    expression = 'max(0, min(1, 1 - O2SN / 0.012636))'
    block = 'waste'
  []
  [X_eq_Fe_def]
    type = ParsedAux
    variable = X_eq_Fe
    coupled_variables = 'BCC_A2_Fe LIQUID_Fe'
    expression = 'max(0, min(1, 1 - (BCC_A2_Fe + LIQUID_Fe) / 0.002149))'
    block = 'waste'
  []
  [X_eq_Cr_def]
    type = ParsedAux
    variable = X_eq_Cr
    coupled_variables = 'BCC_A2_Cr LIQUID_Cr'
    expression = 'max(0, min(1, 1 - (BCC_A2_Cr + LIQUID_Cr) / 0.001923))'
    block = 'waste'
  []
[]

# ---- optional diagnostics -- track any phase's total moles over time --------
[Postprocessors]
  [NiO_total]        type = ElementIntegralVariablePostprocessor  variable = NIO       block = 'waste'  []
  [NiO_S2_total]      type = ElementIntegralVariablePostprocessor  variable = NIO_S2    block = 'waste'  []
  [O2SN_total]        type = ElementIntegralVariablePostprocessor  variable = O2SN      block = 'waste'  []
  [ZrO2_mono_total]   type = ElementIntegralVariablePostprocessor  variable = ZRO2_MONO block = 'waste'  []
  [ZrO2_tetr_total]   type = ElementIntegralVariablePostprocessor  variable = ZRO2_TETR block = 'waste'  []
  [NB2O5_total]       type = ElementIntegralVariablePostprocessor  variable = NB2O5     block = 'waste'  []
  [BCC_A2_total]      type = ElementIntegralVariablePostprocessor  variable = BCC_A2    block = 'waste'  []
  [HCP_A3_total]      type = ElementIntegralVariablePostprocessor  variable = HCP_A3    block = 'waste'  []
  [LIQUID_total]      type = ElementIntegralVariablePostprocessor  variable = LIQUID    block = 'waste'  []
  [GAS_Ni_total]      type = ElementIntegralVariablePostprocessor  variable = GAS_Ni    block = 'waste'  []
  [GAS_Sn_total]      type = ElementIntegralVariablePostprocessor  variable = GAS_Sn    block = 'waste'  []
  [GAS_Fe_total]      type = ElementIntegralVariablePostprocessor  variable = GAS_Fe    block = 'waste'  []
  [GAS_Cr_total]      type = ElementIntegralVariablePostprocessor  variable = GAS_Cr    block = 'waste'  []
[]

# ==============================================================================
# STEP 6b: radioactivity data. One group of 3 lines per radioactive isotope
# you're tracking for that element (half-life -> specific activity, plus mean
# decay energy). Consumed by dose_field_4elem in the core file, not used
# directly here.
# ==============================================================================
isotopic_fraction_Ni59 = 0.2318   # [DGR-CALIBRATED]
isotopic_fraction_Ni63 = 0.0454   # [DGR-CALIBRATED]

specific_activity_molar_Ni59 = 1.741e11  # Bq/mol  [COMPUTED, t1/2=76000yr, M=58.93]
specific_activity_molar_Ni63 = 1.322e14  # Bq/mol  [COMPUTED, t1/2=100.1yr, M=62.93]

mean_energy_per_decay_Ni59 = 0.010   # MeV   [LITERATURE, EC, X-ray/Auger only]
mean_energy_per_decay_Ni63 = 0.0174  # MeV   [LITERATURE, pure beta, mean energy]

[Outputs]
  [exodus]
    show = 'T dose_field_4elem'
  []
[]
