# Diagnose the "backwards" Vgs response: cutline under the gate
# center (x=7.5) at the final Vgs=-8V, Vds=1V state, full channel
# depth into the SubCap insulator, to see where the (unexpectedly
# large) electron current is actually flowing.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S1"
set d [load_file "${RD}/S1vth_des.tdr"]
set p [create_plot -dataset $d -name "backward"]

set cl_gate [create_cutline -plot $p -type free -points {7.5 -0.005 0 7.5 0.55 0}]
export_variables {Y eDensity ConductionBandEnergy ValenceBandEnergy PE_Charge} -dataset $cl_gate -filename "${RD}/backward_cut_gate.csv" -overwrite

set cl_src [create_cutline -plot $p -type free -points {1.0 -0.005 0 1.0 0.55 0}]
export_variables {Y eDensity ConductionBandEnergy} -dataset $cl_src -filename "${RD}/backward_cut_src.csv" -overwrite

puts "Done backward cutlines"
