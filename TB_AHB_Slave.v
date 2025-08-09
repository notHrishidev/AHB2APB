module AHB_Slave_tb();
    reg hclk, hresetn, hwrite, hreadyin;
    reg [1:0] htrans, hresp;
    reg [31:0] hwdata, haddr, prdata;
    wire valid, hwrite_reg;
    wire [31:0] haddr_1, haddr_2, hwdata_1, hwdata_2,hrdata;
    wire [2:0] temp_selx;
    AHB_Slave DUT
    (
        .hclk(hclk), .hresetn(hresetn), .hwrite(hwrite), .hreadyin(hreadyin),
        .htrans(htrans),
        .hwdata(hwdata), .haddr(haddr), .prdata(prdata),
        .valid(valid), .hwrite_reg(hwrite_reg),
        .haddr_1(haddr_1), .haddr_2(haddr_2), .hwdata_1(hwdata_1), .hwdata_2(hwdata_2),
        .temp_selx(temp_selx),
        .hrdata(hrdata)
    );

    initial //generating clock pulse
    begin
        hclk = 1'b0;
        forever #10 hclk = ~hclk;
    end
    
    task reset(); //Reset task; Tasks are resuable code blocks.
    begin
        @(negedge hclk);
            hresetn = 1'b0; //momentary low reset for the next posedge
        @(negedge hclk);
            hresetn = 1'b1; //after posedge, reset is back to high
    end
    endtask

    task sigInp(input i, j, [1:0]k); //setting input signals
    begin
        @(negedge hclk);
            haddr = i;
            hwdata = j;
            htrans = k;
    end
    endtask

    task dataInp(input [31:0] data, addr);
    begin
        @(negedge hclk);
            hwdata = data;
            haddr = addr;
    end
    endtask

    initial
    begin
        reset();
        
        sigInp(1,1,2'b10); //setting contol signals
        dataInp(32'h28, 32'h8000_0003); //setting data signals
        
        sigInp(1,1,2'b11);
        dataInp(32'h65, 32'h8000_0003);
        
        sigInp(1,1,2'b01);
        dataInp(32'h94, 32'h8000_0004);
        
        sigInp(1,1,2'b11);
        dataInp(32'h107, 32'h8000_0005);
        
        sigInp (0,1,2'b10);
        dataInp(32'h0,32'h0);
        
        @(negedge hclk);
            prdata=32'h84;
    end

endmodule