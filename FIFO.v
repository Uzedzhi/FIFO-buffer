`include "FIFO_h.v"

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
    parameter DEPTH     = `DEPTH,
    parameter WIDTH     = `WIDTH,
    parameter ADDR_W    = $clog2(DEPTH + 1)
)(
    input clock,
    input reset,
    input push,
    input pop,
    input [WIDTH - 1:0] data_in,

    output reg [WIDTH - 1:0] data_out,
    output reg val,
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

    always @(posedge clock) begin
        if (reset) begin
            tail <= 0;
            head <= 0;
            size <= 0;
        end
        else begin
            // data_out <= (push & pop & head == tail) ? data_in       :
            //             (push & pop & head != tail) ? buffer[tail]  :
            //             (pop  & ~empty)             ? buffer[tail]  : data_out;
            if (push & pop & head == tail) begin
                    data_out <= data_in;
                    val <= 1;
            end else if (push & pop & head != tail) begin              
                    buffer[head] <= data_in;
                    data_out     <= buffer[tail];

                    head <= (head == DEPTH - 1) ? 0 : head + 1;
                    tail <= (tail == DEPTH - 1) ? 0 : tail + 1;
                    val <= 1;
            end else if (pop & ~empty) begin
                    data_out <= buffer[tail];

                    tail <= (tail == DEPTH - 1) ? 0 : tail + 1;
                    size <= size - 1;
                    val <= 1;
            end else if (push & ~full) begin
                    buffer[head] <= data_in;

                    head <= (head == DEPTH - 1) ? 0 : head + 1;
                    size <= size + 1;
                    val <= 0;
            end
            else 
                val <= 0;
        end
    end
endmodule