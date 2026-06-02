# Makefile providing the commands for the Nexys A7 workflow:
# 
# given the bitstream build/top.bit, commands are provided
#
# - building the bitstream on a Linux server supporting Vivado
# - copying the bitstream back to local (Mac)
# - programing the FPGA locally with bistream input to openFPGALoader.

PART  ?= xc7a100tcsg324-1
BOARD ?= nexys_a7_100

-include config/local.mk

REMOTE     ?= your_username@your_linux_or_windows_server_with_vivado.edu
REMOTE_DIR ?= ~/directory/to/test/project

.PHONY: build program flash clean sync fetch-bit

# server command to execute vivado script and build the bitstream remotely
build:
	vivado -mode batch -source scripts/build.tcl -tclargs $(PART)

# local command to pull the bitstream from the server
fetch-bit:
	mkdir -p build
	scp $(REMOTE):$(REMOTE_DIR)/build/top.bit build/top.bit

# loads bitstream into the FPGA's SRAM (for testing)
program:
	./scripts/program_mac.sh $(BOARD) build/top.bit

# loads bitstream into the FPGA's nonvolatile flash memory (for production)
flash:
	openFPGALoader -b $(BOARD) -f build/top.bit

# copies local files to the remote server
sync:
	ssh $(REMOTE) 'mkdir -p $(REMOTE_DIR)'
	rsync -av --delete --exclude '.git' --exclude 'build' ./ $(REMOTE):$(REMOTE_DIR)/

# deletes the existing build files to start from a fresh build
clean:
	rm -rf build .Xil *.jou *.log *.str
