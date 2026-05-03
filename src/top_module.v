module top_module (
    input clk,
    input  btnC,
    input  btnR,
    input  btnL,
    input  [15:0] sw,
    output [15:0] led,
    output [6:0] seg,
    output [3:0] an,
    output dp
);

    wire clk_1hz, clk_500hz;
    wire btn_enter, btn_submit, btn_reset;
    wire [3:0] state;
    wire [1:0] fail_count;
    wire start_timer, timer_done;
    wire [15:0] entered_code;
    wire digits_full;
    wire [1:0]  digit_index;
    wire [15:0] master_key;
    wire match, mismatch;
    wire admin_mode;

    reg [1:0]  brief_pos;
    reg brief_active;
    reg [26:0] brief_counter;
    reg flash_latch;
    reg [25:0] flash_cnt;
    reg flash_phase;
    reg [2:0] flash_toggles;

    reg admin_prev;
    wire admin_falling;

    assign admin_mode = sw[15];
    assign dp = 1'b1;
    assign admin_falling = admin_prev & ~sw[15];

    always @(posedge clk or posedge btn_reset) begin
        if (btn_reset) admin_prev <= 0;
        else admin_prev <= sw[15];
    end

    clk_divider u_clkdiv (
        .clk (clk),
        .rst (btn_reset),
        .clk_1hz (clk_1hz),
        .clk_500hz (clk_500hz)
    );

    debounce u_deb_enter (
        .clk (clk),
        .rst (btn_reset),
        .btn_raw (btnC),
        .btn_clean (btn_enter)
    );

    debounce u_deb_submit (
        .clk (clk),
        .rst (btn_reset),
        .btn_raw (btnR),
        .btn_clean (btn_submit)
    );

    debounce u_deb_reset (
        .clk (clk),
        .rst (1'b0),
        .btn_raw (btnL),
        .btn_clean (btn_reset)
    );

    security_fsm u_fsm (
        .clk (clk),
        .rst (btn_reset),
        .btn_enter (btn_enter),
        .digits_full(digits_full),
        .match (match),
        .mismatch (mismatch),
        .timer_done (timer_done),
        .admin_mode (admin_mode),
        .state (state),
        .fail_count (fail_count),
        .start_timer(start_timer)
    );

    code_input u_code_in (
        .clk (clk),
        .rst (btn_reset),
        .clear (btn_submit | start_timer | admin_falling),
        .btn_enter (btn_enter & ~admin_mode),
        .sw_digit (sw[3:0]),
        .entered_code(entered_code),
        .digits_full (digits_full),
        .digit_index (digit_index)
    );

    comparator u_cmp (
        .entered_code(entered_code),
        .master_key (master_key),
        .btn_submit (btn_submit),
        .digits_full (digits_full),
        .match(match),
        .mismatch (mismatch)
    );

    admin_module u_admin (
        .clk (clk),
        .rst (btn_reset),
        .admin_sw (sw[15]),
        .btn_enter (btn_enter),
        .btn_submit(btn_submit),
        .sw_digit (sw[3:0]),
        .state (state),
        .master_key(master_key)
    );

    timer_module u_timer (
        .clk_1hz(clk_1hz),
        .rst (btn_reset),
        .start (start_timer),
        .done (timer_done)
    );

    always @(posedge clk or posedge btn_reset) begin
        if (btn_reset) begin
            brief_pos <= 0;
            brief_active  <= 0;
            brief_counter <= 0;
        end else if (btn_enter && ~admin_mode &&
                     (state == 4'b0001 || state == 4'b0010)) begin
            brief_pos     <= digit_index;
            brief_active  <= 1;
            brief_counter <= 0;
        end else if (btn_submit || start_timer) begin
            brief_active  <= 0;
            brief_counter <= 0;
        end else if (brief_active) begin
            if (brief_counter == 27'd99_999_999) begin
                brief_active  <= 0;
                brief_counter <= 0;
            end else begin
                brief_counter <= brief_counter + 1;
            end
        end
    end

    always @(posedge clk or posedge btn_reset) begin
        if (btn_reset) begin
            flash_latch <= 0;
            flash_cnt <= 0;
            flash_phase <= 0;
            flash_toggles <= 0;
        end else begin
            if (mismatch) begin
                flash_latch <= 1;
                flash_cnt <= 0;
                flash_phase <= 0;
                flash_toggles <= 0;
            end else if (flash_latch) begin
                if (flash_cnt == 26'd24_999_999) begin
                    flash_cnt <= 0;
                    flash_phase <= ~flash_phase;
                    flash_toggles <= flash_toggles + 1;
                    if (flash_toggles == 3'd7)
                        flash_latch <= 0;
                end else begin
                    flash_cnt <= flash_cnt + 1;
                end
            end else begin
                flash_phase <= 0;
                flash_cnt <= 0;
            end
        end
    end

    assign led[0] = (state == 4'b0001) || (state == 4'b0010);
    assign led[1] = (state == 4'b0100);
    assign led[2] = (state == 4'b1000);
    assign led[3] = admin_mode;
    assign led[15:4] = (flash_latch && flash_phase) ? 12'hFFF : 12'h000;

    display_controller u_disp (
        .clk_500hz   (clk_500hz),
        .rst (btn_reset),
        .state (state),
        .admin_mode (admin_mode),
        .entered_code(entered_code),
        .digit_index (digit_index),
        .brief_pos (brief_pos),
        .brief_active(brief_active),
        .an (an),
        .seg (seg)
    );

endmodule
