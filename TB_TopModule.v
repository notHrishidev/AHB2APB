module top_tb();

    reg hclk, hresetn;
    wire [31:0] haddr, hwdata, hrdata, paddr, pwdata, pwdata_out, paddr_out, prdata;
    wire [1:0] hresp, htrans;
    wire [2:0] temp_selx, pselx, psel_out;
    wire hreadyout, hwrite, hreadyin, hwrite_reg1, hwrite_reg2, penable, pwrite_out, penable_out;

    AHB_Master ahb
    (
        .hclk(hclk),
        .hresetn(hresetn),
        .hreadyout(hreadyout),
        .hrdata(hrdata),
        .haddr(haddr),
        .hwdata(hwdata),
        .hwrite(hwrite),
        .hreadyin(hreadyin),
        .htrans(htrans)
    );

    APB_Interface apb
    (
        .pwrite(pwrite),
        .penable(penable),
        .pselx(temp_selx),
        .paddr(paddr),
        .pwdata(pwdata),
        .pwrite_out(pwrite_out),
        .penable_out(penable_out),
        .psel_out(psel_out),
        .paddr_out(paddr_out),
        .pwdata_out(pwdata_out),
        .prdata(prdata)
    );

    Bridge_top bridge
    (
        .hclk(hclk),
        .hresetn(hresetn),
        .hwrite(hwrite),
        .hreadyin(hreadyin),
        .hwdata(hwdata),
        .haddr(haddr),
        .prdata(prdata),
        .htrans(htrans),
        .pwrite(pwrite),
        .penable(penable),
        .hr_readyout(hreadyout),
        .psel(pselx),
        .paddr(paddr),
        .pwdata(pwdata),
        .hrdata(hrdata)
    );

    initial
    begin
        hclk = 1'b0;
        forever
        begin
            #10 hclk = ~hclk;
        end
    end

    task reset();
    begin
        @(negedge hclk);
        hresetn = 1'b0;
        @(negedge hclk);
        hresetn = 1'b1;
    end
    endtask

    initial
    begin
        reset;
        //ahb.single_write();
        ahb.burst_write();
        ahb.single_read();
    end

endmodule