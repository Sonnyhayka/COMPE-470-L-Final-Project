module comparator (
    input [15:0] entered_code,
    input [15:0] master_key,
    input btn_submit,
    input digits_full,
    output match,
    output mismatch
);
    // Comparator module: Compares entered code with master key on submit. Outputs match/mismatch signals.
    assign match = btn_submit && digits_full && (entered_code == master_key);
    assign mismatch = btn_submit && digits_full && (entered_code != master_key);

endmodule
