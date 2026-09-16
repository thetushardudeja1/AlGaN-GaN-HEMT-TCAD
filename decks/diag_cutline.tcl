# Vertical eDensity/ConductionBandEnergy cutlines through S1 diagnostic
# snapshot: one in the source-access region (ungated, x=3.5) and one
# under the gate (x=7.5), from surface (y=0) down through the channel.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S1"
set d [load_file "${RD}/S1diag_des.tdr"]
set p [create_plot -dataset $d -name "S1diag"]

# NOTE: this is a 2D structure built in the X-Y plane (Z=0 always) —
# X=lateral (source->drain), Y=depth (0=top surface, increasing downward).
set cl_access [create_cutline -plot $p -type free -points {3.5 -0.005 0 3.5 0.15 0}]
export_variables {Y eDensity ConductionBandEnergy PE_Charge} -dataset $cl_access -filename "${RD}/cut_access.csv" -overwrite

set cl_gate [create_cutline -plot $p -type free -points {7.5 -0.005 0 7.5 0.15 0}]
export_variables {Y eDensity ConductionBandEnergy PE_Charge} -dataset $cl_gate -filename "${RD}/cut_gate.csv" -overwrite

puts "Done diag cutlines"
