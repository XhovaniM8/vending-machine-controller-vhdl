----------------------------------------------------------------------------------
-- College: Farmingdale State College
-- Course: EET 316
-- Professor: Professor. Radu
-- Engineer: Xhovani Mali
--
-- Create Date: 12/02/2020
-- Project Name: Vending Machine
-- Notes:
-- This testbench has been automatically generated using types std_logic and
-- std_logic_vector for the ports of the unit under test.  Xilinx recommends
-- that these types always be used for the top-level I/O of a design in order
-- to guarantee that the testbench will bind correctly to the post-implementation
-- simulation model.
----------------------------------------------------------------------------------

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY vm_fsm_tb IS
END vm_fsm_tb;

ARCHITECTURE behavior OF vm_fsm_tb IS

    -- Component Declaration for the Unit Under Test (UUT)

    COMPONENT vm_fsm
    PORT(
         reset      : IN  std_logic;
         clk        : IN  std_logic;
         cout       : OUT std_logic;
         nickel_in  : IN  std_logic;
         dime_in    : IN  std_logic;
         quarter_in : IN  std_logic;
         nickel_out : OUT std_logic;
         dime_out   : OUT std_logic;
         candy_out  : OUT std_logic
        );
    END COMPONENT;

    --Inputs
    signal reset      : std_logic := '0';
    signal clk        : std_logic := '0';
    signal nickel_in  : std_logic := '0';
    signal dime_in    : std_logic := '0';
    signal quarter_in : std_logic := '0';

    --Outputs
    signal cout       : std_logic;
    signal nickel_out : std_logic;
    signal dime_out   : std_logic;
    signal candy_out  : std_logic;

    -- Clock period definitions
    constant clk_period : time := 10 ns;

BEGIN

    -- Instantiate the Unit Under Test (UUT)
    uut: vm_fsm PORT MAP (
          reset      => reset,
          clk        => clk,
          cout       => cout,
          nickel_in  => nickel_in,
          dime_in    => dime_in,
          quarter_in => quarter_in,
          nickel_out => nickel_out,
          dime_out   => dime_out,
          candy_out  => candy_out
        );

    -- Clock process definitions
    clk_process : process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin

        wait for 100 us;

        wait for 100 us;
        reset <= '1';
        wait for 100 us;
        reset <= '0';

        wait for 200 us;
        nickel_in <= '1';
        wait for 200 us;
        quarter_in <= '1';
        wait for 200 us;
        nickel_in <= '0';
        wait for 200 us;
        quarter_in <= '0';

        wait for 750 us;
        dime_in <= '1';
        wait for 250 us;
        dime_in <= '0';

        wait for 250 us;
        dime_in <= '1';
        wait for 250 us;
        dime_in <= '0';

        wait for 250 us;
        dime_in <= '1';
        wait for 250 us;
        dime_in <= '0';

        wait for 500 us;
        dime_in <= '1';
        wait for 250 us;
        dime_in <= '0';

        wait for 250 us;
        dime_in <= '1';
        wait for 250 us;
        dime_in <= '0';

        wait for 300 us;
        quarter_in <= '1';
        wait for 300 us;
        quarter_in <= '0';

        wait;
    end process;

END;
