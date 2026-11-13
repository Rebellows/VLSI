module i2c_driver
(
    input  logic clock,
    input  logic reset,
    input  logic [7:0] data_p,
    input  logic enable,
    output logic busy,
    output logic scl,
    inout  wire  sda
);

// sart -> manda endereço -> r/!w -> ack do perif -> se r: le do endereco / se !w: escreve no endereco -> depois do ack do perif pode ou nao mandar stop condition

    typedef enum logic [1:0] {
        IDLE            = 2'b00,
        START           = 2'b01,
        BUSY            = 2'b10,
        STOP            = 2'b11
    } state_t;

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            current_state  <= IDLE;
        end else begin
            current_state <= next_state;
        end
    end

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin

        end else begin

            case (current_state)

                IDLE: begin

                end

                START: begin

                end

                BUSY: begin
                
                end

                STOP: begin

                end

                default: begin

                end

            endcase
        end
    end

    always_comb begin
        next_state = current_state;

        case (current_state)

            IDLE: begin
                if (enable) next_state = START;
            end

            START: begin
                if (!sda && scl) next_state = BUSY;
            end

            BUSY: begin
                if (sda && scl) next_state = STOP;
            end

            STOP: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase

    end

endmodule
