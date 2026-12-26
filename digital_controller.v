
`timescale 1ns/1ps

module digital_controller (
    input wire clk,
    input wire reset,
    input wire enable,
    input wire input_a,
    input wire input_b,
    output reg y
);

always @(posedge clk or posedge reset)
begin
    if (reset)
        y <= 1'b0;
    else if (enable)
        y <= input_a & input_b;
    else
        y <= 1'b0;
end

endmodule
