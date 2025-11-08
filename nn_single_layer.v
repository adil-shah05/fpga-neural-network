// nn_single_layer.v

module nn_single_layer (
    input wire clk,
    input wire rst_n,
    output reg [7:0] io_led
);

    // Include trained weights
    `include "weights.vh"
    
    // Test patterns (fixed-point: value * 128)
    reg signed [7:0] pattern_a [0:3];
    reg signed [7:0] pattern_b [0:3];
    
    initial begin
        pattern_a[0] = 8'sd115;  // 0.9 (HIGH)
        pattern_a[1] = 8'sd13;   // 0.1 (LOW)
        pattern_a[2] = 8'sd115;  // 0.9 (HIGH)
        pattern_a[3] = 8'sd13;   // 0.1 (LOW)
        
        pattern_b[0] = 8'sd13;   // 0.1 (LOW)
        pattern_b[1] = 8'sd115;  // 0.9 (HIGH)
        pattern_b[2] = 8'sd13;   // 0.1 (LOW)
        pattern_b[3] = 8'sd115;  // 0.9 (HIGH)
    end
    
    // State machine
    reg [2:0] state;
    reg [2:0] step;
    reg signed [7:0] inp [0:3];
    reg signed [15:0] acc0, acc1;
    reg signed [15:0] out0, out1;
    reg pattern_select;  // 0 = A, 1 = B
    reg [26:0] delay_counter;
    
    localparam IDLE = 0, LOAD = 1, COMPUTE_N0 = 2, COMPUTE_N1 = 3, DONE = 4, WAIT = 5;
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            step <= 0;
            acc0 <= 0;
            acc1 <= 0;
            out0 <= 0;
            out1 <= 0;
            pattern_select <= 0;
            delay_counter <= 0;
            
        end 
        
        else begin
            case (state)
                IDLE: begin
                    // Show which pattern will be tested
                    if (pattern_select == 0)
                        io_led <= 8'b00000001;  // LED[0] = Testing Pattern A next
                    else
                        io_led <= 8'b00000010;  // LED[1] = Testing Pattern B next
                    
                    delay_counter <= delay_counter + 1;
                    if (delay_counter == 27'd50000000) begin  // 0.5 sec
                        state <= LOAD;
                        delay_counter <= 0;
                    end
                end
                
                LOAD: begin
                    // Load current pattern
                    if (pattern_select == 0) begin
                        inp[0] <= pattern_a[0];
                        inp[1] <= pattern_a[1];
                        inp[2] <= pattern_a[2];
                        inp[3] <= pattern_a[3];
                    end else begin
                        inp[0] <= pattern_b[0];
                        inp[1] <= pattern_b[1];
                        inp[2] <= pattern_b[2];
                        inp[3] <= pattern_b[3];
                    end
                    state <= COMPUTE_N0;
                    step <= 0;
                    acc0 <= 0;
                end
                
                COMPUTE_N0: begin
                    io_led <= 8'b00000100;  // LED[2] = Computing
                    
                    case (step)
                        0: begin acc0 <= inp[0] * W0_0; step <= 1; end
                        1: begin acc0 <= acc0 + (inp[1] * W0_1); step <= 2; end
                        2: begin acc0 <= acc0 + (inp[2] * W0_2); step <= 3; end
                        3: begin acc0 <= acc0 + (inp[3] * W0_3); step <= 4; end
                        4: begin 
                            out0 <= acc0 + (B0 <<< 6);
                            state <= COMPUTE_N1;
                            step <= 0;
                            acc1 <= 0;
                        end
                    endcase
                end
                
                COMPUTE_N1: begin
                    io_led <= 8'b00001000;  // LED[3] = Computing
                    
                    case (step)
                        0: begin acc1 <= inp[0] * W1_0; step <= 1; end
                        1: begin acc1 <= acc1 + (inp[1] * W1_1); step <= 2; end
                        2: begin acc1 <= acc1 + (inp[2] * W1_2); step <= 3; end
                        3: begin acc1 <= acc1 + (inp[3] * W1_3); step <= 4; end
                        4: begin 
                            out1 <= acc1 + (B1 <<< 6);
                            state <= DONE;
                        end
                    endcase
                end
                
                DONE: begin
                    // Display result for 2 seconds
                    if (out0 > out1) begin
                        io_led <= 8'b00001111;  // Bottom 4 = Pattern A [0.9,0.1,0.9,0.1]
                    end else begin
                        io_led <= 8'b11110000;  // Top 4 = Pattern B [0.1,0.9,0.1,0.9]
                    end
                    
                    state <= WAIT;
                    delay_counter <= 0;
                end
                
                WAIT: begin
                    // Hold result display
                    delay_counter <= delay_counter + 1;
                    
                    if (delay_counter == 27'd100000000) begin  // 1 second
                        pattern_select <= ~pattern_select;  // Toggle pattern
                        state <= IDLE;
                        delay_counter <= 0;
                    end
                end
            endcase
        end
    end

endmodule