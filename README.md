# TCAD Simulation of an AlGaN/GaN HEMT on Si(111) with AlGaN/AlN Superlattice Buffer

**Author:** Tushar Dudeja
**Tool:** Synopsys Sentaurus TCAD W-2024.09 (SDE, Sentaurus Device, Sentaurus Visual) — 2D, CLI batch mode

> **Publication status: under review at IEEE.** A manuscript reporting this work by Tushar Dudeja has been submitted to an IEEE journal and is currently under peer review.
>
> This work has been submitted to the IEEE for possible publication. Copyright may be transferred without notice, after which this version may no longer be accessible.
>
> The figures, tables and summary results here are shared by the authors under IEEE's policy permitting authors to post their own work on a personal website or public repository. Please cite the published article once it appears; until then, contact the authors before reusing any material.

> **This is not a generic/textbook HEMT.** The device built and simulated here is a direct
> TCAD reproduction of a real **fabricated** device — sample S2 from Razeen et al.,
> *Vacuum* 219 (2024) 112704 — with every layer thickness, Al composition, and layout
> dimension taken from that fabrication paper's reported structure (Fig. 1b/Fig. 8a).
> The goal is to reproduce a device that was actually grown and measured, in TCAD, from
> the ground up.

---

## Abstract

This project is a physics-based TCAD reproduction of an AlGaN/GaN high-electron-mobility
transistor (HEMT) grown on Si(111) with an AlGaN/AlN superlattice buffer stack, replicating
sample **S2** of Razeen et al. (*Vacuum* 219 (2024) 112704). The device — an 18.4 nm
Al₀.₂₄Ga₀.₇₆N barrier / 1.1 nm AlN spacer / 300 nm GaN channel on a ~5 µm graded
AlGaN/AlN superlattice buffer, with Lg = 5 µm, Wg = 100 µm — was built and meshed in
Sentaurus Structure Editor (86,780 elements, sub-nm resolution across the barrier/spacer)
and simulated in Sentaurus Device using drift-diffusion transport with spontaneous and
piezoelectric polarization, surface donor traps under SiN passivation to reproduce
2DEG formation via the Ibbetson mechanism, and n⁺ ohmic contact doping to represent
the alloyed Ti/Al/Ni/Au contact anneal. The simulation is isothermal (300 K, no
self-heating) and uses ideal ohmic contacts, so it is intentionally **uncalibrated**
against measured DC data and reads optimistic on current and on-resistance. Simulated
DC figures of merit are: threshold voltage V_th = −1.88 V, peak transconductance
g_m,max = 297.7 mS/mm at V_GS = 2.20 V, maximum drain current I_DSS = 2424 mA/mm
(V_GS = 7 V, V_DS = 10 V), subthreshold swing SS ≈ 60 mV/dec (the 300 K thermal
limit), on/off current ratio ≈ 2.9×10¹⁴, and on-resistance R_ON = 4.80 Ω·mm. The
repository includes the full Sentaurus Structure Editor and Sentaurus Device decks,
the Sentaurus Visual (svisual) TCL post-processing scripts used to extract 2DEG
profiles, band diagrams, and cutlines, and the resulting figures (transfer/output
characteristics, 2DEG sheet-charge maps, band diagrams, mesh/structure views).

---

## Device structure (from Fig. 1b of the Vacuum paper)

| Layer | Thickness |
|---|---|
| Al₀.₂₄Ga₀.₇₆N barrier (gate sits directly on this) | 18.4 nm |
| AlN spacer | 1.1 nm |
| GaN channel (2DEG forms at its top) | 300 nm |
| C-doped GaN buffer | 1.0 µm |
| AlGaN/AlN superlattice SL2 | 1.5 µm |
| AlGaN buffer | 1.4 µm |
| AlGaN/AlN superlattice SL1 | 588 nm |
| AlN nucleation | 217 nm |
| Si(111) substrate | (modeled 0.5 µm) |

Total epitaxial stack ≈ 5.02 µm. Layout: Lg = 5 µm, Wg = 100 µm, L_GS = 3 µm, L_GD = 7 µm.
Sample S2 has no GaN cap layer (unlike sample S1 in the same paper).

## Simulated DC results

| Parameter | Value |
|---|---|
| Threshold voltage, V_th | −1.88 V |
| Max drain current, I_DSS (V_GS = 7 V, V_DS = 10 V) | 2424 mA/mm |
| Peak transconductance, g_m,max (at V_GS = 2.20 V) | 297.7 mS/mm |
| Off-state current, I_off | 8.46×10⁻¹² mA/mm |
| On/off current ratio | 2.9×10¹⁴ |
| Subthreshold swing, SS | 60 mV/dec |
| On-resistance, R_ON (V_GS = 0 V, linear region) | 4.80 Ω·mm |
| Max gate leakage, I_G | 3.20×10⁻⁴ mA/mm |

## Figures

