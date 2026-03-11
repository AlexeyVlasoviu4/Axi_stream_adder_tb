
    package axis_adder_pkg;

        typedef enum { e_master_name, e_slave_name } input_mode_type;
    
        `include "uvm_macros.svh"
        import uvm_pkg::*;
        import axis_agent_pkg::*;
        
        //`include "axis_file_writer.svh" // Запись в файл
        `include "axis_predictor.svh" // Предсказатель
        `include "axis_scrb.svh" // Scoreboard
        `include "slave_sequence.svh" // Генератор последовательностей для слейва
        `include "master_sequence.svh" // Генератор последовательностей для мастера
        `include "top_config.svh" // Топовая конфигурация
        `include "axis_env.svh" // Окружение
        `include "axis_test_default.svh" // Тест
    
    endpackage: axis_adder_pkg   