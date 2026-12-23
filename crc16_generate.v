`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.09.2026 16:36:17
// Design Name: 
// Module Name: crc16_generate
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


module crc16_generate #(
parameter [15:0] crc_poly = 16'h1201,// this is a crc-16 bit taken uisng generating polynomial x^16 + x^
parameter [15:0] crc_init = 16'h0000
)//parameter is used so that the value of crc polynomial doesn't get altered in middle of simulation(
    (input  [15:0] data_in,// here data_in refers to actual data that we are going to  transmit
    output [15:0] crc_generated// this is the genarated crc
);

    integer i;
    reg [15:0] crc;

    always @(*) begin
        crc = crc_init;

        for (i = 15; i >= 0; i = i - 1) begin
            if (crc[15] ^ data_in[i]) 
                crc = {crc[14:0], 1'b0} ^ crc_poly;//shiftand xor
            else
                crc = {crc[14:0], 1'b0};//shift
        end
    end

    assign crc_generated = crc;

    
endmodule
