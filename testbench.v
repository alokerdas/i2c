`default_nettype none
`timescale 1ns / 1ps

module testbench;

  wire sda, scl;
  wire [7:0] datutM, datutS;
  reg [7:0] datinM, datinS;
  reg ck, rs, cs, rw;

  initial begin
    ck = 0; rs = 0; cs = 0; rw = 0;
    datinM = 8'h88;
    #5 rs = 1;
    #30 rs = 0;
    #80 cs = 1; #20 cs = 0; #10 datinM = 8'h53;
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

  i2c i2c_M (
`ifdef USE_POWER_PINS
    .vccd1(1'b1),
    .vssd1(1'b0),
`endif
    .datain(datinM),
    .dataout(datutM),
    .SDA(sda),
    .SCL(scl),
    .load(rw),
    .chipEn(cs),
    .clock_in(ck),
    .reset(rs)
  );
  i2c_slave i2c_S (
`ifdef USE_POWER_PINS
    .vccd1(1'b1),
    .vssd1(1'b0),
`endif
    .datain(datinS),
    .dataout(datutS),
    .SDA(sda),
    .SCL(scl),
    .reset(rs)
  );
endmodule
