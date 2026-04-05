// alu_32.sv
// ALU de 32 bits para a unidade de multiplicacao otimizada
//
// Otimizacao: no algoritmo com product compartilhado, a soma ocorre
// apenas nos 32 bits superiores do registrador product — o multiplicando
// e fixo em 32 bits. Uma ALU de 32 bits e suficiente.

module alu_32 (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] sum
);
    assign sum = a + b;

endmodule
