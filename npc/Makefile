all:
	@echo "Write this Makefile by your self."

sim:
	$(call git_commit, "sim RTL") # DO NOT REMOVE THIS LINE!!!
	
	verilator --cc vsrc/*.v csrc/*.cpp --exe --build -j 0 -o Vtop
	./obj_dir/Vtop
include ../Makefile
