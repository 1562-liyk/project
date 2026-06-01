library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity project1 is
    port(
        key1,key2,key3,key4,key5 : in  std_logic;
        vote_pass   : out std_logic

    );
end entity project1;

architecture rtl of project1 is
begin
    process(key1,key2,key3,key4,key5)
        variable count : integer range 0 to 5;
    begin
        count := 0;
        -- 拨码 ON = 0 = 赞成
        if key1 = '0' then count := count + 1; end if;
        if key2 = '0' then count := count + 1; end if;
        if key3 = '0' then count := count + 1; end if;
        if key4 = '0' then count := count + 1; end if;
        if key5 = '0' then count := count + 1; end if;

        -- 大于等于3赞成 → 亮灯
        if count >= 3 then
            vote_pass <= '1';
        else
            vote_pass <= '0';
        end if;
    end process;
end architecture rtl;

