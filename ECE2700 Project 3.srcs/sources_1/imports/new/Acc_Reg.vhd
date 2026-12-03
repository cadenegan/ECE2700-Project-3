library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Acc_Reg is
  Port ( clk, rst, Cin : in std_logic;
         alu_in : in std_logic_vector (7 downto 0);
         Cout : out std_logic;
         acc_out : out std_logic_vector (7 downto 0) );
end Acc_Reg;

architecture Behavioral of Acc_Reg is
begin
    process (clk, rst)
    begin
        -- asynchronous reset sets accumulator output and Cout to zeros
        if rst = '1' then
            acc_out <= "00000000";
            Cout <= '0';
        -- otherwise accumulator output gets the input from the alu
        elsif rising_edge(clk) then
            acc_out <= alu_in;
            Cout <= Cin;
        end if;
    end process;
end Behavioral;
