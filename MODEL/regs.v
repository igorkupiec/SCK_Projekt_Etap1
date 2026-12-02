module regs #(
    parameter M = 8, // liczba rejestrow
    parameter N = 16 // rozmiar rejestrow
)(
    input  wire                 i_clk, //zegar
    input  wire                 i_rstn, //reset
    input  wire [$clog2(M)-1:0] i_rd, //port zapisu
    input  wire [$clog2(M)-1:0] i_rs, //port odczytu 1
    input  wire [$clog2(M)-1:0] i_rt, //port odczytu 2
    input  wire [N-1:0]         i_ddata, //dane do zapisu
    output reg  [N-1:0]         o_sdata, //dane odczytane 1
    output reg  [N-1:0]         o_tdata  //dane odczytane 2
);

reg [N-1:0] mem [0:M-1]; // tablica rejestrow
integer i;

always @(posedge i_clk or negedge i_rstn) begin
    // ustawiamy wartosc 0 we wszystkich rejestrach przy resecie
    if (!i_rstn) begin
        for (i = 0; i < M; i = i + 1) begin
            mem[i] <= {N{1'b0}};
        end
        // ustawiamy wartosc 0 na wyjsciach przy resecie
        o_sdata <= {N{1'b0}};
        o_tdata <= {N{1'b0}};
    
    end else begin

        // nie mozna zapisywac do rejestru 0
        if (i_rd != 0) begin
            mem[i_rd] <= i_ddata; // zapis do rejestru
        end

        if (i_rs == 0) //odczyt z rejestru 0 zawsze zwraca 0
            o_sdata <= {N{1'b0}}; 
        else // odczyt z rejestru
            o_sdata <= mem[i_rs];

        if (i_rt == 0)
            o_tdata <= {N{1'b0}};
        else
            o_tdata <= mem[i_rt];
    end
end

endmodule                                                  