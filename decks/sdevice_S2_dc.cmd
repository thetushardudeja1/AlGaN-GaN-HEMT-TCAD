*=====================================================================
* S2 DC VALIDATION RUN -- transfer characteristic Id-Vg at Vds=10V.
*
* Purpose: first electrical check of the S2 build. One sweep gives all
* four numbers we need to judge whether the device is physically right:
*     V_th        (paper: -2.69 V)
*     g_m,max     (paper:  81.5 mS/mm)
*     I_DSS@Vgs=7 (paper: 406.3 mA/mm)
*     and, most importantly, whether the gate CONTROLS the channel at all
*     -- the failure that invalidated the whole earlier S1 effort.
*
* Vds=10V is the paper's stated transfer condition (Sec. 3.4 body text
* and the inset box in Fig. 9d-f both say VDS = 10 V; note the Fig. 9
* CAPTION says 7 V -- the paper is internally inconsistent here, going
* with 10 V as that is stated twice).
*
* Model set follows the two validated Synopsys references rather than
* our earlier S1 deck:
*   Applications_Library/Power/GaN/GaN_AlGaN_Polarization (greadme p.5)
*   Applications_Library/Hetero/HFET_GaN_DC
*=====================================================================

Electrode {
    { Name="source"    Voltage=0.0 }
    { Name="drain"     Voltage=0.0 }
    { Name="gate"      Voltage=0.0  Schottky WorkFunction=5.8 }
    { Name="substrate" Voltage=0.0 }
}
* Gate WorkFunction 5.8 eV. Paper Sec. 3.4: "a Ni/Au Schottky metal
* stack 50/150 nm was deposited to act as gate (G) metal".
*
* Was 5.15 (bare literature Ni) on the first launch; raised to 5.8 after
* surveying every GaN HEMT template in the Applications_Library, where
* the gate value clusters firmly at 5.8 (also 6.0 and 6.1; only two
* older decks use 5.1). Notably GaN_HEMT_FermiStat -- the closest match
* to this device -- uses exactly 5.8.
*
* This is NOT merely a convergence knob: WorkFunction is the primary
* determinant of V_th via Vth = phi_b - dEc - q*sigma*d/eps, and shifts
* it by ~0.65 V between 5.15 and 5.8. Since V_th (-2.69 V) is one of the
* four numbers this run is meant to validate, starting from the
* template-supported value avoids baking in a known offset.
* It also removes the forward-Schottky gate-leakage divergence that hit
* the S1 work at positive Vgs with WF=5.1 (S1 needed 5.7 to converge).
*
* Contact resistance deliberately OMITTED on this run (ideal ohmics).
* The paper's TLM gives R_c = 0.142 Ohm.mm which is real and does limit
* R_ON, but leaving it out keeps this first run a clean test of the
* INTRINSIC device. Expect R_ON to come out optimistic as a result.

File {
    Grid      = "S2_msh.tdr"
    Parameter = "sdevice_S2.par"
    Plot      = "S2dc_des.tdr"
    Current   = "S2dc_des.plt"
    Output    = "S2dc_des.log"
}

Physics {
    DefaultParametersFromFile
    Fermi
    Thermionic
    EffectiveIntrinsicDensity( NoBandGapNarrowing )
    Mobility(
        DopingDependence( Masetti )
        HighFieldSaturation( CaugheyThomas )
    )
    Recombination( SRH Radiative )
    Piezoelectric_Polarization( strain )
    Aniso( Poisson direction=(0 0 1) )
}
* Aniso is scoped to POISSON ONLY, copied verbatim from the
* GaN_AlGaN_Polarization reference. This models the anisotropic wurtzite
* permittivity (GaN.par: Epsilon 9.5 vs Epsilon_aniso 10.4).
* NOTE: our earlier S1 deck used a BARE Aniso(direction=zAxis), which
* also makes MOBILITY anisotropic -- an unintended and probably harmful
* side effect. Do not reintroduce the bare form.
*
* Plain 'strain' (not 'strain(GateDependent)'): both references use
* plain strain. GateDependent was tried on S1, did not fix the gate-
* control bug, and made convergence worse.

Physics(Region="Barrier")  { MoleFraction(xFraction=0.24) }
* Al mole fraction from Fig. 1(b) label Al(0.24)Ga(0.76)N.

