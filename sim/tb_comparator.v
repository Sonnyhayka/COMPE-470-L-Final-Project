`timescale 1ns / 1ps

module tb_comparator;

    reg [15:0] entered_code, master_key;
    reg btn_submit, digits_full;
    wire match, mismatch;

    comparator uut (
        .entered_code(entered_code),
        .master_key (master_key),
        .btn_submit (btn_submit),
        .digits_full (digits_full),
        .match (match),
        .mismatch (mismatch)
    );

    initial begin
        master_key = 16'h1234;
        digits_full = 1;

        $display("Test: correct code, submit");
        entered_code = 16'h1234; btn_submit = 1; #10;
        if (match && !mismatch) $display("PASS: match=1 mismatch=0");
        else $display("FAIL: match=%b mismatch=%b", match, mismatch);

        $display("Test: wrong code, submit");
        entered_code = 16'h5678; btn_submit = 1; #10;
        if (!match && mismatch) $display("PASS: match=0 mismatch=1");
        else $display("FAIL: match=%b mismatch=%b", match, mismatch);

        $display("Test: no submit, no output");
        entered_code = 16'h1234; btn_submit = 0; #10;
        if (!match && !mismatch) $display("PASS: both 0 when no submit");
        else $display("FAIL: match=%b mismatch=%b", match, mismatch);

        $display("Test: incomplete code, no output");
        entered_code = 16'h1234; btn_submit = 1; digits_full = 0; #10;
        if (!match && !mismatch) $display("PASS: both 0 when digits_full=0");
        else $display("FAIL: match=%b mismatch=%b", match, mismatch);

        $display("All comparator tests done");
        $finish;
    end

endmodule
