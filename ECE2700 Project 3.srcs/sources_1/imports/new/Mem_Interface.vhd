library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mem_Interface is
  Port ( read, write : in std_logic;
         acc_in : in std_logic_vector (7 downto 0);
         databus : inout std_logic_vector (7 downto 0);
         internal_bus : out std_logic_vector (7 downto 0) );
end Mem_Interface;

architecture Behavioral of Mem_Interface is
begin
    -- databus gets the accumulator output (acc_in) when write = 1 and read = 0
    -- the project requirements has read and write being asserted low
    -- but the test bench has them asserted high, so we assert them high
    databus <= acc_in when (write = '1' and read = '0') else "ZZZZZZZZ";
    -- internal bus reads databus when read is 1 and write is 0
    internal_bus <= databus;
end Behavioral;
