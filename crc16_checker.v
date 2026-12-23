`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.09.2026 16:31:37
// Design Name: 
// Module Name: crc16_checker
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


module crc16_checker #(
    parameter [15:0] crc_poly = 16'h1201,
    parameter [15:0] crc_init = 16'h0000
)(
    input  [15:0] data_out, //data recievd from error injection
    input  [15:0] crc_generated,// crc which we genenrated initially

    output [15:0] calculated_crc,
    output        crc_error
);

    integer i;
    reg [15:0] crc;

    always @(*) begin
        crc = crc_init;

        for (i = 15; i >= 0; i = i - 1) begin
            if (crc[15] ^ data_out[i])
                crc = {crc[14:0], 1'b0} ^ crc_poly;
            else
                crc = {crc[14:0], 1'b0};
        end
    end

    assign calculated_crc = crc;

    // error = 0 if data is considered correct
    // error = 1 if CRC mismatch, error detected
    assign crc_error = (calculated_crc != crc_generated);


endmodule
