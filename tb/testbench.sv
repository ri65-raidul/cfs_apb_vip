`include "cfs_algn_test_pkg.sv"

module testbench();
  
  import uvm_pkg::*;
  import cfs_algn_test_pkg::*;
  
  // Generating the clock
  reg clk;
  
  initial begin
    clk = 0;
    
    forever begin
      clk = #5ns ~clk;
    end
   
  end
  
  // Instance of the APB interface
  cfs_apb_if apb_if(
    .pclk(clk)
  );
  
  
  // Generating the reset signal
  initial begin
    apb_if.preset_n = 1;
    #6ns;
    apb_if.preset_n = 0;
    #30ns;
    apb_if.preset_n = 1;
  end
  
  // Begin of the UVM
  
  initial begin
    
    // Generating the waveforms
    $dumpfile("dump.vcd");
    $dumpvars;
    
    // Connecting the interface to the database
    uvm_config_db#(virtual cfs_apb_if)::set(null, "uvm_test_top.env.apb_agent", "vif", apb_if);
    
    run_test("");
  end
  
  
  // Instance of the dut
  cfs_aligner dut(
    .clk    (clk),
    .reset_n(apb_if.preset_n),
    
    .paddr  (apb_if.paddr),
    .pwrite (apb_if.pwrite),
    .psel   (apb_if.psel),
    .penable(apb_if.penable),
    .pwdata (apb_if.pwdata),
    .pready (apb_if.pready),
    .prdata (apb_if.prdata),
    .pslverr(apb_if.pslverr)
    
    
  );
  
endmodule