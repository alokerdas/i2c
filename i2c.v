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
  output reg SCL, // clock line, master controls
  output reg [7:0] dataout // interface with other ip
);

  reg sdaReg, wrBit;
  reg [1:0] state;
  reg [7:0] datareg;
  reg [2:0] cntreg;

  assign SDA = sdaReg;
  always @(posedge clock_in or posedge reset) begin
    if (reset) begin
      state <= 0;
      cntreg <= 0;
      sdaReg <= 1;
      datareg <= 0;
      SCL <= 1;
    end else begin
      case (state)
        0: begin
          if (chipEn) begin
	    sdaReg <= 0;
	    datareg <= datain;
	    cntreg <= cntreg + 1;
            state <= state + 1;
	  end
	end
        1: begin
	  SCL <= ~SCL;
	  if (SCL == 0) begin
	    if (cntreg) begin
	      sdaReg <= datareg[7];
	      datareg <= datareg << 1;
            end else begin
	      wrBit = datareg[7];
	      if (chipEn) begin
		datareg <= datain;
              end else begin
                state <= state + 1;
	      end
	    end
	    cntreg <= cntreg + 1;
	  end
	end
        2: begin
	  if (!SDA) begin
            state <= state + 1;
	    if (wrBit) begin
	      datareg[0] <= SDA;
            end else begin
	      if (chipEn) begin
	        datareg <= datain;
	      end
	    end
          end else begin
            state <= state + 3;
	  end
	end
        default: begin
	  cntreg <= cntreg + 1;
	  datareg <= datareg << 1;
	  if (cntreg == 0) begin
            state <= state + 3;
	  end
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
