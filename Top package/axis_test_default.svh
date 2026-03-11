    // Класс теста
    class axis_test_default extends uvm_test; // Наследуем класс из библиотеки UVM
    
        `uvm_component_utils(axis_test_default) //Регестрируем компонент в фабрике UVM
        
        axis_env axis_test_env; // Экземпляр окружения
        
        master_sequence gen_seq_master_1; // Экземпляры генераторов для мастеров и слейва
        master_sequence gen_seq_master_2;
        slave_sequence gen_seq_slave;
        
        function new(string name = "axis_test_default", uvm_component parent = null);
            super.new(name, parent);
        endfunction: new // Конструктор компонента
        
        virtual function void build_phase(uvm_phase phase); // Фаза создания
            super.build_phase(phase);
            // Создание окружения
            axis_test_env = axis_env::type_id::create("axis_test_env", this);
        endfunction: build_phase
        
        virtual task run_phase(uvm_phase phase); // Фаза запуска
            // Создание 3 отдельных генраторов для каждой из частей сумматора
            phase.raise_objection(this);
            gen_seq_master_1 = master_sequence::type_id::create("gen_seq_master_1");
            gen_seq_master_2 = master_sequence::type_id::create("gen_seq_master_2");
            gen_seq_slave = slave_sequence::type_id::create("gen_seq_slave");
            // Проверка на успешность рандомизации каждого из генераторов
            if (!gen_seq_master_1.randomize()) begin
                `uvm_fatal({get_full_name(), "FIRST SEQ"}, "Randomize failed")
            end
            if (!gen_seq_master_2.randomize()) begin
                `uvm_fatal({get_full_name(), "SECOND SEQ"}, "Randomize failed")
            end
            if (!gen_seq_slave.randomize()) begin
                `uvm_fatal({get_full_name(), "THIRD SEQ"}, "Randomize failed")
            end
            // Одновременный запуск всех трех последовательностей внутри агентов по иерархии вниз
            fork
                gen_seq_master_1.start(axis_test_env.axis_agent_first_master.seqr_axis);
                gen_seq_master_2.start(axis_test_env.axis_agent_second_master.seqr_axis);
                gen_seq_slave.start(axis_test_env.axis_agent_slave.seqr_axis);
                wait_coverage();
            join_any
            phase.drop_objection(this);
        endtask: run_phase

        task wait_coverage();
            real cov_1, cov_2, cov_3;
            forever begin
                #100ns;
                cov_1 = axis_test_env.axis_agent_first_master.agent_monitor.get_cg();
                cov_2 = axis_test_env.axis_agent_second_master.agent_monitor.get_cg();
                cov_3 = axis_test_env.axis_agent_slave.agent_monitor.get_cg();
                if ((cov_1 == 50.00) && (cov_2 == 50.00) && (cov_3 == 50.00)) begin
                    break;
                end
            end
        endtask: wait_coverage
    
    endclass: axis_test_default