function strLine = fetchMatchedLine(fid, strSearch, rewindFile)
if nargin < 3
    rewindFile = false;
end
if rewindFile
    frewind(fid)
end
line_number = 0;
while ~feof(fid)
    line_number = line_number + 1;
    % strSearch = '| Tool Version ';
    strLine = fgetl(fid);
    if strncmp(strLine,strSearch,length(strSearch))
        return;
    end  
end
strLine = '';

%% AMD FPGAs and SoCs
%
% Tested Device: Zynq Ultrascale Plus xczu7ev-ffvc1156-2-e (with Ultra RAM)
% Tested in Vivado Version 2023.1
%
% Recipe Utilization:
%
% * Open hdl_prj\vivado_prj\HDL_DUT_vivado.runs\impl_1\HDL_DUT_utilization_placed.rpt (after Implementation)
% * Search for Version number, line starting with: '| Tool Version :' -> [regexpStr, outKey] = regexpLibrary(1);
% * Search for '1. CLB Logic' and then:
%   * Search for line starting with:
%     1. '| CLB LUTs '              -> [regexpStr, outKey] = regexpLibrary(4); 
%     2. '|   LUT as Logic '        -> [regexpStr, outKey] = regexpLibrary(4); 
%     3. '|   LUT as Memory '       -> [regexpStr, outKey] = regexpLibrary(4); 
%     4. '| CLB Registers '         -> [regexpStr, outKey] = regexpLibrary(4); 
% * Search for '2. CLB Logic Distribution' and then:
%   * Search for line starting with:
%     5. '| CLB '                   -> [regexpStr, outKey] = regexpLibrary(4);
% * Search for '3. BLOCKRAM' and then:
%   * Search for line starting with:
%     6. '| Block RAM Tile '        -> [regexpStr, outKey] = regexpLibrary(4);
%     7. '| URAM '                  -> [regexpStr, outKey] = regexpLibrary(4); 
% * Search for '4. ARITHMETIC' and then:
%   * Search for line starting with:
%     8. '| DSPs '                  -> [regexpStr, outKey] = regexpLibrary(4); 
%
%  totalNumCLBs = fourth number of 5.
%  usedCLBs = first number of 5.
%  totalNumCLBLUTs = fourth number of 1.
%  usedCLBLUTs = first number of 1.
%  totalNumRegs = fourth number of 4.
%  usedRegs = first number of 4.
%  totalNumDSP = fourth number of 8.
%  usedDSP = first number of 8.
%  totalNumBRAM = fourth number of 6.
%  usedBRAM = first number of 6.
%  totalNumURAM = fourth number of 7.
%  usedURAM = first number of 7.
%  totalNumLogicLUTs = fourth number of 2.
%  usedLogicLUTs = first number of 2.
%  totalNumMemoryLUTs = fourth number of 3.
%  usedMemoryLUTs = first number of 3.
%
%                    Resource                           Usage          Available            Utilization (%)
%    ______________________________________             ________       _________            _______________
%
%    {'Configurable Logic Blocks (CLBs)'           }    usedCLBs       totalNumCLBs         usedCLBs/totalNumCLBs*100 
%    {'DSPs'                                       }    usedDSP        totalNumDSP          usedDSP/totalNumDSP*100
%    {'Block RAM'                                  }    usedBRAM       totalNumBRAM         usedBRAM/totalNumBRAM*100
%    {'Ultra RAM'                                  }    usedURAM       totalNumURAM         usedURAM/totalNumURAM*100
%    {'CLB Registers'                              }    usedRegs       totalNumRegs         usedRegs/totalNumRegs*100
%    {'CLB LUTs'                                   }    usedCLBLUTs    totalNumCLBLUTs      usedCLBLUTs/totalNumCLBLUTs*100
%    {'LUTs for Logic and Arithmetic'              }    usedLogicLUTs  totalNumLogicLUTs    usedLogicLUTs/totalNumLogicLUTs*100
%    {'LUTs for Distributed RAM and Shift Register'}    usedMemoryLUTs totalNumMemoryLUTs   usedMemoryLUTs/totalNumMemoryLUTs*100
%
% Recipe Timing:
%
% * Open hdl_prj\vivado_prj\timing_post_route.rpt (after Implementation)
% * Search for 'Max Delay Paths' and then:
%   * Search for line starting with:
%     1. 'Slack '                        -> [regexpStr, outKey] = regexpLibrary(9); 
%     2. '  Requirement:'                -> [regexpStr, outKey] = regexpLibrary(9); 
%     3. '  Data Path Delay:'            -> [regexpStr, outKey] = regexpLibrary(9); 
%     4. '  Clock Path Skew:'            -> [regexpStr, outKey] = regexpLibrary(9); 
%
%  clockRequirement = first number of 2. in ns
%  dataDelay = first number of 3. in ns
%  slack = first number of 1. in ns
%  clockSkew = first number of 4. in ns
%  clockFreqRequired = 1/clockRequirement in MHz
%  clockFreqPossible = 1/(clockRequirement-slack) in MHz
%  
%       Timing                          Value       
% ___________________             __________________
% 
% {'Requirement'             }    clockRequirement
% {'Data Delay'              }    dataDelay
% {'Slack'                   }    slack
% {'Clock Skew'              }    clockSkew
% {'Clock Frequency Required'}    clockFreqRequired
% {'Clock Frequency Possible'}    clockFreqPossible

