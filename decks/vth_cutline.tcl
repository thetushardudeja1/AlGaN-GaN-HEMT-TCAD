# Vertical cutlines through the final Vgs=-12V, Vds=1V state, under
# the gate (x=7.5) and in the drain access region (x=12.5), to see
# why the channel isn't depleting despite -12V of reverse gate bias.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S1"
set d [load_file "${RD}/S1vth_des.tdr"]
set p [create_plot -dataset $d -name "S1vth"]

set cl_gate [create_cutline -plot $p -type free -points {7.5 -0.005 0 7.5 0.15 0}]
export_variables {Y eDensity ConductionBandEnergy ValenceBandEnergy Potential PE_Charge ElectricField_Y} -dataset $cl_gate -filename "${RD}/vth_cut_gate.csv" -overwrite

set cl_access [create_cutline -plot $p -type free -points {12.5 -0.005 0 12.5 0.15 0}]
export_variables {Y eDensity ConductionBandEnergy ValenceBandEnergy Potential PE_Charge ElectricField_Y} -dataset $cl_access -filename "${RD}/vth_cut_access.csv" -overwrite

puts "Done vth cutlines"
