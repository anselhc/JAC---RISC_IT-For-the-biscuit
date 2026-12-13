module speaker_peripheral #(
    parameter CLK_FREQ = 12000000    // Theoretically 12,000,000 MHZ clk
)    
(
    input logic         clk,
    input logic         reset,
    input logic [31:0]  freq,
    output logic        speaker_out,
    output logic        _48b
);
    logic [31:0] HALF_CLK = CLK_FREQ/2;
    logic [31:0] accum;

    always_ff @(posedge clk) begin  
        if (reset || freq == 32'd0) begin
            accum       <= 32'd0;
            speaker_out <= 1'b0;
        end else if (accum + freq >= HALF_CLK) begin
            accum       <= (accum + freq) - HALF_CLK;
            speaker_out <= ~speaker_out;
        end else begin
            accum <= accum + freq;
        end
    end

    assign _48b = speaker_out;

endmodule