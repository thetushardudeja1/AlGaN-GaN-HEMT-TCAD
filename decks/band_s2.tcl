# Energy band diagram, rendered by Sentaurus Visual (batch, -batchx).
#
# METHOD NOTE. The svisual User Guide p.92 "Plotting Band Diagrams"
# documents a one-click band-diagram feature, and the API reference gives
# band_diagram(plotList). That is the PYTHON-mode API: in Tcl mode the
# interpreter replies 'invalid command name "band_diagram"' (verified),
# and create_plot has neither -dataset-from-cutline nor -xy there.
# The correct Tcl idiom (same as our CFET figure scripts) is:
#     create_plot -1d -name NAME
#     create_curve -name C -plot NAME -dataset DS -axisX .. -axisY ..
#     set_curve_prop C -plot NAME -color .. -line_style .. -line_width ..
# which builds exactly what the band-diagram feature builds: the four
# quantities the manual requires (Ec, Ev, and the quasi-Fermi levels)
# plotted against a spatial cut of the 2D solution.
#
# Solution: S2dc_final_des.tdr -- end of the Id-Vg sweep, Vgs=+7V, Vds=10V.
# Layers: AlGaN barrier 0-18.4 nm | AlN spacer 18.4-19.5 nm | GaN channel.

set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"
set d [load_file ${RD}/S2dc_final_des.tdr]
set p2d [create_plot -dataset $d -name SRC2D]

proc make_band {cutname xpos pname title outfile} {
    global p2d RD
    create_cutline -plot $p2d -type free \
        -points [list $xpos -0.006 0 $xpos 0.090 0] -name $cutname
    set p [create_plot -1d -name $pname]

    create_curve -name "${pname}_Ec"  -plot $p -dataset $cutname -axisX "Y" -axisY "ConductionBandEnergy"
    create_curve -name "${pname}_Ev"  -plot $p -dataset $cutname -axisX "Y" -axisY "ValenceBandEnergy"
    create_curve -name "${pname}_EFn" -plot $p -dataset $cutname -axisX "Y" -axisY "eQuasiFermiEnergy"

    set_curve_prop "${pname}_Ec"  -plot $p -label "E<sub>C</sub>" -color #d62728 -line_style solid -line_width 6
    set_curve_prop "${pname}_Ev"  -plot $p -label "E<sub>V</sub>" -color #2ca02c -line_style solid -line_width 6
    set_curve_prop "${pname}_EFn" -plot $p -label "E<sub>Fn</sub>" -color #000000 -line_style dash -line_width 4

    set_axis_prop -plot $p -axis x -title "Depth from surface (&mu;m)" \
        -title_font_size 26 -label_font_size 22 -ticks_position in
    set_axis_prop -plot $p -axis y -title "Energy (eV)" \
        -title_font_size 26 -label_font_size 22 -ticks_position in
    set_plot_prop -plot $p -show_grid -show_legend -title $title -frame_width 3
    set_legend_prop -plot $p -label_font_size 20
    export_view ${RD}/$outfile -plots [list $pname] -format png -resolution 1200x900 -overwrite
    puts "wrote $outfile"
    return $p
}

set pa [make_band CL_ACC 3.5 BANDACC "S2 band diagram - access region (x=3.5 um)" S2_band_access.png]
set pg [make_band CL_GAT 7.5 BANDGAT "S2 band diagram - under gate (x=7.5 um)"    S2_band_gate.png]

# Zoom on the heterointerface: the triangular quantum well holding the 2DEG
# y range must span BOTH bands: GaN Eg ~3.4 eV puts Ev near -4.5 eV, and
# the AlN spacer spike reaches ~+1.5 eV, so -6..+3 captures everything.
set_axis_prop -plot $pa -axis x -min 0.0 -min_fixed -max 0.05 -max_fixed
set_axis_prop -plot $pa -axis y -min -6.0 -min_fixed -max 3.0 -max_fixed
set_plot_prop -plot $pa -title "S2 - 2DEG triangular well at the AlN/GaN interface"
export_view ${RD}/S2_band_zoom.png -plots {BANDACC} -format png -resolution 1200x900 -overwrite
puts "wrote S2_band_zoom.png"

# same zoom, under the gate, for comparison
set_axis_prop -plot $pg -axis x -min 0.0 -min_fixed -max 0.05 -max_fixed
set_axis_prop -plot $pg -axis y -min -6.0 -min_fixed -max 3.0 -max_fixed
set_plot_prop -plot $pg -title "S2 - band diagram under the gate (Vgs=+7 V)"
export_view ${RD}/S2_band_gate_zoom.png -plots {BANDGAT} -format png -resolution 1200x900 -overwrite
puts "wrote S2_band_gate_zoom.png"

puts DONE_BAND
