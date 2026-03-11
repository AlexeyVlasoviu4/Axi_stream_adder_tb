    // Класс предсказателя(gold reference), который формирует выходной результат 
    class axis_predictor extends uvm_component;
    
        `uvm_component_utils(axis_predictor) // Регистрация в фабрике
        
        // Аналитические порты FIFO
        uvm_tlm_analysis_fifo #(axis_item) axis_result_in_1;
        uvm_tlm_analysis_fifo #(axis_item) axis_result_in_2;
        
        // Аналитический порт
        uvm_analysis_port #(axis_item) axis_result_out;

        int file_handle;
        
        // Конструктор
        function new(string name = "axis_predictor", uvm_component parent = null);
            super.new(name, parent);
        endfunction: new
        
        // Фаза создания, где создаются аналитические порты
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            axis_result_in_1 = new("axis_result_in_1", this);
            axis_result_in_2 = new("axis_result_in_2", this);
            axis_result_out  = new("axis_result_out", this);
            file_handle = $fopen("output_predictor.txt", "w");
            if (file_handle == 0) begin
                `uvm_error("FILE_OPEN_ERROR", "Не удалось открыть файл для записи")
            end
        endfunction: build_phase
        
        task run_phase(uvm_phase phase);
            axis_item transaction_input_1; // 3 экземпляра транзакции для двух входов и выхода предсказателя
            axis_item transaction_input_2;
            axis_item transaction_output;
            forever begin
                // Одновременное получение из очередей в экземпляры
                fork
                    axis_result_in_1.get(transaction_input_1);
                    axis_result_in_2.get(transaction_input_2);
                join
                // Первоочердная проверка на размер неупакованного массива, после нее идет сложение и запись в выходную транзакцию
                if ($size(transaction_input_1.axis_tdata) != $size(transaction_input_2.axis_tdata)) begin
                    `uvm_error({get_full_name(), "PREDICTOR"}, $sformatf(
                        "First axis_tdata size array = %4h, Second axis_tdata size array = %4h", 
                        $size(transaction_input_1.axis_tdata),
                        $size(transaction_input_2.axis_tdata)
                    ))
                end
                transaction_output = axis_item::type_id::create("transaction_output");
                foreach (transaction_input_1.axis_tdata[i]) begin
                    transaction_output.axis_tdata[i] = transaction_input_1.axis_tdata[i] + transaction_input_2.axis_tdata[i];
                    $fdisplay(
                        file_handle, 
                        "Данные захваченные предсказателем в момент времени [%0t] для выходной трпнзакции  = %0h, первой транзакции = %0h, второй транзакции = %0h", 
                        $time(), 
                        transaction_output.axis_tdata[i],
                        transaction_input_1.axis_tdata[i],
                        transaction_input_2.axis_tdata[i]
                    );
                end
                axis_result_out.write(transaction_output);// Отправить полученную транзакцию в аналитический порт
            end
        endtask: run_phase

        virtual function void final_phase(uvm_phase phase);
            super.final_phase(phase);
            $fclose(file_handle);
        endfunction: final_phase
    
    endclass: axis_predictor