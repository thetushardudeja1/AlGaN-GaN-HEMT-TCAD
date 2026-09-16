;=================================================================
; AlGaN/GaN HEMT — Sample S1 (step-graded buffer on Si, Razeen et
; al., Vacuum 219 (2024) 112704, Fig.1a / Fig.8a) — SDE structure
;
; Scope: DC I-V only. The electrically-inert epitaxial layers
; (4-layer step-graded AlGaN buffer, AlN nucleation, Si substrate)
; are stress/dislocation-management layers for growth and are
; SKIPPED here — the 2DEG and current flow live entirely in the
; barrier/spacer/channel stack modeled below. See project plan
; note in HEMT/decks/README (design-call flagged to user).
;
; Simplification: gate Schottky metal sits directly on the GaN cap
; (non-recessed) rather than etched through to the barrier — a
; common industrial process option and much simpler geometry.
;
; Reference syntax validated against Synopsys Applications_Library
; examples on the server: Power/GaN/pGate_HEMT (sde_dvs.cmd — metal
; via/boundary-contact technique) and
; Power/GaN/GaN_AlGaN_Polarization (sdevice_des.cmd — polarization
; physics keywords).
;=================================================================

(sde:clear)

;=================================================================
;                  DIMENSIONAL PARAMETERS (micrometers)
;=================================================================

;--- Lateral (x): source -> gate -> drain ---
(define Lsc 2.0)     ; source contact width
(define Lsg 3.0)     ; source-gate spacing (L_G-S)
(define Lg  5.0)      ; gate length
(define Lgd 7.0)     ; gate-drain spacing (L_G-D)
(define Ldc 2.0)     ; drain contact width

(define x0 0.0)
(define x1 (+ x0 Lsc))
(define x2 (+ x1 Lsg))
(define x3 (+ x2 Lg))
(define x4 (+ x3 Lgd))
(define x5 (+ x4 Ldc))

