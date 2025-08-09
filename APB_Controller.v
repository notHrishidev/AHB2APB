module APB_Controller
(
    input hclk, hresetn, hwrite, hwrite_reg, valid,
    input [31:0] haddr, haddr_1, haddr_2, hwdata, hwdata_1, hwdata_2, prdata,
    input [2:0] temp_selx,
    output reg penable, pwrite, hr_readyout,
    output reg [31:0] paddr, pwdata,
    output reg [2:0] psel    
);
    //temporary variables/registers

    reg penable_temp, pwrite_temp, hr_readyout_temp;
    reg [2:0] psel_temp;
    reg[31:0] paddr_temp, pwdata_temp;
    
    //States of the FSM: Parameter declarations
    parameter ST_IDLE = 3'b000,
                ST_WWAIT = 3'b001,
                ST_WRITEP = 3'b010,
                ST_WRITE = 3'b011,
                ST_WENABLE = 3'b100,
                ST_WENABLEP = 3'b101,
                ST_READ = 3'b110,
                ST_RENABLE = 3'b111;
    reg [2:0] present, next;

    //present state logic:

    always @(posedge hclk )
    begin
        if(!hresetn)
        begin
            present <= ST_IDLE;
        end
        else
        begin
            present <= next;
        end
    end

    //next state logic:

    always @(posedge hclk )
    begin
        next = ST_IDLE;
        case (present) //Synthesis of FSM
            
            ST_IDLE: 
            begin
                if(valid==1 && hwrite==1)
                begin
                    next = ST_WWAIT;
                end
                else if(valid==1 && hwrite==0)
                begin
                    next = ST_READ;
                end
                else
                begin
                    next = ST_IDLE;
                end
            end
            
            ST_WWAIT:
            begin
                if(valid)
                begin
                    next = ST_WRITEP;
                end
                else
                begin
                    next = ST_WRITE;
                end
            end

            ST_WRITEP:
            begin
                next = ST_WENABLEP;
            end

            ST_WRITE:
            begin
                if(valid)
                begin
                    next = ST_WENABLEP;
                end
                else
                begin
                    next = ST_WENABLE;
                end
            end

            ST_WENABLEP:
            begin
                if(hwrite_reg)
                begin
                    if(valid)
                    begin
                        next = ST_WRITEP;
                    end
                    else
                    begin
                        next = ST_WRITE;
                    end
                end
                else
                begin
                    next = ST_READ;
                end
            end

            ST_WENABLE:
            begin
                if(valid)
                begin
                    if(hwrite)
                    begin
                        next = ST_WWAIT;
                    end
                    else
                    begin
                        next = ST_READ;
                    end
                end
                else
                begin
                    next = ST_IDLE;
                end
            end

            ST_READ:
            begin
                next = ST_RENABLE;
            end

            ST_RENABLE:
            begin
                if(valid)
                begin
                    if(hwrite)
                    begin
                        next = ST_WWAIT;
                    end
                    else
                    begin
                        next = ST_READ;
                    end
                end
                else
                begin
                    next = ST_IDLE;
                end
            end
        endcase
    end
    
    //temporary logic for output:

    always @(*)
    begin
        case(present)
            ST_IDLE:
            begin
                if(valid==1 && hwrite == 0) //reading
                begin
                    paddr_temp = haddr;
                    pwrite_temp = hwrite;
                    
                    psel_temp = temp_selx;
                    penable_temp = 0;
                    hr_readyout_temp = 0;
                end
                else if(valid==1 && hwrite == 1) //writing
                begin
                    psel_temp = 0;
                    penable_temp = 0;
                    hr_readyout_temp = 1;
                end
                else //not valid
                begin
                    psel_temp = 0;
                    penable_temp = 0;
                    hr_readyout_temp = 0;
                end
            end

            ST_READ:
            begin
                penable_temp = 1;
                hr_readyout_temp = 1;
            end

            ST_RENABLE:
            begin
                if(valid == 1 && hwrite == 0) //reading
                begin
                    paddr_temp = haddr;
                    pwrite_temp = hwrite;
                    psel_temp = temp_selx;
                    penable_temp = 0;
                    hr_readyout_temp = 0;
                end
                else if(valid == 1 && hwrite == 1) //writing
                begin
                    psel_temp = 0;
                    penable_temp = 0;
                    hr_readyout_temp = 1;
                end
                else //not valid
                begin
                    psel_temp = 0;
                    penable_temp = 0;
                    hr_readyout_temp = 0;
                end
            end

            ST_WWAIT:
            begin
                if(valid == 1)
                begin
                    paddr_temp = haddr_2;
                    pwdata_temp = hwdata_1;
                    pwrite_temp = hwrite;
                    psel_temp = temp_selx;
                    penable_temp = 0;
                    hr_readyout_temp = 1;
                end
                else 
                begin
                    paddr_temp = haddr;
                    pwdata_temp = hwdata;
                    pwrite_temp = hwrite;
                    hr_readyout_temp = 0;
                end
            end

            ST_WRITE:
            begin
                penable_temp = 1;
                hr_readyout_temp = 1;
            end

            ST_WRITEP:
            begin
                penable_temp = 1;
                paddr_temp = haddr_1;
                pwdata_temp = hwdata;
                hr_readyout_temp = 0;
            end

            ST_WENABLEP:
            begin
                paddr_temp = haddr_1;
                pwdata_temp = hwdata;
                pwrite_temp = hwrite;
                psel_temp = temp_selx;
                penable_temp = 0;
                hr_readyout_temp = 0;
            end

            ST_WENABLE:
            begin
                paddr_temp = haddr_1;       // Set the address to haddr_1
                pwdata_temp = hwdata_2;     // Set the write data to hwdata_2
                pwrite_temp = hwrite;       // Set the write enable signal
                psel_temp = temp_selx;      // Set the select signal
                penable_temp = 1;           // Enable the peripheral
                hr_readyout_temp = 1;       // Indicate that the controller is ready
            end
        endcase        
    end

    //Assigning the temp variables to the output variables:
    always @(posedge hclk)
    begin
        if(!hresetn)
        begin
            penable <= 0;
            pwrite <= 0;
            hr_readyout <= 0;
            paddr <= 0;
            pwdata <= 0;
            psel <= 0;
        end
        else
        begin
            penable <= penable_temp;
            pwrite <= pwrite_temp;
            hr_readyout <= hr_readyout_temp;
            paddr <= paddr_temp;
            pwdata <= pwdata_temp;
            psel <= psel_temp;
        end
    end

endmodule