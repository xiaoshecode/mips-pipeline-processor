IVERILOG ?= iverilog
VVP ?= vvp
BUILD := build
OUTPUT := $(BUILD)/tb_mips_core.vvp

.PHONY: test clean
test: $(OUTPUT)
	$(VVP) $(OUTPUT)

$(OUTPUT): rtl/mips_core.v sim/tb_mips_core.v
	mkdir -p $(BUILD)
	$(IVERILOG) -g2012 -Wall -s tb_mips_core -o $@ $^

clean:
	rm -rf $(BUILD)
