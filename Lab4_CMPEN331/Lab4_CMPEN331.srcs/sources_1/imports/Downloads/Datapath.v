`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Penn State
// Engineer: Armin Rejaie
// 
// Create Date: [10/25/2026]
// Design Name: Lab 3 - Instruction Fetch and Decode
// Module Name: datapath
// Project Name: Lab 3 - Instruction Fetch and Decode
// Target Devices: XC7Z010-CLG400-1
// Description: Implementation of IF and ID stages of a 5-stage pipelined CPU
// 
// Instructions to implement:
//   Address 100: lw $v0, 00($at)  ->  lw $2, 0($1)
//   Address 104: lw $v1, 04($at)  ->  lw $3, 4($1)
//   Assume register $at ($1) has value 0
//
//////////////////////////////////////////////////////////////////////////////////

//==============================================================================
// TOP-LEVEL DATAPATH MODULE
//==============================================================================
// This module connects all the pipeline stages together.
// Input:  clk - clock signal
// Output: None (all signals are internal)
//
// You need to:
// 1. Declare all internal wires to connect the modules
// 2. Instantiate all 9 modules and connect them properly
// 3. Decode the instruction fields (op, rs, rt, rd, func, imm) from dinstOut
//==============================================================================

module Datapath(
    input clk
);

// *********************************************************
// ALL WE HAVE TO DO IS INSTANTIATE WBMUX AND NEW INPUTS FOR 
// REG FILE AND THEIR CORRESPONDING WIRES!!!!!!!!!!!!!!!!!!
// *********************************************************


    // TODO: Declare wires for IF stage
    // Hint: You need wires for pc, nextpc, instOut
    wire [31:0] pc, nextpc, instOut;
    
    // TODO: Declare wire for IF/ID pipeline register output
    // Hint: dinstOut holds the instruction in the ID stage
    wire [31:0] dinstOut;
    
    // TODO: Decode instruction fields from dinstOut
    // Hint: Use assign statements to extract:
    //   Example: op    = dinstOut[31:26]  (6 bits - opcode)
    wire [5:0] op, func;
    wire [4:0] rs, rt, rd;
    wire [15:0] imm;
    
   assign op = dinstOut[31:26]; // 1000 1100
   assign rs = dinstOut[25:21];
   assign rt = dinstOut[20:16];
   assign rd = dinstOut[15:11];
   assign imm = dinstOut[15:0];
   assign func = dinstOut[5:0];

    
    // TODO: Declare wires for control unit outputs
    // Hint: wreg, m2reg, wmem, aluc[3:0], aluimm, regrt
    wire wreg, m2reg, wmem, aluimm, regrt;
    wire [3:0] aluc;
    
    // TODO: Declare wires for ID stage
    // Hint: destReg[4:0], qa[31:0], qb[31:0], imm32[31:0]
    wire [4:0] destReg;
    wire [31:0] qa, qb, imm32;
    
    // TODO: Declare wires for ID/EXE pipeline register outputs
    // Hint: Use 'e' prefix for EXE stage signals (ewreg, em2reg, etc.)
    wire ewreg, em2reg, ewmem, ealuimm;
    wire [3:0] ealuc;
    wire [4:0] edestReg;
    wire [31:0] eqa, eqb, eimm32;
    
    // TODO: Declare wires for EXE stage
    wire [31:0] b;
    wire [31:0] r;
    
    // TODO: Declare wires for EXE/MEM pipeline register outputs
    wire mwreg, mm2reg, mwmem;
    wire [4:0] mdestReg;
    wire [31:0] mr;
    wire [31:0] mqb;
    
    // TODO: Declare wire for MEM stage
    wire [31:0] mdo;
    
    // TODO: Declare wires for MEM/WB pipeline register outputs
    wire wwreg, wm2reg;
    wire [4:0] wdestReg;
    wire [31:0] wr;
    wire [31:0] wdo;
    
    //==========================================================================
    // STAGE 1: INSTRUCTION FETCH (IF) - Instantiate modules
    //==========================================================================
    
    // TODO: Instantiate PC (Program Counter)
    PC programCounter (clk, nextpc, pc);
    
    // TODO: Instantiate PCAdd4 (PC + 4 Adder)
    PCAdd4 programCounterPlus4 (pc, nextpc);
    
    // TODO: Instantiate IM (Instruction Memory)
    IM instructionMemory (pc, instOut);
    
    // TODO: Instantiate IFID (IF/ID Pipeline Register)
    IFID instructionFetchInstructionDecode (clk, instOut, dinstOut);

    //==========================================================================
    // STAGE 2: INSTRUCTION DECODE (ID) - Instantiate modules
    //==========================================================================
    
    // TODO: Instantiate CU (Control Unit)
    CU controlUnit (op, func, wreg, m2reg, wmem, aluc, aluimm, regrt);
    
    // TODO: Instantiate Regfile (Register File)
    Regfile registerFile (rs, rt, qa, qb);
    
    // TODO: Instantiate Mux (Regrt Multiplexer)
    Mux regrtMultiplexer (rd, rt, regrt, destReg);
    
    // TODO: Instantiate Ext (Sign Extender)
    Ext signExtender (imm, imm32);
    
    // TODO: Instantiate IDEXE (ID/EXE Pipeline Register)
    IDEXE instructionDecodeExecution (clk, wreg, m2reg, wmem, aluc,
    aluimm, destReg, qa, qb, imm32, ewreg, em2reg, ewmem, ealuc, 
    ealuimm, edestReg, eqa, eqb, eimm32);
    
    //==========================================================================
    // STAGE 3: EXECUTION (EXE) - Instantiate modules
    //==========================================================================

    // TODO: Instantiate ALUMUX (ALU Multiplexer)
    ALUMux aluMultiplexer (eqb, eimm32, ealuimm, b);
    
     // TODO: Instantiate ALU (Arithmetic Logic Unit)
     ALU arithmeticLogicUnit (eqa, b, ealuc, r);
     
     // TODO: Instantiate EXEMEM (EXE/MEM Pipeline Register)
     EXEMEM executionMemoryAccess (ewreg, em2reg, ewmem, edestReg, r, eqb,
     clk, mwreg, mm2reg, mwmem, mdestReg, mr, mqb);
     
    //==========================================================================
    // STAGE 4: MEMORY ACCESS (MEM) - Instantiate modules
    //==========================================================================
    
    // TODO: Instantiate dataMemory (Data Memory)
    dataMemory dataMem (mr, mqb, mwmem, clk, mdo);
    
    // TODO: Instantiate MEMWB (MEM/WB Pipeline Register)
    MEMWB memoryWriteBack (mwreg, mm2reg, mdestReg, mr, mdo, clk,
    wwreg, wm2reg, wdestReg, wr, wdo);
    
endmodule


//==============================================================================
// STAGE 1: INSTRUCTION FETCH (IF) MODULES
//==============================================================================

//------------------------------------------------------------------------------
// PC - Program Counter
//------------------------------------------------------------------------------
// Holds the address of the current instruction being fetched.
// Starts at address 100 as specified in the lab.
//
// Inputs:
//   clk     - clock signal (update PC on positive edge)
//   nextpc  - the next PC value (PC + 4)
//
// Outputs:
//   pc      - current program counter value (32 bits)
//
// Hints:
//   - Use an initial block to set pc = 100
//   - Use always @(posedge clk) to update pc with nextpc
//   - Use non-blocking assignment (<=) in sequential logic
//------------------------------------------------------------------------------

module PC(
    input clk,
    input [31:0] nextpc,
    output reg [31:0] pc
);
    // TODO: Implement the program counter
    // Initialize pc to 100, update to nextpc on each clock edge
     initial 
     begin
        pc[31:0] = 32'd100; // Intiailize pc to 100
    end
    
    always @(posedge clk)
    begin
        pc <= nextpc;   // Update pc with nextpc on each positive edge of clk
    end
endmodule


//------------------------------------------------------------------------------
// PCAdd4 - PC + 4 Adder
//------------------------------------------------------------------------------
// Calculates the address of the next sequential instruction.
//
// Inputs:
//   pc      - current program counter value (32 bits)
//
// Outputs:
//   nextpc  - next program counter value (pc + 4) (32 bits)
//
// Hints:
//   - This is combinational logic, use always @(*)
//------------------------------------------------------------------------------

module PCAdd4(
    input [31:0] pc,
    output reg [31:0] nextpc
);
    always @(*) 
    begin
        nextpc = pc + 4;    // PC + 4
    end
    // TODO: Implement the PC + 4 adder
    
endmodule


//------------------------------------------------------------------------------
// IM - Instruction Memory
//------------------------------------------------------------------------------
// Stores the program instructions. Read-only memory.
// Address 100 (index 25) and 104 (index 26) contain the lw instructions.
//
// Inputs:
//   pc      - program counter (address to read from) (32 bits)
//
// Outputs:
//   instOut - instruction at the given address (32 bits)
//
// Hints:
//   - Declare a reg array: reg [31:0] instructions [0:127]
//   - Use initial block 
//------------------------------------------------------------------------------

module IM(
    input [31:0] pc,
    output reg [31:0] instOut
);
    // TODO: Declare instruction memory array
    reg [31:0] instructions [0:127];
    
    // TODO: Initialize instructions at index 25 and 26
    initial 
    begin
    instructions[25] = {     // lw $2, 00($1)
        6'b100011,  // op
        5'b00001,    // rs --> $1
        5'b00010,    // rt --> $2
        16'b0000000000000000    // imm
    };
    
    instructions[26] = {    // lw $3, 04($1)
        6'b100011,  // op
        5'b00001,    // rs
        5'b00011,    // rt
        16'b0000000000000100   // imm
    };
    
    instructions[27] = { // lw $4, 08($1)
        6'b100011,  // op
        5'b00001,    // rs
        5'b00100,    // rt
        16'b0000000000001000   // imm
    };
    
    instructions[28] = { // lw $5, 12($1)
        6'b100011,  // op
        5'b00001,    // rs
        5'b00101,    // rt
        16'b0000000000001100   // imm
    };
    
    instructions[29] = { // add $6, $2, $10
        6'b000000,  // op
        5'b00110,    // rs
        5'b00010,    // rt
        5'b01010,   // rd
        5'b00000,   // shamt
        6'b100000  // func
    };
    
    end
    
    // TODO: Read instruction based on pc (use pc >> 2 or pc / 4 as index)
    
    always @(*)
    begin
        instOut = instructions[pc >> 2];    // Gives instructions[25] at start of program, passes the instruction
    end
    
endmodule


//------------------------------------------------------------------------------
// IFID - IF/ID Pipeline Register
//------------------------------------------------------------------------------
// Stores the instruction fetched in IF stage for use in ID stage.
// Updates on the positive edge of the clock.
//
// Inputs:
//   clk     - clock signal
//   instOut - instruction from instruction memory (32 bits)
//
// Outputs:
//   dinstOut - instruction passed to ID stage (32 bits)
//
// Hints:
//   - Use always @(posedge clk)
//   - Use non-blocking assignment (<=)
//------------------------------------------------------------------------------

module IFID(
    input clk,
    input [31:0] instOut,
    output reg [31:0] dinstOut
);
    // TODO: Implement the IF/ID pipeline register
    always @(posedge clk)
    begin
        dinstOut <= instOut; // Sets dinstOut to instOut at every posedge of clk
    end
    
endmodule


//==============================================================================
// STAGE 2: INSTRUCTION DECODE (ID) MODULES
//==============================================================================

//------------------------------------------------------------------------------
// CU - Control Unit
//------------------------------------------------------------------------------
// Generates control signals based on the opcode and function code.
//
// Inputs:
//   op      - opcode field from instruction (6 bits)
//   func    - function field from instruction (6 bits)
//
// Outputs:
//   wreg    - write enable for register file (1 bit)
//   m2reg   - memory to register (1 = load data from memory) (1 bit)
//   wmem    - write enable for data memory (1 bit)
//   aluc    - ALU control signals (4 bits)
//   aluimm  - ALU source B select (1 = use immediate) (1 bit)
//   regrt   - register destination select (0 = rd, 1 = rt) (1 bit)
//
// Hints:
//   - Use a case statement on the opcode
//   - Add a default case to handle undefined opcodes
//------------------------------------------------------------------------------

module CU(
    input [5:0] op,
    input [5:0] func,
    output reg wreg,    // writeRegister
    output reg m2reg,   // memoryToRegister
    output reg wmem,    // writeMemory
    output reg [3:0] aluc,  // ALU Control
    output reg aluimm,  // ALU immediate
    output reg regrt    // Register rt
);
    // TODO: Implement the control unit using a case statement
    
    always @(*) 
    begin
    wreg = 0;
    m2reg = 0;
    wmem = 0;
    aluc = 4'b0000;
    aluimm = 0;
    regrt = 0;
    
        case (op)
            6'b000000:  // r-types
            begin
                case (func)
                    6'b100000: // ADD instruction
                    begin
                    wreg = 1;
                    m2reg = 0;
                    wmem = 0;
                    aluc = 4'b0010;
                    aluimm = 0;
                    regrt = 0;
                    end
                    
                    6'b100010: // SUBTRACT instruction
                    begin
                    wreg = 1;
                    m2reg = 0;
                    wmem = 0;
                    aluc = 4'b0110;
                    aluimm = 0;
                    regrt = 0;
                    end
                    
                    6'b100100: // AND instruction
                    begin
                    wreg = 1;
                    m2reg = 0;
                    wmem = 0;
                    aluc = 4'b0000;
                    aluimm = 0;
                    regrt = 0;
                    end
                    
                    6'b100101: // OR instruction
                    begin
                    wreg = 1;
                    m2reg = 0;
                    wmem = 0;
                    aluc = 4'b0001;
                    aluimm = 0;
                    regrt = 0;
                    end
                    
                    6'b101010: // Set on less than instruction
                    begin
                    wreg = 1;
                    m2reg = 0;
                    wmem = 0;
                    aluc = 4'b0111;
                    aluimm = 0;
                    regrt = 0;
                    end
                    
                    default:
                    begin
                    wreg = 0;
                    m2reg = 0;
                    wmem = 0;
                    aluc = 4'b0000;
                    aluimm = 0;
                    regrt = 0;
                    end
                    
                endcase
            end
            6'b100011:  // LOAD WORD instruction
            begin
                wreg = 1;
                m2reg = 1;
                wmem = 0;
                aluc = 4'b0010;
                aluimm = 1;
                regrt = 1;
            end
            6'b101011:  // STORE WORD instruction
            begin
                wreg = 0;
                m2reg = 0;
                wmem = 1;
                aluc = 4'b0010;
                aluimm = 1;
                regrt = 1;
            end
            6'b000100:  // Branch-if-equal instruction
            begin
                wreg = 0;
                m2reg = 0;
                wmem = 0;
                aluc = 4'b0110;
                aluimm = 0;
                regrt = 0;
            end
            default:    // If invalid OP-code
            begin
                wreg = 0;
                m2reg = 0;
                wmem = 0;
                aluc = 4'b0000;
                aluimm = 0;
                regrt = 0;
            end
        endcase 
    end
endmodule


//------------------------------------------------------------------------------
// Regfile - Register File
//------------------------------------------------------------------------------
// Contains 32 general-purpose registers. Provides two read ports.
// All registers should be initialized to 0.
//
// Inputs:
//   rs      - source register 1 address (5 bits)
//   rt      - source register 2 address (5 bits)
//   wdestReg - destination register we write to (5 bits)
//   wbData - data we write to wdestReg (32 bits)
//   wwreg - write enable (1 bit)
//   clk - clock (1 bit)
//
// Outputs:
//   qa      - data from register rs (32 bits)
//   qb      - data from register rt (32 bits)
//
// Hints:
//   - Declare a reg array: reg [31:0] registers [0:31]
//   - Use a for loop in initial block to set all registers to 0
//   - Use always @(*) for combinational read logic
//------------------------------------------------------------------------------

module Regfile(
    input [4:0] rs,
    input [4:0] rt,
    input [4:0] wdestReg,
    input [31:0] wbData,
    input wwreg,
    input clk,
    output reg [31:0] qa,
    output reg [31:0] qb
);
    // TODO: Declare register array
    reg [31:0] registers [0:31];
    
    // TODO: Initialize all 32 registers to 0
    integer i; 
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
           registers[i] = 32'b00000000000000000000000000000000;
        end
    end
        
    // TODO: Read registers based on rs and rt
    
    always @(*)
    begin
        qa = registers[rs];
        qb = registers[rt];
    end
    
    always @(negedge clk)
    begin
        case(wwreg)
        1: registers[wdestReg] = wbData;
        endcase
    end
endmodule


//------------------------------------------------------------------------------
// Mux - Regrt Multiplexer
//------------------------------------------------------------------------------
// Selects the destination register number.
// For R-type instructions, destination is rd.
// For I-type instructions (like lw), destination is rt.
//
// Inputs:
//   rd      - destination register for R-type (5 bits)
//   rt      - destination register for I-type (5 bits)
//   regrt   - select signal (0 = rd, 1 = rt)
//
// Outputs:
//   destReg - selected destination register (5 bits)
//
// Hints:
//   - Use if-else
//   - When regrt = 0, select rd
//   - When regrt = 1, select rt
//------------------------------------------------------------------------------

module Mux(
    input [4:0] rd,
    input [4:0] rt,
    input regrt,
    output reg [4:0] destReg
);
    // TODO: Implement the multiplexer
    always @(*) 
    begin
        case(regrt)
        0: destReg = rd;    
        1: destReg = rt;
        endcase
    end
endmodule


//------------------------------------------------------------------------------
// Ext - Immediate Extender
//------------------------------------------------------------------------------
// Extends the 16-bit immediate value to 32 bits using sign extension.
//
// Inputs:
//   imm     - 16-bit immediate value from instruction
//
// Outputs:
//   imm32   - 32-bit sign-extended immediate
//
// Hints:
//   - Use concatenation with replication
//   - imm[15] is the sign bit
//   - Replicate the sign bit 16 times and concatenate with original imm
//------------------------------------------------------------------------------

module Ext(
    input [15:0] imm,
    output reg [31:0] imm32
);
    // TODO: Implement sign extension
    always @(*)
    begin
    imm32 = {{16{imm[15]}}, imm};
    end
    
endmodule


//------------------------------------------------------------------------------
// IDEXE - ID/EXE Pipeline Register
//------------------------------------------------------------------------------
// Stores all control signals and data from ID stage for use in EXE stage.
// Updates on the positive edge of the clock.
//
// Inputs:
//   clk     - clock signal
//   wreg    - write register enable (1 bit)
//   m2reg   - memory to register (1 bit)
//   wmem    - write memory enable (1 bit)
//   aluc    - ALU control (4 bits)
//   aluimm  - ALU immediate select (1 bit)
//   destReg - destination register (5 bits)
//   qa      - register data A (32 bits)
//   qb      - register data B (32 bits)
//   imm32   - sign-extended immediate (32 bits)
//
// Outputs (active in EXE stage, prefix 'e'):
//   ewreg   - write register enable
//   em2reg  - memory to register
//   ewmem   - write memory enable
//   ealuc   - ALU control
//   ealuimm - ALU immediate select
//   edestReg - destination register
//   eqa     - register data A
//   eqb     - register data B
//   eimm32  - sign-extended immediate
//
// Hints:
//   - Use always @(posedge clk)
//   - Use non-blocking assignments (<=)
//   - Transfer each input to its corresponding output
//------------------------------------------------------------------------------

module IDEXE(
    input clk,
    input wreg,
    input m2reg,
    input wmem,
    input [3:0] aluc,
    input aluimm,
    input [4:0] destReg,
    input [31:0] qa,
    input [31:0] qb,
    input [31:0] imm32,
    output reg ewreg,
    output reg em2reg,
    output reg ewmem,
    output reg [3:0] ealuc,
    output reg ealuimm,
    output reg [4:0] edestReg,
    output reg [31:0] eqa,
    output reg [31:0] eqb,
    output reg [31:0] eimm32
);
    // TODO: Implement the ID/EXE pipeline register
    
    always @(posedge clk)
    begin
        ewreg <= wreg;
        em2reg <= m2reg;
        ewmem <= wmem;
        ealuc <= aluc;
        ealuimm <= aluimm;
        edestReg <= destReg;
        eqa <= qa;
        eqb <= qb;
        eimm32 <= imm32;
    end
    
endmodule


//------------------------------------------------------------------------------
// ALU MUX    
//------------------------------------------------------------------------------
// Inputs:
// eqb - 32 bits
// eimm32 - 32 bits
// ealuimm
//
// Output:
// b - 32 bits
//------------------------------------------------------------------------------

module ALUMux(
    input [31:0] eqb,
    input [31:0] eimm32,
    input ealuimm,
    output reg [31:0] b
    );
    
    always @(*) 
    begin
        case(ealuimm)
        0: b = eqb; // if ealuimm = 0, b = eqb
        1: b = eimm32; // if ealuimm = 1, b = eimm32
        endcase
    end
       
endmodule

//------------------------------------------------------------------------------
// ALU  
//------------------------------------------------------------------------------
// Inputs:
// eqa - 32 bits
// b - 32 bits
// ealuc - 4 bits
//
// Output:
// r - 32 bits
//------------------------------------------------------------------------------

module ALU(
    input [31:0] eqa,
    input [31:0] b,
    input [3:0] ealuc,
    output reg [31:0] r
    );
    
    always @(*)
    begin
        case(ealuc)    
        2: r = eqa + b; // If ealuc = 0010, ADD operation
        endcase
    end
    
endmodule

//------------------------------------------------------------------------------
// EXE/MEM Pipeline Register
//------------------------------------------------------------------------------
// Inputs:
// ewreg
// em2reg
// ewmem
// edestReg - 5 bits
// r - 32 bits
// eqb - 32 bits
// clk
//
// Outputs:
// mwreg
// mm2reg
// mwmem
// mdestReg - 5 bits
// mr - 32 bits
// mqb - 32 bits
//------------------------------------------------------------------------------

module EXEMEM(
    input ewreg,
    input em2reg,
    input ewmem,
    input [4:0] edestReg,
    input [31:0] r,
    input [31:0] eqb,
    input clk,
    output reg mwreg,
    output reg mm2reg,
    output reg mwmem,
    output reg [4:0] mdestReg,
    output reg [31:0] mr,
    output reg [31:0] mqb
    );
    
    always @(posedge clk)
    begin
        mwreg <= ewreg;
        mm2reg <= em2reg;
        mwmem <= ewmem;
        mdestReg <= edestReg;
        mr <= r;
        mqb <= eqb;
    end
endmodule

//------------------------------------------------------------------------------
// Data Memory  
//------------------------------------------------------------------------------
// Inputs:
// mr - 32 bits
// mqb - 32 bits
// mwmem
// clk
//
// Output:
// mdo - 32 bits
//------------------------------------------------------------------------------

module dataMemory(
    input [31:0] mr,
    input [31:0] mqb,
    input mwmem,
    input clk,
    output reg [31:0] mdo
    );

 reg [31:0] memory [0:127];
    
    // Initialize first 10 words of the Data memory with these values:
    initial 
    begin
    memory[0] = {     // A000000AA --> 1010 0000 0000 0000 0000 0000 1010 1010
        4'b1010,
        20'b00000000000000000000,
        4'b1010,
        4'b1010
    };
    
    memory[1] = {    // 10000011
        4'b0001,
        20'b00000000000000000000,
        4'b0001,
        4'b0001
    };
    
    memory[2] = {    // 20000022
        4'b0010,
        20'b00000000000000000000,
        4'b0010,
        4'b0010
    };
    
    memory[3] = {    // 30000033
        4'b0011,
        20'b00000000000000000000,
        4'b0011,
        4'b0011
    };
    
     memory[4] = {    // 40000044
        4'b0100,
        20'b00000000000000000000,
        4'b0100,
        4'b0100
    };
    
    memory[5] = {    // 50000055
        4'b0101,
        20'b00000000000000000000,
        4'b0101,
        4'b0101
    };
    
    memory[6] = {    // 60000066
        4'b0110,
        20'b00000000000000000000,
        4'b0110,
        4'b0110
    };
    
    memory[7] = {    // 70000077
        4'b0111,
        20'b00000000000000000000,
        4'b0111,
        4'b0111
    };
    
    memory[8] = {    // 80000088
        4'b1000,
        20'b00000000000000000000,
        4'b1000,
        4'b1000
    };
    
    memory[9] = {    // 90000099
        4'b1001,
        20'b00000000000000000000,
        4'b1001,
        4'b1001
    };
    end
    
    always @(*)
    begin
        mdo = memory[mr >> 2];    
    end
    
    always @(negedge clk)
    begin
       case(mwmem)
       1: memory[mr >> 2] = mqb;
       endcase    
    end
    
endmodule

//------------------------------------------------------------------------------
// MEM/WB Pipeline Register
//------------------------------------------------------------------------------
// Inputs:
// mwreg
// mm2reg
// mdestReg - 5 bits
// mr - 32 bits
// mdo - 32 bits
// clk
//
// Outputs:
// wwreg
// wm2reg
// wdestReg - 5 bits
// wr - 32 bits
// wdo - 32 bits
//------------------------------------------------------------------------------

module MEMWB(
    input mwreg,
    input mm2reg,
    input [4:0] mdestReg,
    input [31:0] mr,
    input [31:0] mdo,
    input clk,
    output reg wwreg,
    output reg wm2reg,
    output reg [4:0] wdestReg,
    output reg [31:0] wr,
    output reg [31:0] wdo
    );
    
    always @(posedge clk)
    begin
        wwreg <= mwreg;
        wm2reg <= mm2reg;
        wdestReg <= mdestReg;
        wr <= mr;
        wdo <= mdo;
    end
endmodule

//------------------------------------------------------------------------------
// WbMux  
//------------------------------------------------------------------------------
// Inputs:
// wr - 32 bits
// wdo - 32 bits
// wm2reg - 1 bit
//
// Output:
// wbData - 32 bits
//------------------------------------------------------------------------------

module WbMux (
    input [31:0] wr,
    input [31:0] wdo,
    input wm2reg,
    output reg [31:0] wbData
    );
    
    always @(*)
    begin
        case(wm2reg)
        0: wbData = wr;
        1: wbData = wdo;
        endcase
    end
endmodule