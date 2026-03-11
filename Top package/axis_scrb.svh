    // Класс scoreboard
    class axis_scrb extends uvm_component;
    
        `uvm_component_utils(axis_scrb) // Регистрация в фабрике
        
        // Объявляем аналитические экспортные порты
        // с типом указанной транзакции
        uvm_analysis_export #(axis_item) axis_received;
        uvm_analysis_export #(axis_item) axis_exepcted;
        
        // FIFO для сбора данных из предсказателя и фактического значения
        uvm_tlm_analysis_fifo #(axis_item) received_fifo;
        uvm_tlm_analysis_fifo #(axis_item) exepcted_fifo;
        
        // Переменные для подсчета статистики
        int all_tests;
        int match_result;
        
        function new(string name = "axis_scrb", uvm_component parent = null);
            super.new(name, parent);
        endfunction: new // Констурктор класса
        
        virtual function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            // Создаем эти порты
            axis_received = new("axis_received", this);
            axis_exepcted = new("axis_exepcted", this);
            received_fifo = new("received_fifo", this);
            exepcted_fifo = new("exepcted_fifo", this);
        endfunction: build_phase
        
        // Присваивание порта для сбора данных с очередью внутри scorboard 
        // с одной стороны с фактических данных(выход сумматора), с другой
        // с формированных данных (предсказатель)
        virtual function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            axis_received.connect(received_fifo.analysis_export);
            axis_exepcted.connect(exepcted_fifo.analysis_export);
        endfunction: connect_phase
        
        // Фаза запуска, в которой идет сравнение фактических данных, с полученными
        // и считается результат
        task run_phase(uvm_phase phase);
            axis_item predictor_item;
            axis_item actual_item;
            forever begin
                received_fifo.get(predictor_item);
                exepcted_fifo.get(actual_item);
                foreach (predictor_item.axis_tdata[i]) begin
                    all_tests++;
                    if (!predictor_item.compare(actual_item)) begin
                        `uvm_error("SCOREBOARD", $sformatf("Mismatch! Pred: %s Actual: %s",
                            actual_item.convert2string(), predictor_item.convert2string()
                        ))
                    end else begin
                        match_result++;
                    end
                end
            end
        endtask: run_phase
        
        virtual function void final_phase(uvm_phase phase);
            super.final_phase(phase);
            my_summarize_test_results();
        endfunction: final_phase

        function void my_summarize_test_results();
            real total;
            total = (match_result * 1.0 / all_tests) * 100;
            `uvm_info("AXIS_RESULT", $sformatf(
                "TOTAL TESTS = %2d, TOTAL MATCHES = %2d Statistic = %0.2f%%", 
                all_tests, 
                match_result, 
                total
            ), UVM_MEDIUM)
        endfunction: my_summarize_test_results
    
    endclass: axis_scrb