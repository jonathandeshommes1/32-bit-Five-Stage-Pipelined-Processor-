# Create work library
vlib work


# Compile additional helper modules if needed
vlog mux2x1.v
vlog mux4x1.v
vlog  full_adder.v
vlog  shift_left1.v
vlog  shift_left2.v
vlog  shift_left4.v
vlog  shift_left8.v
vlog  shift_left16.v
vlog  shift_left.v
vlog  shift_right1.v
vlog  shift_right2.v
vlog  shift_right4.v
vlog  shift_right8.v
vlog  shift_right16.v
vlog  shift_right.v
vlog adder_n.v  
vlog  subtr_n.v

# Compile all lower-level modules first
vlog PC.v
vlog rom64x32.v
vlog instr_handler.v
vlog control_unit.v
vlog alu_unit.v
vlog ram32x32.v
vlog register_file.v
vlog bprediction_unit.v
vlog IF_ID_BUFFER.v
vlog control_hazard_unit.v
vlog hazardDetection_unit.v
vlog ID_EX_BUFFER.v
vlog forwarding_unit.v
vlog EX_MEM_BUFFER.v
vlog MEM_WB_BUFFER.v

# Compile the top-level design (DUT)
vlog  top_level_design.v

# Compile the testbench last
vlog pipeline_datapath_tb.v

# Load the testbench to simulator
vsim work.pipeline_datapath_tb

# Add all signals to waveform
radix -hex
add wave *

# Run simulation for enough time
run 34000 ms
wave zoomful
configure wave -gridperiod 1000ns
configure wave -timelineunits ms