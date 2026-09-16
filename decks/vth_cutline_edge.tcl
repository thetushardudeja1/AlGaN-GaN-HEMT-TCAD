# Cutlines right at the gate edges (x2=5.0 source-side, x3=10.0
# drain-side) to check for a lateral leakage path around the
# depleted gate region at Vgs=-12V.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S1"
set d [load_file "${RD}/S1vth_des.tdr"]
set p [create_plot -dataset $d -name "S1vth_edge"]

set cl_s [create_cutline -plot $p -type free -points {4.99 -0.005 0 4.99 0.15 0}]
export_variables {Y eDensity ConductionBandEnergy} -dataset $cl_s -filename "${RD}/vth_cut_edgeS.csv" -overwrite

set cl_d [create_cutline -plot $p -type free -points {10.01 -0.005 0 10.01 0.15 0}]
export_variables {Y eDensity ConductionBandEnergy} -dataset $cl_d -filename "${RD}/vth_cut_edgeD.csv" -overwrite

# Horizontal cutline right at the 2DEG depth (y=0.0212) across the
# whole gate length, to see the depletion profile along x
set cl_h [create_cutline -plot $p -type free -points {4.5 0.0212 0 10.5 0.0212 0}]
export_variables {X eDensity} -dataset $cl_h -filename "${RD}/vth_cut_horiz.csv" -overwrite

puts "Done edge cutlines"
