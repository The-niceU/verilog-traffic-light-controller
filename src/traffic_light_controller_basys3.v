`timescale 1ns / 1ps

module traffic_light_controller_basys3 (
    input  wire clk,
    input  wire btnc,
    input  wire sw,
    output wire led_hwy_g,
    output wire led_hwy_y,
    output wire led_hwy_r,
    output wire led_cntry_g,
    output wire led_cntry_y,
    output wire led_cntry_r
);

    wire [2:0] hwy;
    wire [2:0] cntry;
    wire rst_n;

    assign rst_n = ~btnc;

    traffic_light_controller dut (
        .clk   (clk),
        .rst_n (rst_n),
        .sw    (sw),
        .hwy   (hwy),
        .cntry (cntry)
    );

    assign led_hwy_g   = hwy[0];
    assign led_hwy_y   = hwy[1];
    assign led_hwy_r   = hwy[2];
    assign led_cntry_g = cntry[0];
    assign led_cntry_y = cntry[1];
    assign led_cntry_r = cntry[2];

endmodule

