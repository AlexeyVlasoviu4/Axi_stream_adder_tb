puts {
	*** COMPILATION SCRIPT ***
}

if {![info exists lib_name]} {
	set lib_name work
}

quietly set path_dut           [file join [pwd]]


if [catch [vlib ${lib_name}]] {
    puts "library exists"
}

set incl_dir_list "
	[file join $::env(MODEL_TECH) .. uvm-1.1d .. verilog_src uvm-1.1d src]
	[file dirname ${path_dut}]
"

quietly set glbl_loc [file join .. data verilog src glbl.v]
quietly set dirlst [split $::env(PATH) ";"]
quietly set glbl_found 0
foreach dir $dirlst {
	quietly set tstfile [file join $dir $glbl_loc]
	if {[file exists $tstfile]} {
		set glbl_file ${tstfile}
		quietly set glbl_found 1
	} 
}



if {![info exists TOP_DEFINE]} {
	set TOP_DEFINE ""
}
set tb_compile_string "vlog -sv -incr -mfcu -work ${lib_name} ${TOP_DEFINE} ${glbl_file} [file join ${path_dut} inf_adder.sv] [file join ${path_dut} axis_reg.sv] [file join ${path_dut} axis_adder.sv] [file join ${path_dut} axis_adder_top.sv] [file join ${path_dut} axis_agent_pkg.sv] [file join ${path_dut} axis_adder_pkg.sv] [file join ${path_dut} uvm_axis_adder_tb1.sv]"
eval exec $tb_compile_string
