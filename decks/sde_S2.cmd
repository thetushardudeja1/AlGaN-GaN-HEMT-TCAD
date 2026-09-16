;=====================================================================
; AlGaN/GaN HEMT -- sample S2 (AlGaN/AlN superlattice buffer on Si(111))
; Razeen et al., Vacuum 219 (2024) 112704, Fig. 1(b) + Sec. 2 / 3.1.
; Companion growth detail: Optical Materials 150 (2024) 115135, Sec. 2.1
; (same wafer, called "S1" in that paper).
;
; S2 is the paper's BEST device of the three:
;   I_DSS = 406.3 mA/mm @ Vgs=7V, g_m = 81.5 mS/mm, V_th = -2.69 V,
;   R_ON = 0.027 mOhm.mm, Hall Ns = 1.08e13 cm^-2, mu = 1550 cm2/Vs.
;
; Pair with sdevice_S2.par (polarization + mobility calibration).
; Region names here MUST stay in sync with the Region= blocks there.
;=====================================================================

(sde:clear)

;=====================================================================
;                 LATERAL GEOMETRY (um)  [PAPER Sec. 3.4, Fig. 8a]
;=====================================================================
; "HEMT devices were fabricated with metal gates having a length (Lg)
;  of 5 um and width (Wg) of 100 um, and asymmetric G-S and G-D
;  spacings of L_G-S = 3 um and L_G-D = 7 um."
; 2D sim is per-um-of-width; Wg=100um only matters for post-processing.

(define Lsc 2.0)     ; source ohmic contact width
(define Lsg 3.0)     ; source-gate spacing  L_G-S  [PAPER]
(define Lg  5.0)     ; gate length                 [PAPER]
(define Lgd 7.0)     ; gate-drain spacing  L_G-D   [PAPER]
(define Ldc 2.0)     ; drain ohmic contact width

(define x0 0.0)
(define x1 (+ x0 Lsc))
(define x2 (+ x1 Lsg))
(define x3 (+ x2 Lg))
(define x4 (+ x3 Lgd))
(define x5 (+ x4 Ldc))

;=====================================================================
;                 VERTICAL STACK (um, y increases DOWNWARD from y=0)
;=====================================================================
; Thicknesses read off Fig. 1(b) and cross-checked against the STEM /
; XRR numbers in Sec. 3.1. Total epi ~5.02 um, matching the paper's
; "~5 um" annotation.
;
; NOTE: S2 has NO GaN cap layer. The paper is explicit:
;   "Notably, in contrast to the S1 structure, no GaN cap layer was
;    grown in S2."  (Sec. 2)
; So the Schottky gate sits DIRECTLY on the AlGaN barrier here, unlike
; the S1 deck where it sat on a 2.2 nm GaN cap.

(define t_barrier  0.0184)  ; Al(0.24)Ga(0.76)N barrier   [Fig. 1b: ~18.4 nm]
                            ; (XRR Sec.3.1 gives 18.2 nm; STEM 18.41 nm)
(define t_spacer   0.0011)  ; AlN spacer                  [Fig. 1b: ~1.1 nm]
(define t_channel  0.300)   ; undoped GaN channel         [PAPER Sec. 2]
(define t_bufferC  1.000)   ; C-doped GaN buffer          [PAPER Sec. 2: ~1 um]
                            ; (Fig. 1b lumps these last two as "~1.3 um GaN Buffer")

;--- Deep stress-management stack. See the SUPERLATTICE note below. ---
(define t_SL2      1.500)   ; C-doped long-period AlGaN/AlN SL2  [Fig. 1b: ~1.5 um]
(define t_bufAlGaN 1.400)   ; AlGaN buffer                       [Fig. 1b: ~1.4 um]
(define t_SL1      0.588)   ; short-period AlGaN/AlN SL1         [Fig. 1b: ~588 nm]
(define t_AlNnuc   0.217)   ; AlN nucleation                     [Fig. 1b: ~217 nm]
(define t_Si       0.500)   ; Si(111) substrate -- REPRESENTATIVE thickness.
                            ; The real wafer is 1.0 mm thick (Sec. 2), which is
                            ; 200x the whole epi stack and pointless to mesh:
                            ; it is field-free everywhere below the first few
                            ; hundred nm. 0.5 um is ample to carry the substrate
                            ; boundary condition.

