`timescale 1ns / 1ps

module traffic_light_controller #(
    parameter integer CLOCKS_PER_TICK   = 100_000_000,
    parameter integer HIGHWAY_HOLD_TICKS = 5,
    parameter integer YELLOW_TICKS       = 2,
    parameter integer COUNTRY_HOLD_TICKS = 5
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       sw,
    output reg  [2:0] hwy,
    output reg  [2:0] cntry
);

    localparam integer SAFE_CLOCKS_PER_TICK   = (CLOCKS_PER_TICK   < 1) ? 1 : CLOCKS_PER_TICK;
    localparam integer SAFE_HIGHWAY_HOLD_TICKS = (HIGHWAY_HOLD_TICKS < 1) ? 1 : HIGHWAY_HOLD_TICKS;
    localparam integer SAFE_YELLOW_TICKS       = (YELLOW_TICKS       < 1) ? 1 : YELLOW_TICKS;
    localparam integer SAFE_COUNTRY_HOLD_TICKS = (COUNTRY_HOLD_TICKS < 1) ? 1 : COUNTRY_HOLD_TICKS;

    localparam [1:0] S_HWY_GREEN   = 2'd0;
    localparam [1:0] S_HWY_YELLOW  = 2'd1;
    localparam [1:0] S_CNTRY_GREEN = 2'd2;
    localparam [1:0] S_CNTRY_YELLOW = 2'd3;

    localparam [2:0] LIGHT_GREEN  = 3'b001;
    localparam [2:0] LIGHT_YELLOW = 3'b010;
    localparam [2:0] LIGHT_RED    = 3'b100;

    reg [1:0]  state;
    reg [31:0] div_counter;
    reg [31:0] state_ticks;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= S_HWY_GREEN;
            div_counter <= 32'd0;
            state_ticks <= 32'd0;
        end else begin
            if (div_counter == SAFE_CLOCKS_PER_TICK - 1) begin
                div_counter <= 32'd0;

                case (state)
                    S_HWY_GREEN: begin
                        if (sw) begin
                            if (state_ticks == SAFE_HIGHWAY_HOLD_TICKS - 1) begin
                                state       <= S_HWY_YELLOW;
                                state_ticks <= 32'd0;
                            end else begin
                                state_ticks <= state_ticks + 1'b1;
                            end
                        end else begin
                            state_ticks <= 32'd0;
                        end
                    end

                    S_HWY_YELLOW: begin
                        if (state_ticks == SAFE_YELLOW_TICKS - 1) begin
                            state       <= S_CNTRY_GREEN;
                            state_ticks <= 32'd0;
                        end else begin
                            state_ticks <= state_ticks + 1'b1;
                        end
                    end

                    S_CNTRY_GREEN: begin
                        if (!sw) begin
                            if (state_ticks == SAFE_COUNTRY_HOLD_TICKS - 1) begin
                                state       <= S_CNTRY_YELLOW;
                                state_ticks <= 32'd0;
                            end else begin
                                state_ticks <= state_ticks + 1'b1;
                            end
                        end else begin
                            state_ticks <= 32'd0;
                        end
                    end

                    S_CNTRY_YELLOW: begin
                        if (state_ticks == SAFE_YELLOW_TICKS - 1) begin
                            state       <= S_HWY_GREEN;
                            state_ticks <= 32'd0;
                        end else begin
                            state_ticks <= state_ticks + 1'b1;
                        end
                    end

                    default: begin
                        state       <= S_HWY_GREEN;
                        state_ticks <= 32'd0;
                    end
                endcase
            end else begin
                div_counter <= div_counter + 1'b1;
            end
        end
    end

    always @(*) begin
        hwy   = LIGHT_RED;
        cntry = LIGHT_RED;

        case (state)
            S_HWY_GREEN: begin
                hwy   = LIGHT_GREEN;
                cntry = LIGHT_RED;
            end

            S_HWY_YELLOW: begin
                hwy   = LIGHT_YELLOW;
                cntry = LIGHT_RED;
            end

            S_CNTRY_GREEN: begin
                hwy   = LIGHT_RED;
                cntry = LIGHT_GREEN;
            end

            S_CNTRY_YELLOW: begin
                hwy   = LIGHT_RED;
                cntry = LIGHT_YELLOW;
            end

            default: begin
                hwy   = LIGHT_RED;
                cntry = LIGHT_RED;
            end
        endcase
    end

endmodule

