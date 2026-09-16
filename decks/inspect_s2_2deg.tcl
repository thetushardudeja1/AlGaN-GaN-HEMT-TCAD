# ============================================================
#  S2 -- tight zooms onto the 2DEG-forming interface, to confirm the
#  barrier / AlN spacer / channel are actually resolved by the mesh.
#
#  svisual PRESERVES ASPECT RATIO: asking for a thin sliver window just
#  expands the other axis. Measured on the v4 render: the displayed
#  Y span comes out ~1.27x the requested X span. So to see a 0.05 um
#  depth range, the X (lateral) window must also be ~0.05 um wide.
#  Note svisual draws X (lateral) VERTICALLY and Y (depth) horizontally
#  for this dataset.
#
#  Layer boundaries to look for (depth from surface):
#     0        -> 0.0184 um   Al(0.24)Ga(0.76)N barrier  (18.4 nm)
#     0.0184   -> 0.0195 um   AlN spacer                 ( 1.1 nm)
#     0.0195   -> 0.3195 um   GaN channel   <- 2DEG sits at its top
# ============================================================

set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"

set d [load_file ${RD}/S2_msh.tdr]
set p [create_plot -dataset $d -name ZOOM]

set_plot_prop -plot $p -hide_title -color_bg "#ffffff" -bg_solid -show_legend
set_field_prop DopingConcentration -plot $p -label "" -show_bands
foreach m {AlGaN AlN GaN Silicon} {
    set_material_prop $m -plot $p -show_mesh -mesh_color black -mesh_width 1
}

# --- Zoom A: mid-gate, top 50 nm (whole barrier + spacer + channel top) ---
zoom_plot -plot $p -window {7.475 0.000 7.525 0.050}
export_view ${RD}/S2_z1_barrier.png -plots {ZOOM} -format png -resolution 1000x750 -overwrite
puts "wrote zoomA"

# --- Zoom B: tighter still, centred on the AlN spacer at 18.4-19.5 nm ---
zoom_plot -plot $p -reset
zoom_plot -plot $p -window {7.490 0.012 7.510 0.028}
export_view ${RD}/S2_z2_spacer.png -plots {ZOOM} -format png -resolution 1000x750 -overwrite
puts "wrote zoomB"

# --- Zoom C: access region (ungated, between gate and drain) for
#     comparison -- confirms the fine 2DEG mesh is not gate-only ---
zoom_plot -plot $p -reset
zoom_plot -plot $p -window {12.475 0.000 12.525 0.050}
export_view ${RD}/S2_z3_access.png -plots {ZOOM} -format png -resolution 1000x750 -overwrite
puts "wrote zoomC"

puts "DONE_ZOOMS"
