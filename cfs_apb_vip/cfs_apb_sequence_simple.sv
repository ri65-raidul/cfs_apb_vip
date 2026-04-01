`ifndef CFS_APB_SEQUENCE_SIMPLE_SV
  `define CFS_APB_SEQUENCE_SIMPLE_SV

  class cfs_apb_sequence_simple extends cfs_apb_sequence_base;

    cfs_apb_item_drv item;
    
    `uvm_object_utils(cfs_apb_sequence_simple)
    
    // CONSTRUCTOR
    function new (string name="");
      super.new(name);
      
      item = cfs_apb_item_drv::type_id::create("item");
    endfunction
    
    // BODY
    virtual task body();

      start_item(item);
      finish_item(item);
      
    endtask
    
  endclass

`endif
