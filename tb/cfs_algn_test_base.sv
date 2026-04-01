`ifndef CFS_ALGN_TEST_BASE_SV
  `define CFS_ALGN_TEST_BASE_SV

  class cfs_algn_test_base extends uvm_test;
    
    // Instance of the environment
    cfs_algn_env env;
    
    // Macros
    `uvm_component_utils(cfs_algn_test_base)
    
    // Constructor - Mandatory
    function new(string name = "", uvm_component parent);
      super.new(name, parent);
    endfunction
    
    // Build Phase
    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      
      env = cfs_algn_env::type_id::create("env", this);
    endfunction
    
  endclass

`endif