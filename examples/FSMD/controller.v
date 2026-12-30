// controller of the accumulator in examples/FSMD
module ctrl (
	input  wire clk,
	input  wire rst,
	input  wire start,
	input  wire eq,
	output reg  en,
	output reg  sel
);
	localparam [1:0] IDLE = 2'd0, RUN = 2'd1, DONE = 2'd2;
	reg [1:0] state, next;

	always @(posedge clk)
		if (rst) state <= IDLE;
		else     state <= next;

	always @* begin
		next = state;
		en   = 1'b0;
		sel  = 1'b0;
		case (state)
			IDLE: begin
				en = 1'b1;
				if (start) next = RUN;
			end
			RUN: begin
				if (eq) next = DONE;
				else begin en = 1'b1; sel = 1'b1; end
			end
			DONE: if (!start) next = IDLE;
			default: next = IDLE;
		endcase
	end
endmodule
