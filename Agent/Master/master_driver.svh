    // Класс драйвера, который направляет сигналы
    class master_driver extends uvm_driver #(axis_item);
    
        `uvm_component_utils(master_driver) // Регистрация в фабрике
        
        typedef axis_agent_config::input_mode_type input_mode_type;
        input_mode_type mode;
        
        virtual inf_adder vif; // Виртуальный интерфесы для связью со проектом
        axis_item driver_item; // Указатель транзакций
        int file_handle;
            
        function new(string name = "master_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction: new
        
        virtual function void build_phase(uvm_phase phase); // Фаза создания
            super.build_phase(phase);
            file_handle = $fopen("output_driver_master.txt", "w");
            if (file_handle == 0) begin
                `uvm_error("FILE_OPEN_ERROR", "Не удалось открыть файлы для записи")
            end
        endfunction: build_phase
        
        virtual task run_phase(uvm_phase phase); // Фаза запуска
            super.run_phase(phase);
            forever begin
                // Каждый такт создаем новую транзакцию созданного ранее типа и
                // записываем в нее сигналы, пришедшие из интерфейса
                seq_item_port.get_next_item(driver_item);
                reset_master();
                wait (vif.aresetn);
                forever begin
                    fork
                        forever begin
                            drive_item(driver_item);
                        end
                    join_none
                    wait(!vif.aresetn);
                    disable fork;
                    reset_master();
                    wait(vif.aresetn);
                end
                // После записи отправляем сигнал завершения
                seq_item_port.item_done();
            end
        endtask: run_phase
        
        // Работы драйвера в зависимости от режима (MASTER, SLAVE)
        task drive_item(input axis_item item);
            foreach (item.axis_tdata[i]) begin
                repeat (item.delay_tvalid) @(posedge vif.aclk);
                vif.tvalid <= 1'b1;
                vif.tdata  <= item.axis_tdata[i];
                do begin
                    @(posedge vif.aclk);
                end
                while (!vif.tready);
                vif.tvalid <= 1'b0;
                if (i < $size(item.axis_tdata) - 1) begin
                    repeat (item.delay[i]) @(posedge vif.aclk);
                end

                /*$fdisplay(
                    file_handle, 
                    "Данные записанные master-драейвером в момент времени [%0t]  данные = %0h , задержка сигнала tvalid = %0d, задержка пакета = %0d", 
                    $time(), 
                    item.axis_tdata[i],
                    item.delay_tvalid,
                    item.delay[i]
                );*/
            end
            file_write(item);
        endtask: drive_item

        virtual task reset_master();
            vif.tvalid <= 1'b0;
        endtask: reset_master

        protected virtual function void file_write(axis_item v_item);
            string log_str;
            string data_str;
            string delay_tvalid;
            string delay; 

            data_str = $sformatf("размер массива данных = [%0d] ", $size(v_item.axis_tdata));
            foreach (v_item.axis_tdata[i]) begin
                data_str = {data_str, $sformatf("%0h, ", v_item.axis_tdata[i])};
            end

            delay_tvalid = $sformatf("Задержка сигнала валидности = %0d", v_item.delay_tvalid);

            delay = $sformatf("размер задержки = [%0d] ", v_item.delay.size());
            foreach (v_item.delay[i]) begin
                delay = {delay, $sformatf("%0d, ", v_item.delay[i])};
            end

            log_str = $sformatf("Время: [%0t] Данные: %s, %s, %s",$time(), data_str, delay_tvalid, delay);
            $fdisplay(file_handle, log_str);

        endfunction: file_write

        virtual function void final_phase(uvm_phase phase);
            super.final_phase(phase);
            $fclose(file_handle);
        endfunction: final_phase
    
    endclass: master_driver