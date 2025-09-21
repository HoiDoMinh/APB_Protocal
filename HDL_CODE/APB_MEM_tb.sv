
// Fixed Testbench
module APB_MEM_tb;
  reg Pclk;
  reg Prst;
  reg [4:0] Paddr;
  reg Pselx;
  reg Penable;
  reg Pwrite;
  reg [31:0] Pwdata;  // Fixed: Changed from [4:0] to [31:0]
  
  //output signal
  wire Pready;
  wire Pslverr;
  wire [31:0] Prdata;
  wire [31:0] temp;
  
  // Store written data and address for verification
  reg [31:0] written_data;
  reg [4:0] written_addr;
  
  APB_MEM dut(
   .Pclk(Pclk),
   .Prst(Prst),
   .Paddr(Paddr),
   .Pselx(Pselx),
   .Penable(Penable),
   .Pwrite(Pwrite),
   .Pwdata(Pwdata),
   .Pready(Pready),
   .Pslverr(Pslverr),
   .Prdata(Prdata),
   .temp(temp)
  );
  
  initial Pclk = 0;
  always #10 Pclk = ~Pclk;
  
  //khoi tao
  task reset_and_initialization;
    begin
      Prst = 0;
      Paddr = 0;
      Pselx = 0;
      Penable = 0;
      Pwrite = 0;
      Pwdata = 0;
      
      #25 Prst = 1;
      @(posedge Pclk);
    end
  endtask
  
  //write task
  task write(input [4:0] addr, input [31:0] data);
    begin
      @(posedge Pclk);
      // Setup phase
      Pselx = 1;
      Pwrite = 1;
      Pwdata = data;
      Paddr = addr;
      Penable = 0;
      
      @(posedge Pclk);
      // Access phase
      Penable = 1;
      
      // Wait for Pready
      wait(Pready == 1);
      
      @(posedge Pclk);
      // End transaction
      Penable = 0;
      Pselx = 0;
      
      $display("WRITE: Address=%0d, Data=%0d (0x%h)", addr, data, data);
    end
  endtask
  
  //read task
  task read(input [4:0] addr);
    begin
      @(posedge Pclk);
      // Setup phase
      Pselx = 1;
      Pwrite = 0;
      Paddr = addr;  // Fixed: Set address for read
      Penable = 0;
      
      @(posedge Pclk);
      // Access phase
      Penable = 1;
      
      // Wait for Pready
      wait(Pready == 1);
      
      @(posedge Pclk);
      // End transaction
      Penable = 0;
      Pselx = 0;
      
      $display("READ:  Address=%0d, Data=%0d (0x%h)", addr, Prdata, Prdata);
    end
  endtask
  
  //read_write task
  task read_write_test;
    reg [31:0] test_data;
    reg [4:0] test_addr;
    begin
      repeat(3) begin
        test_data = $random;
        test_addr = $random % 32;  // Ensure address is within range
        
        $display("\n=== Test %0d ===", $time);
        write(test_addr, test_data);
        #20;  // Small delay
        read(test_addr);  // Read from same address
        #20;
      end
    end
  endtask
  
  initial begin
    $display("Starting APB Memory Test");
    reset_and_initialization;
    #50;
    
    read_write_test;
    
    #100; 
    $display("Test completed");
    $finish;
  end
  
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
  end
  
endmodule