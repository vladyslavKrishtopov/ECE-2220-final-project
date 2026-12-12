module snake_game #(
    parameter integer STEP_TICKS = 10_000_000 // 5 Hz movement at 50 MHz clk
)(
    input  wire         clk,
    input  wire         reset,
    input  wire [3:0]   KEY,
    output reg  [599:0] snake_x,
    output reg  [599:0] snake_y,
    output reg  [6:0]   snake_length,
    output reg  [5:0]   food_x,
    output reg  [5:0]   food_y
);

    reg [5:0] snake_x_array [0:99];
    reg [5:0] snake_y_array [0:99];

    localparam [1:0] S_IDLE      = 2'd0,
                     S_PLAYING   = 2'd1,
                     S_GAME_OVER = 2'd2;

    localparam [1:0] DIR_UP    = 2'd0,
                     DIR_RIGHT = 2'd1,
                     DIR_DOWN  = 2'd2,
                     DIR_LEFT  = 2'd3;

    reg [1:0] state;
    reg [1:0] dir;
    reg [1:0] next_dir;
    reg       dir_locked;

    reg [5:0] next_head_x;
    reg [5:0] next_head_y;
    reg	      wall_collision;
    reg       self_collision;
    reg       food_collision;
    reg       game_over;

    reg [27:0] tick_cnt;
    wire       move_tick = (tick_cnt == (STEP_TICKS - 1));

    integer i;

    // Pack 2D arrays into flat output vectors
    always @(*) begin
        for (i = 0; i < 100; i = i + 1) begin
            snake_x[i*6 +: 6] = snake_x_array[i];
            snake_y[i*6 +: 6] = snake_y_array[i];
        end
    end

    // Single synchronous block for timer, input buffering, and snake movement
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state        <= S_PLAYING;
            game_over    <= 1'b0;
            snake_length <= 7'd3;
            food_x       <= 10'd20;
            food_y       <= 9'd15;

            dir          <= DIR_RIGHT;
            next_dir     <= DIR_RIGHT;
            dir_locked   <= 1'b0;
            tick_cnt     <= 28'd0;

            snake_x_array[0] <= 6'd32;
            snake_y_array[0] <= 6'd24;
            snake_x_array[1] <= 6'd31;
            snake_y_array[1] <= 6'd24;
            snake_x_array[2] <= 6'd30;
            snake_y_array[2] <= 6'd24;
        end else begin
            // 1. Step timer (50 MHz -> move_tick pulse)
            if (move_tick) begin
                tick_cnt <= 28'd0;
            end else begin
                tick_cnt <= tick_cnt + 28'd1;
            end

            // 2. Capture directional input (one turn per movement step)
            if (state == S_PLAYING && !dir_locked) begin
                if (!KEY[3] && (dir != DIR_DOWN)) begin
                    next_dir   <= DIR_UP;
                    dir_locked <= 1'b1;
                end else if (!KEY[2] && (dir != DIR_UP)) begin
                    next_dir   <= DIR_DOWN;
                    dir_locked <= 1'b1;
                end else if (!KEY[1] && (dir != DIR_RIGHT)) begin
                    next_dir   <= DIR_LEFT;
                    dir_locked <= 1'b1;
                end else if (!KEY[0] && (dir != DIR_LEFT)) begin
                    next_dir   <= DIR_RIGHT;
                    dir_locked <= 1'b1;
                end
            end

            // 3. Advance snake on movement tick
            if (move_tick && (state == S_PLAYING)) begin
                dir        <= next_dir;
                dir_locked <= 1'b0;

                next_head_x = snake_x_array[0];
                next_head_y = snake_y_array[0];

                case (next_dir)
                    DIR_UP:    next_head_y = snake_y_array[0] - 6'd1;
                    DIR_DOWN:  next_head_y = snake_y_array[0] + 6'd1;
                    DIR_LEFT:  next_head_x = snake_x_array[0] - 6'd1;
                    DIR_RIGHT: next_head_x = snake_x_array[0] + 6'd1;
                endcase
                
                wall_collision = 1'b0;
                if(next_head_x == 6'd63 || next_head_x == 6'd0 || next_head_y == 6'd47 || next_head_y == 6'd0) begin
                	wall_collision = 1'b1;
                end
                
                self_collision = 1'b0;
                for (i = 1; i < 100; i = i + 1) begin
                    if (i < snake_length) begin
                        if ((next_head_x == snake_x_array[i]) && (next_head_y == snake_y_array[i])) begin
                            self_collision = 1'b1;
                        end
                    end
                end
		
		food_collision = 1'b0;
		if(next_head_x == food_x && next_head_y == food_y) begin
		    food_collision = 1'b1;
		    if (snake_length < 7'd100) begin
		    	snake_length = snake_length + 7'd1;
		    end
		end
		
                if (self_collision || wall_collision) begin
                    game_over <= 1'b1;
                    state     <= S_GAME_OVER;
                end else begin
                    if(food_collision) begin 
			food_x <= ((food_x + 6'd11) % 6'd62) + 6'd1;
			food_y <= ((food_y + 6'd7)  % 6'd46) + 6'd1;
                    end
                    for (i = 99; i > 0; i = i - 1) begin
                        if (i < snake_length) begin
                            snake_x_array[i] <= snake_x_array[i - 1];
                            snake_y_array[i] <= snake_y_array[i - 1];
                        end
                    end
                    snake_x_array[0] <= next_head_x;
                    snake_y_array[0] <= next_head_y;
                end
            end
        end
    end

endmodule
