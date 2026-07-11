`include "FIFO.v"

module TB();
// -------------Initialize clock-------------
    reg  clock;
    initial begin
        clock = 0;
    end

    always begin
        #10;
        clock <= ~clock;
    end
// ------------------------------------------

// ----------Instantiate Testing Module----------
    reg reset;
    wire val;
    wire full;
    reg  push;
    reg  pop;
    reg  [`WIDTH - 1:0] data_in;
    wire [`WIDTH - 1:0] data_out;

    FIFO #(
        .WIDTH(`WIDTH),
        .DEPTH(`DEPTH)
    ) TB_FIFO (
        .clock(clock),
        .val(val),
        .reset(reset),
        .full(full),
        .push(push),
        .pop(pop),
        .data_in(data_in),
        .data_out(data_out)
    );
// ----------------------------------------------

    // Waveform Dump
    initial begin
        $dumpfile("simulation.vcd");
        $dumpvars(0, TB);
        $dumpvars(0, TB_FIFO);
    end

    reg AllCorrect = 1;
    integer Result;
    initial begin: Tests
        integer Temp;
        reg [`WIDTH - 1:0] RandomArray [`DEPTH - 1:0];

        // сброс буфера в начальное состояние
        reset = 1;
        @(posedge clock);
        @(negedge clock);
        reset = 0;

        push  <= 0;
        pop   <= 0;

// ------------Запись в массив рандомных чисел-------------
        Result = $value$plusargs("seed=%d", Temp);

        for (integer i = 0; i < `DEPTH; i = i + 1) begin
            RandomArray[i] = ($test$plusargs("seed")) ? $random(Temp)  % (2 ** `WIDTH) :
                                                        $random        % (2 ** `WIDTH);
        end
// ---------------------------------------------------------

// -------------Проверка на дурака(Pop в пустом буфере)--------------
        @(posedge clock);
        push    <= 0;
        pop     <= 1;
        @(posedge clock);

        if (val === 1 | full === 1) begin
            $write("%c[1;31m[ОШИБКА]%c[0m при pop в пустом буфере вернулись неправильные флаги\n", `ESC, `ESC);
            if (val === 1)
                $write("\tval должен быть 0 а не 1\n"); 
            if (full === 1)
                $write("\tfull должен быть 0 а не 1\n"); 
            AllCorrect = 0;
        end
// ------------------------------------------------------------------

// ---------Запись во все ячейки памяти рандомных чисел---------
        @(posedge clock);

        push   <= 1;
        pop    <= 0;

        for (integer i = 0; i < `DEPTH; i = i + 1) begin
            data_in <= RandomArray[i];
            @(posedge clock);

            if (full === 1) begin
                $write("%c[1;31m[ОШИБКА]%c[0m при %d push'е в буфер флаг full выставился в единицу!\n", `ESC, `ESC, i + 1);
                AllCorrect = 0;
            end
        end
// -------------------------------------------------------------

// -------------Push в полный буфер---------------
        @(posedge clock);
        if (full !== 1) begin
            $write("%c[1;31m[ОШИБКА]%c[0m при push в полный буфер флаг full не выставился в единицу!\n", `ESC, `ESC);
            AllCorrect = 0;
        end
// -----------------------------------------------

// ----------------Pop из буфера(неполный)------------------
        pop     <= 1;
        push    <= 0;
        @(posedge clock);

        for (integer i = 0; i < `DEPTH / 2; i = i + 1) begin
            @(posedge clock);

            if (data_out !== RandomArray[i] | val !== 1 | full === 1) begin                
            $write("%c[1;31m[ОШИБКА]%c[0m при %d pop'e из буфера что-то пошло не так!\n", `ESC, `ESC, i + 1);
            if (data_out !== RandomArray[i])
                $write("\tdata_out: %d, Random: %d\n", data_out, RandomArray[i]);
            if (val !== 1)
                $write("\tval: %d\n", val);
            if (full === 1)
                $write("\tfull: %d\n", full);
            AllCorrect = 0;
            end
        end
// ---------------------------------------------------------

// ----------------Делаем push в недостающую часть---------------
        push   <= 1;
        pop    <= 0;
        for (integer i = 0; i < `DEPTH / 2 + 1; i = i + 1) begin
            data_in <= i;
            @(posedge clock);

            if (full === 1) begin
                $write("%c[1;31m[ОШИБКА]%c[0m при %d push'е в наполовину полный буфер флаг full выставился в единицу!\n", `ESC, `ESC, i + 1);
                AllCorrect = 0;
            end
        end
// --------------------------------------------------------------

// ---------------Делаем pop всего буфера------------------------
        // теперь у нас в первой половине буфера должна быть адреса ячеек,
        // а во второй половины - числа из RandomArray

        pop     <= 1;
        push    <= 0;
        @(posedge clock);

        for (integer i = `DEPTH / 2 + 1; i < `DEPTH; i = i + 1) begin
            @(posedge clock);

            if (data_out !== RandomArray[i] | val !== 1 | full !== 0) begin
                $write("%c[1;31m[ОШИБКА]%c[0m при %d pop'е в наполовине пустом буфере!\n", `ESC, `ESC, i + 1);
                if (data_out !== RandomArray[i])
                    $write("\tdata_out: %d, Random: %d\n", data_out, RandomArray[i]);
                if (val  !== 1)
                    $write("\tфлаг val != 1\n");
                if (full !== 0)
                    $write("\tфлаг full != 0\n");
                AllCorrect = 0;
            end
        end

        for (integer i = 0; i < `DEPTH / 2 + 1; i = i + 1) begin
            @(posedge clock);

            if (data_out !== i | val !== 1 | full !== 0) begin
                $write("%c[1;31m[ОШИБКА]%c[0m при %d pop'е в наполовине пустом буфере1!\n", `ESC, `ESC, i + 1);
                if (data_out !== i)
                    $write("\tdata_out: %d, Random: %d\n", data_out, i);
                if (val  !== 1)
                    $write("\tфлаг val != 1\n");
                if (full !== 0)
                    $write("\tфлаг full != 0\n");
                AllCorrect = 0;
            end
        end
// --------------------------------------------------------------

// -----------Одновременный push и pop в пустом буфере-----------
        push    <= 1;
        pop     <= 1;
        data_in <= RandomArray[0];
        @(posedge clock);

        for (integer i = 1; i < `DEPTH; i = i + 1) begin
            data_in <= RandomArray[i];
            @(posedge clock);

            if (data_out !== RandomArray[i - 1] | val !== 1 | full === 1) begin
                $write("%c[1;31m[ОШИБКА]%c[0m при %d одновременном pop и push!\n", `ESC, `ESC, i);
                if (data_out !== RandomArray[i - 1])
                    $write("\tdata_out: %d, Random: %d\n", data_out, RandomArray[i - 1]);
                if (val !== 1)
                    $write("\tфлаг val равен 0\n");
                if (full === 1)
                    $write("\tфлаг full равен 1\n");
                AllCorrect = 0;
            end
        end
// --------------------------------------------------------
        if (AllCorrect) begin
            $display("%c[1;32mВсе тесты пройдены успешно!%c[0m", `ESC, `ESC);
        end
        $finish;
    end

endmodule