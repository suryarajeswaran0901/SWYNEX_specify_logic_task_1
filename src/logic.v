module controller(input wire clk, reset, enable, input_a, input_b,
                  output reg y);
  always @(posedge clk)
    if (reset) y <= 1'b0;                        // reset wins
    else       y <= enable & input_a & input_b;  // store the result
endmodule
