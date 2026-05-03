module debounce (
    input clk,
    input rst,
    input btn_raw,
    output reg btn_clean
);

    reg sync0, sync1;
    reg [20:0] counter;
    reg btn_stable, btn_prev;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sync0 <= 0;
            sync1 <= 0;
        end else begin
            sync0 <= btn_raw;
            sync1 <= sync0;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            counter    <= 0;
            btn_stable <= 0;
        end else if (sync1 != btn_stable) begin
            if (counter == 21'd1_999_999) begin
                btn_stable <= sync1;
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end else begin
            counter <= 0;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            btn_prev  <= 0;
            btn_clean <= 0;
        end else begin
            btn_prev  <= btn_stable;
            btn_clean <= btn_stable & ~btn_prev;
        end
    end

endmodule
