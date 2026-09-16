# 2DEG visualisation from the CONVERGED transfer solution
# (S2dc_final_des.tdr = end of the Id-Vg sweep, Vgs=+7 V, Vds=10 V).
#
# Two products:
#   1. a 2D eDensity map of the top of the device -> the 2DEG appears as
#      a bright sheet running source->drain just under the AlN spacer
#   2. vertical cutline CSVs (eDensity + band edges vs depth) for
#      quantitative profile plots
#
# Depths:  AlGaN barrier 0-0.0184 | AlN spacer 0.0184-0.0195 |
#          GaN channel from 0.0195  <- 2DEG sits at its top
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"
set d [load_file ${RD}/S2dc_final_des.tdr]
set p [create_plot -dataset $d -name E2DEG]

set_plot_prop -plot $p -hide_title -color_bg "#ffffff" -bg_solid -show_legend

# guide Rule 1: svisual defaults to DopingConcentration -- must hide it
# explicitly AND show the wanted field with -show_bands.
set_field_prop DopingConcentration -plot $p -hide -hide_bands
set_field_prop eDensity -plot $p -show -show_bands

# Top 120 nm across the full device length: shows the 2DEG sheet and how
# it is modulated under the gate (x=5..10) vs the access regions.
zoom_plot -plot $p -window {0.0 -0.010 19.0 0.110}
export_view ${RD}/S2_2deg_map.png -plots {E2DEG} -format png -resolution 1000x750 -overwrite
puts "wrote 2deg map"

# ---- quantitative cutlines ----
# source-gate access region (undisturbed 2DEG)
set c1 [create_cutline -plot $p -type free -points {3.5 -0.006 0 3.5 0.080 0}]
export_variables {Y eDensity ConductionBandEnergy ValenceBandEnergy eQuasiFermiEnergy} \
  -dataset $c1 -filename "${RD}/2deg_access.csv" -overwrite

# under the gate centre
set c2 [create_cutline -plot $p -type free -points {7.5 -0.006 0 7.5 0.080 0}]
export_variables {Y eDensity ConductionBandEnergy ValenceBandEnergy eQuasiFermiEnergy} \
  -dataset $c2 -filename "${RD}/2deg_gate.csv" -overwrite

# lateral profile along the 2DEG plane
set c3 [create_cutline -plot $p -type free -points {0.05 0.0205 0 18.95 0.0205 0}]
export_variables {X eDensity ConductionBandEnergy} \
  -dataset $c3 -filename "${RD}/2deg_lateral.csv" -overwrite
puts DONE_2DEG
