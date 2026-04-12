module i2c_slave (
`ifdef USE_POWER_PINS
  inout vccd1,
  inout vssd1,
`endif
  input reset,
  input SCL,
  input load, // interface with other ip
  inout SDA, // bi-directional data line
  input [7:0] datain, // interface with other ip
  output reg [7:0] dataout // interface with other ip
);

  reg wrBit, sdaReg;
  reg [1:0] state;
  reg [7:0] datareg;
  reg [2:0] cntreg;
  reg [7:0] slaveID = 8;

  assign SDA = sdaReg;
  always @(posedge SCL or posedge reset) begin
    if (reset) begin
      wrBit <= 0;
      state <= 0;
      cntreg <= 0;
      datareg <= 0;
    end else begin
      case (state)
        0: begin
	  if (!SDA) begin
            datareg[0] <= SDA;
            state <= state + 1;
	  end
	end
        1: begin
	  datareg <= datareg << 1;
	  cntreg <= cntreg + 1;
	  if (cntreg == 0) begin
	    wrBit <= datareg[7];
	    if (datareg == slaveID) begin
	      sdaReg <= 0;
	    end
            state <= state + 1;
	  end
	end
        2: begin
	  if (wrBit) begin
	    datareg <= datain;
	    sdaReg <= datareg[7];
          end else begin
            dataout <= datareg;
	  end
	  if (SDA) begin
            state <= state + 3;
          end else begin
            state <= state + 1;
	  end
	end
        default: begin
	  datareg <= datareg << 1;
	  cntreg <= cntreg + 1;
	  if (cntreg == 0) begin
            state <= state + 3;
	  end
	end
      endcase
    end
  end

endmodule
