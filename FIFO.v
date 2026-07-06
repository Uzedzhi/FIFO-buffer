// ==============Буфер FIFO============================
// PARAMETERS:  DEPTH       - кол-во строк буфера
//              WIDTH       - ширина строки буфера
// IN:          clock       - тактовый сигнал
//              push        - флаг добавления
//              pop       - - флаг удаления
//              data_in     - входные данные
// OUT:         data_out    - выходная строка буфера
//              val         - флаг корректности данных
//              full        - флаг заполненности буфера
// ===============================================================
module FIFO #(
    parameter DEPTH     = 32,
    parameter WIDTH     = 10,
    parameter ADDR_W    = $clog2(DEPTH)
)(
    input clock,
    input reset,
    input push,
    input pop,
    input [WIDTH - 1:0] data_in,

    output reg [WIDTH - 1:0] data_out,
    output val,
    output full    
);
    // для удобства внутренней логики вводим переменную empty
    wire empty;

    // структура буфера FIFO:
    // tail - самый первый включ. элемент
    // head - следующее свободное место после последнего элемента
    //  tail         head
    //   \/           \/
    // ------------------
    // |    |   |   |   | -buffer
    // |    |   |   |   |
    // ------------------
    reg [WIDTH  - 1:0]  buffer [0:DEPTH - 1];
    reg [ADDR_W - 1:0]  tail;
    reg [ADDR_W - 1:0]  head;
    reg [ADDR_W - 1:0]  size;

    assign full  = (size == DEPTH);
    assign empty = (size == 0);
    assign val   = (pop & !empty);

    always @(posedge clock) begin
        if (reset) begin
            tail <= 0;
            head <= 0;
            size <= 0;
        end
        else begin
            if (push & pop) begin               // если одновременно убираем и вставляем элемент
                if (head == tail) begin         // если этот остался всего один элемент
                    data_out <= data_in;
                end else begin                  // если head и tail указывают на разные элементы
                    buffer[head] <= data_in;
                    data_out     <= buffer[tail];

                    tail <= (tail == DEPTH - 1) ? 0 : tail + 1;
                    head <= (head == DEPTH - 1) ? 0 : head + 1;
                end
            end
            else begin                          // если производим только одно действие
                if (pop & ~empty) begin         // только удаление
                    data_out <= buffer[tail];

                    tail <= (tail == DEPTH - 1) ? 0 : tail + 1;
                    size <= size - 1;
                end
                else if (push & ~full) begin    // только вставка
                    buffer[head] <= data_in;

                    head <= (head == DEPTH - 1) ? 0 : head + 1;
                    size <= size + 1;
                end
            end
        end
    end
endmodule