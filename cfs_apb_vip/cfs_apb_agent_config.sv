`ifndef CFS_APB_AGENT_CONFIG_SV
  `define CFS_APB_AGENT_CONFIG_SV

  class cfs_apb_agent_config extends uvm_object;

    local cfs_apb_vif              vif;
    local uvm_active_passive_enum  active_passive = UVM_ACTIVE;

    `uvm_object_utils(cfs_apb_agent_config)

    function new(string name = "");
      super.new(name);
    endfunction

    function void set_vif(cfs_apb_vif vif);
      this.vif = vif;
    endfunction

    function cfs_apb_vif get_vif();
      return vif;
    endfunction

    function uvm_active_passive_enum get_active_passive();
      return active_passive;
    endfunction

  endclass

`endif
