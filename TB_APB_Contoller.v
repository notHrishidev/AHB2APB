module APB_Controller_tb();
reg hclk, hresetn, hwrite_reg, hwrite, valid;
reg [31:0] haddr, hwdata, hwdata_1, hwdata_2, haddr_1, haddr_2,prdata;
reg [2:0] temp_selx;
wire penable, pwrite, hr_readyout;
wire[31:0] paddr, pwdata;
wire[2:0] psel;

APB_Controller DUT
(
  .hclk(hclk),
  .hresetn(hresetn),
  .hwrite(hwrite),
  .hwrite_reg(hwrite_reg),
  .valid(valid),
  .haddr(haddr),
  .hwdata(hwdata),
  .hwdata_1(hwdata_1),
  .hwdata_2(hwdata_2),
  .haddr_1(haddr_1),
  .haddr_2(haddr_2),
  .temp_selx(temp_selx),
  .penable(penable),
  .pwrite(pwrite),
  .hr_readyout(hr_readyout),
  .paddr(paddr),
  .pwdata(pwdata),
  .psel(psel),
  .prdata(prdata)
);

initial 
begin
  hclk = 0;
  forever #10 hclk = ~hclk;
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
    reset();
    hwrite = 1'b1;
    hwrite_reg = 1'b1;
    valid = 1'b1;
    haddr = 32'h8000_1000;
    hwdata = 32'h0A;
    hwdata_1 = 32'h87;
    hwdata_2 = 32'h77;
    haddr_1 = 32'h8000_2000;
    haddr_2 = 32'h8000_3000;
    temp_selx = 3'b001;
    prdata = 32'h76;

    #30;
    
    hwrite = 1'b0;  
    valid = 1'b0;

end
endmodule
    