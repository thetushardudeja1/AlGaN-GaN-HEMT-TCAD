*=================================================================
* Diagnostic: equilibrium-only solve + immediate snapshot, to
* check whether the 2DEG forms at all before running the full
* I-V family. See sdevice_S1_iv.cmd for the real physics/solve
* recipe (this file mirrors it exactly, minus the Solve block).
*=================================================================

Electrode {
    { Name="source"  Voltage=0.0 }
    { Name="drain"   Voltage=0.0 }
    { Name="gate"    Voltage=0.0  Schottky WorkFunction=5.1 }
}

File {
    Grid      = "S1_msh.tdr"
    Parameter = "S1_lattice.par"
    Plot      = "S1diag_des.tdr"
    Current   = "S1diag_des.plt"
    Output    = "S1diag_des.log"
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

* Explicit per-interface activation — the global switch above alone
* was observed to leave PE_Charge = 0 everywhere in an initial test;
* activating polarization explicitly at each III-N heterointerface
* fixes that (mirrors Synopsys GaN_AlGaN_Polarization reference deck).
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
    PE_Polarization/Vector PE_Charge
    xMoleFraction
    BandGap Affinity
}

Math {
    Extrapolate
    RelErrControl
    Digits            = 6
    ErrRef(Electron)  = 1e6
    ErrRef(Hole)      = 1e6
    Iterations        = 30
    Notdamped         = 30
    Number_Of_Threads = 28
    Method            = Blocked
    DirectCurrent
    Wallclock
    ExitOnFailure
    ParameterInheritance = Flatten
}

Solve {
    Coupled( Iterations=1000 LineSearchDamping=1e-4 ) { Poisson }
    Coupled( Iterations=100 ) { Poisson Electron Hole }
    Plot(FilePrefix="n1")
}
