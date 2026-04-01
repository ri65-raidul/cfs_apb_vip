`ifndef CFS_APB_ITEM_BASE_SV
  `define CFS_APB_ITEM_BASE_SV

  class cfs_apb_item_base extends uvm_object;

    rand cfs_apb_dir  dir;
    rand cfs_apb_addr addr;
    rand cfs_apb_data data;

    `uvm_object_utils_begin(cfs_apb_item_base)
      `uvm_field_enum(cfs_apb_dir, dir, UVM_ALL_ON)
      `uvm_field_int(addr, UVM_ALL_ON)
      `uvm_field_int(data, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "");
      super.new(name);
    endfunction

    virtual function string convert2string();
      return $sformatf("dir: %0s, addr: %0x", dir.name(), addr);
    endfunction

  endclass

`endif
