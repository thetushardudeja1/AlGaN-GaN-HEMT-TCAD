*=====================================================================
* S2 OUTPUT CHARACTERISTICS -- Id-Vd family, Vgs = 0..7 V, Vds 0->20 V.
* Companion to sdevice_S2_dc.cmd (transfer curve). Together these two
* runs reproduce the paper's Fig. 9b for sample S2.
*
* Paper targets [Razeen 2024, Vacuum 219 112704, Table 2 + Fig. 9b]:
*     I_DSS @ Vgs=7V = 406.3 mA/mm
*     R_ON           = 0.027 mOhm.mm  (slope of the linear region)
*     knee           ~ 2-4 V
*
* Same physics, same .par, same WorkFunction=5.8 as the transfer deck --
* deliberately identical so the two runs are directly comparable and a
* discrepancy points at the sweep, not the model.
*
* Sweep strategy per curve: hold Vgs, ramp Vds 0->20, ramp Vds back to
* 0, then step Vgs. Returning to Vds=0 between curves keeps each sweep
* starting from a converged low-field state instead of jumping.
*=====================================================================

Electrode {
    { Name="source"    Voltage=0.0 }
    { Name="drain"     Voltage=0.0 }
    { Name="gate"      Voltage=0.0  Schottky WorkFunction=5.8 }
    { Name="substrate" Voltage=0.0 }
}

File {
    Grid      = "S2_msh.tdr"
    Parameter = "sdevice_S2.par"
    Plot      = "S2out_des.tdr"
    Current   = "S2out_des.plt"
    Output    = "S2out_des.log"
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

Physics(Region="Barrier")  { MoleFraction(xFraction=0.24) }
Physics(Region="SL2")      { MoleFraction(xFraction=0.56) }
Physics(Region="BufAlGaN") { MoleFraction(xFraction=0.38) }
Physics(Region="SL1")      { MoleFraction(xFraction=0.70) }

Physics(RegionInterface="Barrier/Spacer") { Piezoelectric_Polarization(activation=1.0) }
Physics(RegionInterface="Spacer/Channel") { Piezoelectric_Polarization(activation=1.0) }

Physics(RegionInterface="Channel/BufferC")   { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="BufferC/SL2")       { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="SL2/BufAlGaN")      { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="BufAlGaN/SL1")      { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="SL1/AlNnuc")        { Piezoelectric_Polarization(activation=0) }
Physics(RegionInterface="AlNnuc/Substrate")  { Piezoelectric_Polarization(activation=0) }

*--- SURFACE DONOR STATES (see sdevice_S2_dc.cmd for full rationale) ---
* Sentaurus UG Ch.10 p.301 Eq.130: a bare non-contact boundary is ideal
* Neumann with P and no compensating surface charge, so exposed AlGaN
* grew a parasitic 2.7e13 cm^-2 hole gas in run 1. Surface donors are
* the physical source of the 2DEG (Ibbetson, APL 77, 250 (2000)).
* Values from the GaN_HEMT_FermiStat template. Kept identical to the
* transfer deck so the two runs stay directly comparable.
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
    Doping
    ElectricField/Vector
    eCurrent/Vector hCurrent/Vector TotalCurrent/Vector
    PE_Charge
    xMoleFraction
}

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
    Number_of_Threads = 10
    Digits      = 5
    Iterations  = 20
    Notdamped   = 30
    ErrRef(electron) = 1e8
    ErrRef(hole)     = 1e8
    CDensityMin = 0

    * Same correction as the transfer deck: this deck uses
    * HighFieldSaturation(CaugheyThomas), so the ACTIVE hole driving
    * force is the _HFS variant -- the un-suffixed keyword used
    * previously damped nothing, and the hole equation blew up at the
    * drain-side gate corner. Both keywords verbatim from
    * GaN_HEMT_FermiStat ("Electrons will move parallel to interface
    * while holes will primarily move vertically").
    RefDens_eGradQuasiFermi_EparallelToInterface = 1e8
    RefDens_hGradQuasiFermi_ElectricField_HFS    = 1e8
    CheckRhsAfterUpdate
    RHSMin = 1e-3
    eMobilityAveraging = ElementEdge
    hMobilityAveraging = ElementEdge
    Wallclock
    ExitOnFailure
    ParameterInheritance = Flatten
}

