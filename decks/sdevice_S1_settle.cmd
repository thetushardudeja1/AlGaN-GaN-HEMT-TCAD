*=================================================================
* DIAGNOSTIC: does the deep trap have enough time to settle during
* our Vgs ramp? Ramp independently to Vgs=-0.12V, Vds=1V (matching
* one point from the swept Id-Vg curve, which gave Isource=0.062
* mA/mm there), then HOLD at that fixed bias for a long time to let
* trap occupancy reach true steady state, and compare the current
* before/after the hold. If it changes significantly, the swept
* curve's "rising hump" is a transient-lag artifact of ramping
* faster than the trap's real response time (a documented risk with
* deep traps -- Auburn Univ. MS thesis on this exact simulation
* type: "traps in wide-bandgap materials... do not respond to
* transients typically used to ramp up biases").
*
* DirectCurrent removed here (unlike the other decks) specifically
* so trap occupancy can evolve with real simulated time during the
* hold instead of being forced to its instantaneous value every step.
*=================================================================

Electrode {
    { Name="source"  Voltage=0.0 }
    { Name="drain"   Voltage=0.0 }
    { Name="gate"    Voltage=0.0  Schottky WorkFunction=5.7  Resist=1e6 }
    { Name="bulk"    Voltage=0.0 }
}

File {
    Grid      = "S1_msh.tdr"
    Parameter = "S1_lattice.par"
    Plot      = "S1settle_des.tdr"
    Current   = "S1settle_des.plt"
    Output    = "S1settle_des.log"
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
Physics(RegionInterface="Spacer/ChannelNear") {
    Piezoelectric_Polarization(activation=1.0)
}

Physics(Region="ChannelDeep") {
    Traps(
        (Acceptor Level Conc=1e19 EnergyMid=-0.5 FromConductionBand)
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
    eTrappedCharge
    TotalTrapConcentration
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

    *--- Ramp gate to -0.12V ---
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-06 MaxStep=0.1
        Goal { Name="gate" Voltage=-0.12 }
    ) { Coupled { Poisson Electron Hole } }

    *--- Ramp drain to 1V ---
    NewCurrentPrefix = "Settle_ramp_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="drain" Voltage=1.0 }
    ) { Coupled { Poisson Electron Hole } }

    *--- HOLD at fixed bias for a long time (1e6x the ramp's own
    *    timescale) to let trap occupancy reach true steady state ---
    NewCurrentPrefix = "Settle_hold_"
    Transient ( InitialTime=0 FinalTime=1e6
        InitialStep=1e-3 MinStep=1e-06 MaxStep=1e5
        Goal { Name="drain" Voltage=1.0 }
    ) { Coupled { Poisson Electron Hole } }

    Plot(FilePrefix="S1settle_snap")

}
