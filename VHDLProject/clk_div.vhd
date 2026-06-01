library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity clk_div is
    port(
        clk_50m  : in  std_logic;
        rst      : in  std_logic;
        clk_1hz  : out std_logic
    );
end entity clk_div;

architecture rtl of clk_div is
    signal cnt      : integer range 0 to 24999999 := 0;
    signal clk_temp : std_logic := '0';
begin
    process(clk_50m, rst)
    begin
        if rst = '1' then
            cnt <= 0;
            clk_temp <= '0';
        elsif rising_edge(clk_50m) then
            if cnt = 24999999 then
                cnt <= 0;
                clk_temp <= not clk_temp;
            else
                cnt <= cnt + 1;
            end if;
        end if;
    end process;
    clk_1hz <= clk_temp;
end architecture rtl;

