*=================================================================
* S1 Id-Vd at Vgs=0V only, Vds 0 -> 20V (matches Fig.9a axes).
* This is the ONE bias condition proven to converge cleanly
* end-to-end with the current geometry -- generating a clean,
* complete dataset for review before deciding how to tackle the
* still-unresolved nonzero-Vgs gate-edge convergence issue.
*=================================================================

Electrode {
    { Name="source"  Voltage=0.0 }
    { Name="drain"   Voltage=0.0 }
    { Name="gate"    Voltage=0.0  Schottky WorkFunction=5.1 }
}

File {
    Grid      = "S1_msh.tdr"
    Parameter = "S1_lattice.par"
    Plot      = "S1vgs0_des.tdr"
    Current   = "S1vgs0_des.plt"
    Output    = "S1vgs0_des.log"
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

    *--- Id-Vd at Vgs=0V, Vds 0 -> 20V ---
    NewCurrentPrefix = "IdVd_Vgs0_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

}
