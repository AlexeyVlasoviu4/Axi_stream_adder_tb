
    package axis_agent_pkg;
        // Глобальные импорты и макросы нужны в каждом пакете
        import uvm_pkg::*;
        `include "uvm_macros.svh"
        // Именно такая последовательность должна быть в агенте
        `include "axis_agent_config.svh"
        `include "axis_item.svh"
        `include "slave_driver.svh"
        `include "master_driver.svh"
        `include "axis_monitor.svh"
        typedef uvm_sequencer #(axis_item) sequencer_axis;
        `include "axis_agent.svh"
    
    endpackage: axis_agent_pkg