library verilog;
use verilog.vl_types.all;
entity APB_MEM is
    generic(
        idle            : vl_logic_vector(1 downto 0) := (Hi0, Hi0);
        setup           : vl_logic_vector(1 downto 0) := (Hi0, Hi1);
        \access\        : vl_logic_vector(1 downto 0) := (Hi1, Hi0)
    );
    port(
        Pclk            : in     vl_logic;
        Prst            : in     vl_logic;
        Paddr           : in     vl_logic_vector(4 downto 0);
        Pselx           : in     vl_logic;
        Penable         : in     vl_logic;
        Pwrite          : in     vl_logic;
        Pwdata          : in     vl_logic_vector(31 downto 0);
        Pready          : out    vl_logic;
        Pslverr         : out    vl_logic;
        Prdata          : out    vl_logic_vector(31 downto 0);
        temp            : out    vl_logic_vector(31 downto 0)
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of idle : constant is 2;
    attribute mti_svvh_generic_type of setup : constant is 2;
    attribute mti_svvh_generic_type of \access\ : constant is 2;
end APB_MEM;
