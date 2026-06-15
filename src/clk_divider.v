module clk_divider (
    input clk,
    input rst,
    output reg clk_1hz,
    output reg clk_500hz
);

    reg [26:0] cnt_1hz;
    reg [16:0] cnt_500hz;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt_1hz <= 0;
            clk_1hz <= 0;
        end else if (cnt_1hz == 27'd49_999_999) begin
            cnt_1hz <= 0;
            clk_1hz <= ~clk_1hz;
        end else begin
            cnt_1hz <= cnt_1hz + 1;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt_500hz <= 0;
            clk_500hz <= 0;
        end else if (cnt_500hz == 17'd99_999) begin
            cnt_500hz <= 0;
            clk_500hz <= ~clk_500hz;
        end else begin
            cnt_500hz <= cnt_500hz + 1;
        end
    end

endmodule