%% Intel FPGAs and SoCs
%
% Tested Device: Cyclone V 5CSEMA4U23C6
% Tested in Quartus Prime Version 21.1.1
%
% Recipe Utilization:
%
% * Open hdl_prj\quartus_prj\<dut_name>_quartus.fit.rpt (after P&R)
% * Search for Version number, line starting with: '; Quartus Prime Version' -> [regexpStr, outKey] = regexpLibrary(7);
% * Search for '; Fitter Summary ' and then:
%   * Search for line starting with:
%     1. '; Logic utilization (in ALMs) ' -> [regexpStr, outKey] = regexpLibrary(5); 
%     2. '; Total registers '             -> [regexpStr, outKey] = regexpLibrary(5); % only 1 number
%     3. '; Total block memory bits '     -> [regexpStr, outKey] = regexpLibrary(5); 
%     4. '; Total RAM Blocks '            -> [regexpStr, outKey] = regexpLibrary(5); 
%     5. '; Total DSP Blocks '            -> [regexpStr, outKey] = regexpLibrary(5); 
% * Search for '; Fitter Resource Usage Summary ' and then:
%   * Search for line starting with:
%     6. '; Combinational ALUT usage for logic '  -> [regexpStr, outKey] = regexpLibrary(5); % only 1 number
%     7. '; Memory ALUT usage '                   -> [regexpStr, outKey] = regexpLibrary(5); % only 1 number
%     8. '; Total MLAB memory bits '              -> [regexpStr, outKey] = regexpLibrary(5); % only 1 number
%
%  totalNumALMs = second number of 1.
%  usedALMs = first number of 1.
%  totalNumRegs = totalNumALMs*4.
%  usedRegs = first number of 2.
%  totalNumDSP = second number of 5.
%  usedDSP = first number of 5.
%  totalNumRAM = second number of 4.
%  usedRAM = first number of 4.
%  totalNumRAMbits = second number of 3.
%  usedRAMbits = first number of 3.
%  usedLogicLUTs = first number of 6.
%  usedALUTsMLAB = first number of 7.
%  usedMLABbits = first number of 8.
%
%                    Resource             Usage         Available         Utilization (%)
%    _________________________________    ________      _________         _______________
%   
%    {'Adaptive Logic Modules (ALMs)'}    usedALMs      totalNumALMs      usedALMs/totalNumALMs*100 
%    {'DSP Blocks'                   }    usedDSP       totalNumDSP       usedDSP/totalNumDSP*100
%    {'M10K Blocks'                  }    usedRAM       totalNumRAM       usedRAM/totalNumRAM*100
%    {'M10K memory bits'             }    usedRAMbits   totalNumRAMbits   usedRAMbits/totalNumRAMbits*100
%    {'Dedicated Logic Registers'    }    usedRegs      totalNumRegs      usedRegs/totalNumRegs*100
%    {'ALUTs for Logic'              }    usedLogicLUTs
%    {'ALUTS for MLAB'               }    usedALUTsMLAB
%    {'MLAB memory bits'             }    usedMLABbits
%
%
% Recipe Timing:
%
% * Open hdl_prj\quartus_prj\HDL_DUT_postroute.tqr (after P&R)
% * Search for 'Path #1: ' and then:
%   * Search for line starting with:
%     1. '; Slack '                 -> [regexpStr, outKey] = regexpLibrary(8); 
%     2. '; Setup Relationship '    -> [regexpStr, outKey] = regexpLibrary(8); 
%     3. '; Clock Skew '            -> [regexpStr, outKey] = regexpLibrary(8); 
%     4. '; Data Delay '            -> [regexpStr, outKey] = regexpLibrary(8); 
%
%  clockRequirement = first number of 2. in ns
%  dataDelay = first number of 4. in ns
%  slack = first number of 1. in ns
%  clockSkew = first number of 3. in ns
%  clockFreqRequired = 1/clockRequirement in MHz
%  clockFreqPossible = 1/(clockRequirement-slack) in MHz
%  
%       Timing                          Value       
% ___________________             __________________
% 
% {'Requirement'             }    clockRequirement
% {'Data Delay'              }    dataDelay
% {'Slack'                   }    slack
% {'Clock Skew'              }    clockSkew
% {'Clock Frequency Required'}    clockFreqRequired
% {'Clock Frequency Possible'}    clockFreqPossible
