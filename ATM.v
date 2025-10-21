//==========================================================
// Project: ATM Controller using FSM
// Developed by: Deepak Jain
// Description: FSM-based ATM system with authentication,
//              retry limit, minimum balance check, and
//              multiple transaction operations.
//==========================================================

module atm_controller (
    input clk,
    input reset,
    input card_inserted,
    input [3:0] entered_pin,
    input [2:0] option,        // 000: Balance | 001: Withdraw | 010: Deposit
    input [15:0] amount,       // For withdraw/deposit
    output reg [15:0] balance
);

    // FSM States
    parameter IDLE          = 3'b000;
    parameter PIN_ENTRY     = 3'b001;
    parameter MENU          = 3'b011;
    parameter PROCESSING    = 3'b100;
    parameter UPDATE_ACCOUNT= 3'b101;
    parameter EJECT_CARD    = 3'b110;

    reg [2:0] curr_state, next_state;

    // Internal signals
    reg [3:0] stored_pin = 4'b1010; // Correct PIN = 10
    reg [1:0] pin_attempts;
    reg [15:0] temp_balance;
    localparam MIN_BAL = 16'd100;   // Minimum balance = 100

    // Sequential block
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            curr_state <= IDLE;
            pin_attempts <= 0;
            balance <= 16'd1000; // Default 1000
        end else begin
            curr_state <= next_state;
        end
    end

    // Combinational FSM logic
    always @(*) begin
        next_state = curr_state;

        case (curr_state)

            // -------------------------
            IDLE: begin
                if (card_inserted) begin
                    $display("\nWelcome! Card detected. Please enter your PIN.");
                    next_state = PIN_ENTRY;
                end
            end

            // -------------------------
            PIN_ENTRY: begin
                $display("Enter your PIN...");
                if (entered_pin == stored_pin) begin
                    $display("Authentication successful!");
                    pin_attempts = 0;
                    next_state = MENU;
                end else begin
                    pin_attempts = pin_attempts + 1;
                    if (pin_attempts < 3) begin
                        $display("Wrong PIN! Attempts left: %0d", 3 - pin_attempts);
                        next_state = PIN_ENTRY;
                    end else begin
                        $display("Maximum attempts reached. Card blocked!");
                        next_state = EJECT_CARD;
                    end
                end
            end

            // -------------------------
            MENU: begin
                $display("ATM MENU: [000] Balance Inquiry | [001] Withdraw | [010] Deposit");
                next_state = PROCESSING;
            end

            // -------------------------
            PROCESSING: begin
                case (option)
                    3'b000: begin
                        $display("Current balance: %0d", balance);
                        next_state = EJECT_CARD;
                    end

                    3'b001: begin
                        if (balance - amount >= MIN_BAL) begin
                            temp_balance = balance - amount;
                            $display("Withdrawal successful. Amount: %0d", amount);
                            next_state = UPDATE_ACCOUNT;
                        end else begin
                            $display("Insufficient balance or below minimum balance!");
                            next_state = EJECT_CARD;
                        end
                    end

                    3'b010: begin
                        temp_balance = balance + amount;
                        $display("Deposit successful. Amount: %0d", amount);
                        next_state = UPDATE_ACCOUNT;
                    end

                    default: begin
                        $display("Invalid option selected!");
                        next_state = EJECT_CARD;
                    end
                endcase
            end

            // -------------------------
            UPDATE_ACCOUNT: begin
                balance = temp_balance;
                $display("Updated balance: %0d", balance);
                next_state = EJECT_CARD;
            end

            // -------------------------
            EJECT_CARD: begin
                $display("Please take your card.");
                $display("Thank you for using our ATM. Goodbye!\n");
                next_state = IDLE;
            end
        endcase
    end
endmodule