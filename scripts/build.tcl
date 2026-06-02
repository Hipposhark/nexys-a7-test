# Builds the Nexys A7 Vivado project in batch mode.
# Synthesizes, implements, generates a bitstream, and copies it to build/top.bit.

set script_dir [file dirname [file normalize [info script]]]
set repo_dir   [file normalize "$script_dir/.."]

set project_name "nexys_a7_test"
set top_name     "top"

# Default: Nexys A7-100T.
# Override from command line with:
# vivado -mode batch -source scripts/build.tcl -tclargs xc7a50tcsg324-1
set part_name "xc7a100tcsg324-1"

if {$argc >= 1} {
    set part_name [lindex $argv 0]
}

set build_dir "$repo_dir/build"
set vivado_dir "$build_dir/vivado"

file mkdir $build_dir

create_project -force $project_name "$vivado_dir/$project_name" -part $part_name

set_property target_language Verilog [current_project]
set_property source_mgmt_mode None [current_project]

add_files -fileset sources_1 [glob "$repo_dir/src/rtl/*.sv"]
add_files -fileset constrs_1 "$repo_dir/constraints/nexys-a7.xdc"

set_property top $top_name [get_filesets sources_1]
update_compile_order -fileset sources_1

launch_runs synth_1 -jobs 4
wait_on_run synth_1

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1

set bitstream_src "$vivado_dir/$project_name/$project_name.runs/impl_1/$top_name.bit"
set bitstream_dst "$build_dir/$top_name.bit"

file copy -force $bitstream_src $bitstream_dst

puts ""
puts "============================================================"
puts "Bitstream generated:"
puts "$bitstream_dst"
puts "============================================================"
puts ""