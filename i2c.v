module i2c (
`ifdef USE_POWER_PINS
  inout vccd1,
  inout vssd1,
`endif
  input reset,
  input clock_in,
  input load, // interface with other ip
  input chipEn, // interface with other ip
  input [7:0] datain, // interface with other ip
  inout SDA, // bi-directional data line
  output reg SCL, // bi-directional clock line, master controls
  output reg [7:0] dataout // interface with other ip
);

  reg sdaReg;
  reg [1:0] state;
  reg [7:0] datareg;
  reg [2:0] cntreg;

  assign SDA = sdaReg;
  always @(posedge clock_in or posedge reset) begin
    if (reset) begin
      datareg <= 0;
    end else if (chipEn && (cntreg == 0))begin
      datareg <= datain;
    end
  end

  always @(posedge clock_in or posedge reset) begin
    if (reset) begin
      state <= 0;
      cntreg <= 0;
      sdaReg <= 1;
      SCL <= 1;
    end else begin
      case (state)
        0: begin
          if (chipEn) begin
	    sdaReg <= 0;
            state <= state + 1;
	  end
	end
        1: begin
	  SCL <= ~SCL;
	  if (SCL == 0) begin
	    sdaReg <= datareg[7];
	    datareg <= datareg << 1;
	    if (cntreg == 7) begin
	      if (chipEn == 0) begin
                state <= state + 1;
	      end
	    end
	    cntreg <= cntreg + 1;
	  end
	end
        default: begin
	  sdaReg <= 1;
	  SCL <= 1;
          state <= state + 1;
	end
      endcase
    end
  end

  always_latch begin
    if (!load && chipEn) begin
      dataout = datareg;
    end
  end

endmodule
