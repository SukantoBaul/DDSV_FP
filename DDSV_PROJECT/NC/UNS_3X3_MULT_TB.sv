
`timescale 1ns / 1ps
module UNS_3X3_MULT_tb;
	// Internal signal declarations:
	reg SYS_CLOCK;
	reg GO;
	reg FSM_ARESET;
	wire R2_LT_B_1;
	logic [2 : 0] P_STATE, N_STATE;
	logic START;
	logic LOAD_A_REG;
	logic [2 : 0] A;
	logic [2 : 0] A_REG;
	logic LOAD_B_REG;
	logic [2 : 0] B;
	logic [2 : 0] B_REG, B_1;
	logic [2 : 0] ALU_OUT; 
	logic LOAD_R1_REG;
	logic [5 : 0] R1_REG;
	logic LOAD_R2_REG;
	logic [5 : 0] R2_REG;
	logic LOAD_F_REG;
	wire [5:0] F_REG;
	// Hierarchical references to view internal signals directly in simulation:
	assign START = UNS_3X3_MULT_tb.UUT.FSM.START; 
	assign A_REG = UNS_3X3_MULT_tb.UUT.DP.A_REG; 
	assign B_REG = UNS_3X3_MULT_tb.UUT.DP.B_REG;
	assign B_1 = UNS_3X3_MULT_tb.UUT.DP.B_1;
	assign R1_REG = UNS_3X3_MULT_tb.UUT.DP.R1_REG;
	assign R2_REG = UNS_3X3_MULT_tb.UUT.DP.R2_REG;
	assign LOAD_A_REG = UNS_3X3_MULT_tb.UUT.LOAD_A_REG;
	assign LOAD_B_REG = UNS_3X3_MULT_tb.UUT.LOAD_B_REG;
	assign LOAD_R1_REG = UNS_3X3_MULT_tb.UUT.LOAD_R1_REG;
	assign LOAD_R2_REG = UNS_3X3_MULT_tb.UUT.LOAD_R2_REG;
	assign LOAD_F_REG = UNS_3X3_MULT_tb.UUT.LOAD_F_REG;	
	assign ALU_OUT = UNS_3X3_MULT_tb.UUT.DP.ALU_OUT;
	assign P_STATE = UNS_3X3_MULT_tb.UUT.FSM.P_STATE;
	assign N_STATE = UNS_3X3_MULT_tb.UUT.FSM.N_STATE;
	// Unit Under Test port map
	UNS_3X3_MULT UUT (
		.SYS_CLOCK(SYS_CLOCK),
		.FSM_ARESET(FSM_ARESET),
		.GO(GO),
		.A(A),
		.B(B),
		.F_REG(F_REG),
		.R2_LT_B_1(R2_LT_B_1));
time CLOCK_PERIOD = 100ns;
	initial 
		begin : CLOCK_GENERATOR
		SYS_CLOCK = '0;
		forever 
		begin	
		#(CLOCK_PERIOD/2);
		SYS_CLOCK = ~ SYS_CLOCK;			
		end			
	end : CLOCK_GENERATOR
	initial 
		begin : ARESET_GENERATOR
		FSM_ARESET = '0;
		fork
			#3000ns FSM_ARESET = '1;	
			#3020ns FSM_ARESET = '0;	
		join
	end : ARESET_GENERATOR
	initial 
	begin : NUMBER_GENERATOR
	    A = 3'd7;
	    B = 3'd0;        
	    GO = 1'b0; // Initialize GO to 0
	    forever
	    begin    
	        @ (negedge SYS_CLOCK); // Trigger on falling edge
	        if (START) // Check if in START state
	        begin    
	            GO = 1'b1; // Activate GO
	            // Generate new values for A and B
	            A = { A[1:0],  (A[2] ^ A[0]) };
	            B = B + 1;
	        end
	    end
	end
	time RUN_TIME = 24000ns;
	initial 
	begin : SIMULATION_CONTROL 			
		#RUN_TIME;
		$finish;	
	end : SIMULATION_CONTROL
endmodule : UNS_3X3_MULT_tb