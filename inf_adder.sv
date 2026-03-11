
    interface inf_adder #()(
        input logic aclk,
        input logic aresetn
    );
        logic tvalid;
        logic tready;
        logic [8 * 2 - 1 : 0] tdata;
        
    endinterface: inf_adder