# Lateral continuity check along the 2DEG plane.
# Vertical cutlines show a 2DEG exists at x=7.5 and x=12.5, yet the
# device conducts ~1e4 too little. This asks whether the channel is
# BROKEN somewhere along its length (e.g. not reaching the contacts).
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"
set d [load_file "${RD}/S2dc_des.tdr"]
set p [create_plot -dataset $d -name H]
set cl [create_cutline -plot $p -type free -points {0.05 0.0205 0 18.95 0.0205 0}]
export_variables {X eDensity ConductionBandEnergy} -dataset $cl -filename "${RD}/diag_horiz.csv" -overwrite
puts DONE_H
