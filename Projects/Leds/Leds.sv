module Leds(
input logic inclk25Mhz,
output logic J1_R0,
output logic J1_G0,
output logic J1_B0,
output logic J1_R1,
output logic J1_G1,
output logic J1_B1,
output logic hub75_A,
output logic hub75_B,
output logic phy_reset_n);

	logic clk;
	logic pllLock;
	logic rst;
	
	assign phy_reset_n = 1'b1;
	
	pll pll_inst(inclk25Mhz,clk,pllLock);
	
	localparam int CLK = 25_000_000;
	localparam int SEC = CLK;
	localparam int US = CLK / 1_000_000;  // cycles per microsecond
    localparam int MS = CLK / 1_000;      // cycles per millisecond
	
	localparam RESET_ON_CYC = 5;
	localparam int RESET_ON_CYC_WIDTH = $clog2(RESET_ON_CYC+1);

    // Reset counter, initialized to RESET_ON_CYC
    logic [RESET_ON_CYC_WIDTH-1:0] cnt = RESET_ON_CYC[RESET_ON_CYC_WIDTH-1:0];

    always_ff @(posedge clk) begin
        if (pllLock && cnt != '0)
            cnt <= cnt - 1;
    end

    assign rst = (pllLock && cnt != '0);
	
	logic[$clog2(SEC+1):0] delay_cnt;
	
	always_ff @(posedge clk,posedge rst) begin
		if(rst) delay_cnt <= SEC/4;
		else if(delay_cnt == 0) delay_cnt <= SEC/4;
		else delay_cnt <= delay_cnt - 1;
	end
	
	logic [7:0] cnt_1;
	logic dir;
	
	always_ff @(posedge clk, posedge rst) begin
		if(rst) begin
			cnt_1 <= '0;
			dir <= '0;
		end
		else if(cnt_1 == 0) begin
			cnt_1 <= 1;
			dir <= ~dir;
		end
		else if(delay_cnt == 1) cnt_1 <= cnt_1 << 1;
	end
	
	always_comb begin
		J1_G0 = dir?~cnt_1[0]:~cnt_1[7];
		J1_R0 = dir?~cnt_1[1]:~cnt_1[6];
		J1_B0 = dir?~cnt_1[2]:~cnt_1[5];
		J1_R1 = dir?~cnt_1[3]:~cnt_1[4];
		J1_G1 = dir?~cnt_1[4]:~cnt_1[3];
		J1_B1 = dir?~cnt_1[5]:~cnt_1[2];
		hub75_B = dir?~cnt_1[6]:~cnt_1[1];
		hub75_A = dir?~cnt_1[7]:~cnt_1[0];		
	end
	

endmodule



