library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Controller is
    Port ( clk, rst, carry : in std_logic;
        opcode : in std_logic_vector (7 downto 0);
        rd, wr, fetch, ld_pc, ld_mar, inc_pc : out std_logic;
        op : out std_logic_vector (2 downto 0) );
end Controller;

architecture Behavioral of Controller is
    -- copied from TestMicro3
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
    constant alu_add : std_logic_vector(2 downto 0) := "000";
    constant alu_addc : std_logic_vector(2 downto 0) := "001";
    constant alu_xor : std_logic_vector(2 downto 0) := "010";
    constant alu_load : std_logic_vector(2 downto 0) := "011";
    constant alu_hold : std_logic_vector(2 downto 0) := "100";
    -- states
    type state_type is ( fetchS, haltS, jmpS, njmpS, ldiS,
        addiS, adciS, xoriS, ldmS, addmS, adcmS, xormS, stmS,
        mar_ldmS, mar_addmS, mar_adcmS, mar_xormS, mar_stmS );
    signal state, next_state : state_type;

begin
    -- state register
    process(clk, rst)
    begin
        if rst = '1' then state <= fetchS;
        elsif rising_edge(clk) then state <= next_state;
        end if;
    end process;
    
    -- next state register
    process(state, opcode, carry)
    begin
        next_state <= fetchS; rd <= '0'; wr <= '0'; fetch <= '1';
        ld_pc <= '0'; ld_mar <= '0'; inc_pc <= '0'; op <= alu_hold;
    
        case state is 
            when fetchS =>
                rd <= '1'; fetch <= '1'; inc_pc <= '1'; op <= alu_hold;
                
                case opcode is
                    when op_halt => next_state <= haltS;
                    when op_jmp => next_state <= jmpS;
                    when op_jc =>
                        if carry = '1' then next_state <= jmpS;
                        else next_state <= njmpS; end if;
                    when op_jnc =>
                        if carry = '0' then next_state <= jmpS;
                        else next_state <= njmpS; end if;
                    when op_ldi => next_state <= ldiS;
                    when op_addi => next_state <= addiS;
                    when op_adci => next_state <= adciS;
                    when op_xori => next_state <= xoriS;
                    when op_ldm  => next_state <= mar_ldmS;
                    when op_addm => next_state <= mar_addmS;
                    when op_adcm => next_state <= mar_adcmS;
                    when op_xorm => next_state <= mar_xormS;
                    when op_stm  => next_state <= mar_stmS;
                    when others => next_state <= haltS;
                end case;
                     
            when jmpS =>  -- load jump addr from mem into pc
                rd <= '1'; fetch <= '1'; ld_pc <= '1';
                next_state <= fetchS;
            
            when njmpS =>  -- no jump, increment pc
                rd <= '1'; fetch <= '1'; inc_pc <= '1';
                next_state <= fetchS;
            
            -- execute and increment pc cases
            when ldiS =>  -- load
                rd <= '1'; fetch <= '1'; inc_pc <= '1';
                op <= alu_load; next_state <= fetchS;
                
            when addiS =>  -- add
                rd <= '1'; fetch <= '1'; inc_pc <= '1';
                op <= alu_add; next_state <= fetchS;
                
            when adciS =>  -- add with carry
                rd <= '1'; fetch <= '1'; inc_pc <= '1';
                op <= alu_addc; next_state <= fetchS;
                
            when xoriS =>  -- xor
                rd <= '1'; fetch <= '1'; inc_pc <= '1';
                op <= alu_xor; next_state <= fetchS;
            
            -- load address into MAR and increment pc cases
            when mar_ldmS =>  -- load
                rd <= '1'; fetch <= '1'; inc_pc <= '1'; ld_mar <= '1';
                next_state <= ldmS;

            when mar_addmS =>  -- add
                rd <= '1'; fetch <= '1'; inc_pc <= '1'; ld_mar <= '1';
                next_state <= addmS;

            when mar_adcmS =>  -- add with carry
                rd <= '1'; fetch <= '1'; inc_pc <= '1'; ld_mar <= '1';
                next_state <= adcmS;

            when mar_xormS =>  -- xor
                rd <= '1'; fetch <= '1'; inc_pc <= '1'; ld_mar <= '1';
                next_state <= xormS;

            when mar_stmS =>  -- hold
                rd <= '1'; fetch <= '1'; inc_pc <= '1'; ld_mar <= '1';
                next_state <= stmS;
            
            -- use MAR on address bus to rd/wr cases
            when ldmS =>  -- load
                rd <= '1'; fetch <= '0'; op <= alu_load;
                next_state <= fetchS;

            when addmS =>  -- add
                rd <= '1'; fetch <= '0'; op <= alu_add;
                next_state <= fetchS;

            when adcmS =>  -- add with carry
                rd <= '1'; fetch <= '0'; op <= alu_addc;
                next_state <= fetchS;

            when xormS =>  -- xor
                rd <= '1'; fetch <= '0'; op <= alu_xor;
                next_state <= fetchS;

            when stmS =>  -- hold
                rd <= '0'; wr <= '1'; fetch <= '0'; op <= alu_hold;
                next_state <= fetchS;
            
            -- stop running until reset case
            when haltS =>
                rd <= '0'; wr <= '0'; inc_pc <= '0';
                next_state <= haltS;
        end case;
        
    end process;
end Behavioral;