module top (
    input  logic        CLK100MHZ,
    input  logic [15:0] SW,
    output logic [15:0] LED
);

    logic [26:0] counter = 27'd0;

    always_ff @(posedge CLK100MHZ) begin
        counter <= counter + 1'b1;
    end

    assign LED[14:0] = SW[14:0];
    assign LED[15]   = counter[26] ^ SW[15];

endmodule