* --- Effective-medium compositions for the collapsed superlattices ---
* (period-averaged Al content -- see the SUPERLATTICE MODELING NOTE in
*  sde_S2.cmd for the derivation and justification)
Physics(Region="SL2")      { MoleFraction(xFraction=0.56) }
Physics(Region="BufAlGaN") { MoleFraction(xFraction=0.38) }
Physics(Region="SL1")      { MoleFraction(xFraction=0.70) }

*--- Polarization ONLY at the two heterointerfaces that form the 2DEG ---
Physics(RegionInterface="Barrier/Spacer") { Piezoelectric_Polarization(activation=1.0) }
Physics(RegionInterface="Spacer/Channel") { Piezoelectric_Polarization(activation=1.0) }

*--- and explicitly ZEROED everywhere in the deep stack. ---
* A global Piezoelectric_Polarization(strain) auto-activates at EVERY
* region interface. Left alone that would hang a spurious polarization
* sheet charge -- a buried parasitic 2DEG -- on each boundary of the
* deep buffer, 1.3-4.7 um below the real channel. That is precisely the
* artifact class that wrecked the earlier S1 runs.
* Zeroing is justified physically as well as numerically: those deep
* layers are C-doped/compensated in the real device, and the two SL
* regions are effective-medium stand-ins, so their "interfaces" are
* modeling constructs rather than real abrupt junctions.
* The HFET_GaN_DC reference does the same at its GaN/Oxide interface.
Physics(RegionInterface="Channel/BufferC")   { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="BufferC/SL2")       { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="SL2/BufAlGaN")      { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="BufAlGaN/SL1")      { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="SL1/AlNnuc")        { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="AlNnuc/Substrate")  { Piezoelectric_Polarization(activation=0) }

*--- SURFACE DONOR STATES on the passivated AlGaN access regions ---
* This is THE fix for run 1's failure. Run 1 left the AlGaN top face
* bare, and per Sentaurus Device UG Ch.10 p.301 Eq.130 a non-contact
* outer boundary is ideal-Neumann "eps*grad(phi) + P = 0" -- P appears
* with no compensating surface charge. The uncompensated negative
* surface polarization therefore pulled in a parasitic 2D HOLE gas of
* 2.7e13 cm^-2 (larger than the 2DEG), starving the channel and leaving
* Id ~1e4 too low.
*
* Physically, surface donor states are the source of the 2DEG electrons
* -- Ibbetson et al., Appl. Phys. Lett. 77, 250 (2000), still the
* accepted model (donor level ~1.65 eV below Ec for Al0.34GaN).
* Ionized donors leave positive charge that compensates the negative
* surface polarization AND supplies the electrons that populate the
* 2DEG. Without them the electrostatics have no other way to balance.
*
* Values taken verbatim from GaN_HEMT_FermiStat, the closest Synopsys
* template to this device, which places exactly this at its AlGaN/
* Nitride interface. Sanity check on the density: our polarization
* sheet is sigma/q ~ 1.44e13 cm^-2, so 3e13 cm^-2 of donors is ~2x --
* enough to both compensate the surface sheet and fill the 2DEG,
* without being so large it pins the surface artificially hard.
* (Independent studies span 4e13-4e15 cm^-2, so 3e13 is conservative.)
*
* Polarization is switched OFF at this interface (activation=0.0), also
* per the template: SiN is not piezoelectric, so there is no genuine
* polarization discontinuity to model here.
Physics(MaterialInterface="AlGaN/Nitride") {
    Piezoelectric_Polarization(activation=0.0)
    Traps(
        ( Donor Level EnergyMid=0.37 Conc=3e13
          eXsection=1e-15 hXsection=1e-15 )
    )
}

Plot {
    eDensity hDensity
    Potential
    ConductionBandEnergy ValenceBandEnergy
    Doping DonorConcentration AcceptorConcentration
    ElectricField/Vector
    eCurrent/Vector hCurrent/Vector TotalCurrent/Vector
    PE_Polarization/Vector PE_Charge
    xMoleFraction
    BandGap Affinity
    eQuasiFermiEnergy
}

