`timescale 1ns / 1ps

module tb_admin_module;

    reg clk;
    reg rst;
    reg admin_sw;
    reg btn_enter;
    reg btn_submit;
    reg [3:0] sw_digit;
    reg [3:0] state;
    wire [15:0] master_key;
    integer errors;

    localparam IDLE = 4'b0001;
    localparam ENTERING = 4'b0010;
    localparam UNLOCKED = 4'b0100;
    localparam LOCKED_OUT = 4'b1000;

    admin_module uut (
        .clk(clk),
        .rst(rst),
        .admin_sw(admin_sw),
        .btn_enter(btn_enter),
        .btn_submit(btn_submit),
        .sw_digit(sw_digit),
        .state(state),
        .master_key(master_key)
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

    task program_code;
        input [3:0] s;
        input [15:0] code;
        begin
            state = s;
            admin_sw = 1;
            repeat (2) @(posedge clk);
            #1;
            enter_digit(code[15:12]);
            enter_digit(code[11:8]);
            enter_digit(code[7:4]);
            enter_digit(code[3:0]);
            @(posedge clk);
            #1 btn_submit = 1;
            @(posedge clk);
            #1 btn_submit = 0;
            admin_sw = 0;
            @(posedge clk);
            #1;
        end
    endtask

    task expect_key;
        input [15:0] expected;
        begin
            if (master_key !== expected) begin
                $display("FAIL master_key %h expected %h", master_key, expected);
                errors = errors + 1;
            end else begin
                $display("PASS master_key %h", master_key);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        admin_sw = 0;
        btn_enter = 0;
        btn_submit = 0;
        sw_digit = 0;
        state = IDLE;
        errors = 0;

        repeat (2) @(posedge clk);
        #1 rst = 0;
        expect_key(16'h1234);

        program_code(IDLE, 16'h5678);
        expect_key(16'h1234);

        program_code(ENTERING, 16'h5678);
        expect_key(16'h1234);

        program_code(LOCKED_OUT, 16'h5678);
        expect_key(16'h1234);

        program_code(UNLOCKED, 16'h5678);
        expect_key(16'h5678);

        program_code(UNLOCKED, 16'h9F01);
        expect_key(16'h9901);

        if (errors == 0) begin
            $display("PASS tb_admin_module");
        end else begin
            $fatal(1, "FAIL tb_admin_module errors %0d", errors);
        end

        $finish;
    end

endmodule
