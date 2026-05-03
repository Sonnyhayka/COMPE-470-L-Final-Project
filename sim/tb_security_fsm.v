`timescale 1ns / 1ps

module tb_security_fsm;

    reg clk, rst, btn_enter, digits_full;
    reg match, mismatch, timer_done, admin_mode;
    wire [3:0] state;
    wire [1:0] fail_count;
    wire start_timer;

    security_fsm uut (
        .clk (clk),
        .rst (rst),
        .btn_enter (btn_enter),
        .digits_full (digits_full),
        .match (match),
        .mismatch (mismatch),
        .timer_done (timer_done),
        .admin_mode (admin_mode),
        .state (state),
        .fail_count (fail_count),
        .start_timer(start_timer)
    );

    always #5 clk = ~clk;

    task pulse(input reg sig_in);
        @(posedge clk); #1;
        sig_in = 1;
        @(posedge clk); #1;
        sig_in = 0;
    endtask

    initial begin
        clk = 0; rst = 1; btn_enter = 0; digits_full = 0;
        match = 0; mismatch = 0; timer_done = 0; admin_mode = 0;
        #20; rst = 0;

        $display("Test: IDLE -> ENTERING on btn_enter");
        @(posedge clk); #1; btn_enter = 1;
        @(posedge clk); #1; btn_enter = 0;
        @(posedge clk);
        if (state == 4'b0010) $display("PASS: state=ENTERING");
        else $display("FAIL: state=%b", state);

        $display("Test: ENTERING -> UNLOCKED on match");
        digits_full = 1;
        @(posedge clk); #1; match = 1;
        @(posedge clk); #1; match = 0; digits_full = 0;
        @(posedge clk);
        if (state == 4'b0100) $display("PASS: state=UNLOCKED");
        else $display("FAIL: state=%b", state);

        rst = 1; @(posedge clk); #1; rst = 0;

        $display("Test: 3 wrong codes -> LOCKED_OUT");
        repeat(3) begin
            @(posedge clk); #1; btn_enter = 1;
            @(posedge clk); #1; btn_enter = 0;
            @(posedge clk); #1; mismatch = 1;
            @(posedge clk); #1; mismatch = 0;
            @(posedge clk);
        end
        if (state == 4'b1000) $display("PASS: state=LOCKED_OUT");
        else $display("FAIL after 3 wrong: state=%b", state);

        $display("Test: LOCKED_OUT -> IDLE on timer_done");
        @(posedge clk); #1; timer_done = 1;
        @(posedge clk); #1; timer_done = 0;
        @(posedge clk);
        if (state == 4'b0001) $display("PASS: state=IDLE");
        else $display("FAIL: state=%b", state);

        $display("Test: global reset from ENTERING");
        @(posedge clk); #1; btn_enter = 1;
        @(posedge clk); #1; btn_enter = 0;
        rst = 1; @(posedge clk); #1; rst = 0;
        @(posedge clk);
        if (state == 4'b0001) $display("PASS: reset to IDLE");
        else $display("FAIL: state=%b", state);

        $display("All FSM tests done");
        $finish;
    end

endmodule
