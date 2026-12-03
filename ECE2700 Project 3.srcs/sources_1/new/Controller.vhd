library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Controller is
  Port ( clk, rst, carry : in std_logic;
         opcode : in std_logic_vector (7 downto 0);
         rd, wr, fetch, ld_pc, ld_mar, inc_pc : out std_logic;
         op : out std_logic_vector (2 downto 0) );
end Controller;

architecture Behavioral of Controller is
    -- from TestMicro3
    constant op_halt:  std_logic_vector(7 downto 0) := X"00";
	constant op_jmp:   std_logic_vector(7 downto 0) := X"01";
	constant op_jc:    std_logic_vector(7 downto 0) := X"02";
	constant op_jnc:   std_logic_vector(7 downto 0) := X"03";
	constant op_ldi:   std_logic_vector(7 downto 0) := X"10";
	constant op_addi:  std_logic_vector(7 downto 0) := X"11";
	constant op_adci:  std_logic_vector(7 downto 0) := X"12";
	constant op_xori:  std_logic_vector(7 downto 0) := X"13";
	constant op_ldm:   std_logic_vector(7 downto 0) := X"20";
	constant op_addm:  std_logic_vector(7 downto 0) := X"21";
	constant op_adcm:  std_logic_vector(7 downto 0) := X"22";
	constant op_xorm:  std_logic_vector(7 downto 0) := X"23";
	constant op_stm:   std_logic_vector(7 downto 0) := X"30";
    -- from ALU
    constant alu_add  : std_logic_vector(2 downto 0) := "000";
    constant alu_addc : std_logic_vector(2 downto 0) := "001";
    constant alu_exor : std_logic_vector(2 downto 0) := "010";
    constant alu_load : std_logic_vector(2 downto 0) := "011";
    constant alu_hold : std_logic_vector(2 downto 0) := "100";

    type state_type is ( );
    signal state, next_state : state_type;

begin
    process(clk, rst)
    begin
        if rst = '1' then
            state <= ;
        elsif rising_edge(clk) then state <= next_state;
        end if;
    end process;
    
    process(state, opcode, carry)
    begin
    
    
    
        case state is 
            when  =>
        
        
        end case;
    end process;
    
    
     
end Behavioral;
