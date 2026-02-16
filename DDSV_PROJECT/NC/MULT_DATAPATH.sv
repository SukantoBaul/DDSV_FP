
extern module MULT_DATAPATH (
	input logic SYS_CLOCK,	 
	input logic [2 : 0] A,
	input logic [2 : 0] B,
	input logic MUX_IN1_CONT,
	input logic MUX_IN2_CONT,
	input logic [1:0] ALU_CONT,
	input logic LOAD_A_REG,
	input logic LOAD_B_REG,
	input logic LOAD_R1_REG,
	input logic LOAD_R2_REG,
	input logic LOAD_F_REG,
	output logic [5 : 0] F_REG,
	output logic R2_LT_B_1  // Comparator output: 1 if R2_REG < B_REG, 0 otherwise
);
module MULT_DATAPATH (.*);
	logic [2 : 0] A_REG, B_REG, B_1;
	logic [5 : 0] R1_REG, R2_REG;
	logic [5 : 0] ALU_INP1, ALU_INP2, ALU_OUT;
	// Comparator output: 1 if R2_REG < B_REG, 0 otherwise	 
	
	// INPUT REGISTERS
	always_ff @ (posedge SYS_CLOCK)
	begin : INP_REGS
	    if (LOAD_A_REG)
			begin
	         A_REG <= A;	
			end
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
	    
	    if (LOAD_R2_REG)
	        R2_REG <= ALU_OUT;  // Increment counter
	end : ACCUM_REGS
	
	// OUTPUT REGISTER
	always_ff @(posedge SYS_CLOCK) 
	begin : OUT_REGS
	    if (LOAD_F_REG)
	        F_REG <= R1_REG;  // Final multiplication result
	end : OUT_REGS
	
	// MUXES
	always_comb 
	begin : MUXES
	    case (MUX_IN1_CONT)
	        1'b0:  ALU_INP1 = R1_REG;  // Accumulator
	        1'b1:  ALU_INP1 = A_REG;  // Counter
	        default: ALU_INP1 = '0;
	    endcase
	    
	    case (MUX_IN2_CONT)
	        1'b0:  ALU_INP2 = A_REG;   // Multiplicand for repeated addition
	        1'b1:  ALU_INP2 = R2_REG; // Increment for counter
	        default: ALU_INP2 = '0;
	    endcase
	end : MUXES
	
	// ALU
	always_comb 
	begin : ALU
	    case (ALU_CONT)
	        2'b00:  ALU_OUT = ALU_INP1 + ALU_INP2; // Addition for multiplication
	        2'b01:  ALU_OUT = ALU_INP2 + 1;        // Incrementing R2_REG
	        2'b10:  ALU_OUT = 0; // Pass 0
			2'b11:  ALU_OUT = 0; // Pass 0
			default: ALU_OUT = '0;
	    endcase
	end : ALU
	
	// SUBSTRACTOR: B to B-1
	always_comb begin: SUBSTRACTOR 	
		B_1 = B_REG-1;
	end: SUBSTRACTOR   
	
	// COMPARATOR: Check if R2_REG < B_REG
	always_comb begin : COMPARATOR
	    if (R2_REG < B_1)
	        R2_LT_B_1 = 1'b1;  // Continue addition
	    else
	        R2_LT_B_1 = 1'b0;  // Stop when R2_REG == B_REG
	end : COMPARATOR

endmodule : MULT_DATAPATH
