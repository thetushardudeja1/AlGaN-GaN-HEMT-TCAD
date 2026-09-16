*=================================================================
* THRESHOLD CALIBRATION v3: Id-Vg at fixed Vds=1V, Vgs swept 0 -> -8V.
*
* Rebuilt after finding the Synopsys Applications_Library reference
* Hetero/HFET_GaN_DC/sde_dvs.cmd: its deep buffer/substrate region is
* modeled as a literal insulator material ("Oxide"), not doped
* semiconductor. That single change replaces an entire day's worth of
* patchwork (extending buffer depth to 4um, a deep acceptor trap up
* to 1e19cm^-3, a grounded bulk contact) with something structurally
* simpler and actually validated: an insulator can't conduct, so
* there's no parasitic leakage path to fight regardless of depletion
* depth or bias. sde_S1.cmd now uses a 300nm GaN channel (matching
* the paper's own figure) on a 200nm insulating "Oxide" SubCap layer.
* No bulk contact needed -- the domain boundary sits inside dielectric,
* where Neumann is physically correct, not an artifact.
*=================================================================

Electrode {
    { Name="source"  Voltage=0.0 }
    { Name="drain"   Voltage=0.0 }
    { Name="gate"    Voltage=0.0  Schottky WorkFunction=5.7  Resist=1e6 }
}

File {
    Grid      = "S1_msh.tdr"
    Parameter = "S1_lattice.par"
    Plot      = "S1vth_des.tdr"
    Current   = "S1vth_des.plt"
    Output    = "S1vth_des.log"
}

Physics {
    DefaultParametersFromFile
    Fermi
    Thermionic
    Mobility( DopingDependence HighFieldSaturation )
    Recombination( SRH Radiative Auger )
    EffectiveIntrinsicDensity( NoBandGapNarrowing )
    Piezoelectric_Polarization(strain(GateDependent))
    Aniso(direction=zAxis)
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

* The global Piezoelectric_Polarization(strain) switch in the main
* Physics block auto-activates polarization at EVERY region
* interface by default (Auburn thesis: "if the keyword piezoelectric
* is written in the scripts, the simulator will automatically turn
* on all the piezoelectric polarization effect at all region
* interface even there should not be any polarization effect between
* certain interfaces"). The HFET_GaN_DC reference explicitly zeroes
* this at its GaN/Oxide interface for exactly this reason. Missing
* this line here let a spurious polarization charge form at our new
* Channel/SubCap boundary (now only 300nm from the 2DEG), corrupting
* the whole channel -- symptom: current rose monotonically with MORE
* negative Vgs instead of the gate depleting it, and was near-zero at
* Vgs=0 where it should be near its max.
Physics(RegionInterface="Channel/SubCap") {
    Piezoelectric_Polarization(activation=0)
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

    *--- Ramp drain to 1V (linear region) ---
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="drain" Voltage=1.0 }
    ) { Coupled { Poisson Electron Hole } }

    *--- Id-Vg at Vds=1V, Vgs 0 -> -8V. No trap now, so this should
    *    run at normal speed (no ~20min-per-step slowdown). ---
    NewCurrentPrefix = "IdVg_Vds1_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-06 MaxStep=0.05
        Goal { Name="gate" Voltage=-8.0 }
    ) { Coupled { Poisson Electron Hole } }

}
