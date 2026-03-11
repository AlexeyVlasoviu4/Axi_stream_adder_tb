    // Класс топовой конфигурации
    class top_config extends uvm_object;
    
        `uvm_object_utils(top_config) // Регистрация в фабрике
        
        // Экземпляры конфигураций агентов, которые можно рандомизировать при необходимости
        rand axis_agent_config master_agent_config_1;
        rand axis_agent_config master_agent_config_2;
        rand axis_agent_config slave_agent_config;
        
        uvm_active_passive_enum is_active = UVM_ACTIVE;
        bit enable_check = 1;
        bit enable_coverage = 1;
        bit has_file_writer = 1;
        bit has_scoreboard = 1;
    
        // Конструктор конфигурации
        function new(string name = "top_config");
            super.new(name);
            first_config_agent();
            second_config_agent();
            third_config_agent();
        endfunction: new
        
        // Конфигурация первого агента (мастера)
        function void first_config_agent();
            master_agent_config_1                 = axis_agent_config::type_id::create("master_agent_config_1");
            master_agent_config_1.is_active       = UVM_ACTIVE;
            master_agent_config_1.coverage_enable = 1;
            master_agent_config_1.checks_enable   = 1;
            master_agent_config_1.mode            = axis_agent_config::e_master_name;// Режим работы драйвера
        endfunction: first_config_agent
        
        // Конфигурация второго агента (мастера)
        function void second_config_agent();
            master_agent_config_2                 = axis_agent_config::type_id::create("master_agent_config_2");
            master_agent_config_2.is_active       = UVM_ACTIVE;
            master_agent_config_2.coverage_enable = 1;
            master_agent_config_2.checks_enable   = 1;
            master_agent_config_2.mode            = axis_agent_config::e_master_name;
        endfunction: second_config_agent
        
        // Конфигурация третьего агента (слейва)
        function void third_config_agent();
            slave_agent_config                 = axis_agent_config::type_id::create("slave_agent_config");
            slave_agent_config.is_active       = UVM_ACTIVE;
            slave_agent_config.coverage_enable = 1;
            slave_agent_config.checks_enable   = 1;
            slave_agent_config.mode            = axis_agent_config::e_slave_name;
        endfunction: third_config_agent
    
    endclass: top_config