library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity counter is
    port(
        clk : in  std_logic;
        rst : in  std_logic;  -- 异步复位，高电平有效
        en  : in  std_logic;  -- 使能信号，高电平计数
        cnt : out std_logic_vector(3 downto 0)
    );
end entity counter;

architecture rtl of counter is
    signal count_reg : unsigned(3 downto 0) := (others => '0');
begin
    process(clk, rst)
    begin
        if rst = '1' then
            count_reg <= (others => '0');
        elsif rising_edge(clk) then
            if en = '1' then
                count_reg <= count_reg + 1;
            end if;
        end if;
    end process;

    cnt <= std_logic_vector(count_reg);
end architecture rtl;
