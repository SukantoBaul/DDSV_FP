extern module MULT_FSM (
	input logic SYS_CLOCK,
	input logic FSM_ARESET,
	input logic GO,
	input logic R2_LT_B,
	input logic [2:0] A,
	input logic [2:0] B,
	output logic MUX_IN1_CONT,
	output logic ALU_CONT,
	output logic SCLR,
	output logic INC,
	output logic LOAD_A_REG,
	output logic LOAD_B_REG,
	output logic LOAD_R1_REG,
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
						N_STATE=2'b10;
					end
				else
					begin
					N_STATE = 2'b01;
					end
			end
		end		 
	2'b01: begin 
				if (R2_LT_B) N_STATE = 2'b01;
				else N_STATE = 2'b10;
			end
	2'b10: N_STATE = 2'b00;	
	2'b11: N_STATE = 2'b00;
	default: N_STATE = '0;	
	endcase		
	end : NEXT_STATE_LOGIC	
		
	begin : OUTPUT_LOGIC	
	{LOAD_R1_REG, ALU_CONT, LOAD_A_REG, LOAD_B_REG, MUX_IN1_CONT, LOAD_F_REG, START,SCLR,INC} = 0; 	
	case (P_STATE)
	2'b00: 	begin
				START = 1;
				if(GO) 
					begin
						if(A==0 || B==0)
							begin 
								ALU_CONT=1;
								LOAD_R1_REG=1;
							end
						else
							begin 
								LOAD_A_REG=1;
					            LOAD_B_REG=1;
								SCLR=1;
								ALU_CONT=1;
								LOAD_R1_REG=1;
							end		
					end
				else
				begin
					LOAD_A_REG=0;
					LOAD_B_REG=0;
					SCLR=0;
					LOAD_R1_REG=0;
				end
			end		
	2'b01: 	begin
					MUX_IN1_CONT=0;
					ALU_CONT=0;
					LOAD_R1_REG=1;
					INC=1;
			end	
	2'b10: 	begin 
					LOAD_F_REG = 1;
	        end	
	2'b11:  ; 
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
