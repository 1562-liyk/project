library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top is
    port(
       -- 投票器引脚
        key1,key2,key3,key4,key5 : in  std_logic;
        vote_pass               : out std_logic;
        
        -- 计数器引脚
        clk                     : in  std_logic;
        rst                     : in  std_logic;
        en                      : in  std_logic;
        cnt                     : out std_logic_vector(3 downto 0)

        -- 7-seg显示引脚
        anodes   : out std_logic_vector(7 downto 0);
        segments : out std_logic_vector(7 downto 0)
    );
end entity top;

architecture rtl of top is
    signal clk_1hz : std_logic;
	 
	 component project1
        port(
            key1,key2,key3,key4,key5 : in  std_logic;
            vote_pass   : out std_logic
        );
    end component;

    component counter
        port(
            clk : in  std_logic;
            rst : in  std_logic;
            en  : in  std_logic;
            cnt : out std_logic_vector(3 downto 0)
        );
    end component;

    component clk_div
        port(
            clk_50m  : in  std_logic;
            rst      : in  std_logic;
            clk_1hz  : out std_logic
        );
    end component;

component seg_driver 
    generic(
        REFRESH_DIVIDER : integer = 50000
    );
    port(
        clk      : in std_logic;
        rst      : in std_logic;
        seg_data : in std_logic_vector(63 downto 0);
        anodes   : out std_logic_vector(7 downto 0);
        segments : out std_logic_vector(7 downto 0)
    );
end component seg_driver;

    -- signals for 7-seg driver
    signal seg_anodes  : std_logic_vector(7 downto 0);
    signal seg_segments: std_logic_vector(7 downto 0);


	 
begin

  U1: project1 
  port map(
      key1     => key1,
      key2     => key2,
      key3     => key3,
      key4     => key4,
      key5     => key5,
      vote_pass => vote_pass
  );

U3: clk_div
port map(
    clk_50m => clk,
    rst     => rst,
    clk_1hz => clk_1hz
);

U2: counter
port map(
    clk   => clk_1hz, 
    rst   => rst,
    en    => en,
    cnt   => cnt
);

-- Instantiate 7-seg driver, feed it with counter output (placed into LSBs of seg_data)
U4: seg_driver
 generic map(
     REFRESH_DIVIDER => 1000
 )
 port map(
     clk      => clk,
     rst      => rst,
     seg_data => (63 downto 4 => '0') & cnt,
     anodes   => seg_anodes,
     segments => seg_segments
 );

end architecture rtl;

