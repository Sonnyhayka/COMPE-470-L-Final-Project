module timer_module (
    input  wire clk_1hz,
    input  wire rst,
    input  wire start,
    output reg  done
);

    reg [4:0] count;

    always @(posedge clk_1hz or posedge rst) begin
        if (rst) begin
            count <= 0;
            done <= 0;
        end else if (!start) begin
            count <= 0;
            done <= 0;
        end else if (count == 5'd29) begin
            done <= 1;
        end else begin
            count <= count + 1;
            done <= 0;
        end
    end

endmodule
