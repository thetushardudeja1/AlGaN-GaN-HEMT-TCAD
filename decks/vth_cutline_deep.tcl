# Full-depth vertical cutline under the gate center (x=7.5), from
# the 2DEG interface down to the bottom of the 500nm "Channel"
# region, to check for a parasitic conduction path deep in the bulk
# that the gate's field never reaches.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S1"
set d [load_file "${RD}/S1vth_des.tdr"]
set p [create_plot -dataset $d -name "S1vth_deep"]

set cl [create_cutline -plot $p -type free -points {7.5 0.02 0 7.5 0.53 0}]
export_variables {Y eDensity DonorConcentration} -dataset $cl -filename "${RD}/vth_cut_deep.csv" -overwrite

puts "Done deep cutline"
