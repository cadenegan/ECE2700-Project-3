library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Addr_Unit is
  Port ( clk, rst, ld_mar, ld_pc, inc_pc, fetch : in std_logic;
         internal_bus : in std_logic_vector (7 downto 0);
         addr : out std_logic_vector (7 downto 0) );
end Addr_Unit;

architecture Behavioral of Addr_Unit is
    -- adder_8b from project 1 that's also used in the alu
    component Adder_8b is
        Port ( A, B : in std_logic_vector(7 downto 0);
               Cin : in std_logic;
               Sum : out std_logic_vector(7 downto 0);
               Cout : out std_logic );
    end component;
    
    signal pc_reg, pc_plus_1, mar_reg : std_logic_vector(7 downto 0);
    signal dummy_cout : std_logic;

begin
    -- adder_8b is used here to compute pc_reg + 1
    PC_ADDER: Adder_8b port map (
        A => pc_reg, B => "00000001", Cin => '0',
        Sum => pc_plus_1, Cout => dummy_cout );

    process(clk, rst)
    begin
        if rst = '1' then
            pc_reg <= "00000000";
            mar_reg <= "00000000";
        elsif rising_edge(clk) then
            -- if load mar is 1, then load the mar
            if ld_mar = '1' then
                mar_reg <= internal_bus;
            end if;
        -- if load pc is 1, then pc gets internal bus
        if ld_pc = '1' then
            pc_reg <= internal_bus;
        -- if increment pc is 1, pc adds 1 to pc
        elsif inc_pc = '1' then
            pc_reg <= pc_plus_1;
        end if;
    end if;
    end process;
    -- mux output pc when fetch = 1, otherwise output mar
    addr <= pc_reg when fetch = '1' else mar_reg;

end Behavioral;
