#!/bin/bash

read -p 'enter the directory name for your rtl: ' design
tb_dir="${design}_tb"

mkdir -p $tb_dir




cat << EOF > $tb_dir/top.sv
module top;
bit clk,rst;

//clock generation
always #5 clk = ~clk;

//interface instance
intrf_$design pif(clk,rst);

//dut instance

initial begin
    rst=1;
    clk=0;

    repeat (2) @(posedge clk);
        rst=0;
    end

    //testbench logic
end

endmodule
EOF

cat << EOF > $tb_dir/env_$design.sv
class env_$design;
    agent_$design agent;
    sbd_$design sbd;
    
    task run();
        agent.run();
        sbd.run();

        //any run logic if needed

    endtask

endclass
EOF

cat << EOF > $tb_dir/agent_$design.sv
class agent_$design;
    gen_$design gen;
    drv_$design drv;
    mon_$design mon;
    cov_$design cov;

    //agent functionality

    task run();
        $display("agent is running");
        gen=new();
        drv=new();
        mon=new();
        cov=new();

        fork
            gen.run();
            drv.run();
            mon.run();
            cov.run();
        join
    endtask
endclass
EOF

cat << EOF > $tb_dir/tx_$design.sv
class tx_$design;
    //declare input signals
    //declare output signals

    function void print(input string str="tx");
        $display("----%s----",str);
        //display the signals
    endfunction

    //constrains if any

endclass
EOF

cat << EOF > $tb_dir/gen_$design.sv
class gen_$design;
    tx_$design tx;

    task run();

        case(//case_posibility//);

        //test cases

        //print transactions
        endcase
    endtask
endclass
EOF

cat << EOF > $tb_dir/drv_$design.sv
class drv_$design;
    tx_$design tx;
    virtual intrf_$design vif;
    task run();
		vif=top.pif;
		forever begin
		$display("bfm functionality");
			common::gen2drv.get(tx);
			drive_tx(tx);
			tx.print("driver_tx");
		end
    endtask

    task drive_tx(tx_$design tx);

        //drive logic

    endtask
endclass
EOF

cat << EOF > $tb_dir/mon_$design.sv
class mon_$design;
    virtual intrf_$design vif;
    tx_$design tx;
    task run();
        vif=top.pif;
        $display("moniter functionality");
        forever begin

        //moniter logic
        
        
        common::mon2cov.put(tx);
        common::mon2sbd.put(tx);
        tx.print("moniter_tx");
        end
    endtask
endclass
EOF

cat << EOF > $tb_dir/cov_$design.sv
class cov_$design;
    tx_$design tx;
    covergroup cg_$design;

        //coverpoints and bins 

    endgroup
    function new();
        cg_$design=new();
    endfunction

    task run();
        forever begin
                $display("coverage functionality");
                common::mon2cov.get(tx);
                tx.print("coverage_tx");
                cg_$design.sample();
        end
    endtask
endclass
EOF

cat << EOF > $tb_dir/sbd_$design.sv
class sbd_$design;
    tx_$design tx;
    task run();
        forever begin
            $display("scoreboard functionality");
            common::mon2sbd.get(tx);
            tx.print("sbd_tx");

            //scoreboard logic: compare expected values with actual values
        
        end
    endtask
endclass
EOF

cat << EOF > $tb_dir/intrf_$design.sv
    interface intrf_$design(input reg clk,rst);
        //declare signals

        clocking drv_cd  @(posedge clk);
            //driver clocking block logic

        endclocking
        clocking mon_cb @(posedge clk);
            //moniter clocking block logic

        endclocking

        //assertions

    endinterface
EOF

cat << EOF > $tb_dir/common.sv
//declare global signals
class common;
static mailbox gen2drv=new();
static mailbox mon2cov=new();
static mailbox mon2sbd=new();

//declare static signals or properties

endclass
EOF


output_file="file_list.f "

for file in "$tb_dir"/*; do
    if [ -f "$file" ]; then
        basename  "$file" >> $tb_dir/$output_file
    fi
done

echo "//======================================================="
echo "//Test bench Top"
echo "//design : $design"
echo "//status : completed"
echo "//Testbench template for your $design rtl is generated"
echo "//======================================================="

