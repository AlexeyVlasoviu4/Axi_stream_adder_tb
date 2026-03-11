`timescale 1ns / 1ps

`define DEF_PERIOD_CLK 10.0

module uvm_axis_adder_tb1


#(
int PAR_WDATA_BYTE = 2
);

bit aclk;
logic aresetn;

inf_adder m_vif_1 (aclk, aresetn);
inf_adder m_vif_2 (aclk, aresetn);
inf_adder s_vif (aclk, aresetn);

axis_adder_top #(
    .PAR_WDATA_BYTE(PAR_WDATA_BYTE)
) DUT (
    .aclk         (aclk),
    .aresetn      (aresetn),
    .s_axis_tdata ({m_vif_2.tdata, m_vif_1.tdata}),
    .s_axis_tvalid({m_vif_2.tvalid, m_vif_1.tvalid}),
    .s_axis_tready({m_vif_2.tready, m_vif_1.tready}),

    .m_axis_tdata (s_vif.tdata),
    .m_axis_tvalid(s_vif.tvalid),
    .m_axis_tready(s_vif.tready)
);

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import axis_adder_pkg::*;
    
    // Тактирование //
    initial begin
        aclk <= 0;
        forever begin
            #((`DEF_PERIOD_CLK / 2) * 1.0ns);
            aclk = ~aclk;
        end
    end
    
    // Сигнал сброса
    initial begin
        forever begin
            aresetn <= 1'b0;
            //repeat($urandom_range(5, 10)) @(posedge aclk);
            repeat(100) @(posedge aclk);
            aresetn <= 1'b1;
            repeat(202) @(posedge aclk);
        end
    end
    
    // Формат времени //      
    initial begin
		//! $t?meformat [ (Units, Precision, Suffix, MinFieIdwidth) ] ;
		//! $timeformat(-6, 3, " us", 2);
        $timeformat(-6, 3, "us", 1); // $timeformat(-6, -4, "ns", 1);
    end
    
    
    // Проброс виртуальных интерфейсов в базу данных uvm и запуск тестового класса
    initial begin
        top_config top_env_config;
        top_env_config = top_config::type_id::create("top_env_config");
        if (!top_env_config.randomize()) begin
            `uvm_fatal("TOP CFG", "Failed to randomize top-level configuartion object");
        end
        
        top_env_config.master_agent_config_1.vif = m_vif_1;
        top_env_config.master_agent_config_2.vif = m_vif_2;
        top_env_config.slave_agent_config.vif = s_vif;
        
        top_env_config.is_active = UVM_ACTIVE;
        top_env_config.enable_check = 1;
        top_env_config.enable_coverage = 1;
        top_env_config.has_scoreboard = 1;
        top_env_config.has_file_writer = 1;
        
        uvm_config_db #(top_config)::set(
            null,
            "*",
            "config",
            top_env_config
        );
        run_test();
    end

endmodule: uvm_axis_adder_tb1