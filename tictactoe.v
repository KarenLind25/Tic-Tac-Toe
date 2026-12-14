`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/07/2026 02:32:31 PM
// Design Name: 
// Module Name: tictactoe
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tictactoe(
    input clk,
    input reset, //resets the game
    input btn_next, //moves cursor to the next square
    input btn_prev, //moves cursor to the the previous square
    input btn_select, //selects the current square
    
    output [3:0]red,  //red color signal for VGA
    output [3:0]green, //green color signal for VGA
    output [3:0]blue, //blue color signal for VGA
    
    output hsync, //horizontal synchronization
    output vsync //vertical synchronization
    );
    
    wire pixel_tick; //output from div_clk that divides the basys3 100MHz clock to a 20MHz clock that tells the vga controller when to move to the next pixel
    wire [9:0]hpos; //tracks the current horizontal pixel position
    wire [9:0]vpos; //tracks the current horizontal pixel position
    wire display_on; //indicates whether the current pixel is visible
    
    //can be used in other modules
    wire next; //clean signal that is made by the button_controller from btn_next
    wire prev; //clean signal that is made by the button_controller from btn_prev
    wire select; //clean signal that is made by the button_controller from btn_select
    
    wire [3:0]cursorp; //keeps track of the currently selected square
    wire [17:0]board_state; //stores the states of all 9 squares 
    
    //debounces the physical push button signals to provide a clean signal
    button_controller button1(.btn_next(btn_next),.btn_prev(btn_prev),.btn_select(btn_select),.reset(reset),.clk(clk),.next(next),.prev(prev),.select(select)); 
    
    //controls the cursor movement across the 9 square tictactoe board
    cursor square(.clk(clk),.reset(reset),.next_pulse(next),.prev_pulse(prev),.cursorp(cursorp));
    
    //stores the board and updates it, handles player turns and game rules
    game_logic gamel(.select(select),.clk(clk),.reset(reset),.selected_square(cursorp),.board_state(board_state));
    
    div_clk div1(.mainclk(clk),.reset(reset),.en(pixel_tick));
    
    //Generates the VGA coordinates (0,0) to (800,525) and the synchronization signals
    vga_controller vga1 (.clk(clk),.reset(reset),.pixel_tick(pixel_tick),.hpos(hpos),.vpos(vpos),.hsync(hsync),.vsync(vsync),.display_on(display_on));
    
    //draws the board, initials, X's and O's, and game results
    vga_renderer render1 (.hpos(hpos),.vpos(vpos),.display_on(display_on),.board_state(board_state),.cursorp(cursorp),.red(red),.green(green),.blue(blue));
    
endmodule