(define y0 0.0)                        ; top surface (= AlGaN barrier surface)
(define y1 (+ y0 t_barrier))           ; barrier / spacer
(define y2 (+ y1 t_spacer))            ; spacer / channel   <- 2DEG forms here
(define y3 (+ y2 t_channel))           ; channel / C-GaN buffer
(define y4 (+ y3 t_bufferC))           ; C-GaN buffer / SL2
(define y5 (+ y4 t_SL2))               ; SL2 / AlGaN buffer
(define y6 (+ y5 t_bufAlGaN))          ; AlGaN buffer / SL1
(define y7 (+ y6 t_SL1))               ; SL1 / AlN nucleation
(define y8 (+ y7 t_AlNnuc))            ; AlN nucleation / Si(111)
(define y9 (+ y8 t_Si))                ; bottom of domain

;---------------------------------------------------------------------
; SUPERLATTICE MODELING NOTE  -- deliberate, documented simplification
;---------------------------------------------------------------------
; The real SLs are, from Sec. 3.1:
;   SL1 = 54 periods of AlGaN(5.2 nm)/AlN(5.7 nm)   -> 588 nm
;   SL2 = 50 periods of AlGaN(21.3 nm)/AlN(8.4 nm)  -> 1485 nm
; That is 208 individual layers and 208 heterointerfaces.
;
; They are modeled here as single homogeneous AlGaN regions at the
; period-averaged Al composition:
;   SL1: (5.2*0.38 + 5.7*1.00)/10.9 = 0.70  -> Al(0.70)GaN
;   SL2: (21.3*0.38 + 8.4*1.00)/29.7 = 0.56 -> Al(0.56)GaN
; (0.38 is the paper's measured AlGaN buffer composition, Sec. 3.1.)
;
; Two reasons, both physical rather than convenience:
;  1. Every one of those 208 interfaces would generate its own
;     polarization sheet charge. Resolving them would create a stack of
;     spurious parasitic 2DEG/2DHG sheets 1-4 um below the real channel
;     -- an artifact, not physics, since in the real device the periods
;     alternate sign and the stack is C-doped to stay semi-insulating.
;  2. The SL's job is stress and dislocation management during growth
;     (the paper's whole thesis: it is why S2 has better 2DEG quality
;     than S1). That benefit is already captured in this simulation
;     through the measured mu=1550 and Ns=1.08e13 we calibrate to in
;     sdevice_S2.par. Re-deriving it from SL geometry is not something
;     drift-diffusion TCAD can do.
;
; What matters electrically is preserved exactly: the deep stack is
; wide-bandgap (Al 0.56-0.70 -> Eg ~4.7-5.2 eV) and therefore a genuine
; insulator, so no parasitic source-drain path can form through it.
;---------------------------------------------------------------------

;--- Ohmic contact recess. [PAPER Sec. 3.4]: Ti/Al/Ni/Au 30/180/40/100
;    annealed 850 C / 30 s, which spikes through the barrier to reach
;    the 2DEG. Modeled as metal penetrating 30 nm past the spacer.
(define y_via_top -0.02)
(define y_via_bot (+ y2 0.030))

;--- Gate metal: Ni/Au 50/150 nm Schottky, flush on the barrier
;    surface (no cap in S2, no recess reported).
(define y_gate_top -0.02)
(define y_gate_bot y0)

;=====================================================================
;                             GEOMETRY
;=====================================================================
(sdegeo:set-default-boolean "ABA")

(sdegeo:create-rectangle (position x0 y0 0) (position x5 y1 0) "AlGaN" "Barrier")
(sdegeo:create-rectangle (position x0 y1 0) (position x5 y2 0) "AlN"   "Spacer")
(sdegeo:create-rectangle (position x0 y2 0) (position x5 y3 0) "GaN"   "Channel")
(sdegeo:create-rectangle (position x0 y3 0) (position x5 y4 0) "GaN"   "BufferC")
(sdegeo:create-rectangle (position x0 y4 0) (position x5 y5 0) "AlGaN" "SL2")
(sdegeo:create-rectangle (position x0 y5 0) (position x5 y6 0) "AlGaN" "BufAlGaN")
(sdegeo:create-rectangle (position x0 y6 0) (position x5 y7 0) "AlGaN" "SL1")
(sdegeo:create-rectangle (position x0 y7 0) (position x5 y8 0) "AlN"   "AlNnuc")
(sdegeo:create-rectangle (position x0 y8 0) (position x5 y9 0) "Silicon" "Substrate")

;--- SiN passivation over the two EXPOSED-AlGaN access regions -------
;    (source-gate x1..x2, gate-drain x3..x4). The gate span x2..x3 is
;    deliberately NOT covered -- it must stay a direct Schottky contact
;    on AlGaN, not become a MIS gate.
;
;    WHY THIS EXISTS. Sentaurus Device User Guide Ch.10 p.301,
;    "Boundaries Without Contacts": an outer boundary that is not a
;    contact gets the ideal Neumann condition
;         eps*grad(phi) + P = 0                            (Eq. 130)
;    The polarization vector P appears with NO compensating surface
;    charge term. A BARE AlGaN top face therefore leaves the barrier's
;    large negative surface polarization sheet completely uncompensated,
;    and the electrostatics resolve it by accumulating holes: run 1 grew
;    a parasitic 2D HOLE gas of 2.7e13 cm^-2 at the surface -- bigger
;    than the 2DEG itself -- starving the channel and leaving the drain
;    current ~1e4 too low.
;
;    The missing physics is surface donor states. Ibbetson et al., Appl.
;    Phys. Lett. 77, 250 (2000) established these as the actual source of
;    the 2DEG electrons (donor level ~1.65 eV below Ec for Al0.34GaN);
;    it is still the accepted model. A passivation layer gives a real
;    material interface on which to place those donor traps, exactly as
;    the Synopsys GaN_HEMT_FermiStat template does at its AlGaN/Nitride
;    interface. The traps themselves are declared in the sdevice deck.
(define t_pass 0.005)    ; 5 nm SiN
(sdegeo:create-rectangle
    (position x1 (- y0 t_pass) 0) (position x2 y0 0) "Nitride" "PassSG")
(sdegeo:create-rectangle
    (position x3 (- y0 t_pass) 0) (position x4 y0 0) "Nitride" "PassGD")

;--- Source / drain ohmic vias ---
(define SrcMetal (sdegeo:create-rectangle
    (position x0 y_via_top 0) (position x1 y_via_bot 0) "Aluminum" "SrcVia"))
(define DrnMetal (sdegeo:create-rectangle
    (position x4 y_via_top 0) (position x5 y_via_bot 0) "Aluminum" "DrnVia"))

;--- Gate metal ---
(define GateMetal (sdegeo:create-rectangle
    (position x2 y_gate_top 0) (position x3 y_gate_bot 0) "Aluminum" "GateMetal"))

;--- Substrate backside metal (extracted to a contact, then deleted --
;    same proven pattern as the source/drain vias above) ---
(define SubMetal (sdegeo:create-rectangle
    (position x0 y9 0) (position x5 (+ y9 0.02) 0) "Aluminum" "SubVia"))

;=====================================================================
;                              DOPING
;=====================================================================
; The 2DEG is polarization-induced, NOT doping-induced -- these are
; background/compensation profiles only.

;--- Undoped GaN channel background. [PAPER Sec. 3.3, Fig. 7b]: the
;    C-V depth profile gives a background concentration of
;    2.1e13 cm^-3 in S2 (vs 7.1e13 in S1) -- "indicating that the 2DEG
;    disturbance probabilities in S2 are lower than in S1, and pointing
;    towards better 2DEG quality in S2."
(sdedr:define-refinement-window "RW.Chan" "Rectangle"
    (position x0 y0 0) (position x5 y3 0))
(sdedr:define-constant-profile "DC.bg" "NDopantActiveConcentration" 2.1e13)
(sdedr:define-constant-profile-placement "CPM.bg" "DC.bg" "RW.Chan")

;--- C-doped GaN buffer. Carbon in GaN sits as a DEEP ACCEPTOR
;    (~0.9 eV above Ev) -- that is the documented mechanism by which
;    C-doping makes GaN buffers semi-insulating for voltage blocking,
;    and the paper relies on it: "The AlGaN buffer and top AlGaN/AlN
;    SL2 are C-doped ... ensuring insulation properties in these layers
;    for voltage blocking applications" (Sec. 3.1).
;
;    Modeled here as a compensating acceptor background. Kept modest
;    (1e17) rather than the 1e19 tried earlier in this project: the
;    wide-bandgap stack below already blocks any deep leakage path, so
;    this only needs to pin the C-GaN buffer semi-insulating, and a
;    gentler value avoids the sharp p-n junction / mesh-resolution
;    instability that a heavy shallow acceptor caused before.
(sdedr:define-refinement-window "RW.BufC" "Rectangle"
    (position x0 y3 0) (position x5 y4 0))
(sdedr:define-constant-profile "DC.CBuf" "PDopantActiveConcentration" 1e17)
(sdedr:define-constant-profile-placement "CPM.CBuf" "DC.CBuf" "RW.BufC")

;--- n+ OHMIC CONTACT DOPING under source and drain -------------------
;    THE fix for the ~4000x current deficit.
;
;    Diagnosis: with the surface-donor fix in place the electrostatics
;    came out right (V_th -2.78 V vs paper -2.69; Ns 1.3e13 vs 1.08e13;
;    Rsh ~300 vs 397 Ohm/sq) yet I_DSS was 0.097 mA/mm against 406.3.
;    The lateral profile showed why -- six orders of magnitude collapse
;    right AT the contact:
;        x=2.00 (contact edge)  eDensity = 2.1e13   <- the channel doping
;        x=2.97 (channel)       eDensity = 6.9e19   <- the 2DEG
;    An ideal ohmic contact in Sentaurus enforces charge neutrality
;    n = N_D. Our channel is doped only 2.1e13 cm^-3 (the paper's
;    BACKGROUND concentration), so the contact could inject just
;    2.1e13 into a channel carrying 7e19. The 2DEG itself was fine --
;    at Rsh ~300 Ohm/sq it should pass ~2000 mA/mm -- the contacts were
;    strangling it.
;
;    Physically this is the alloyed ohmic: the paper (Sec. 3.4) anneals
;    Ti/Al/Ni/Au 30/180/40/100 nm at 850 C for 30 s, which spikes metal
;    through the barrier and forms a heavily n+ doped region that
;    contacts the 2DEG. We modeled the metal geometry but never the n+.
;
;    Same construct as the Synopsys reference deck
;    Applications_Library/Hetero/HFET_GaN_DC/sde_dvs.cmd, whose comment
;    reads "Doping to facilitate ohmic contacts" at 5E+20 -- the
;    concentration used here.
;
;    Windows overlap each via and extend 0.3 um laterally into the
;    channel and 0.10 um deep (past the via bottom at 0.0495), so the
;    n+ wraps the cavity walls where the contact actually lives. Both
;    stop far short of the gate (x=5..10), so gate control is untouched.
(sdedr:define-constant-profile "DC.ohmic" "NDopantActiveConcentration" 5e20)

(sdedr:define-refinement-window "RW.OhmS" "Rectangle"
    (position x0 y0 0) (position (+ x1 0.3) 0.10 0))
(sdedr:define-constant-profile-placement "CPM.ohmS" "DC.ohmic" "RW.OhmS")

(sdedr:define-refinement-window "RW.OhmD" "Rectangle"
    (position (- x4 0.3) y0 0) (position x5 0.10 0))
(sdedr:define-constant-profile-placement "CPM.ohmD" "DC.ohmic" "RW.OhmD")

;=====================================================================
;                             CONTACTS
;=====================================================================
(sde:separate-lumps)

(sdegeo:define-contact-set "source" 4 (color:rgb 1.0 0.0 0.0) "##")
(sdegeo:set-current-contact-set "source")
(sdegeo:set-contact-boundary-edges SrcMetal)
(sdegeo:delete-region SrcMetal)

(sdegeo:define-contact-set "drain" 4 (color:rgb 0.0 1.0 0.0) "##")
(sdegeo:set-current-contact-set "drain")
(sdegeo:set-contact-boundary-edges DrnMetal)
(sdegeo:delete-region DrnMetal)

(sdegeo:define-contact-set "gate" 4 (color:rgb 0.0 0.0 1.0) "##")
(sdegeo:set-current-contact-set "gate")
(sdegeo:set-contact-boundary-edges GateMetal)
(sdegeo:delete-region GateMetal)

;--- Substrate contact on the Si(111) back face. Physically this is the
;    grounded wafer chuck during probing. Safe to include here (unlike
;    the earlier S1 attempts) because the channel is isolated from it by
;    ~3.7 um of Al(0.56-0.70)GaN + AlN -- genuinely wide-bandgap, so
;    there is no conductive path to leak through.
(sdegeo:define-contact-set "substrate" 4 (color:rgb 0.5 0.5 0.5) "##")
(sdegeo:set-current-contact-set "substrate")
(sdegeo:set-contact-boundary-edges SubMetal)
(sdegeo:delete-region SubMetal)

;=====================================================================
;                          MESH REFINEMENT
;=====================================================================

;--- Coarse background over the whole 5 um domain. The deep stack is
;    electrically dead (wide-gap insulator), so it gets a cheap mesh.
(sdedr:define-refinement-window "RW.All" "Rectangle"
    (position x0 y0 0) (position x5 y9 0))
(sdedr:define-refinement-size "Ref.All" 1.0 0.25 0.25 0.05 0.05 0.05)
(sdedr:define-refinement-placement "Pl.All" "Ref.All" "RW.All")

;--- Moderate mesh through the active GaN channel + C-buffer.
(sdedr:define-refinement-window "RW.Act" "Rectangle"
    (position x0 y0 0) (position x5 y4 0))
(sdedr:define-refinement-size "Ref.Act" 0.5 0.02 0.02 0.02 0.005 0.005)
(sdedr:define-refinement-placement "Pl.Act" "Ref.Act" "RW.Act")

;--- Sub-nm vertical mesh across barrier/spacer/channel where the 2DEG
;    forms. The 2DEG is ~3-5 nm thick, so this has to resolve well
;    below that; the paper's C-V gives a 33.1 nm depletion depth for S2.
(sdedr:define-refinement-window "RW.2DEG" "Rectangle"
    (position x0 (- y1 0.010) 0) (position x5 (+ y2 0.040) 0))
(sdedr:define-refinement-size "Ref.2DEG" 0.2 0.0008 0.0008 0.0002 0.0002 0.0002)
(sdedr:define-refinement-placement "Pl.2DEG" "Ref.2DEG" "RW.2DEG")

;--- Surface / passivation refinement. The donor traps live on the
;    AlGaN/Nitride interface at y=0, so that plane and the 5 nm SiN
;    above it must be resolved or the trap sheet charge is smeared.
(sdedr:define-refinement-window "RW.Surf" "Rectangle"
    (position x0 (- y0 0.006) 0) (position x5 (+ y0 0.006) 0))
(sdedr:define-refinement-size "Ref.Surf" 0.2 0.001 0.001 0.02 0.0003 0.0003)
(sdedr:define-refinement-placement "Pl.Surf" "Ref.Surf" "RW.Surf")

;--- Heterointerface refinement, double-sided.
(sdedr:define-refinement-function "RS.Het1" "MaxLenInt" "AlGaN" "AlN" 0.002 2.0 "DoubleSide")
(sdedr:define-refinement-function "RS.Het2" "MaxLenInt" "AlN"   "GaN" 0.002 2.0 "DoubleSide")
(sdedr:define-refinement-function "RS.Het3" "MaxLenInt" "GaN"   "AlGaN" 0.005 2.0 "DoubleSide")

;--- Gate-edge corners: the two points where sdevice historically
;    diverged on the S1 build (sharp 90-deg metal corner concentrates
;    the field). Extra-fine, but kept shallow (30 nm) -- going deeper
;    and finer blew the S1 mesh up to 513k elements for no benefit.
(sdedr:define-refinement-size "Ref.GEdge" 0.002 0.0002 0.0002 0.0001 0.0001 0.0001)
(sdedr:define-refinement-window "RW.GEdgeS" "Rectangle"
    (position (- x2 0.01) (- y_gate_bot 0.005) 0) (position (+ x2 0.01) 0.030 0))
(sdedr:define-refinement-placement "Pl.GEdgeS" "Ref.GEdge" "RW.GEdgeS")
(sdedr:define-refinement-window "RW.GEdgeD" "Rectangle"
    (position (- x3 0.01) (- y_gate_bot 0.005) 0) (position (+ x3 0.01) 0.030 0))
(sdedr:define-refinement-placement "Pl.GEdgeD" "Ref.GEdge" "RW.GEdgeD")

;=====================================================================
(sde:build-mesh "S2")
;=====================================================================
