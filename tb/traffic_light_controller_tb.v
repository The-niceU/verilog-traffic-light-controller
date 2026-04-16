`timescale 1ns / 1ps

module traffic_light_controller_tb;

    localparam integer CLOCKS_PER_TICK    = 4;
    localparam integer HIGHWAY_HOLD_TICKS = 3;
    localparam integer YELLOW_TICKS       = 1;
    localparam integer COUNTRY_HOLD_TICKS = 2;

    reg clk;
    reg rst_n;
    reg sw;
    wire [2:0] hwy;
    wire [2:0] cntry;

    traffic_light_controller #(
        .CLOCKS_PER_TICK   (CLOCKS_PER_TICK),
        .HIGHWAY_HOLD_TICKS(HIGHWAY_HOLD_TICKS),
        .YELLOW_TICKS      (YELLOW_TICKS),
        .COUNTRY_HOLD_TICKS(COUNTRY_HOLD_TICKS)
    ) dut (
        .clk   (clk),
        .rst_n (rst_n),
        .sw    (sw),
        .hwy   (hwy),
        .cntry (cntry)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("sim/traffic_light_controller_tb.vcd");
        $dumpvars(0, traffic_light_controller_tb);
    end

    task automatic step_clocks;
        input integer count;
        integer i;
        begin
            for (i = 0; i < count; i = i + 1) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    task automatic step_ticks;
        input integer count;
        integer i;
        begin
            for (i = 0; i < count; i = i + 1) begin
                step_clocks(CLOCKS_PER_TICK);
            end
        end
    endtask

    task automatic expect_onehot;
        input [2:0] lights;
        input [8*24-1:0] label;
        begin
            if ((lights !== 3'b001) && (lights !== 3'b010) && (lights !== 3'b100)) begin
                $display("FAIL: %0s is not one-hot at t=%0t, value=%b", label, $time, lights);
                $fatal(1);
            end
        end
    endtask

    task automatic expect_lights;
        input [2:0] expected_hwy;
        input [2:0] expected_cntry;
        input [8*48-1:0] label;
        begin
            if ((hwy !== expected_hwy) || (cntry !== expected_cntry)) begin
                $display(
                    "FAIL: %0s expected hwy=%b cntry=%b, got hwy=%b cntry=%b at t=%0t",
                    label,
                    expected_hwy,
                    expected_cntry,
                    hwy,
                    cntry,
                    $time
                );
                $fatal(1);
            end

            expect_onehot(hwy, "highway lights");
            expect_onehot(cntry, "country lights");
            $display("PASS: %0s", label);
        end
    endtask

    initial begin
        sw    = 1'b0;
        rst_n = 1'b0;

        step_clocks(2);
        expect_lights(3'b001, 3'b100, "reset places highway on green");

        rst_n = 1'b1;
        step_clocks(1);
        expect_lights(3'b001, 3'b100, "idle highway traffic keeps main road green");

        step_ticks(HIGHWAY_HOLD_TICKS + 1);
        expect_lights(3'b001, 3'b100, "sw=0 does not leave the default state");

        sw = 1'b1;
        step_ticks(HIGHWAY_HOLD_TICKS);
        expect_lights(3'b010, 3'b100, "country request sends highway to yellow");

        step_ticks(YELLOW_TICKS);
        expect_lights(3'b100, 3'b001, "country road receives green after yellow");

        step_ticks(COUNTRY_HOLD_TICKS + 1);
        expect_lights(3'b100, 3'b001, "sw=1 keeps country road active");

        sw = 1'b0;
        step_ticks(COUNTRY_HOLD_TICKS);
        expect_lights(3'b100, 3'b010, "highway request sends country road to yellow");

        step_ticks(YELLOW_TICKS);
        expect_lights(3'b001, 3'b100, "controller returns to default highway green");

        $display("All traffic-light controller checks passed.");
        $finish;
    end

endmodule

