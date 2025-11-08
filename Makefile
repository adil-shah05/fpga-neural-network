PROJECT = nn_single_layer
TOP_MODULE = nn_single_layer
SOURCES = nn_single_layer.v
PCF = alchitry_cu.pcf

all: $(PROJECT).bin

$(PROJECT).json: $(SOURCES)
	yosys -p "synth_ice40 -top $(TOP_MODULE) -json $(PROJECT).json" $(SOURCES)

$(PROJECT).asc: $(PROJECT).json $(PCF)
	nextpnr-ice40 --hx8k --package cb132 --json $(PROJECT).json --pcf $(PCF) --asc $(PROJECT).asc

$(PROJECT).bin: $(PROJECT).asc
	icepack $(PROJECT).asc $(PROJECT).bin

clean:
	rm -f $(PROJECT).json $(PROJECT).asc $(PROJECT).bin

.PHONY: all clean