// multiplier_control.sv  (versao otimizada)
// FSM de controle da unidade de multiplicacao — algoritmo com registrador compartilhado
//
// Otimizacoes em relacao a versao original:
//   1. Estados ADD_OR_SKIP e SHIFT fundidos em COMPUTE (soma + shift no mesmo ciclo).
//   2. Sinal product_wr substituido por compute (semântica mais clara).
//   3. Sinal shift_en eliminado (o shift e sempre parte do estado COMPUTE).
//
// Estados:
//   IDLE    — aguarda 'start'
//   LOAD    — carrega operandos (1 ciclo)
//   COMPUTE — soma condicional + shift right (32 ciclos)
//   DONE    — sinaliza conclusao; volta a IDLE quando 'start' for resetado
//
// Ciclos totais: 1 (LOAD) + 32 (COMPUTE) = 33  (vs. 65 na versao original)

module multiplier_control (
    input  logic clk,
    input  logic rst_n,

    // Interface com o usuario
    input  logic start,
    output logic done,

    // Interface com o datapath
    input  logic product_lsb, // Bit 0 de product_reg (LSB do multiplicador atual)

    output logic load,         // Carrega operandos iniciais
    output logic compute       // Habilita soma condicional + shift
);

    // -----------------------------------------------------------------------
    // Estados — codificacao one-hot
    // -----------------------------------------------------------------------
    typedef enum logic [3:0] {
        IDLE    = 4'b0001,
        LOAD    = 4'b0010,
        COMPUTE = 4'b0100,
        DONE    = 4'b1000
    } state_t;

    state_t state, next_state;

    // -----------------------------------------------------------------------
    // Contador de iteracoes (0 a 31)
    // -----------------------------------------------------------------------
    logic [5:0] count;
    logic       count_en;
    logic       count_rst;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)         count <= '0;
        else if (count_rst) count <= '0;
        else if (count_en)  count <= count + 6'd1;
    end

    // -----------------------------------------------------------------------
    // Registrador de estado
    // -----------------------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= IDLE;
        else        state <= next_state;
    end

    // -----------------------------------------------------------------------
    // Logica de proximo estado
    // -----------------------------------------------------------------------
    always_comb begin
        next_state = state;
        case (state)
            IDLE:    if (start)           next_state = LOAD;
            LOAD:                         next_state = COMPUTE;
            COMPUTE: if (count == 6'd31)  next_state = DONE;
                     else                 next_state = COMPUTE;
            DONE:    if (!start)          next_state = IDLE;
            default:                      next_state = IDLE;
        endcase
    end

    // -----------------------------------------------------------------------
    // Logica de saida
    // -----------------------------------------------------------------------
    always_comb begin
        load      = 1'b0;
        compute   = 1'b0;
        done      = 1'b0;
        count_en  = 1'b0;
        count_rst = 1'b0;

        case (state)
            IDLE: begin
                count_rst = 1'b1;
            end

            LOAD: begin
                load      = 1'b1;
                count_rst = 1'b1;
            end

            COMPUTE: begin
                compute  = 1'b1;
                count_en = 1'b1;
            end

            DONE: begin
                done = 1'b1;
            end

            default: ;
        endcase
    end

endmodule
