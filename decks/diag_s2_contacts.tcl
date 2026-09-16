# Do the source/drain ohmic contacts actually reach the 2DEG?
#
# Hypothesis under test: Id is ~1e3 too low while gate control is
# correct, i.e. charge is fine but transport is throttled. If the
# contact only lands on the TOP surface (y=0) instead of extending down
# the via wall past the 2DEG plane (y=0.0195), then every electron has
# to cross ~18 nm of wide-bandgap AlGaN barrier vertically to enter the
# channel -- which would look exactly like a huge series resistance.
#
# Uses the MESH (S2_msh.tdr), so this is independent of any solve.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"
set d [load_file ${RD}/S2_msh.tdr]
set p [create_plot -dataset $d -name C]

puts "=== REGIONS ==="
puts [list_regions -plot $p]

set_plot_prop -plot $p -hide_title -color_bg "#ffffff" -bg_solid -show_legend
set_field_prop DopingConcentration -plot $p -label "" -show_bands
foreach m {AlGaN AlN GaN Silicon Nitride} {
    set_material_prop $m -plot $p -show_mesh -mesh_color black -mesh_width 1
}
# paint the contacts loudly
foreach r {source drain gate substrate} {
    if {[catch {set_region_prop $r -plot $p -color red -show_border -border_width 4}]} {
        puts "note: region $r not paintable"
    }
}

# Zoom on the SOURCE contact / via wall. Source via spans x=0..2,
# y=-0.02..0.0495. The 2DEG plane is y=0.0195.
zoom_plot -plot $p -window {1.90 -0.010 2.10 0.055}
export_view ${RD}/S2_c1_source_contact.png -plots {C} -format png -resolution 1000x750 -overwrite
puts "wrote c1"

# Wider view of the whole source end incl. passivation edge at x=2
zoom_plot -plot $p -reset
zoom_plot -plot $p -window {0.0 -0.02 4.0 0.30}
export_view ${RD}/S2_c2_source_wide.png -plots {C} -format png -resolution 1000x750 -overwrite
puts "wrote c2"

# Passivation / access region surface at the gate-drain side
zoom_plot -plot $p -reset
zoom_plot -plot $p -window {9.90 -0.012 10.20 0.050}
export_view ${RD}/S2_c3_gate_edge_pass.png -plots {C} -format png -resolution 1000x750 -overwrite
puts "wrote c3"
puts DONE_C
