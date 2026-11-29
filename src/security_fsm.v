module security_fsm (
    input clk,
    input rst,
    input clear,
    input btn_enter,
    input match,
    input mismatch,
    input timer_done,
    input admin_mode,
    output reg [3:0] state = 4'b0001,
    output reg [1:0] fail_count = 2'd0,
    output reg start_timer = 1'b0
);

    localparam IDLE = 4'b0001;
    localparam ENTERING = 4'b0010;
    localparam UNLOCKED = 4'b0100;
    localparam LOCKED_OUT = 4'b1000;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            fail_count <= 0;
            start_timer <= 0;
        end else if (clear && state != LOCKED_OUT) begin
            state <= IDLE;
            start_timer <= 0;
        end else begin
            start_timer <= 0;
            case (state)
                IDLE: begin
                    if (!admin_mode && btn_enter)
                        state <= ENTERING;
                end
                ENTERING: begin
                    if (mismatch) begin
                        if (fail_count == 2'd2) begin
                            state <= LOCKED_OUT;
                            start_timer <= 1;
                            fail_count <= 0;
                        end else begin
                            fail_count <= fail_count + 1;
                            state <= IDLE;
                        end
                    end else if (match) begin
                        state <= UNLOCKED;
                        fail_count <= 0;
                    end
                end
                UNLOCKED: begin
                end
                LOCKED_OUT: begin
                    start_timer <= 1;
                    if (timer_done) begin
                        state <= IDLE;
                        start_timer <= 0;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end

endmodule
