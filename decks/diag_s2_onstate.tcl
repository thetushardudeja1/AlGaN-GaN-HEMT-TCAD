# Where is the current bottleneck in the ON state?
#
# Uses S2out_des.tdr -- the output-family run, which CONVERGED through a
# full Vgs=0 / Vds 0->20 V sweep. That is a genuine ON-state solution
# (unlike S2dc_des.tdr, which was written mid-divergence and gave
# self-contradictory cutlines).
#
# Test: walk along the 2DEG plane from source to drain. If the channel
# is continuous and populated, the ~1e3 current deficit is NOT a dead
# access region and we look elsewhere. If a stretch is depleted, that
# stretch is the series resistance.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"
set d [load_file ${RD}/S2out_des.tdr]
set p [create_plot -dataset $d -name ON]

# Lateral walk right through the 2DEG (source 0-2 | gate 5-10 | drain 17-19)
set cl [create_cutline -plot $p -type free -points {0.05 0.0200 0 18.95 0.0200 0}]
export_variables {X eDensity ConductionBandEnergy eQuasiFermiEnergy} \
  -dataset $cl -filename "${RD}/on_horiz.csv" -overwrite

# Vertical cuts: source-gate access, mid-gate, gate-drain access
set a [create_cutline -plot $p -type free -points {3.5 -0.006 0 3.5 0.060 0}]
export_variables {Y eDensity hDensity ConductionBandEnergy} -dataset $a -filename "${RD}/on_v_sg.csv" -overwrite
set b [create_cutline -plot $p -type free -points {7.5 -0.006 0 7.5 0.060 0}]
export_variables {Y eDensity hDensity ConductionBandEnergy} -dataset $b -filename "${RD}/on_v_gate.csv" -overwrite
set e [create_cutline -plot $p -type free -points {13.5 -0.006 0 13.5 0.060 0}]
export_variables {Y eDensity hDensity ConductionBandEnergy} -dataset $e -filename "${RD}/on_v_gd.csv" -overwrite
puts DONE_ON
