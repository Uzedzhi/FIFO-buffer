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
    reg LastOpIsPush;

    assign full  = (head == tail &&  LastOpIsPush);
    assign empty = (head == tail && ~LastOpIsPush);

// -------------data_out-----------------
    always @(posedge clock)
        if (reset)
            data_out <= 0;
        else
            data_out <= (push & pop & empty)    ? data_in       :
                        (pop  & ~empty)         ? buffer[tail]  : data_out;
// --------------------------------------    


// ---------------buffer-----------------    
    always @(posedge clock)
        buffer[head] <= (~reset & push & pop & ~empty) ? data_in :
                        (~reset & push & ~full)        ? data_in : buffer[head];
// --------------------------------------    


// ----------------val-------------------    
    always @(posedge clock)
        val <= (push & pop | pop & ~empty) ? 1 : 0;
// --------------------------------------    


// -------------LastOpIsPush-------------    
    always @(posedge clock)
        if (reset)
            LastOpIsPush <= 0;
        else
            LastOpIsPush <= (push & ~pop) ? 1 :
                            (pop)         ? 0 : LastOpIsPush;
// --------------------------------------    


// -----------------head-----------------    
    always @(posedge clock)
        if (reset)
            head <= 0;
        else
            head <= (push & pop  & ~empty)  ? (head == DEPTH - 1) ? 0 : head + 1 :
                    (~pop & push & ~full)   ? (head == DEPTH - 1) ? 0 : head + 1 : head;
// --------------------------------------    


// -----------------tail-----------------    
    always @(posedge clock)
        if (reset)
            tail <= 0;
        else
            tail <= (pop & ~empty) ? (tail == DEPTH - 1) ? 0 : tail + 1 : tail;
// --------------------------------------    
endmodule