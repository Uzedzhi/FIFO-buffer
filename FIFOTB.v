`include "FIFO.v"

`define NUM_OF_TESTS 10
`define WIDTH 10
`define DEPTH 32

module TB();
    reg clock;
    initial begin
        clock = 0;
    end
    reg [`WIDTH - 1:0] tests [0:`NUM_OF_TESTS - 1];

    always begin
        #10; clock = ~clock;
    end

    integer file_ptr;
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


    // initial begin
    //     $dumpfile("simulation.vcd");
    //     $dumpvars(0, TB);
    //     $dumpvars(0, TB_FIFO);
    // end

    initial begin
        $display("push, poop, data_in, data_out, val, full");
        $monitor("%d, %d, %d, %d, %d, %d",  push,
                                            pop,
                                            data_in,
                                            data_out,
                                            val,
                                            full);

        file_ptr = $fopen("TB.txt", "r");
        if (file_ptr == 0) begin
            $display("Не смог открыть файл тестбенча.");
            $finish;
        end
    end

    initial begin: running_tests
        integer status;

        reg  t_push;
        reg  t_pop;
        reg  [`WIDTH - 1:0] t_data_in;

        reset = 1;
        #25;
        reset = 0;

        for (integer i = 0; i < `NUM_OF_TESTS && !$feof(file_ptr); i = i+1) begin
            @(posedge clock);
            status = $fscanf(file_ptr, "%d, %d, %d", t_pop, t_push, t_data_in);

            push    <= t_push;
            pop     <= t_pop;
            data_in <= t_data_in;
        end
        #30;

        $fclose(file_ptr);
        $finish;
    end

endmodule