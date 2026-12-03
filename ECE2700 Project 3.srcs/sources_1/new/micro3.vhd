library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity micro3 is
    Port ( clk, rst : in STD_LOGIC;
           rd, wr : out STD_LOGIC;
           addr : out STD_LOGIC_VECTOR (7 downto 0);
           data : inout STD_LOGIC_VECTOR (7 downto 0));
end micro3;

architecture Structural of micro3 is

    component ALU is
      Port ( A, B : in std_logic_vector(7 downto 0);
             Cin : in std_logic;
             op : in std_logic_vector(2 downto 0);
             Rslt : out std_logic_vector(7 downto 0);
             Cout : out std_logic );
    end component;
    
    component Acc_Reg is
      Port ( clk, rst, Cin : in std_logic;
             alu_in : in std_logic_vector (7 downto 0);
             Cout : out std_logic;
             acc_out : out std_logic_vector (7 downto 0) );
    end component;
    
    component Mem_Interface is
      Port ( read, write : in std_logic;
             acc_in : in std_logic_vector (7 downto 0);
             databus : inout std_logic_vector (7 downto 0);
             internal_bus : out std_logic_vector (7 downto 0) );
    end component;
    
    component Addr_Unit is
      Port ( clk, rst, ld_mar, ld_pc, inc_pc, fetch : in std_logic;
             internal_bus : in std_logic_vector (7 downto 0);
             addr : out std_logic_vector (7 downto 0) );
    end component;
    
    component Controller is
      Port ( clk, rst, carry : in std_logic;
             opcode : in std_logic_vector (7 downto 0);
             rd, wr, fetch, ld_pc, ld_mar, inc_pc : out std_logic;
             op : out std_logic_vector (2 downto 0) );
    end component;
    
    signal alu_cout, carry_flag : std_logic;
    signal rd_sig, wr_sig, fetch, ld_pc, ld_mar, inc_pc : std_logic; -- controller
    signal internal_bus, acc_out, alu_rslt : std_logic_vector(7 downto 0);
    signal op : std_logic_vector(2 downto 0);

begin

    rd <= rd_sig;
    wr <= wr_sig;

    UUT_ALU: ALU port map (
        A => acc_out, B => internal_bus, Cin => carry_flag, op => op,
        Rslt => alu_rslt, Cout => alu_cout );
    
    UUT_ACC: Acc_Reg port map (
        clk => clk, rst => rst, Cin => alu_cout, alu_in => alu_rslt,
        Cout => carry_flag, acc_out => acc_out );

    UUT_MEM: Mem_Interface port map (
        read => rd_sig, write => wr_sig, acc_in => acc_out,
        databus => data, internal_bus => internal_bus );

    UUT_ADDR: Addr_Unit port map (
        clk => clk, rst => rst, ld_mar => ld_mar, ld_pc => ld_pc, inc_pc => inc_pc,
        fetch => fetch, internal_bus => internal_bus, addr => addr );
        
    UUT_CTRL: Controller port map ( 
        clk => clk, rst => rst, carry => carry_flag, opcode => internal_bus,
        rd => rd_sig, wr => wr_sig, fetch => fetch, ld_pc => ld_pc,
        ld_mar => ld_mar, inc_pc => inc_pc, op => op );

end Structural;
