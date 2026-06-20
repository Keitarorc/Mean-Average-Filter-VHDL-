----------------------------------------------------------------------------------
-- Engineer: Keitaro Cho
-- Create Date: 06/20/2026 03:21:56 PM
-- Module Name: Mean_Average_Filter - Behavioral
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.numeric_std.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Mean_Average_Filter is
    Port ( 
           clk : in STD_LOGIC;
           rst_n : in STD_LOGIC;
           en_i : in STD_LOGIC;
           data_i : in STD_LOGIC_VECTOR (7 downto 0);
           
           done_o : out STD_LOGIC;
           data_o : out STD_LOGIC_VECTOR (7 downto 0)
         );
end Mean_Average_Filter;

architecture Behavioral of Mean_Average_Filter is

signal max,min: std_logic_vector (7 downto 0);
signal sum: std_logic_vector (11 downto 0);
signal num: std_logic_vector (3 downto 0);

begin


--Created Process to SUM all input values
process(clk)
begin
    if rising_edge(clk) then
        if rst_n = '0' then
            sum <= "00000000";
        elsif en_i = '1' then
            sum <= std_logic_vector(signed(sum) + signed(data_i)); 
        else
            sum <= "00000000";
        end if;
    end if;
end process;

--Created Process to find MIN value
process(clk)
begin
    if rst_n = '0' then
        min <= "11111111";
    elsif en_i = '1' then
        if data_i < min then
            min <= data_i;
        end if;
    else
        min <= "11111111";
    end if;
end process;

--Created Process to find MAX value
process(clk)
begin
    if rst_n = '0' then
        max <= "00000000";
    elsif en_i = '1' then
        if data_i > max then
            max <= data_i;
        end if;
    else
        max <= "00000000";
    end if;
end process;

--Created Process to calculate how many input data has been recieved
process(clk)
begin
    if rising_edge(clk) then
        if rst_n = '0' then
            num <= "00000000";
        elsif en_i = '1' then
            if num = "1010" then
                num <= "0000";
            else
                num <= std_logic_vector(unsigned(num) + 1);
            end if;
        else
            num <= "0000";
        end if; 
    end if;
end process;

--Created Process to calculate data_o
process(clk)
begin
    if rising_edge(clk) then
        if rst_n = '0' then
            data_o <= "00000000";
            done_o <= '0';
        elsif en_i = '1' then
            if num = "1010" then
                data_o <= std_logic_vector(
                            resize(
                              shift_right(
                                signed(sum) 
                                - resize(signed(max),12) 
                                - resize(signed(min),12)
                              ,3)
                            ,8)
                          );
                done_o <= '1';
            else
                data_o <= "00000000";
                done_o <= '0';
            end if;
        else
            data_o <= "00000000";
            done_o <= '0';
        end if; 
    end if;
end process;

end Behavioral;