Solve {

    Coupled( Iterations=1000 LineSearchDamping=1e-4 ) { Poisson }
    Coupled( Iterations=100 ) { Poisson Electron Hole }

*--- Vgs = 0 V (D-mode: already ON, Vth ~ -2.7 V) ---
    NewCurrentPrefix = "IdVd_Vgs0_"
    Quasistationary( InitialStep=0.005 MinStep=1e-6 MaxStep=0.02
        Goal { Name="drain" Voltage=20.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "ret0_"
    Quasistationary( InitialStep=0.02 MinStep=1e-6 MaxStep=0.1
        Goal { Name="drain" Voltage=0.0 } ) { Coupled { Poisson Electron Hole } }

*--- Vgs = 1 V ---
    NewCurrentPrefix = "g1_"
    Quasistationary( InitialStep=0.05 MinStep=1e-6 MaxStep=0.2
        Goal { Name="gate" Voltage=1.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IdVd_Vgs1_"
    Quasistationary( InitialStep=0.005 MinStep=1e-6 MaxStep=0.02
        Goal { Name="drain" Voltage=20.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "ret1_"
    Quasistationary( InitialStep=0.02 MinStep=1e-6 MaxStep=0.1
        Goal { Name="drain" Voltage=0.0 } ) { Coupled { Poisson Electron Hole } }

*--- Vgs = 2 V ---
    NewCurrentPrefix = "g2_"
    Quasistationary( InitialStep=0.05 MinStep=1e-6 MaxStep=0.2
        Goal { Name="gate" Voltage=2.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IdVd_Vgs2_"
    Quasistationary( InitialStep=0.005 MinStep=1e-6 MaxStep=0.02
        Goal { Name="drain" Voltage=20.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "ret2_"
    Quasistationary( InitialStep=0.02 MinStep=1e-6 MaxStep=0.1
        Goal { Name="drain" Voltage=0.0 } ) { Coupled { Poisson Electron Hole } }

*--- Vgs = 3 V ---
    NewCurrentPrefix = "g3_"
    Quasistationary( InitialStep=0.05 MinStep=1e-6 MaxStep=0.2
        Goal { Name="gate" Voltage=3.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IdVd_Vgs3_"
    Quasistationary( InitialStep=0.005 MinStep=1e-6 MaxStep=0.02
        Goal { Name="drain" Voltage=20.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "ret3_"
    Quasistationary( InitialStep=0.02 MinStep=1e-6 MaxStep=0.1
        Goal { Name="drain" Voltage=0.0 } ) { Coupled { Poisson Electron Hole } }

*--- Vgs = 4 V ---
    NewCurrentPrefix = "g4_"
    Quasistationary( InitialStep=0.05 MinStep=1e-6 MaxStep=0.2
        Goal { Name="gate" Voltage=4.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IdVd_Vgs4_"
    Quasistationary( InitialStep=0.005 MinStep=1e-6 MaxStep=0.02
        Goal { Name="drain" Voltage=20.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "ret4_"
    Quasistationary( InitialStep=0.02 MinStep=1e-6 MaxStep=0.1
        Goal { Name="drain" Voltage=0.0 } ) { Coupled { Poisson Electron Hole } }

*--- Vgs = 5 V ---
    NewCurrentPrefix = "g5_"
    Quasistationary( InitialStep=0.05 MinStep=1e-6 MaxStep=0.2
        Goal { Name="gate" Voltage=5.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IdVd_Vgs5_"
    Quasistationary( InitialStep=0.005 MinStep=1e-6 MaxStep=0.02
        Goal { Name="drain" Voltage=20.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "ret5_"
    Quasistationary( InitialStep=0.02 MinStep=1e-6 MaxStep=0.1
        Goal { Name="drain" Voltage=0.0 } ) { Coupled { Poisson Electron Hole } }

*--- Vgs = 6 V ---
    NewCurrentPrefix = "g6_"
    Quasistationary( InitialStep=0.05 MinStep=1e-6 MaxStep=0.2
        Goal { Name="gate" Voltage=6.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IdVd_Vgs6_"
    Quasistationary( InitialStep=0.005 MinStep=1e-6 MaxStep=0.02
        Goal { Name="drain" Voltage=20.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "ret6_"
    Quasistationary( InitialStep=0.02 MinStep=1e-6 MaxStep=0.1
        Goal { Name="drain" Voltage=0.0 } ) { Coupled { Poisson Electron Hole } }

*--- Vgs = 7 V  (the I_DSS point: paper 406.3 mA/mm) ---
    NewCurrentPrefix = "g7_"
    Quasistationary( InitialStep=0.05 MinStep=1e-6 MaxStep=0.2
        Goal { Name="gate" Voltage=7.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IdVd_Vgs7_"
    Quasistationary( InitialStep=0.005 MinStep=1e-6 MaxStep=0.02
        Goal { Name="drain" Voltage=20.0 } ) { Coupled { Poisson Electron Hole } }

    Plot( FilePrefix="S2out_final" )
}
