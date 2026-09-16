# Probe: find the correct sequence for band_diagram in batch mode.
set RD "/home/userdata/24bvd0090/STDB/HEMT/HEMT_EXPERIMENTS/S2"
set d [load_file ${RD}/S2dc_final_des.tdr]
set p2d [create_plot -dataset $d -name SRC2D]
puts "PLOTS after 2D load: [list_plots]"

set cl1 [create_cutline -plot $p2d -type free -points {3.5 -0.006 0 3.5 0.090 0} -name CL1]
puts "cutline returned: >>$cl1<<"
puts "PLOTS after cutline: [list_plots]"
puts "DATASETS: [list_datasets]"

# try band_diagram on each existing plot
foreach pl [list_plots] {
    if {[catch {band_diagram -plotList [list $pl]} err]} {
        puts "band_diagram on '$pl' -> FAILED: $err"
    } else {
        puts "band_diagram on '$pl' -> OK"
        puts "  curves now: [list_curves -plot $pl]"
        export_view ${RD}/S2_band_probe_$pl.png -plots [list $pl] -format png -resolution 1000x750 -overwrite
        puts "  exported S2_band_probe_$pl.png"
    }
}
puts DONE_PROBE
