# Decisive check: does a 2DEG actually exist in the S2 build?
# The output run gives only 0.026 mA/mm at Vgs=0 where the paper says
# ~250-300 mA/mm, so the question is whether the polarization sheet
# charge and the electron gas are there at all.
#
# Cutline in the ACCESS region (x=12.5 um, between gate and drain) so the
# result is independent of gate bias -- the access 2DEG must be present
# regardless of what the gate is doing.
#
# Depths: barrier 0-0.0184 / AlN spacer 0.0184-0.0195 / channel to 0.3195
# 2DEG should appear as an eDensity spike just below 0.0195 um.

set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"
set d [load_file "${RD}/S2dc_des.tdr"]
set p [create_plot -dataset $d -name DIAG]

# access region, top 60 nm
set cl1 [create_cutline -plot $p -type free -points {12.5 -0.001 0 12.5 0.060 0}]
export_variables {Y eDensity hDensity PE_Charge ConductionBandEnergy ValenceBandEnergy DopingConcentration} \
  -dataset $cl1 -filename "${RD}/diag_access.csv" -overwrite

# deep cut through the whole stack, to see if charge ended up somewhere wrong
set cl2 [create_cutline -plot $p -type free -points {12.5 -0.001 0 12.5 5.4 0}]
export_variables {Y eDensity hDensity PE_Charge ConductionBandEnergy} \
  -dataset $cl2 -filename "${RD}/diag_deep.csv" -overwrite

# under the gate for comparison
set cl3 [create_cutline -plot $p -type free -points {7.5 -0.001 0 7.5 0.060 0}]
export_variables {Y eDensity PE_Charge ConductionBandEnergy} \
  -dataset $cl3 -filename "${RD}/diag_gate.csv" -overwrite

puts "DONE_DIAG"
