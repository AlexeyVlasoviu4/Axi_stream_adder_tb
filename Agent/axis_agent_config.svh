    // Класс конфигурации агента
    class axis_agent_config extends uvm_object;
    
        `uvm_object_utils(axis_agent_config) // Регистрация в фабрике
        
        int file_handle;

        virtual inf_adder vif;
        // режим работы драйвера: лиюо MASTER, либо SLAVE
        typedef enum { e_master_name, e_slave_name } input_mode_type;
        input_mode_type mode = e_master_name;
        
        uvm_active_passive_enum is_active = UVM_ACTIVE; // Режим работы агента
        bit coverage_enable;
        bit checks_enable;
        
        int word_width = 16;

        int beat_min = 1; // Минимальная длина массива данных
        int beat_max = 4096; // Максимальная длина массива данных

        int min_lenght = 16'h1000; // Минимальное значение вектора данных
        int max_lenght = 16'hFFFF; // Максимальное значение вектора данных

        int master_delay_min = 0; // Минимальная задержка между активацией сигнала валидности
        int master_delay_max = 15; // Максимальная задержка между активацией сигнала валидности

        int slave_delay_min = 0; // Минимальная задержка между активацией сигнала готовности
        int slave_delay_max = 15; // Максимальная задержка между активацией сигнала готовности

        int delay_array_min = 0; // Минимальное значение длины задержки между словами
        int delay_array_max = 20; // Максимальное значение длины задержки между словами
        
        // Конструктор конфигурации
        function new(string name = "axis_agent_config");
            super.new(name);
            file_handle = $fopen("output_cgf.txt", "w");
            if (file_handle == 0) begin
                `uvm_error("FILE_OPEN_ERROR", "Не удалось открыть файлы для записи")
            end
        endfunction: new

        function void post_randomize();
            string str_cfg;
            string str_out_cfg;
            str_cfg = {str_cfg, $sformatf(
                "Минимальная длина массива данных = %1d\n", beat_min
            )};
            str_cfg = {str_cfg, $sformatf(
                "Максимальная длина массива данных = %4d\n", beat_max
            )};
            str_cfg = {str_cfg, $sformatf(
                "Минимальное значение вектора данных = 0x%4h\n", min_lenght
            )};
            str_cfg = {str_cfg, $sformatf(
                "Максимальное значение вектора данных = 0x%4h\n", max_lenght
            )};
            str_cfg = {str_cfg, $sformatf(
                "Минимальная задержка между активацией сигнала валидности = %1d\n", master_delay_min
            )};
            str_cfg = {str_cfg, $sformatf(
                "Максимальная задержка между активацией сигнала валидности = %2d\n", master_delay_max
            )};
            str_cfg = {str_cfg, $sformatf(
                "Минимальная задержка между активацией сигнала готовности = %1d\n", slave_delay_min
            )};
            str_cfg = {str_cfg, $sformatf(
                "Максимальная задержка между активацией сигнала готовности = %2d\n", slave_delay_max
            )};
            str_cfg = {str_cfg, $sformatf(
                "Минимальное значение длины задержки между словами = %1d\n", delay_array_min
            )};
            str_cfg = {str_cfg, $sformatf(
                "Максимальное значение длины задержки между словами = %2d\n", delay_array_max
            )};
            str_out_cfg = $sformatf("Значения конфигурации:\n%s", str_cfg);
            $fdisplay(file_handle, str_out_cfg);
            $fclose(file_handle);
        endfunction: post_randomize
        
    endclass: axis_agent_config