module display_controller (
    input clk_500hz,
    input rst,
    input [3:0] state,
    input admin_mode,
    input [15:0] entered_code,
    input [1:0] brief_pos,
    input brief_active,
    output reg [3:0] an,
    output [6:0] seg
);

    localparam IDLE = 4'b0001;
    localparam ENTERING = 4'b0010;
    localparam UNLOCKED = 4'b0100;
    localparam LOCKED_OUT = 4'b1000;

    localparam DASH = 4'hA;
    localparam O_CHR = 4'hB;
    localparam P_CHR = 4'hC;
    localparam E_CHR = 4'hD;
    localparam N_CHR = 4'hE;
    localparam R_CHR = 4'hF;

    reg [1:0] mux_sel;
    reg [3:0] digit_val;
    wire [1:0] logical_pos = 2'd3 - mux_sel;

    always @(posedge clk_500hz or posedge rst) begin
        if (rst) mux_sel <= 0;
        else mux_sel <= mux_sel + 1;
    end

    always @(*) begin
        case (mux_sel)
            2'd0: an = 4'b1110;
            2'd1: an = 4'b1101;
            2'd2: an = 4'b1011;
            2'd3: an = 4'b0111;
        endcase
    end
    // Display controller update logic: Determines what to show on the 7-segment display based on current state, admin mode, and brief timer.
    always @(*) begin
        digit_val = DASH;
        case (state)
            IDLE: begin
                if (admin_mode) begin
                    // Basys 3 an[0] is the rightmost digit; logical_pos 0 is leftmost.
                    case (logical_pos)
                        2'd0: digit_val = P_CHR;
                        2'd1: digit_val = R_CHR;
                        2'd2: digit_val = O_CHR;
                        2'd3: digit_val = 4'h6; // 'g' approximated by digit 6
                    endcase
                end else begin
                    digit_val = DASH;
                end
            end

            ENTERING: begin
                if (admin_mode) begin
                    // Dead path (FSM blocks ENTERING while admin_mode=1),
                    // kept for safety.
                    digit_val = DASH;
                end else if (brief_active && brief_pos == logical_pos) begin
                    case (logical_pos)
                        2'd0: digit_val = entered_code[15:12];
                        2'd1: digit_val = entered_code[11:8];
                        2'd2: digit_val = entered_code[7:4];
                        2'd3: digit_val = entered_code[3:0];
                    endcase
                end else begin
                    digit_val = DASH;
                end
            end

            UNLOCKED: begin
                case (logical_pos)
                    2'd0: digit_val = O_CHR;
                    2'd1: digit_val = P_CHR;
                    2'd2: digit_val = E_CHR;
                    2'd3: digit_val = N_CHR;
                endcase
            end

            LOCKED_OUT: begin
                case (logical_pos)
                    2'd0: digit_val = E_CHR;
                    2'd1: digit_val = R_CHR;
                    2'd2: digit_val = R_CHR;
                    2'd3: digit_val = DASH;
                endcase
            end

            default: digit_val = DASH;
        endcase
    end

    seven_seg_decoder u_dec (
        .bcd(digit_val),
        .seg(seg)
    );

endmodule
