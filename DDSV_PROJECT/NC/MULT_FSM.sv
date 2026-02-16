extern module MULT_FSM (
	input logic SYS_CLOCK,
	input logic FSM_ARESET,
	input logic GO,
	input logic R2_LT_B_1,
	input logic [2 : 0] A,
	input logic [2 : 0] B,
	output logic MUX_IN1_CONT,
	output logic MUX_IN2_CONT,
	output logic [1:0] ALU_CONT,
	output logic LOAD_A_REG,
	output logic LOAD_B_REG,
	output logic LOAD_R1_REG,
	output logic LOAD_R2_REG,
	output logic LOAD_F_REG,
	output logic START);

module MULT_FSM (.*);	
	
	logic [1 : 0] P_STATE, N_STATE;
	
	always_comb
	begin : NEXT_STATE_AND_OUTPUT_LOGIC
		begin : NEXT_STATE_LOGIC
	N_STATE = 'x; 	
	case (P_STATE)		
	2'b00: begin 				
		if (!GO) 
			begin
			N_STATE = 2'b00;
			end
		else 
			begin
				if	(A==0 || B==0)
					begin
						N_STATE=2'b11;
					end
				else
					begin
					N_STATE = 2'b01;
					end
			end
		end		 
	2'b01: N_STATE = 2'b10;
	2'b10: begin 
				if (R2_LT_B_1) N_STATE = 2'b01;
				else N_STATE = 2'b11;
			end
	2'b11: N_STATE = 2'b00;
	default: N_STATE = '0;	
	endcase		
	end : NEXT_STATE_LOGIC	
		
	begin : OUTPUT_LOGIC	
	{LOAD_R1_REG, LOAD_R2_REG, ALU_CONT, LOAD_A_REG, LOAD_B_REG, MUX_IN1_CONT, MUX_IN2_CONT, LOAD_F_REG, START} = 0; 	
	case (P_STATE)
	2'b00: 	begin
				START = 1;
				if(GO) 
					begin
						if(A==0 || B==0)
							begin 
								ALU_CONT=2;
								LOAD_R1_REG=1;
							end
						else
							begin 
								LOAD_A_REG=1;
					            LOAD_B_REG=1;
								ALU_CONT = 2;
					            LOAD_R2_REG=1;
								LOAD_R1_REG=1;
							end		
					end
				else
				begin
					LOAD_A_REG=0;
					LOAD_B_REG=0;
					LOAD_R2_REG=0;
					LOAD_R1_REG=0;
				end
			end		
	2'b01: 	begin
					ALU_CONT = 0;
					LOAD_R1_REG=1;
					MUX_IN1_CONT = 0;
					MUX_IN2_CONT = 0;
			end	
	2'b10: 	begin 
					MUX_IN2_CONT = 1;
					ALU_CONT = 1;
					LOAD_R2_REG = 1;
					LOAD_R1_REG = 0;
	        end	
	2'b11: begin 
					LOAD_F_REG = 1;
			end		  	
	default: ;	
	endcase		
	end : OUTPUT_LOGIC	 
	
	end : NEXT_STATE_AND_OUTPUT_LOGIC 
	
	
	always_ff @ (posedge SYS_CLOCK,posedge FSM_ARESET)
	begin : PRESENT_STATE_REGISTER
		if (FSM_ARESET)
			P_STATE <= '0;
		else
			P_STATE <= N_STATE;		
	end : PRESENT_STATE_REGISTER
	
endmodule : MULT_FSM
