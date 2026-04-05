// multiplier_top.sv  (versao otimizada)
// Top-level da unidade de multiplicacao de 32 bits — algoritmo com registrador compartilhado
//
// Interface externa identica a versao original: testbench nao precisa ser alterado.
//
// Uso:
//   1. Apresentar os operandos em 'multiplicand_in' e 'multiplier_in'
//   2. Setar 'start' por pelo menos 1 ciclo de clock
//   3. Aguardar 'done' (apos 33 ciclos: 1 LOAD + 32 COMPUTE)
//   4. Ler o produto de 64 bits em 'product'
//   5. Resetar 'start' para permitir nova operacao

module multiplier_top (
    input  logic        clk,
    input  logic        rst_n,

    input  logic        start,
    input  logic [31:0] multiplicand_in,
    input  logic [31:0] multiplier_in,

    output logic [63:0] product,
    output logic        done
);

    // -----------------------------------------------------------------------
    // Sinais internos entre controle e datapath
    // -----------------------------------------------------------------------
    logic load;
    logic compute;
    logic product_lsb;

    // -----------------------------------------------------------------------
    // Datapath otimizado
    // -----------------------------------------------------------------------
    multiplier_datapath datapath (
        .clk             (clk),
        .rst_n           (rst_n),
        .multiplicand_in (multiplicand_in),
        .multiplier_in   (multiplier_in),
        .load            (load),
        .compute         (compute),
        .product_lsb     (product_lsb),
        .product         (product)
    );

    // -----------------------------------------------------------------------
    // FSM de controle otimizada
    // -----------------------------------------------------------------------
    multiplier_control control (
        .clk         (clk),
        .rst_n       (rst_n),
        .start       (start),
        .done        (done),
        .product_lsb (product_lsb),
        .load        (load),
        .compute     (compute)
    );

endmodule
