read_liberty $::env(SKY130_LIB)
read_verilog build/fifo_async/fifo_async_sky130.v
link_design fifo_async
read_sdc constraints/fifo_async/fifo_async_pre_sta.sdc

check_setup -verbose
