module AHB_Slave
(
    input hclk, hresetn, hwrite, hreadyin,
    input [1:0] htrans,
	 output [1:0] hresp,
    input [31:0] hwdata, haddr, prdata,
    output reg valid, hwrite_reg,
    output reg [31:0] haddr_1, haddr_2, hwdata_1, hwdata_2,
    output reg [2:0] temp_selx,
    output [31:0] hrdata
);
    always@(posedge hclk) //two stage pipelining for haddress and hdata(Both read and write)
    if(!hresetn)
    begin
        haddr_1<=0;
        haddr_2<=0;
        hwdata_1<=0;
        hwdata_2<=0;
        hwrite_reg<=0;
    end
    else
    begin
        haddr_1<=haddr;
        haddr_2<=haddr_1;
        hwdata_1<=hwdata;
        hwdata_2<=hwdata_1;
        hwrite_reg<=hwrite;
    end

    always@(*) //Valid or not control
    begin
        valid = 1'b0;
        if(hreadyin==1 && haddr >=32'h8000_0000 && haddr < 32'h8C00_0000 && htrans==2'b10 || htrans==2'b11)
        //hready is true, address is in the required range and htrans is either SEQ or NONSEQ
        begin
            valid=1;
        end
        else
        begin
            valid=0;
        end
    end

    always@(*) //temp_selx control
    begin
        temp_selx = 3'b000;
        if(haddr >=32'h8000_0000 && haddr < 32'h8400_0000) //interrupt controller range
        begin
            temp_selx = 3'b001;
        end
        
        else if(haddr >=32'h8400_0000 && haddr < 32'h8800_0000) //timer range
        begin
            temp_selx = 3'b010;
        end
        
        else if(haddr >=32'h8800_0000 && haddr < 32'h8C00_0000) //uart range
        begin
            temp_selx = 3'b011;
        end

        else //default
        begin
            temp_selx = 3'b000;
        end
    end

    assign hrdata = prdata; //output should be always assigned to read data from APB controller.
    assign hresp = 2'b00; //OKAY response

endmodule