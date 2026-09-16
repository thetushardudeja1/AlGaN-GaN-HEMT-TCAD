*=================================================================
* AlGaN/GaN HEMT — Sample S1 — SDevice DC I-V
*
* Reproduces Fig.9a (Id-Vd output family, Vgs=0..7V) and Fig.9d
* (Id-Vg transfer, Vds=10V) of Razeen et al., Vacuum 219 (2024)
* 112704, for comparison against measured I_DSS=153.8 mA/mm,
* g_m,max=26 mS/mm, V_th=-0.4V, R_ON=0.05 mOhm.mm.
*
* Physics/keyword syntax validated against Synopsys
* Applications_Library examples on this server:
*   Power/GaN/pGate_HEMT/Common_des.cmd  (Fermi/Thermionic/
*     Piezoelectric_Polarization/MoleFraction pattern)
*   Power/GaN/GaN_AlGaN_Polarization/sdevice_des.cmd (minimal
*     working polarization physics block)
*
* Mesh basename "S1" (from sde_S1.cmd) -> literal filenames below,
* no SWB/@tag@ tokens (CLI batch mode only, per project rules).
*=================================================================

Electrode {
    { Name="source"  Voltage=0.0 }
    { Name="drain"   Voltage=0.0 }
    { Name="gate"    Voltage=0.0  Schottky WorkFunction=5.1 }
}

File {
    Grid      = "S1_msh.tdr"
    Parameter = "S1_lattice.par"
    Plot      = "S1_des.tdr"
    Current   = "S1_des.plt"
    Output    = "S1_des.log"
}

Physics {
    DefaultParametersFromFile

    * Fermi statistics + thermionic emission at the AlGaN/GaN
    * heterointerface (2DEG transport)
    Fermi
    Thermionic

    Mobility( DopingDependence HighFieldSaturation )
    Recombination( SRH Radiative Auger )
    EffectiveIntrinsicDensity( NoBandGapNarrowing )

    * Spontaneous + piezoelectric polarization charge -> forms the
    * 2DEG at the AlN-spacer/GaN interface automatically
    Piezoelectric_Polarization(strain)
}

Physics(Region="Barrier") {
    MoleFraction(xFraction=0.22)
}

* Explicit per-interface activation (global switch above alone was
* observed to leave PE_Charge = 0 during diagnostics)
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
    RelErrControl
    Digits            = 6
    ErrRef(Electron)  = 1e6
    ErrRef(Hole)      = 1e6
    Iterations        = 30
    Notdamped         = 30
    Number_Of_Threads = 28
    Method            = Blocked
    Transient         = BE
    Wallclock
    ExitOnFailure
    ParameterInheritance = Flatten
}

Solve {

    *--- Equilibrium ---
    Coupled( Iterations=1000 LineSearchDamping=1e-4 ) { Poisson }
    Coupled( Iterations=100 ) { Poisson Electron Hole }

*=================================================================
* OUTPUT FAMILY: Id-Vd at Vgs = 0,1,2,3,4,5,6,7 V
* Vds swept 0 -> 20V at each Vgs (matches Fig.9a axes)
* Transient (not Quasistationary) ramps, matching the validated
* Synopsys pGate_HEMT/IdVd_des.cmd pattern -- the implicit
* backward-Euler time term damps the Newton iteration through the
* stiff saturation-region nonlinearity that made pure DC
* (Quasistationary) continuation oscillate without converging.
*=================================================================

    NewCurrentPrefix = "IdVd_Vgs0_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="drain" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=1.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = "IdVd_Vgs1_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="drain" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=2.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = "IdVd_Vgs2_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="drain" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=3.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = "IdVd_Vgs3_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="drain" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=4.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = "IdVd_Vgs4_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="drain" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=5.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = "IdVd_Vgs5_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="drain" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=6.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = "IdVd_Vgs6_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="drain" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=7.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = "IdVd_Vgs7_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-05 MaxStep=0.05
        Goal { Name="drain" Voltage=20.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = ""
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="drain" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

    *--- reset gate to 0 before the transfer sweep ---
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.05 MinStep=1e-05 MaxStep=0.5
        Goal { Name="gate" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }

*=================================================================
* TRANSFER: Id-Vg at Vds = 10V, Vgs swept -5V -> +7V
*=================================================================

    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="gate" Voltage=-5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.02 MinStep=1e-05 MaxStep=0.1
        Goal { Name="drain" Voltage=10.0 }
    ) { Coupled { Poisson Electron Hole } }

    NewCurrentPrefix = "IdVg_Vds10_"
    Transient ( InitialTime=0 FinalTime=1
        InitialStep=0.01 MinStep=1e-06 MaxStep=0.02
        Goal { Name="gate" Voltage=7.0 }
    ) { Coupled { Poisson Electron Hole } }

}
