library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 8 anode digit select (阳极位选), 8 segment cathode outputs (段选)
-- seg_data: 8 digits * 8 bits = 64 bits, digit0 in bits 7..0, digit1 in 15..8, ...
entity seg_driver is
    generic(
        REFRESH_DIVIDER : integer := 50000  -- clock ticks per digit
    );
    port(
        clk       : in  std_logic;
        rst       : in  std_logic;
        seg_data  : in  std_logic_vector(63 downto 0); -- 8 digits x 8 segments
        anodes    : out std_logic_vector(7 downto 0);  -- 阳极位选 (one-hot)
        segments  : out std_logic_vector(7 downto 0)   -- 阴极段选 (active high)
    );
end entity seg_driver;

architecture rtl of seg_driver is
    signal scan_idx    : unsigned(2 downto 0) := (others => '0'); -- 0..7
    signal refresh_ctr : unsigned(31 downto 0) := (others => '0');
    signal cur_segs    : std_logic_vector(7 downto 0) := (others => '0');
    signal anode_int   : std_logic_vector(7 downto 0) := (others => '0');
begin
    -- Refresh counter to multiplex digits
    process(clk, rst)
    begin
        if rst = '1' then
            refresh_ctr <= (others => '0');
            scan_idx <= (others => '0');
        elsif rising_edge(clk) then
            if refresh_ctr = to_unsigned(REFRESH_DIVIDER - 1, refresh_ctr'length) then
                refresh_ctr <= (others => '0');
                scan_idx <= scan_idx + 1;
            else
                refresh_ctr <= refresh_ctr + 1;
            end if;
        end if;
    end process;

    -- Select current 8-bit segment pattern for active digit
    process(scan_idx, seg_data)
        variable idx : integer;
    begin
        idx := to_integer(scan_idx);
        cur_segs <= seg_data((idx*8+7) downto (idx*8));
    end process;

    -- One-hot anode enable (阳极位选)
    process(scan_idx)
    begin
        anode_int <= (others => '0');
        anode_int(to_integer(scan_idx)) <= '1';
    end process;

    anodes <= anode_int;
    segments <= cur_segs;

end architecture rtl;
