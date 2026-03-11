    // Наследование класса из библиотеки, данный класс работает с типом транзакций
    class master_sequence extends uvm_sequence #(axis_item);
    
        `uvm_object_utils(master_sequence) // Регистрация объекта в фабрике
        
        axis_item axis_seq_item; // Указатель на элемент последовательности

        typedef enum {master_manual_seq , master_automatic_seq} master_sequence_mode;
        master_sequence_mode master_seq_mode = master_automatic_seq;
        
        function new(string name = "master_sequence");
            super.new(name);
        endfunction: new // Конструктор
        
        // Генерация происходит в теле
        virtual task body();
            case (master_seq_mode)
                master_automatic_seq : begin
                    repeat (255) begin
                        axis_seq_item = axis_item::type_id::create("axis_seq_item");
                        start_item(axis_seq_item);
                        if (!axis_seq_item.randomize()) begin
                            `uvm_error({get_full_name(), "SLAVE SEQUENCE"}, "Randomize failed")
                        end
                        finish_item(axis_seq_item);
                    end
                end
                master_manual_seq : begin
                    int file_handle;
                    int status;
                    string file_path = "master_data.txt";
                    string line;
                    int delay_size;
                    bit [15 : 0] tdata [4];
                    int tvalid;
                    int size[3];
                    int parsed_string;
                    
                    file_handle = $fopen(file_path, "r");
                    if (file_handle == 0) begin
                        `uvm_error("FILE_OPEN_ERROR", $sformatf("Не удалось открыть файл: %s", file_path))
                        return;
                    end

                    while (!$feof(file_handle)) begin
                        axis_seq_item = axis_item::type_id::create("axis_seq_item");
                        // Парсинг строки
                        // Сначала читаем значения axis_tdata

                        foreach (axis_seq_item.axis_tdata[i]) begin
                            status = $sscanf(file_handle, "%h", axis_seq_item.axis_tdata[i]);
                        end
                        
                        //Читаем delay_tvalid
                        status = $fscanf(line, "%d", axis_seq_item.delay_tvalid);
                        
                        // Читаем значения delay
                        status = $fscanf(line, "%d", delay_size);
                        foreach (axis_seq_item.delay[i]) begin
                            status = $sscanf(line, "%d", axis_seq_item.delay[i]);
                        end
                        
                        // Отправка элемента
                        start_item(axis_seq_item);
                        finish_item(axis_seq_item);
                    end 
                
                    // Закрытие файла
                    $fclose(file_handle);
                end
            endcase
        endtask: body
    
    endclass: master_sequence