ICARUS:=iverilog
VCD_DIR:=vcd
IMG_DIR:=img

%:
	@$(MAKE) vcd/$@.vcd


vcd/%.vcd: tb_%.o
	@mkdir -p vcd
	vvp $<

tb_%.o: tb/tb_%.sv ../rtl/*.sv
	
	iverilog -o $@ -g2012 $^