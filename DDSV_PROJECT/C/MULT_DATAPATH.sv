extern module MULT_DATAPATH (
	input logic SYS_CLOCK,	 
	input logic [2 : 0] A,
	input logic [2 : 0] B,
	input logic MUX_IN1_CONT,
	input logic ALU_CONT,
	input logic SCLR,
	input logic INC,
	input logic LOAD_A_REG,
	input logic LOAD_B_REG,
	input logic LOAD_R1_REG,
	input logic LOAD_F_REG,
	output logic [5 : 0] F_REG,
	output logic R2_LT_B);// Comparator output: 1 if R2_REG < B_REG, 0 otherwise
module MULT_DATAPATH (.*);
	logic [2 : 0] A_REG,B_REG,Q1;
	logic [5 : 0] R1_REG;
	logic [5 : 0] ALU_INP1, ALU_INP2, ALU_OUT; 
	// INPUT REGISTERS
	always_ff @ (posedge SYS_CLOCK)
	begin : INP_REGS
	    if (LOAD_A_REG)
	        A_REG <= A;
	    if (LOAD_B_REG)
		begin
	        B_REG <= B;
		end
	end : INP_REGS
	// ACCUMULATOR/DATA REGISTERS
	always_ff @(posedge SYS_CLOCK) 
	begin : ACCUM_REGS
	    if (LOAD_R1_REG)
	        R1_REG <= ALU_OUT;  // Accumulate the sum	    
	end : ACCUM_REGS
	// OUTPUT REGISTER
	always_ff @(posedge SYS_CLOCK) 
	begin : OUT_REGS
	    if (LOAD_F_REG)
	        F_REG <= R1_REG;  // Final multiplication result
	end : OUT_REGS
	//ALU EXTERNAL COUNTER
	always_ff @(posedge SYS_CLOCK) 
		begin 
    	if (SCLR) 
        	Q1 <= 3'b001;  // Reset Q1 to one
    	else if (INC) 
        	Q1 <= Q1 + 1;	 
		else
			Q1 <= Q1;
		end
	// MUXES
	always_comb 
	begin : MUX
	    case (MUX_IN1_CONT)
	        1'b0:  ALU_INP1 = R1_REG;  // Accumulator
	        1'b1:  ALU_INP1 = A_REG;  // Counter
	        default: ALU_INP1 = '0;
	    endcase
	end : MUX
	// ALU
	always_comb 
	begin : ALU	 
		ALU_INP2 = A_REG;
	    case (ALU_CONT)
	        1'b0:  ALU_OUT = ALU_INP1 + ALU_INP2; // Addition for multiplication
	        1'b1:  ALU_OUT = 0;       
			default: ALU_OUT = '0;
	    endcase
	end : ALU
	// COMPARATOR: Check if R2_REG < B_REG
	always_comb begin : COMPARATOR
	    if (Q1 < B_REG)
	        R2_LT_B = 1'b1;  // Continue addition
	    else
	        R2_LT_B = 1'b0;  // Stop when Q1 == B_REG
	end : COMPARATOR
endmodule : MULT_DATAPATH
