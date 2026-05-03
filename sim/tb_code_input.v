`timescale 1ns / 1ps

module tb_code_input;

    reg    clk, rst, clear, btn_enter;
    reg  [3:0] sw_digit;
    wire [15:0] entered_code;
    wire digits_full;
    wire [1:0]  digit_index;

    code_input uut (
        .clk (clk),
        .rst (rst),
        .clear (clear),
        .btn_enter (btn_enter),
        .sw_digit (sw_digit),
        .entered_code (entered_code),
        .digits_full (digits_full),
        .digit_index (digit_index)
    );

    always #5 clk = ~clk;

    task enter_digit(input [3:0] d);
        sw_digit = d;
        @(posedge clk); #1; btn_enter = 1;
        @(posedge clk); #1; btn_enter = 0;
    endtask

    initial begin
        clk = 0; rst = 1; clear = 0; btn_enter = 0; sw_digit = 0;
        #20; rst = 0;

        $display("Test: enter digits 1,2,3,4");
        enter_digit(4'd1);
        enter_digit(4'd2);
        enter_digit(4'd3);
        enter_digit(4'd4);
        @(posedge clk);
        if (entered_code == 16'h1234) $display("PASS: entered_code=0x1234");
        else $display("FAIL: entered_code=%h", entered_code);
        if (digits_full) $display("PASS: digits_full=1");
        else $display("FAIL: digits_full=0");

        $display("Test: clamp sw_digit > 9");
        rst = 1; @(posedge clk); #1; rst = 0;
        enter_digit(4'd15);
        @(posedge clk);
        if (entered_code[15:12] == 4'd9) $display("PASS: clamped to 9");
        else $display("FAIL: entered_code[15:12]=%d", entered_code[15:12]);

        $display("Test: clear erases partial entry");
        enter_digit(4'd2);
        clear = 1; @(posedge clk); #1; clear = 0;
        @(posedge clk);
        if (entered_code == 16'h0000 && digit_index == 0 && !digits_full)
            $display("PASS: clear erased partial entry");
        else
            $display("FAIL: code=%h idx=%d full=%b", entered_code, digit_index, digits_full);

        $display("Test: reset clears code");
        rst = 1; @(posedge clk); #1; rst = 0;
        @(posedge clk);
        if (entered_code == 16'h0000 && digit_index == 0)
            $display("PASS: reset cleared");
        else $display("FAIL: code=%h idx=%d", entered_code, digit_index);

        $display("All code_input tests done");
        $finish;
    end

endmodule
