module top (
    // Clocks
    input CLOCK_50,
    input CLOCK2_50,
    input CLOCK3_50,

    // VGA
    output reg [7:0] VGA_R,
    output reg [7:0] VGA_G,
    output reg [7:0] VGA_B,
    output reg VGA_HS,
    output reg VGA_VS,
	 output VGA_CLK,
	 output VGA_BLANK_N,
	 output VGA_SYNC_N,

    // Keys
    input [3:0] KEY,

    // Switches
    input [9:0] SW,

    // LEDs
    output [9:0] LEDR,

    // Seven-segment displays
    output [6:0] HEX0,
    output [6:0] HEX1,
    output [6:0] HEX2,
    output [6:0] HEX3,
    output [6:0] HEX4,
    output [6:0] HEX5
);

    wire [31:0] col, row;
    wire [3:0] red, green, blue;

    wire h_sync, v_sync;
    wire disp_ena;
    wire vga_clk;
	 
	 // snake game variables
	 wire [599:0] snake_x;
	 wire [599:0] snake_y;
	 wire [6:0]   snake_length;
	 wire [5:0]   food_x;
	 wire [5:0]   food_y;

	 // snake game computations
	 snake_game u_snake_game (
		  .clk(CLOCK_50),
		  .reset(~SW[0]),
		  .KEY(KEY),
		  .snake_x(snake_x),
		  .snake_y(snake_y),
		  .snake_length(snake_length),
		  .food_x(food_x),
		  .food_y(food_y)
    );
	 
    // Pixel generation logic
    comb_ckt_generator comb_ckt (
        .col(col[9:0]),
        .row(row[8:0]),
        .red(red),
        .green(green),
        .blue(blue),
        .KEY(KEY),
        .SW(SW),
        .LEDR(LEDR),
        .HEX0(HEX0),
        .HEX1(HEX1),
        .HEX2(HEX2),
        .HEX3(HEX3),
        .HEX4(HEX4),
        .HEX5(HEX5),
	.food_x(food_x),
	.food_y(food_y),
	.snake_x(snake_x),
	.snake_y(snake_y),
	.snake_length(snake_length)
    );
	
	 assign VGA_CLK     = vga_clk;
	 assign VGA_BLANK_N = disp_ena;
	 assign VGA_SYNC_N  = 1'b0;
    // VGA output
    always @(posedge vga_clk) begin
        if (disp_ena) begin
            VGA_R <= {red, red};
            VGA_G <= {green, green};
            VGA_B <= {blue, blue};
        end
        else begin
            VGA_R <= 8'd0;
            VGA_G <= 8'd0;
            VGA_B <= 8'd0;
        end

        VGA_HS <= h_sync;
        VGA_VS <= v_sync;
    end

    // PLL
    pll vgapll_inst (
        .refclk(CLOCK_50),
        .outclk_0(vga_clk),
        .locked(),
		  .rst(1'b0)
    );

    // VGA controller
    vga_controller control (
        .pixel_clk(vga_clk),
        .reset_n(SW[0]),
        .h_sync(h_sync),
        .v_sync(v_sync),
        .disp_ena(disp_ena),
        .column(col),
        .row(row)
    );

endmodule
