`timescale 1ns / 1ps

module tb_code_input;

    reg clk;
    reg rst;
    reg clear;
    reg btn_enter;
    reg [3:0] sw_digit;
    wire [15:0] entered_code;
    wire digits_full;
    wire [1:0] digit_index;
    integer errors;

    code_input uut (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .btn_enter(btn_enter),
        .sw_digit(sw_digit),
        .entered_code(entered_code),
        .digits_full(digits_full),
        .digit_index(digit_index)
    );

    always #5 clk = ~clk;

    task enter_digit;
        input [3:0] digit;
        begin
            sw_digit = digit;
            @(posedge clk);
            #1 btn_enter = 1;
            @(posedge clk);
            #1 btn_enter = 0;
        end
    endtask

    task expect_code;
        input [15:0] expected_code;
        input expected_full;
        input [1:0] expected_index;
        begin
            @(posedge clk);
            #1;
            if (entered_code !== expected_code ||
                digits_full !== expected_full ||
                digit_index !== expected_index) begin
                $display("FAIL code %h full %b index %d expected code %h full %b index %d",
                         entered_code, digits_full, digit_index,
                         expected_code, expected_full, expected_index);
                errors = errors + 1;
            end else begin
                $display("PASS code %h full %b index %d",
                         entered_code, digits_full, digit_index);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        clear = 0;
        btn_enter = 0;
        sw_digit = 0;
        errors = 0;

        repeat (2) @(posedge clk);
        #1 rst = 0;

        enter_digit(4'd1);
        expect_code(16'h1000, 1'b0, 2'd1);

        enter_digit(4'd2);
        expect_code(16'h1200, 1'b0, 2'd2);

        enter_digit(4'd3);
        expect_code(16'h1230, 1'b0, 2'd3);

        enter_digit(4'd4);
        expect_code(16'h1234, 1'b1, 2'd0);

        enter_digit(4'd5);
        expect_code(16'h1234, 1'b1, 2'd0);

        #1 rst = 1;
        @(posedge clk);
        #1 rst = 0;

        enter_digit(4'd15);
        expect_code(16'h9000, 1'b0, 2'd1);

        enter_digit(4'd2);
        #1 clear = 1;
        @(posedge clk);
        #1 clear = 0;
        expect_code(16'h0000, 1'b0, 2'd0);

        enter_digit(4'd7);
        #1 rst = 1;
        @(posedge clk);
        #1 rst = 0;
        expect_code(16'h0000, 1'b0, 2'd0);

        if (errors == 0) begin
            $display("PASS tb_code_input");
        end else begin
            $fatal(1, "FAIL tb_code_input errors %0d", errors);
        end

        $finish;
    end

endmodule
