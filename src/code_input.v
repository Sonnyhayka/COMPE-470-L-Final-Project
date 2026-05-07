module code_input (
    input clk,
    input rst,
    input clear,
    input btn_enter,
    input [3:0] sw_digit,
    output reg [15:0] entered_code,
    output reg digits_full,
    output reg [1:0] digit_index
);

    wire [3:0] clamped = (sw_digit > 4'd9) ? 4'd9 : sw_digit;
    // Code input module: Handles digit entry and code assembly. Clears on reset, submit, timer start, or admin mode entry.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            entered_code <= 16'h0000;
            digits_full  <= 0;
            digit_index  <= 0;
        end else if (clear) begin
            entered_code <= 16'h0000;
            digits_full  <= 0;
            digit_index  <= 0;
        end else if (btn_enter && !digits_full) begin
            case (digit_index)
                2'd0: entered_code[15:12] <= clamped;
                2'd1: entered_code[11:8] <= clamped;
                2'd2: entered_code[7:4] <= clamped;
                2'd3: entered_code[3:0] <= clamped;
            endcase
            if (digit_index == 2'd3) begin
                digits_full <= 1;
                digit_index <= 0;
            end else begin
                digit_index <= digit_index + 1;
            end
        end
    end

endmodule
