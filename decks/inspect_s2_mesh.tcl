# ============================================================
#  S2 structure + mesh inspection.
#  Run: svisual -batchx inspect_s2_mesh.tcl
#
#  Follows the proven pattern in
#  TCAD/shared/svisual_figure_guide/fig1_structure_LOCKED.tcl
#  (verified 2026-07-18) rather than inventing syntax:
#    * export_view MUST be given -plots {NAME} -- omitting it exports a
#      blank canvas (that was the bug in the first attempt here).
#    * -resolution is a STRING "1000x750", not a Tcl list {1000 750}.
#    * set_material_prop takes the material name POSITIONALLY.
#    * guide Rule 4: 1000x750 is the right export size, not higher.
#    * guide Rule 9: -line_width / -line_color are 2D-only (fine here).
# ============================================================

set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"

set d [load_file ${RD}/S2_msh.tdr]
set p [create_plot -dataset $d -name STRUCT]

puts "=== MATERIALS ==="
puts [list_materials -plot $p]

# Clean canvas (guide Rule 2/10). Axes kept ON here: for a mesh QA render
# we WANT the um scale visible, unlike a publication figure.
set_plot_prop -plot $p -hide_title -color_bg "#ffffff" -bg_solid -show_legend

# Colour the device by doping so the layers are distinguishable
# (guide Rule 1: svisual loads DopingConcentration by default on TDR
#  load; -show_bands is what actually paints the device, Rule 2).
set_field_prop DopingConcentration -plot $p -label "" -show_bands

# ---------------- View 1: full stack, structure only ----------------
export_view ${RD}/S2_v1_struct.png -plots {STRUCT} -format png -resolution 1000x750 -overwrite
puts "wrote v1"

# ---------------- View 2: same, with mesh overlaid ----------------
foreach m {AlGaN AlN GaN Silicon} {
    set_material_prop $m -plot $p -show_mesh -mesh_color black -mesh_width 1
}
export_view ${RD}/S2_v2_mesh_full.png -plots {STRUCT} -format png -resolution 1000x750 -overwrite
puts "wrote v2"

# ---------------- View 3: zoom on top HEMT stack under the gate ------
# Gate spans x = 5..10 um. Barrier 0-18.4nm, spacer to 19.5nm,
# channel to 319.5nm. Must show many mesh lines across barrier/spacer
# or the 2DEG is not resolved.
zoom_plot -plot $p -window {4.6 -0.03 10.4 0.34}
export_view ${RD}/S2_v3_zoom_2deg.png -plots {STRUCT} -format png -resolution 1000x750 -overwrite
puts "wrote v3"

# ---------------- View 4: zoom on drain-side gate corner -------------
# x = 10 um is the exact vertex where the S1 build kept diverging.
zoom_plot -plot $p -reset
zoom_plot -plot $p -window {9.88 -0.03 10.12 0.055}
export_view ${RD}/S2_v4_zoom_gateedge.png -plots {STRUCT} -format png -resolution 1000x750 -overwrite
puts "wrote v4"

puts "DONE_ALL_VIEWS"
