`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.08.2026 21:08:11
// Design Name: 
// Module Name: Parity_bit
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


module Parity_bit(

    input [15:0] data_in,
    input [15:0] data_out,
    output parity_error);// here i am checking using even parity , this acn detect only if there are odd number of erroes are present in the tranmsitted data
    
    wire received_parity;
    wire even_parity;
    assign received_parity = ^data_in;
    // this is simple just XOR all bits to find its parity bit then later you compare it with transmitted data's parity
    assign even_parity = ^data_out;
   
    assign parity_error = even_parity ^ received_parity;
endmodule