;--- Vertical (y, downward from top surface y=0) ---
(define t_cap     0.0022)   ; 2.2nm GaN cap
(define t_barrier 0.018)    ; 18nm Al0.22GaN barrier
(define t_spacer  0.001)    ; 1nm AlN spacer
;    300nm GaN channel (matches the paper's own "300 nm undoped GaN
;    channel" figure for S1's top HEMT layer).
(define t_channel 0.3)
;    Insulating "substrate cap" below the channel, standing in for
;    the paper's step-graded AlGaN buffer + AlN nucleation + Si
;    substrate (which we don't model in detail). Modeled as a literal
;    insulator material, not doped semiconductor -- this is the
;    actual Synopsys reference pattern (Applications_Library/Hetero/
;    HFET_GaN_DC/sde_dvs.cmd uses material "Oxide" for exactly this
;    layer, commented "AlN emulated as Oxide"). An insulator can't
;    conduct by definition, so it sidesteps entirely what earlier
;    turned into a whole day of chasing: a doped deep buffer with an
;    artificial Neumann boundary kept producing a parasitic
;    source-to-drain leakage path no matter how deep we made it or
;    how much we compensated it (tried extending depth to 4um, tried
;    a deep acceptor trap up to 1e19cm^-3, tried a grounded bulk
;    contact) -- all real, standard techniques, but for a genuinely
;    conductive deep buffer, not a substitute for the substrate
;    simply being an insulator like it is in the reference.
(define t_subcap 0.2)

(define y0 0.0)
(define y1 (+ y0 t_cap))
(define y2 (+ y1 t_barrier))
(define y3 (+ y2 t_spacer))
(define y4 (+ y3 t_channel))
(define y5_sub (+ y4 t_subcap))

;--- Contact via depth (source/drain metal penetrates into channel) ---
(define y_via_top -0.02)     ; metal box extends above surface
(define via_depth  0.03)     ; 30nm past spacer into channel
(define y_via_bot (+ y3 via_depth))

;--- Gate metal box: flush on the cap surface (y0). Recessing this
;    into the barrier was tried to fix a gate-edge convergence issue
;    but only relocated the same singularity without fixing it (and
;    fillet-2d proved unreliable through the scripting API either
;    way) -- reverted to the simple flush gate, which is the geometry
;    that's actually proven to converge cleanly through a full 0-20V
;    Vgs=0 sweep. Gate-edge convergence at nonzero Vgs remains a known
;    open issue for a future, more careful geometry rebuild. ---
(define y_gate_top -0.02)
(define y_gate_bot y0)

;=================================================================
;                     GEOMETRY
;=================================================================

(sdegeo:set-default-boolean "ABA")

;--- Full-width layer stack ---
(sdegeo:create-rectangle (position x0 y0 0) (position x5 y1 0) "GaN"  "Cap")
(sdegeo:create-rectangle (position x0 y1 0) (position x5 y2 0) "AlGaN" "Barrier")
(sdegeo:create-rectangle (position x0 y2 0) (position x5 y3 0) "AlN"  "Spacer")

;--- GaN channel (300nm) ---
(sdegeo:create-rectangle (position x0 y3 0) (position x5 y4 0) "GaN" "Channel")

;--- Insulating substrate cap (stands in for the AlGaN buffer/AlN
;    nucleation/Si substrate -- see comment above at t_subcap) ---
(sdegeo:create-rectangle (position x0 y4 0) (position x5 y5_sub 0) "Oxide" "SubCap")

;--- Source/drain ohmic vias: metal carved down into the channel ---
(define SrcMetal (sdegeo:create-rectangle
    (position x0 y_via_top 0) (position x1 y_via_bot 0) "Aluminum" "SrcVia"))
(define DrnMetal (sdegeo:create-rectangle
    (position x4 y_via_top 0) (position x5 y_via_bot 0) "Aluminum" "DrnVia"))

;--- Gate metal: recessed through the cap, 1nm into the barrier ---
;    A sharp 90-degree gate edge concentrates the E-field enough to
;    blow up the hole-continuity equation there under bias (confirmed:
;    sdevice diverged at vertex (10.02, 0.0021), exactly the
;    drain-side gate edge -- Synopsys's own pGate_HEMT reference deck
;    rounds this same corner for the same reason). sde's fillet-2d
;    proved too fragile in scripted batch mode here (repeatedly
;    invalidated the region handle needed for contact extraction, or
;    refused to compute a normal vector on a flush external boundary)
;    to be worth forcing through, so instead: the gate is recessed
;    into the barrier (moving the corner off the Cap's flat external
;    boundary, which changes the local field distribution) and backed
;    by aggressive local mesh refinement below, which is the standard
;    fallback where explicit geometric rounding isn't practical.
(define GateMetal (sdegeo:create-rectangle
    (position x2 y_gate_top 0) (position x3 y_gate_bot 0) "Aluminum" "GateMetal"))

;=================================================================
;                     DOPING (2DEG itself is polarization-induced,
;                     not doping-induced -- this is background only)
;=================================================================

;--- Uniform light n-type background through the full (now 4um deep)
;    channel/buffer, matching the paper's own measured S1 background
;    concentration (7.1e13 cm^-3). No junction, no compensation --
;    the domain is just deep enough now that the natural depletion
;    region (see t_channel comment above) stays within it. ---
(sdedr:define-refinement-window "RW.Global" "Rectangle"
    (position x0 y0 0) (position x5 y4 0))
(sdedr:define-constant-profile "DC.bg" "NDopantActiveConcentration" 7.1e13)
(sdedr:define-constant-profile-placement "CPM.bg" "DC.bg" "RW.Global")

;=================================================================
;                     CONTACTS
;=================================================================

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

;--- No bulk/substrate contact needed: the SubCap layer below the
;    channel is a genuine insulator (Oxide), so the bottom domain
;    boundary sits inside dielectric material where a Neumann
;    (zero-flux) condition is physically correct, not an artifact.
;    Matches the Synopsys HFET_GaN_DC reference exactly (no bulk
;    contact in its Electrode block either). ---

;=================================================================
;                     MESH REFINEMENT
;=================================================================

;--- Global background mesh ---
(sdedr:define-refinement-size "Ref.Global" 1.0 0.05 0.05 0.005 0.005 0.005)
(sdedr:define-refinement-placement "Pl.Global" "Ref.Global" "RW.Global")

;--- Fine mesh at the barrier/spacer/channel interfaces where the
;    2DEG forms — needs sub-nm vertical resolution ---
(sdedr:define-refinement-window "RW.2DEG" "Rectangle"
    (position x0 (- y2 0.01) 0) (position x5 (+ y3 0.02) 0))
(sdedr:define-refinement-size "Ref.2DEG" 0.2 0.0008 0.0008 0.0002 0.0002 0.0002)
(sdedr:define-refinement-placement "Pl.2DEG" "Ref.2DEG" "RW.2DEG")

;--- Finer mesh under/near the gate (steepest field gradients) ---
(sdedr:define-refinement-window "RW.Gate" "Rectangle"
    (position (- x2 0.2) y0 0) (position (+ x3 0.2) y2 0))
(sdedr:define-refinement-size "Ref.Gate" 0.05 0.0015 0.0015 0.0005 0.0005 0.0005)
(sdedr:define-refinement-placement "Pl.Gate" "Ref.Gate" "RW.Gate")

(sdedr:define-refinement-function "RS.Het" "MaxLenInt" "GaN" "AlGaN" 0.002 2.0 "DoubleSide")
(sdedr:define-refinement-function "RS.Het2" "MaxLenInt" "AlGaN" "AlN" 0.002 2.0 "DoubleSide")
(sdedr:define-refinement-function "RS.Het3" "MaxLenInt" "AlN" "GaN" 0.002 2.0 "DoubleSide")

;--- Extra-fine mesh at the two gate edge corners, where sdevice
;    repeatedly diverged. Auburn Univ. MS thesis on Sentaurus
;    AlGaN/GaN HEMT DC simulation (Wang, 2013) explicitly warns
;    default/shallow refinement here is insufficient: "meshing is
;    also required to be refined" at "the gate contact edge deep
;    below the channel region" -- our first attempt only refined
;    ~13nm deep (barely into the barrier). Extended here down through
;    the whole barrier/spacer/channel column beneath each gate edge.
;    (First attempt at 0.1um depth / 0.00005um elements blew the mesh
;    up to 513K elements, 25x -- far too slow to solve. Dialed back
;    to 30nm deep (barrier+spacer+top of channel, where the 2DEG and
;    its lateral gradient near the gate edge actually live) at the
;    original element size.)
(sdedr:define-refinement-window "RW.GateEdgeS" "Rectangle"
    (position (- x2 0.01) (- y_gate_bot 0.005) 0) (position (+ x2 0.01) 0.03 0))
(sdedr:define-refinement-size "Ref.GateEdge" 0.002 0.0002 0.0002 0.0001 0.0001 0.0001)
(sdedr:define-refinement-placement "Pl.GateEdgeS" "Ref.GateEdge" "RW.GateEdgeS")

(sdedr:define-refinement-window "RW.GateEdgeD" "Rectangle"
    (position (- x3 0.01) (- y_gate_bot 0.005) 0) (position (+ x3 0.01) 0.03 0))
(sdedr:define-refinement-placement "Pl.GateEdgeD" "Ref.GateEdge" "RW.GateEdgeD")

;=================================================================
(sde:build-mesh "S1")
;=================================================================
