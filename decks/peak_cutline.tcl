# Vertical cutline under the gate center (x=7.5) at the Vgs=-2.64V,
# Vds=1V peak condition, full depth, to see whether current is
# flowing through the near-2DEG channel or leaking through the
# trap-compensated deep buffer.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S1"
set d [load_file "${RD}/S1peak_snap_des.tdr"]
set p [create_plot -dataset $d -name "S1peak"]

set cl [create_cutline -plot $p -type free -points {7.5 0.02 0 7.5 4.53 0}]
export_variables {Y eDensity ConductionBandEnergy eTrappedCharge TotalTrapConcentration} -dataset $cl -filename "${RD}/peak_cut_gate.csv" -overwrite

puts "Done peak cutline"
