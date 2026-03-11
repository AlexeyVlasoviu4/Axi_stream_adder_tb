    //Класс монитора, который собирает данные согласно логике работы тестируемого компонента
    class axis_monitor extends uvm_monitor;
        // Регистрация в фабрике
        `uvm_component_utils(axis_monitor)
        
        bit checks_enable = 1'b1;
        bit coverage_enable = 1'b1;
        virtual inf_adder vif;
        axis_item monitor_item; // Указатель транзакций
        uvm_analysis_port #(axis_item) axis_ap; // Аналитический порт
        axis_agent_config monitor_cfg;
        int file_handle_1;
        int file_handle_2;
        uvm_event coverage_complete;
        
        // Группа функционального покрытия
        covergroup collect_axis_stream ();
            option.per_instance = 1; //каждый экземпляр монитора собирает собственные данные покрытия.
            
            s_axis_tvalid: coverpoint vif.tvalid {
            
                bins tvalid_cp1[] = (0 => 1);
                bins tvalid_cp2[] = (1 => 0);
                bins tvalid_cp3 = {1'b1};
                bins tvalid_cp4 = {1'b0};
            }

            s_axis_tready: coverpoint vif.tready {
            
                bins tready_cp1[] = (0 => 1);
                bins tready_cp2[] = (1 => 0);
                bins tready_cp3 = {1'b1};
                bins tready_cp4 = {1'b0};
            }

            axis_tvalid_tready: coverpoint {vif.tvalid, vif.tready} {
            
                bins wait_tvalid = (2'b00 => 2'b10);
                bins wait_tready = (2'b00 => 2'b01);
                bins wait_all   = (2'b00 => 2'b11);
            }

            axis_cg: cross s_axis_tvalid, s_axis_tready;

        endgroup: collect_axis_stream

        // Конструктор
        function new(string name = "axis_monitor", uvm_component parent = null);
            super.new(name, parent);
            collect_axis_stream = new();
            collect_axis_stream.set_inst_name({get_full_name(), ".collect_axis_stream"});
        endfunction: new
        
        virtual function void build_phase(uvm_phase phase); // Фаза создания
            super.build_phase(phase);
            axis_ap = new("axis_ap", this);
            file_handle_1 = $fopen("output_monitor_master.txt", "w");
            file_handle_2 = $fopen("output_monitor_slave.txt", "w");
            if (file_handle_1 == 0 || file_handle_2 == 0) begin
                `uvm_error("FILE_OPEN_ERROR", "Не удалось открыть файлы для записи")
            end
        endfunction: build_phase
        
        virtual task run_phase(uvm_phase phase); // Фаза запуска
            super.run_phase(phase);
            fork
                collect_transactions();
                perform_transfer_coverage();
            join
        endtask: run_phase

        virtual function void final_phase(uvm_phase phase);
            super.final_phase(phase);
            $fclose(file_handle_1);
            $fclose(file_handle_2);
        endfunction: final_phase
    
        virtual task collect_transactions();
            forever begin
                @(posedge vif.aresetn);
                wait (vif.aresetn);
                fork
                    forever begin
                    // Каждый такт при успешном рукопожатии создаем транзакцию указанного типа
                    // и записываем данные с виртуального интерфейса в экземпляр транзакции 
                    // и затем отправялем ее в аналитический порт
                        monitor_item = axis_item::type_id::create("monitor_item", this);
                        foreach (monitor_item.axis_tdata[i]) begin
                            do begin
                                @(posedge vif.aclk);
                            end
                            while (!(vif.tready && vif.tvalid));
                            monitor_item.axis_tdata[i] = vif.tdata;
                            case(monitor_cfg.mode)
                                axis_agent_config:: e_master_name: begin
                                    $fdisplay(
                                        file_handle_1, 
                                        "Данные захваченные master-монитором #1 в момент времени [%0t]  = %0h", 
                                        $time(), 
                                        monitor_item.axis_tdata[i]
                                    );
                                end
                                axis_agent_config:: e_slave_name: begin
                                    $fdisplay(
                                        file_handle_2, 
                                        "Данные захваченные slave-монитором в момент времени [%0t]  = %0h", 
                                        $time(), 
                                        monitor_item.axis_tdata[i]
                                    );
                                end
                                default: `uvm_fatal("CFG_ERROR", "Unsupported agent mode!") 
                            endcase
                        end
                        if (checks_enable) begin
                            checks_transactions();
                        end
                        axis_ap.write(monitor_item);
                    end
                    @(negedge vif.aresetn);
                join_none
                wait (!vif.aresetn);
                disable fork;
            end
        endtask: collect_transactions
        
        virtual function void checks_transactions();
            // Проверка на длину массива
            check_transfer_size();

            check_delay_tvalid();
            
            check_delay_tready();

            //check_delay_size();

            //check_delay_range();

            // Проверка на совпадение длины задержки между соседними словами
            foreach (monitor_item.delay[i]) begin
                if ((monitor_item.delay[i] < monitor_cfg.delay_array_min || 
                    monitor_item.delay[i] > monitor_cfg.delay_array_max)
                ) begin
                    `uvm_fatal(
                        {get_full_name(), " MONITOR CHECKER "}, 
                        $sformatf(
                            "Delay size %0d out of range [%0d:%0d]", 
                            monitor_item.delay.size(), 
                            monitor_cfg.delay_array_min, 
                            monitor_cfg.delay_array_max
                        )
                    )
                end
            end
        endfunction: checks_transactions

        function void check_transfer_size();
            if (($size(monitor_item.axis_tdata) < monitor_cfg.beat_min) ||
                ($size(monitor_item.axis_tdata) > monitor_cfg.beat_max)
            ) begin
                `uvm_fatal(
                    {get_full_name(), " MONITOR CHECKER "}, 
                    $sformatf(
                        "Transaction size %0d out of range [%0d:%0d]", 
                        $size(monitor_item.axis_tdata), 
                        monitor_cfg.beat_min, 
                        monitor_cfg.beat_max
                    )
                )
            end
        endfunction: check_transfer_size

        function void check_delay_tvalid();
            if (
                monitor_item.delay_tvalid < monitor_cfg.master_delay_min ||
                monitor_item.delay_tvalid > monitor_cfg.master_delay_max
            ) begin
                `uvm_fatal(
                    {get_full_name(), " MONITOR CHECKER "}, 
                        $sformatf(
                        "tvalid delay %0d out of range [%0d:%0d]", 
                        monitor_item.delay_tvalid, 
                        monitor_cfg.master_delay_min, 
                        monitor_cfg.master_delay_max
                    )
                )
            end
        endfunction: check_delay_tvalid

        function void check_delay_tready();
            if (
                monitor_item.delay_tready < monitor_cfg.slave_delay_min ||
                monitor_item.delay_tready > monitor_cfg.slave_delay_max
            ) begin
                `uvm_fatal(
                    {get_full_name(), " MONITOR CHECKER "}, 
                    $sformatf(
                        "tready delay %0d out of range [%0d:%0d]", 
                        monitor_item.delay_tready, 
                        monitor_cfg.slave_delay_min, 
                        monitor_cfg.slave_delay_max
                    )
                )
            end
        endfunction: check_delay_tready

        /*function void check_delay_range();
            check_delay_range : assert (
                monitor_item.delay <= monitor_cfg.delay_array_min ||
                monitor_item.delay >= monitor_cfg.delay_array_max
            ) else begin
                `uvm_fatal(
                    {get_full_name(), " MONITOR CHECKER "}, 
                    $sformatf(
                        "Size delay %0d out of range [%0d:%0d]", 
                        monitor_item.delay, 
                        monitor_cfg.delay_array_min, 
                        monitor_cfg.delay_array_max
                    )
                )
            end
        endfunction: check_delay_range*/

        /*function void check_delay_size();
            if (monitor_item.delay.size() != ($size(monitor_item.axis_tdata) - 1)) begin
                `uvm_fatal(
                    {get_full_name(), " MONITOR CHECKER "}, 
                    $sformatf(
                        "Delay = %0d is not equality axis_tdata size - 1 = %0d", 
                        monitor_item.delay.size(), 
                        $size(monitor_item.axis_tdata) - 1
                    )
                )
            end
        endfunction: check_delay_size*/

        virtual task perform_transfer_coverage();
            forever begin
                @(posedge vif.aclk);
                if (coverage_enable) begin
                    collect_axis_stream.sample();
                end
            end
        endtask: perform_transfer_coverage

        function real get_cg();
            return collect_axis_stream.get_coverage();
        endfunction: get_cg
    
    endclass: axis_monitor