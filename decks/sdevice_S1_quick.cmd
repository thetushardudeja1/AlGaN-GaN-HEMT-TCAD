*=================================================================
* QUICK VALIDATION RUN — single Id-Vd curve at Vgs=7V, Vds->12V.
*
* New hypothesis for the recurring gate-edge divergence: every failed
* log shows HOLE current exploding exponentially right at the gate
* edge once Vgs goes positive -- classic forward-biased Schottky
* diode behavior (I ~ exp(qV/kT)), not a meshing artifact. At
* Vgs=+7V against only a ~1eV barrier (WorkFunction=5.1eV, GaN cap
* affinity ~4.1eV), the idealized gate-to-channel diode is being
* driven into unbounded forward conduction.
*
* Fix under test: (1) raise WorkFunction to 5.35eV, the upper end of
* the real Ni gate metal's literature range (paper's Section 3.4:
* "Ni/Au Schottky metal stack... deposited as gate (G) metal") --
* taller barrier, far less forward injection at a given Vgs; (2) add
* a gate series resistance to numerically bound any residual forward
* current instead of letting it run away, the same technique
* Synopsys's own pGate_HEMT reference deck uses on its contacts
* (Resist= parameter).
*=================================================================

Electrode {
    { Name="source"  Voltage=0.0 }
    { Name="drain"   Voltage=0.0 }
    { Name="gate"    Voltage=0.0  Schottky WorkFunction=5.35  Resist=1e6 }
}

File {
    Grid      = "S1_msh.tdr"
    Parameter = "S1_lattice.par"
    Plot      = "S1quick_des.tdr"
    Current   = "S1quick_des.plt"
    Output    = "S1quick_des.log"
}

Physics {
    DefaultParametersFromFile
    Fermi
    Thermionic
    Mobility( DopingDependence HighFieldSaturation )
    Recombination( SRH Radiative Auger )
    EffectiveIntrinsicDensity( NoBandGapNarrowing )
    Piezoelectric_Polarization(strain)
}

Physics(Region="Barrier") {
    MoleFraction(xFraction=0.22)
}

Physics(RegionInterface="Cap/Barrier") {
    Piezoelectric_Polarization(activation=1.0)
}
Physics(RegionInterface="Barrier/Spacer") {
    Piezoelectric_Polarization(activation=1.0)
}
Physics(RegionInterface="Spacer/Channel") {
    Piezoelectric_Polarization(activation=1.0)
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
}

* Recommended AlGaN/GaN HFET numeric parameter set from the Sentaurus
* TCAD Tutorial, "16.6 AlGaN-Specific Numeric Parameters" -- our
* repeated hole-equation blowups near the gate edge are exactly the
* documented failure mode ("Occasionally, convergence problems can be
* attributed to the GradQuasiFermi driving force ... typically the
* case for regions with a small carrier density" -- our hole density
* is near-zero everywhere except where it diverges). Adopted verbatim
* except Number_of_Threads=28 (project rule) and no Traps section
* (we don't model traps, so Traps(Damping=0) is a no-op but harmless).
Math {
    Extrapolate
    ExtendedPrecision
    Method = Blocked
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
    Number_of_Threads = 28
    Digits = 5
    Iterations = 20
    Notdamped = 30
    Transient = BE
    Traps(Damping=0)
    DirectCurrent
    ErrRef(electron) = 1e8
    ErrRef(hole)     = 1e8
    CDensityMin = 0
    RefDens_eGradQuasiFermi_ElectricField = 1e8
    RefDens_hGradQuasiFermi_ElectricField = 1e8
    Wallclock
    ExitOnFailure
    ParameterInheritance = Flatten
}

Solve {

    *--- Equilibrium ---
    Coupled( Iterations=1000 LineSearchDamping=1e-4 ) { Poisson }
    Coupled( Iterations=100 ) { Poisson Electron Hole }

    *--- Ramp gate to 7V (D-mode, should already be strongly ON) ---
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=7.0 }
    ) { Coupled { Poisson Electron Hole } }

    *--- Id-Vd at Vgs=7V, Vds 0 -> 12V ---
    NewCurrentPrefix = "IdVd_Vgs7_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=12.0 }
    ) { Coupled { Poisson Electron Hole } }

}
