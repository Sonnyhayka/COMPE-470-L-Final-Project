`timescale 1ns / 1ps

module tb_comparator;

    reg [15:0] entered_code;
    reg [15:0] master_key;
    reg btn_submit;
    reg digits_full;
    wire match;
    wire mismatch;
    integer errors;

    comparator uut (
        .entered_code(entered_code),
        .master_key(master_key),
        .btn_submit(btn_submit),
        .digits_full(digits_full),
        .match(match),
        .mismatch(mismatch)
    );

    task expect_outputs;
        input expected_match;
        input expected_mismatch;
        begin
            #10;
            if (match !== expected_match || mismatch !== expected_mismatch) begin
                $display("FAIL match %b mismatch %b expected match %b mismatch %b",
                         match, mismatch, expected_match, expected_mismatch);
                errors = errors + 1;
            end else begin
                $display("PASS match %b mismatch %b", match, mismatch);
            end
        end
    endtask

    initial begin
        errors = 0;
        master_key = 16'h1234;

        entered_code = 16'h1234;
        btn_submit = 1;
        digits_full = 1;
        expect_outputs(1'b1, 1'b0);

        entered_code = 16'h5678;
        btn_submit = 1;
        digits_full = 1;
        expect_outputs(1'b0, 1'b1);

        entered_code = 16'h1234;
        btn_submit = 0;
        digits_full = 1;
        expect_outputs(1'b0, 1'b0);

        entered_code = 16'h1234;
        btn_submit = 1;
        digits_full = 0;
        expect_outputs(1'b0, 1'b0);

        if (errors == 0) begin
            $display("PASS tb_comparator");
        end else begin
            $fatal(1, "FAIL tb_comparator errors %0d", errors);
        end

        $finish;
    end

endmodule
