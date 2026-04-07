`default_nettype none
`timescale 1ns / 1ps

module testbench;

  wire sda, scl;
  wire [7:0] datut;
  reg [7:0] datin;
  reg ck, rs, cs, rw;

  initial begin
    ck = 0; rs = 0; cs = 0; rw = 0;
    datin = 8'h53;
    #5 rs = 1;
    #30 rs = 0;
    #80 cs = 1; #20 cs = 0;
    #900 $finish;
  end 

`ifdef DUMP_VCD
  initial begin
    $dumpfile("i2c.vcd");
    $dumpvars(0, testbench);
  end 
`endif

  always
    #10 ck = ~ck;

  i2c i2c0 (
`ifdef USE_POWER_PINS
    .vccd1(1'b1),
    .vssd1(1'b0),
`endif
    .datain(datin),
    .dataout(datut),
    .SDA(sda),
    .SCL(scl),
    .load(rw),
    .chipEn(cs),
    .clock_in(ck),
    .reset(rs)
  );
endmodule
