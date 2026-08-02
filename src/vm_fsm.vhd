----------------------------------------------------------------------------------
-- College: Farmingdale State College
-- Course: EET 316
-- Professor: Professor. Radu
-- Engineer: Xhovani Mali
--
-- Create Date: 12/02/2020
-- Project Name: Vending Machine
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity vm_fsm is
    Port ( reset       : in  STD_LOGIC;
           clk         : in  STD_LOGIC;
           cout        : out STD_LOGIC;
           nickel_in   : in  STD_LOGIC;
           dime_in     : in  STD_LOGIC;
           quarter_in  : in  STD_LOGIC;
           nickel_out  : out STD_LOGIC;
           dime_out    : out STD_LOGIC;
           candy_out   : out STD_LOGIC);
end vm_fsm;

architecture Behavioral of vm_fsm is

    -- Clock Divider Signals
    constant TIMECONST : integer := 10; -- Set integer to 87 to get circuit around 1-2 Hz

    signal count0, count1, count2, count3 : integer range 0 to 1000;
    signal D : std_logic := '0';

    -- FSM Signals

    type state_type is
        (s0, s5, s10, s15, s20, s25, s30, s35, s40, s45);

    signal current_state, next_state : state_type;

begin

    -- SLOW CLOCK
    process (clk, D)
    begin

        if clk'event and clk = '1' then
            count0 <= count0 + 1;

            if count0 = TIMECONST then
                count0 <= 0;
                count1 <= count1 + 1;

            elsif count1 = TIMECONST then
                count1 <= 0;
                count2 <= count2 + 1;

            elsif count2 = TIMECONST then
                count2 <= 0;
                count3 <= count3 + 1;

            elsif count3 = TIMECONST then
                count3 <= 0;

                D <= not D;

            end if;
        end if;

        cout <= D;

    end process;

    -- FSM

    process (D, reset, current_state, nickel_in, dime_in, quarter_in)
    begin

        if (reset = '1') then

            current_state <= s0;

        elsif (D'event and D = '1') then

            current_state <= next_state;

        end if;

        case current_state is

            -- Initial State
            when s0 =>
                candy_out  <= '0';
                nickel_out <= '0';
                dime_out   <= '0';

                if (nickel_in = '1') then
                    next_state <= s5;

                elsif (dime_in = '1') then
                    next_state <= s10;

                elsif (quarter_in = '1') then
                    next_state <= s25;

                end if;

            -- State '5'
            when s5 =>
                candy_out  <= '0';
                nickel_out <= '0';
                dime_out   <= '0';

                if (nickel_in = '1') then
                    next_state <= s10;

                elsif (dime_in = '1') then
                    next_state <= s15;

                elsif (quarter_in = '1') then
                    next_state <= s30;

                end if;

            -- State '10'
            when s10 =>
                candy_out  <= '0';
                nickel_out <= '0';
                dime_out   <= '0';

                if (nickel_in = '1') then
                    next_state <= s15;

                elsif (dime_in = '1') then
                    next_state <= s20;

                elsif (quarter_in = '1') then
                    next_state <= s35;

                end if;

            -- State '15'
            when s15 =>
                candy_out  <= '0';
                nickel_out <= '0';
                dime_out   <= '0';

                if (nickel_in = '1') then
                    next_state <= s20;

                elsif (dime_in = '1') then
                    next_state <= s25;

                elsif (quarter_in = '1') then
                    next_state <= s40;

                end if;

            -- State '20'
            when s20 =>
                candy_out  <= '0';
                nickel_out <= '0';
                dime_out   <= '0';

                if (nickel_in = '1') then
                    next_state <= s25;

                elsif (dime_in = '1') then
                    next_state <= s30;

                elsif (quarter_in = '1') then
                    next_state <= s45;

                end if;

            -- State '25'
            when s25 =>
                candy_out  <= '1';
                nickel_out <= '0';
                dime_out   <= '0';
                next_state <= s0;

            -- State '30'
            when s30 =>
                candy_out  <= '1';
                nickel_out <= '1';
                dime_out   <= '0';
                next_state <= s0;

            -- State '35'
            when s35 =>
                candy_out  <= '1';
                nickel_out <= '0';
                dime_out   <= '1';
                next_state <= s0;

            -- State '40'
            when s40 =>
                candy_out  <= '1';
                nickel_out <= '1';
                dime_out   <= '0';
                next_state <= s35;

            -- State '45'
            when s45 =>
                candy_out  <= '1';
                nickel_out <= '0';
                dime_out   <= '1';
                next_state <= s35;

            when others =>
                next_state <= s0;

        end case;
    end process;
end Behavioral;
