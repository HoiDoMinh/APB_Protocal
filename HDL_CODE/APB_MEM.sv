
// Code your design here
module APB_MEM(
  //input signal
  input Pclk,
  input Prst,
  input [4:0] Paddr,
  input Pselx,
  input Penable,
  input Pwrite,
  input [31:0] Pwdata,
  //output signal
  output reg Pready,
  output reg Pslverr,
  output reg [31:0] Prdata,
  output reg [31:0] temp
);

  //mem declaration 
  reg [31:0] mem [31:0];

  //state declaration
  parameter [1:0] idle   = 2'b00;
  parameter [1:0] setup  = 2'b01;
  parameter [1:0] access = 2'b10;
                  
  reg [1:0] present_state, next_state;
  
  // State register
  always @(posedge Pclk or negedge Prst) begin
    if (Prst == 0) begin
      present_state <= idle;
      next_state    <= idle;  
    end else begin
      present_state <= next_state;
    end
  end
  
 
  always @(*) begin
    case (present_state) 
      idle : begin
        next_state = setup;
      end 
      
      setup: begin
        if (Pselx) begin //Pselx = 1 
          next_state = access;
        end else begin
          next_state = idle;
        end
      end 
      
      access: begin
       	Pready = 1;
        if(Penable && Pwrite) begin
          if(Paddr > 31) Pslverr =1;
          else begin
            mem[Paddr] = Pwdata;
            temp = mem[Paddr];
            Pslverr = 0;
          end

        end else if(Penable && Pwrite ==0) begin
          Prdata = mem[Paddr];

        end else if(!Penable) begin
          next_state = setup;
        end
        
      end
      default : next_state = idle;
    endcase
  end

endmodule

