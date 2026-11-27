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

    typedef enum logic [2:0] {
        IDLE, START, ADDR, ACK_ADDR, DATA, ACK_DATA, STOP
    } state_t;
    
    state_t current_state, next_state;   
    
    logic       bit_end;   // tick && phase == 3
    logic [2:0] bit_cnt;
    logic       ack_ok;  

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
                    bit_end <= 0;
                    bit_cnt <= 0;
                    ack_ok  <= 0;
                    scl     <= 1;
                    sda     <= 1;

                end
                
                START: begin
                    bit_end <= 1;
                    bit_cnt <= 0;
                    ack_ok  <= 0;
                    scl     <= 1;
                    sda     <= 0;
                    bit_cnt <= bit_cnt + 1;
                end
                
                ADDR: begin
                    if (bit_cnt == 7) bit_end <= 1;
                    bit_cnt <= bit_cnt + 1;
                end
                
                ACK_ADDR: begin

                end
                
                DATA: begin

                end
                
                ACK_DATA: begin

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
            IDLE:     if (enable)                    next_state = START;
            START:    if (bit_end)                   next_state = ADDR;
            ADDR:     if (bit_end && bit_cnt == 0)   next_state = ACK_ADDR;
            ACK_ADDR: if (bit_end)                   next_state = ack_ok ? DATA : STOP;
            DATA:     if (bit_end && bit_cnt == 0)   next_state = ACK_DATA;
            ACK_DATA: if (bit_end)                   next_state = STOP;
            STOP:     if (bit_end)                   next_state = IDLE;
            default:                                 next_state = IDLE;
        endcase
    end
    
endmodule
