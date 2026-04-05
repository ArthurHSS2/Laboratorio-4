// multiplier_datapath.sv  (versao otimizada)
// Datapath da unidade de multiplicacao — algoritmo com registrador compartilhado
//
// Otimizacoes em relacao a versao original (Patterson & Hennessy Fig. 3.3):
//
//   1. Registrador multiplicand_reg reduzido de 64 para 32 bits (fixo, sem shift).
//   2. Registrador multiplier_reg eliminado: o multiplicador e carregado nos
//      32 bits baixos de product_reg e desloca junto com o produto a cada ciclo.
//   3. ALU reduzida de 64 para 32 bits: opera apenas nos bits [63:32] de product_reg.
//   4. Operacao de soma e deslocamento ocorrem no mesmo ciclo (single-cycle COMPUTE).
//
// Layout de product_reg ao longo da execucao:
//
//   Inicio:  product_reg = { 32'b0 | multiplier_in }
//            bits [63:32] = 0 (produto parcial)
//            bits [31: 0] = multiplier_in
//
//   A cada ciclo COMPUTE:
//     1. Se product_reg[0] == 1 → bits [63:32] += multiplicand_reg  (ALU 32 bits)
//     2. product_reg >>= 1  (shift right logico em 64 bits)
//
//   Apos 32 ciclos: product_reg[63:0] contem o produto completo.
//
// Sinais de controle vindos da FSM:
//   load       — carrega operandos (1 ciclo)
//   compute    — habilita soma condicional + shift right no mesmo ciclo

module multiplier_datapath (
    input  logic        clk,
    input  logic        rst_n,

    // Entradas de dados
    input  logic [31:0] multiplicand_in,
    input  logic [31:0] multiplier_in,

    // Sinais de controle vindos da FSM
    input  logic        load,       // Carrega operandos iniciais
    input  logic        compute,    // Soma condicional + shift (1 ciclo)

    // Saida de status para a FSM
    output logic        product_lsb, // Bit 0 de product_reg (era multiplier_lsb)

    // Saida do resultado
    output logic [63:0] product
);

    // -----------------------------------------------------------------------
    // Registradores internos
    // -----------------------------------------------------------------------
    logic [31:0] multiplicand_reg; // Fixo durante toda a operacao
    logic [63:0] product_reg;      // Bits altos: produto parcial | Bits baixos: multiplier

    // -----------------------------------------------------------------------
    // ALU de 32 bits — opera apenas nos 32 bits superiores de product_reg
    // -----------------------------------------------------------------------
    logic [31:0] alu_sum;

    alu_32 alu (
        .a   (product_reg[63:32]),  // Parte alta do produto acumulado
        .b   (multiplicand_reg),    // Multiplicando fixo
        .sum (alu_sum)
    );

    // -----------------------------------------------------------------------
    // Saidas combinacionais
    // -----------------------------------------------------------------------
    assign product_lsb = product_reg[0];
    assign product     = product_reg;

    // -----------------------------------------------------------------------
    // Atualizacao dos registradores
    // -----------------------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            multiplicand_reg <= '0;
            product_reg      <= '0;

        end else if (load) begin
            multiplicand_reg <= multiplicand_in;
            product_reg      <= {32'b0, multiplier_in}; // Multiplier nos bits baixos

        end else if (compute) begin
            // Passo 1: soma condicional nos 32 bits altos
            // Passo 2: shift right logico nos 64 bits — tudo no mesmo ciclo
            // Os assignments nao-bloqueantes garantem que ambos usam o valor atual
            if (product_lsb)
                product_reg <= {1'b0, alu_sum, product_reg[31:1]};
            else
                product_reg <= {1'b0, product_reg[63:1]};
        end
    end

endmodule
