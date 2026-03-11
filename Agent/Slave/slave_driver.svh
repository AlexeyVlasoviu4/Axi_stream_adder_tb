    // Класс драйвера, который направляет сигналы
    class slave_driver extends uvm_driver #(axis_item);
    
        `uvm_component_utils(slave_driver) // Регистрация в фабрике
        
        typedef axis_agent_config::input_mode_type input_mode_type;
        input_mode_type mode;
        
        virtual inf_adder vif; // Виртуальный интерфесы для связью со проектом
        axis_item driver_item; // Указатель транзакций
        int file_handle;
        
        function new(string name = "slave_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction: new
        
        virtual function void build_phase(uvm_phase phase); // Фаза создания
            super.build_phase(phase);
            file_handle = $fopen("output_driver_slave.txt", "w");
            if (file_handle == 0) begin
                `uvm_error("FILE_OPEN_ERROR", "Не удалось открыть файлы для записи")
            end
        endfunction: build_phase
        
        virtual task run_phase(uvm_phase phase); // Фаза запуска
            super.run_phase(phase);
            forever begin
                @(posedge vif.aresetn);
                seq_item_port.get_next_item(driver_item);
                wait (vif.aresetn);
                forever begin
                    fork
                        forever begin
                        // Каждый такт создаем новую транзакцию созданного ранее типа и
                        // записываем в нее сигналы, пришедшие из интерфейса
                        drive_item(driver_item);
                        // После записи отправляем сигнал завершения
                        end
                    join_none
                    wait (!vif.aresetn);
                    disable fork;
                    wait (vif.aresetn);
                end
                seq_item_port.item_done();
            end
        endtask: run_phase
        
        // Работы драйвера в зависимости от режима (MASTER, SLAVE)
        task drive_item(input axis_item item);
            foreach (item.axis_tdata[i]) begin
                repeat (item.delay_tready) @(posedge vif.aclk);
                vif.tready <= 1'b1;
                @(posedge vif.aclk);
                vif.tready <= 1'b0;
            end
            file_writer(item);
        endtask: drive_item

        protected virtual function void file_writer(input axis_item file_item);
            string data_str;
            string log_str;

            data_str = $sformatf("размер задержки данных = %0d", (file_item.delay_tvalid));
            log_str = $sformatf("Время: [%0t] Данные: %s",$time(), data_str);
            $fdisplay(file_handle, log_str);
            
        endfunction: file_writer

        virtual function void final_phase(uvm_phase phase);
            super.final_phase(phase);
            $fclose(file_handle);
        endfunction: final_phase
    
    endclass: slave_driver