**Electrical characteristics**

| | |
|---|---|
| ![Transfer characteristic](figures/FIG_S2_transfer.png) | ![Transfer (log) + gm](figures/FIG_S2_transfer_log_gm.png) |
| Transfer characteristic, I_D–V_GS at V_DS = 10 V | Log transfer + transconductance |
| ![Output family](figures/FIG_S2_output.png) | ![Device structure](figures/S2_v1_struct.png) |
| Output characteristics, I_D–V_DS, V_GS = 0–1 V | Simulated device structure |

**2DEG and band structure**

| | |
|---|---|
| ![2DEG sheet map](figures/FIG_S2_2deg_map.png) | ![2DEG lateral profile](figures/FIG_S2_2deg_lateral.png) |
| Electron sheet-charge map | 2DEG density, lateral cut under the channel |
| ![2DEG vertical profile](figures/FIG_S2_2deg_profile.png) | ![Band diagram at gate](figures/S2_band_gate.png) |
| 2DEG confinement, vertical cut through the barrier | Conduction/valence band diagram under the gate |

The full figure set (mesh views, contact zoom-ins, band diagrams at multiple cuts, n⁺
contact doping before/after) is in [`figures/`](figures/).

## Repository layout

```
decks/              Sentaurus Structure Editor (sde) + Sentaurus Device (sdevice) decks,
                     parameter files, and Sentaurus Visual (svisual) TCL post-processing
                     scripts for sample S2 (final device) and the S1 exploratory iterations
figures/             All simulation output figures (electrical, structural, band diagrams)
```

### Key decks (sample S2, final device)

| File | Purpose |
|---|---|
| `decks/sde_S2.cmd` | Structure + mesh build (Sentaurus Structure Editor, Scheme) → produces `S2_msh.tdr` |
| `decks/sdevice_S2.par` | Parameter file: polarization constants, mobility, crystal orientation |
| `decks/sdevice_S2_dc.cmd` | Transfer sweep, I_D–V_GS at V_DS = 10 V |
| `decks/sdevice_S2_out.cmd` | Output family, I_D–V_DS at V_GS = 0–7 V |
| `decks/*.tcl` | Sentaurus Visual batch scripts (`-batchx`) for 2DEG profiles, band diagrams, mesh/contact inspection, cutlines |

Run with:
```
sde     -e -l sde_S2.cmd
sdevice sdevice_S2_dc.cmd
sdevice sdevice_S2_out.cmd
svisual -batchx <script>.tcl
```

## Modeling notes

- **Superlattice buffers are homogenized.** The real SL1/SL2 are 54 and 50 alternating
  AlGaN/AlN periods; resolving all 208 interfaces would create spurious polarization
  sheets that are a meshing artifact, not physics. They are modeled as single AlGaN
  regions at the period-averaged Al fraction (0.70 and 0.56).
- **Surface donor states** under 5 nm SiN passivation on the access regions reproduce
  2DEG formation via the accepted Ibbetson et al. mechanism (*Appl. Phys. Lett.* 77,
  250 (2000)); the gate region is left uncovered so it stays a Schottky contact.
- **n⁺ ohmic contact doping** (5×10²⁰ cm⁻³) under source/drain represents the alloyed
  Ti/Al/Ni/Au 850 °C anneal.
- **Gate work function 5.8 eV** (effective value for the Ni/Au Schottky contact, per the
  Synopsys GaN HEMT reference templates — Schottky–Mott does not hold on AlGaN because
  surface states pin the barrier).
- **Self-heating is not modeled** (isothermal, 300 K) and contacts are ideal ohmic, so
  the simulation reads high against fabricated/measured DC data — this is expected for
  an uncalibrated physical simulation, not an error.

## Citation

This device structure (sample S2) and its performance benchmarks are a TCAD replica of
the device reported in:

> A. S. Razeen, G. Yuan, J. Ong, H. K. Hui, K. Radhakrishnan, S. Tripathy,
> "Structural, optical, and electrical characterization and performance comparison of
> AlGaN/GaN HEMT structures with different buffer layers," *Vacuum*, vol. 219, p. 112704,
> 2024. https://doi.org/10.1016/j.vacuum.2023.112704

Growth detail was cross-checked against the companion paper (same wafer, referred to
there as sample "S1"):

> A. S. Razeen, E. X. Tang, G. Yuan, J. Ong, K. Radhakrishnan, S. Tripathy,
> "Self-powered action in metal-semiconductor-metal ultraviolet photodetectors based on
> AlGaN/GaN high electron mobility transistor structures on different substrates,"
> *Optical Materials*, vol. 150, p. 115135, 2024. https://doi.org/10.1016/j.optmat.2024.115135

Both papers are copyright their respective publisher (Elsevier); they are not redistributed
in this repository, only cited above with DOIs. This repository's own content (TCAD decks,
scripts, figures, README) is original work by Tushar Dudeja.
