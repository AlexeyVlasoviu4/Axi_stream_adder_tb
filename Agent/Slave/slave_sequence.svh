    // Наследование класса из библиотеки, данный класс работает с типом транзакций
    class slave_sequence extends uvm_sequence #(axis_item);
    
        `uvm_object_utils(slave_sequence) // Регистрация объекта в фабрике
        
        axis_item axis_seq_item; // Указатель на элемент последовательности

        typedef enum {slave_manual_seq , slave_automatic_seq} slave_sequence_mode;
        slave_sequence_mode slave_seq_mode = slave_automatic_seq;
        
        function new(string name = "slave_sequence");
            super.new(name);
        endfunction: new // Конструктор
        
        // Генерация происходит в теле
        virtual task body();
            case(slave_seq_mode)
                slave_automatic_seq : begin
                    repeat (255) begin
                        axis_seq_item = axis_item::type_id::create("axis_seq_item");
                        start_item(axis_seq_item);
                        if (!axis_seq_item.randomize()) begin
                            `uvm_error({get_full_name(), "SLAVE SEQUENCE"}, "Randomize failed")
                        end
                        finish_item(axis_seq_item);
                    end
                end
                slave_manual_seq : begin
                    int file_handle;
                    string file_path = "slave_data.txt";
                    string line;
                    
                    file_handle = $fopen(file_path, "r");
                    if (file_handle == 0) begin
                        `uvm_error("FILE_OPEN_ERROR", $sformatf("Не удалось открыть файл: %s", file_path))
                        return;
                    end

                    while ($fgets(line, file_handle)) begin
                        axis_seq_item = axis_item::type_id::create("axis_seq_item");

                        $sscanf(line, "%d", axis_seq_item.delay_tready);

                        start_item(axis_seq_item);
                        finish_item(axis_seq_item);
                    end

                    $fclose(file_handle);
                end
            endcase
        endtask: body
    
    endclass: slave_sequence