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

module single_bit_error_injector(
input wire clk,rst_n,enable,     // these are inputs dont expect me to explain them
input wire [15:0] data_in,          // i want to cry😭
output reg [15:0] data_out,
output reg [15:0] error_mask
);

reg [15:0] lfsr; // 16-bit random number it will generate . infact pseudo
reg [3:0] bit_position ;// this is the bit i am going to corrupt hehe


always @(posedge clk or negedge rst_n) begin
        if (!rst_n)begin
            lfsr <= 16'hBEEF;
        end
        else begin
            lfsr <={lfsr[14:0],lfsr[15]^lfsr[13]^lfsr[12]^lfsr[10]};
    end
end


always @(posedge clk or negedge rst_n )begin
    if (!rst_n)begin
        data_out <= data_in; // stfu and set all to 0 if restart is triggered
        error_mask <=16'b0;// same thing with this also
    end

else if (enable) begin
    error_mask <= 16'h0001 << lfsr[3:0];
    data_out   <= data_in ^ (16'h0001 << lfsr[3:0]);
//assuming that the 4 LSBs of the LFSR create a random number. practicall it does bro chill
//that gives the position where we need to create a mask
//then creates a h0001 and and << n moves it by n times
// you XOR this with  error mask to get the corrupt data finally .huh what a pain to corrupt the data 🥲
    end
end

endmodule