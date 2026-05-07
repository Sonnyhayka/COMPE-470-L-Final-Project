module admin_module (
    input clk,
    input rst,
    input admin_sw,
    input btn_enter,
    input btn_submit,
    input [3:0] sw_digit,
    input [3:0] state,
    output reg [15:0] master_key = 16'h1234
);

    localparam IDLE = 4'b0001;

    reg [15:0] new_code;
    reg [2:0] idx;
    reg collecting;

    wire [3:0] clamped = (sw_digit > 4'd9) ? 4'd9 : sw_digit;
    wire active  = admin_sw && (state == IDLE);
    // Admin mode: When admin_sw is high and system is idle, allow setting a new master key.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            new_code <= 16'h0000;
            idx <= 0;
            collecting <= 0;
        end else begin
            if (!active) begin
                idx <= 0;
                collecting <= 0;
                new_code <= 16'h0000;
            end else begin
                collecting <= 1;
                if (btn_enter && collecting && idx < 3'd4) begin
                    case (idx[1:0])
                        2'd0: new_code[15:12] <= clamped;
                        2'd1: new_code[11:8] <= clamped;
                        2'd2: new_code[7:4] <= clamped;
                        2'd3: new_code[3:0] <= clamped;
                    endcase
                    idx <= idx + 3'd1;
                end
                if (btn_submit && idx == 3'd4) begin
                    master_key <= new_code;
                    new_code <= 16'h0000;
                    idx <= 0;
                end
            end
        end
    end

endmodule
