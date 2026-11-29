`timescale 1ns / 1ps

module tb_security_fsm;

    reg clk;
    reg rst;
    reg clear;
    reg btn_enter;
    reg match;
    reg mismatch;
    reg timer_done;
    reg admin_mode;
    wire [3:0] state;
    wire [1:0] fail_count;
    wire start_timer;
    integer errors;

    localparam IDLE = 4'b0001;
    localparam ENTERING = 4'b0010;
    localparam UNLOCKED = 4'b0100;
    localparam LOCKED_OUT = 4'b1000;

    security_fsm uut (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .btn_enter(btn_enter),
        .match(match),
        .mismatch(mismatch),
        .timer_done(timer_done),
        .admin_mode(admin_mode),
        .state(state),
        .fail_count(fail_count),
        .start_timer(start_timer)
    );

    always #5 clk = ~clk;

    task reset_dut;
        begin
            rst = 1;
            @(posedge clk);
            #1 rst = 0;
            @(posedge clk);
            #1;
        end
    endtask

    task pulse_enter;
        begin
            @(posedge clk);
            #1 btn_enter = 1;
            @(posedge clk);
            #1 btn_enter = 0;
        end
    endtask

    task pulse_match;
        begin
            @(posedge clk);
            #1 match = 1;
            @(posedge clk);
            #1 match = 0;
        end
    endtask

    task pulse_clear;
        begin
            @(posedge clk);
            #1 clear = 1;
            @(posedge clk);
            #1 clear = 0;
        end
    endtask

    task pulse_mismatch;
        begin
            @(posedge clk);
            #1 mismatch = 1;
            @(posedge clk);
            #1 mismatch = 0;
        end
    endtask

    task expect_state;
        input [3:0] expected_state;
        input [1:0] expected_fail_count;
        begin
            @(posedge clk);
            #1;
            if (state !== expected_state || fail_count !== expected_fail_count) begin
                $display("FAIL state %b fail_count %d expected state %b fail_count %d",
                         state, fail_count, expected_state, expected_fail_count);
                errors = errors + 1;
            end else begin
                $display("PASS state %b fail_count %d", state, fail_count);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 0;
        clear = 0;
        btn_enter = 0;
        match = 0;
        mismatch = 0;
        timer_done = 0;
        admin_mode = 0;
        errors = 0;

        reset_dut();
        expect_state(IDLE, 2'd0);

        admin_mode = 1;
        pulse_enter();
        expect_state(IDLE, 2'd0);
        admin_mode = 0;

        pulse_enter();
        expect_state(ENTERING, 2'd0);

        pulse_match();
        expect_state(UNLOCKED, 2'd0);

        reset_dut();
        pulse_enter();
        pulse_mismatch();
        expect_state(IDLE, 2'd1);

        pulse_enter();
        pulse_mismatch();
        expect_state(IDLE, 2'd2);

        pulse_enter();
        pulse_mismatch();
        expect_state(LOCKED_OUT, 2'd0);

        if (start_timer !== 1'b1) begin
            $display("FAIL start_timer %b expected 1", start_timer);
            errors = errors + 1;
        end else begin
            $display("PASS start_timer 1");
        end

        @(posedge clk);
        #1 timer_done = 1;
        @(posedge clk);
        #1 timer_done = 0;
        expect_state(IDLE, 2'd0);

        pulse_enter();
        reset_dut();
        expect_state(IDLE, 2'd0);

        pulse_enter();
        pulse_match();
        pulse_clear();
        expect_state(IDLE, 2'd0);

        pulse_enter();
        pulse_mismatch();
        pulse_clear();
        expect_state(IDLE, 2'd1);

        pulse_enter();
        pulse_mismatch();
        pulse_clear();
        expect_state(IDLE, 2'd2);

        pulse_enter();
        pulse_mismatch();
        expect_state(LOCKED_OUT, 2'd0);

        pulse_clear();
        expect_state(LOCKED_OUT, 2'd0);

        if (start_timer !== 1'b1) begin
            $display("FAIL start_timer %b expected 1 after clear in lockout", start_timer);
            errors = errors + 1;
        end

        @(posedge clk);
        #1 timer_done = 1;
        @(posedge clk);
        #1 timer_done = 0;
        expect_state(IDLE, 2'd0);

        if (errors == 0) begin
            $display("PASS tb_security_fsm");
        end else begin
            $fatal(1, "FAIL tb_security_fsm errors %0d", errors);
        end

        $finish;
    end

endmodule
