    //Класс агента, который объединяет в себе драйвер монитор и секвенсор
    class axis_agent extends uvm_agent;
    
        `uvm_component_utils(axis_agent)
        
        axis_agent_config agent_config; // Конфигурация агента
        
        sequencer_axis seqr_axis; // Секвенсор
        slave_driver slave_agent_driver; // Slave Драйвер
        master_driver master_agent_driver; // Master Драйвер
        axis_monitor agent_monitor; // Монитор
        
        uvm_analysis_port #(axis_item) port_axis; // Аналтитический порт
        
        function new(string name = "axis_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction: new
        
        virtual function void build_phase(uvm_phase phase);// Фаза создания
            super.build_phase(phase);
            // Создание драйвера, секвенсора, монитора соответственно
            port_axis = new("port_axis", this);
            agent_monitor = axis_monitor::type_id::create("agent_monitor", this);
            // Проверка на наличие конфигурации
            if (agent_config == null) begin
                `uvm_fatal("CFG_ERROR", "agent_config is not set!")
            end
            if (agent_config.is_active == UVM_ACTIVE) begin
                case(agent_config.mode)
                    axis_agent_config:: e_master_name: begin
                        master_agent_driver = master_driver::type_id::create("master_agent_driver", this);
                    end
                    axis_agent_config:: e_slave_name: begin
                        slave_agent_driver = slave_driver::type_id::create("slave_agent_driver", this);
                    end
                    default: `uvm_fatal("CFG_ERROR", "Unsupported agent mode!") 
                endcase
                seqr_axis = sequencer_axis::type_id::create("seqr_axis", this);
            end
            if (agent_config.coverage_enable) begin
            
            end
        endfunction: build_phase
        
        // Здесь соединяем порт передачи драйвера с портом последовательности
        virtual function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            // Коннект интерфейса с монитором всегда по умолчанию включен
            agent_monitor.vif = agent_config.vif;
            agent_monitor.axis_ap.connect(port_axis);
            agent_monitor.monitor_cfg = agent_config;
            
            // Соеднияем агент с драйвером и монитором
            if (agent_config.is_active == UVM_ACTIVE) begin
                case(agent_config.mode)
                    axis_agent_config:: e_master_name: begin
                        master_agent_driver.seq_item_port.connect(seqr_axis.seq_item_export);
                        master_agent_driver.vif = agent_config.vif;
                        master_agent_driver.driver_item.transaction_cfg = agent_config;
                        //master_agent_driver.driver_master_config = agent_config;
                    end
                    axis_agent_config:: e_slave_name: begin
                        slave_agent_driver.seq_item_port.connect(seqr_axis.seq_item_export);
                        slave_agent_driver.vif = agent_config.vif;
                        slave_agent_driver.driver_item.transaction_cfg = agent_config;
                        //slave_agent_driver.driver_slave_config = agent_config;
                    end
                endcase
                //axis_driver.rsp_port.connect(seqr_axis.rsp_export); // Двунаправленный порт
            end    
        endfunction: connect_phase
    
    endclass: axis_agent