    // Класс окружения
    class axis_env extends uvm_env;
    
        `uvm_component_utils(axis_env)
        
        top_config top_cfg; // Топовая конфигурация
        
        axis_agent_config agent_cfg [string];
        
        axis_scrb env_scrb; // Scoreboard
        axis_predictor predictor; // Predictor
        
        axis_agent axis_agent_first_master; // Агенты
        axis_agent axis_agent_second_master;
        axis_agent axis_agent_slave;

        //axis_file_writer axis_writer;
        
        function new(string name = "axis_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction: new // Конструктор
        
        // Фаза создания
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            // Создание агентов
            axis_agent_first_master = axis_agent::type_id::create("axis_agent_first_master", this);
            axis_agent_second_master = axis_agent::type_id::create("axis_agent_second_master", this);
            axis_agent_slave = axis_agent::type_id::create("axis_agent_slave", this);
            // Получение конфигурации окружения
            if (!uvm_config_db #(top_config)::get(this, "", "config", top_cfg)) begin
                `uvm_fatal({get_full_name(), "CFG_ERROR"}, "Configuration not found")
            end
            // Присваивание конректной конфигурации агента конфигурации из окружения
            agent_cfg ["first_master_agent_cfg"] = top_cfg.master_agent_config_1;
            agent_cfg ["second_master_agent_cfg"] = top_cfg.master_agent_config_2;
            agent_cfg ["slave_agent_cfg"] = top_cfg.slave_agent_config;
            
            axis_agent_first_master.agent_config = top_cfg.master_agent_config_1;
            axis_agent_second_master.agent_config = top_cfg.master_agent_config_2;
            axis_agent_slave.agent_config = top_cfg.slave_agent_config;
            // Если есть флаг создаем скорборду и предсказатель
            if (top_cfg.has_scoreboard) begin
                env_scrb = axis_scrb::type_id::create("env_scrb", this);
                predictor = axis_predictor::type_id::create("predictor", this);
            end
        endfunction: build_phase
        
        // Связующая фаза
        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            if (top_cfg.has_scoreboard) begin
                //Связь между аналитическим портом монитора во входном агенте сумматора и портом предсказателя
                // для обоих входных мониторов
                axis_agent_first_master.port_axis.connect(predictor.axis_result_in_1.analysis_export);
                axis_agent_second_master.port_axis.connect(predictor.axis_result_in_2.analysis_export);
                // Связь между выходом предсказателя после суммирования внутри с одним 
                // из двух входов скорборды. Второй вход скорборды соединен с
                // аналитическим портом внутри монитора выходного агента
                predictor.axis_result_out.connect(env_scrb.axis_received);
                axis_agent_slave.port_axis.connect(env_scrb.axis_exepcted);
            end
            /*if (top_cfg.has_file_writer) begin
                axis_agent_first_master.port_axis.connect(axis_writer.file_imp_master_1);
                //axis_agent_second_master.port_axis.connect(axis_writer.file_imp_master_2);
                //axis_agent_slave.port_axis.connect(axis_writer.file_imp_slave);
            end*/
        endfunction: connect_phase
    
    endclass: axis_env