* AlGaN-specific numeric set from the Sentaurus TCAD Tutorial
* "16.6 AlGaN-Specific Numeric Parameters" -- validated on the S1 work.
Math {
    Extrapolate
    ExtendedPrecision
    Method    = Blocked
    SubMethod = ILS(set=27)
    ILSrc = "
    set(26){
      iterative(gmres(100), tolrel=1e-16, tolunprec=1e-8, tolabs=0, maxit=200);
      preconditioning(ilut(1.0e-15,-1),left);
      ordering ( symmetric=nd, nonsymmetric=mpsilst );
      options( compact=yes, linscale=0, refineresidual=60, verbose=0);
    };
    set(27){
      iterative(gmres(100), tolrel=1e-10, tolunprec=1e-4, tolabs=0, maxit=200);
      preconditioning(ilut(1.0e-9,-1), right);
      ordering(symmetric=nd, nonsymmetric=mpsilst);
      options(compact=yes, linscale=0, refineresidual=10, verbose=0);
    };
    "
    * 10, not the usual 28: two CFET jobs (cfet_vtc3f_b8_bot/top) were
    * already running on this 32-core box when this was launched.
    * CLAUDE.md rule is 28 solo / 14 when sharing; with THREE jobs, 10
    * keeps the total inside the core count instead of oversubscribing
    * and slowing the CFET runs down.
    Number_of_Threads = 10
    Digits      = 5
    Iterations  = 20
    Notdamped   = 30
    ErrRef(electron) = 1e8
    ErrRef(hole)     = 1e8
    CDensityMin = 0

    * Driving-force damping thresholds. CORRECTED after run 1 failed:
    * it diverged at Vgs=-1.085V (of a -6V ramp) with the HOLE equation
    * ~3000x worse than Poisson/electron, at vertex (10.00, 0.0013) um --
    * exactly the drain-side gate corner, where hole density is ~8e9
    * cm^-3, i.e. numerically zero, so its quasi-Fermi gradient is noise.
    *
    * Run 1 used RefDens_hGradQuasiFermi_ElectricField (no suffix). That
    * is the WRONG variant here: this deck uses HighFieldSaturation
    * (CaugheyThomas), so the active hole driving force is the _HFS one,
    * which was therefore never being damped at all.
    *
    * These two are taken verbatim from GaN_HEMT_FermiStat, the closest
    * template to this device, whose own comment gives the physics:
    * "Electrons will move parallel to interface while holes will
    *  primarily move vertically".
    RefDens_eGradQuasiFermi_EparallelToInterface = 1e8
    RefDens_hGradQuasiFermi_ElectricField_HFS    = 1e8

    * Also from GaN_HEMT_FermiStat: refine the solution until the RHS
    * increases or drops below RHSMin. Its comment: "This improves
    * robustness as initial guesses for computing new solution are more
    * precise. However, it leads to a larger number of Newton iterations
    * and, therefore, slower simulations." Worth the cost given run 1
    * spent 2h45m and produced 7 usable points.
    CheckRhsAfterUpdate
    RHSMin = 1e-3

    * "believed to be a better option today than the default 'Element'"
    * -- GaN_HEMT_FermiStat
    eMobilityAveraging = ElementEdge
    hMobilityAveraging = ElementEdge
    Wallclock
    ExitOnFailure
    ParameterInheritance = Flatten
}

Solve {

    *--- Equilibrium ---
    Coupled( Iterations=1000 LineSearchDamping=1e-4 ) { Poisson }
    Coupled( Iterations=100 ) { Poisson Electron Hole }

    *--- Turn the device OFF first. Ramping the gate negative at Vds=0
    *    is the numerically gentlest path, and it means the subsequent
    *    drain ramp happens with the channel pinched off (small current,
    *    easy convergence) instead of at full I_DSS. ---
    Quasistationary(
        InitialStep=0.05 MinStep=1e-5 MaxStep=0.1
        Goal { Name="gate" Voltage=-6.0 }
    ) { Coupled { Poisson Electron Hole } }

    *--- Ramp drain to the paper's 10 V transfer condition ---
    Quasistationary(
        InitialStep=0.02 MinStep=1e-5 MaxStep=0.05
        Goal { Name="drain" Voltage=10.0 }
    ) { Coupled { Poisson Electron Hole } }

    *--- THE measurement: sweep gate -6 V -> +7 V at Vds = 10 V.
    *    Gives V_th, g_m and I_DSS in a single curve, and immediately
    *    shows whether the gate controls the channel. ---
    NewCurrentPrefix = "IdVg_Vds10_"
    Quasistationary(
        InitialStep=0.005 MinStep=1e-6 MaxStep=0.01
        Goal { Name="gate" Voltage=7.0 }
    ) { Coupled { Poisson Electron Hole } }

    Plot( FilePrefix="S2dc_final" )
}
