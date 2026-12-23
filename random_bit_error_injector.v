`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 20.09.2026 15:59:24
// Design Name:
// Module Name: single_bit_error_injector
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////

module random_bit_error_injector(//pseudo random injector
input wire clk,rst_n,enable,     // these are inputs dont expect me to explain them
input wire [15:0] data_in,          // i want to cry😭
output reg [15:0] data_out,
output reg [15:0] error_mask
);

reg [15:0] lfsr; // 16-bit random number it will generate . infact pseudo
//reg [3:0] bit_position ;// this is the bit i am going to corrupt hehe


always @(posedge clk or negedge rst_n) begin
        if (!rst_n)begin
            lfsr <= 16'hBEEF;
        end
        else begin
            lfsr <={lfsr[14:0],lfsr[15]^lfsr[13]^lfsr[12]^lfsr[10]};
    end
end


always @(posedge clk or negedge rst_n)begin
    if (!rst_n)begin
        data_out <= data_in; // stfu and set all to 0 if restart is triggered
        error_mask <= 16'b0;
    end

else if (enable) begin 
    error_mask <= lfsr;
    data_out   <= data_in ^ lfsr[15:0];
// i copy pasted the one bit error and just removed thing to make this first understant that to understand this
    end
end

endmodule