`timescale 1ns/1ps

module atm_controller_tb;

    // Inputs
    reg clk;
    reg reset;
    reg card_inserted;
    reg [3:0] entered_pin;
    reg [2:0] option;
    reg [15:0] amount;

    // Output
    wire [15:0] balance;

    // Instantiate the ATM controller
    atm_controller uut (
        .clk(clk),
        .reset(reset),
        .card_inserted(card_inserted),
        .entered_pin(entered_pin),
        .option(option),
        .amount(amount),
        .balance(balance)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk; // 10ns period

    // Test sequence
    initial begin
        // Initialize inputs
        reset = 1;
        card_inserted = 0;
        entered_pin = 4'b0000;
        option = 3'b000;
        amount = 16'd0;

        // Release reset
        #10;
        reset = 0;

        // -------- Test Case 1: Correct PIN, Balance Inquiry --------
        #10;
        card_inserted = 1;
        #10;
        card_inserted = 0;       // simulate card insertion
        entered_pin = 4'b1010;   // correct PIN
        #10;
        option = 3'b000;          // Balance inquiry
        #10;

        // -------- Test Case 2: Withdraw amount within limit --------
        card_inserted = 1;
        #10;
        card_inserted = 0;
        entered_pin = 4'b1010;
        #10;
        option = 3'b001;          // Withdraw
        amount = 16'd200;         // Withdraw 200
        #10;

        // -------- Test Case 3: Withdraw amount below minimum balance --------
        card_inserted = 1;
        #10;
        card_inserted = 0;
        entered_pin = 4'b1010;
        #10;
        option = 3'b001;          // Withdraw
        amount = 16'd900;         // Withdraw 900 (should fail)
        #10;

        // -------- Test Case 4: Deposit amount --------
        card_inserted = 1;
        #10;
        card_inserted = 0;
        entered_pin = 4'b1010;
        #10;
        option = 3'b010;          // Deposit
        amount = 16'd500;         // Deposit 500
        #10;

        // -------- Test Case 5: Wrong PIN attempts --------
        card_inserted = 1;
        #10;
        card_inserted = 0;
        entered_pin = 4'b0001;   // wrong PIN
        #10;
        entered_pin = 4'b0001;   // wrong PIN
        #10;
        entered_pin = 4'b0001;   // wrong PIN -> card blocked
        #10;

        $finish;
    end

endmodule