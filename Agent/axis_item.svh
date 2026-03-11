    // Класс транзакций
    class axis_item extends uvm_sequence_item;
    
        `uvm_object_utils(axis_item) // Регистрация в фабрике

        static axis_agent_config transaction_cfg;
        
        rand bit [16 - 1 : 0] axis_tdata [10]; // Данные
        rand bit [(16/8) - 1 : 0] axis_tkeep [];
        rand bit [(16/8) - 1 : 0] axis_tstrb [];
        
        rand int delay_tvalid; // Задержка сигнала валидности
        rand int delay_tready; // Задержка сигнала готовности

        rand int delay[]; // массив задержки между словами

        /*constraint axis_tdata_size {
            //$size(axis_tdata) inside {[transaction_cfg.beat_min : transaction_cfg.beat_max]};
            //$size(axis_tdata) == transaction_cfg.beat_max;
        }

        /*constraint axi4_constr {
            $size(axis_tkeep) == $size(axis_tdata);
            $size(axis_tstrb) == $size(axis_tdata);
        }*/

        // Ограничение длины задержки между словами и размера вектора длины
        constraint delay_array_size {
            delay.size() == ($size(axis_tdata) - 1);
            foreach (delay[i]) delay[i] inside {
                [transaction_cfg.delay_array_min : transaction_cfg.delay_array_max]
            };
        }

        // Ограничение на размер вектора неупакованного массива
        constraint axis_tdata_lenght {
            foreach (axis_tdata[i]) axis_tdata[i] inside {
                [transaction_cfg.min_lenght : transaction_cfg.max_lenght]
            };
        }

        // Ограничение на задержки между сигналами валидности данных и готовности их принимать соответственно
        constraint delay_tvalid_tready {
            delay_tvalid inside {
                [transaction_cfg.master_delay_min : transaction_cfg.master_delay_max]
            };
            delay_tready inside {
                [transaction_cfg.slave_delay_min : transaction_cfg.slave_delay_max]
            };
            //delay_tready > delay_tvalid;
        }

        function new(string name = "axis_item");
            super.new(name);
        endfunction: new // Конструктор
        
        //Функция для корректного вывода результата в строку
        function string convert2string();
            string s;
            s = $sformatf("axis_tdata size array = %d\n", $size(axis_tdata)); 
            foreach (axis_tdata[i]) begin
                s = {s, $sformatf("[%4d] = %4h", i, axis_tdata[i])};
            end
            return s;
        endfunction: convert2string
        
        // Метод сравнения
        virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
            // Основной метод для сравнения двух объектов транзакции
            // rhs (Right-Hand Side) — объект, с которым сравнивается текущий экземпляр.
            // comparer — объект, управляющий процессом сравнения и сохраняющий результаты.
            axis_item rhs_item; // Временная переменная для приема привиденного типа
            bit status = 1; // Бит состояния
            // Привидение объекта транзакции с ее временным экземпялром
            // Если rhs не является экземпляром транзакции, возникает ошибка
            if (!$cast(rhs_item, rhs)) begin
                `uvm_fatal(get_full_name(), "cast failed")
                return 0;
            end
            // Вспомогательный метод для сравнения массива данных текущего объекта с rhs_item
            status &= compare_axis_tdata(rhs_item, comparer);
            // Сравнение полей родительского класса
            status &= super.do_compare(rhs, comparer);
            return status;
        endfunction: do_compare

        protected function bit compare_axis_tdata(axis_item rhs, uvm_comparer comparer);
            bit status = 1; // Инициализация флага
            // Проверка размера массива
            // Если размеры массивов не совпадают
            // то идет запись о различии в comparer
            // и устанавливается флаг в состяние 0
            if ($size(axis_tdata) != $size(rhs.axis_tdata)) begin
                // compare_string: Используется для сравнения строковых представлений размеров массивов.
                comparer.compare_string(
                    "axis_tdata.size", 
                    $sformatf("%0d", 
                    $size(axis_tdata)),
                    $sformatf("%0d", $size(rhs.axis_tdata))
                );
                status = 0;
            end else begin
                // Поэлементное сравнение массива данных
                // compare_field_int сравнивает 2 целочисленных значения и результат сравнения записывает в comparer
                // для каждого индекса в массиве
                foreach (axis_tdata[i]) begin
                    status &= comparer.compare_field_int(
                        $sformatf("axis_tdata[%0d]", i),
                        axis_tdata[i], // значение текущего объекта
                        rhs.axis_tdata[i], // значение объекта rhs
                        16
                    );
                end
                return status;
            end
        endfunction: compare_axis_tdata

        //Метод копирования объектов
        function void do_copy(uvm_object rhs);
            axis_item rhs_item;
            if (!$cast(rhs_item, rhs)) begin
                `uvm_fatal(get_full_name(), "cast failed")
            end
            super.do_copy(rhs);
            foreach (axis_tdata[i]) begin
                axis_tdata[i] = rhs_item.axis_tdata[i];
                //axis_tkeep[i] = rhs_item.axis_tkeep[i];
                //axis_tstrb[i] = rhs_item.axis_tstrb[i];
            end
        endfunction: do_copy
        
        /*virtual function void do_print();
        
        endfunction: do_print
        
        virtual function void do_record();
        
        endfunction: do_record*/
        
    endclass: axis_item