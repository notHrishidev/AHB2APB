module Bridge_top
(
    input hclk, hresetn, hwrite, hreadyin,
    input [31:0] hwdata, haddr, prdata,
    input [1:0] htrans,
    output pwrite, penable, hr_readyout,
    output [2:0] psel,
    output [31:0] paddr, pwdata, hrdata
);
    wire valid;
    wire [31:0] hwdata_1, hwdata_2, haddr_1, haddr_2;
    wire [2:0] temp_selx;
    wire [1:0] hresp;

    //AHB Slave instantiation
    AHB_Slave ahb_s
    (
        .hclk(hclk), 
        .hresetn(hresetn),
        .hwrite(hwrite),
        .hreadyin(hreadyin),
        .htrans(htrans),
        .hresp(hresp),
        .hwdata(hwdata),
        .haddr(haddr),
        .prdata(prdata),
        .valid(valid),
        .hwrite_reg(hwrite_reg),
        .haddr_1(haddr_1),
        .haddr_2(haddr_2),
        .hwdata_1(hwdata_1),
        .hwdata_2(hwdata_2),
        .temp_selx(temp_selx),
        .hrdata(hrdata)
    );

    //APB Controller instantiation
    APB_Controller apb_c
    (
        .hclk(hclk),
        .hresetn(hresetn),
        .hwrite(hwrite),
        .hwrite_reg(hwrite_reg),
        .valid(valid),
        .haddr(haddr),
        .haddr_1(haddr_1),
        .haddr_2(haddr_2),
        .hwdata(hwdata),
        .hwdata_1(hwdata_1),
        .hwdata_2(hwdata_2),
        .prdata(prdata),
        .temp_selx(temp_selx),
        .penable(penable),
        .pwrite(pwrite),
        .hr_readyout(hr_readyout),
        .paddr(paddr),
        .pwdata(pwdata),
        .psel(psel)
    );
    
endmodule