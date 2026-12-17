function [resourceUtilization,timingInformation] = runGetReportInfo(model,device_info)

hdlsrcDirectory = fullfile(hdlget_param(model,'TargetDirectory'),model);
hdlsrcDirectoryParts = strsplit(hdlsrcDirectory,filesep);
projectDirectory = hdlsrcDirectoryParts{1:end-2};

[~,hdlSubsystem] = fileparts(hdlget_param(model,'HDLSubsystem'));

resourceUtilization = [];

% Utilization Mapping
utilizationFilePath = fullfile(projectDirectory, 'efinity_prj', 'outflow',[hdlSubsystem '.res.csv']);
if exist(utilizationFilePath,'file')
    [fid, fullPath] = checkAndOpenFile(utilizationFilePath);
    fclose(fid);
    T = readtable(fullPath);
    
    % Define a function to extract numbers from a string
    extractNumbers = @(str) str2double(regexp(str, '\d+', 'match'));
    T2 = T(:,1);
    for i = 2:size(T,2)
        % Use cellfun to apply the function to each element of the cell array
        numbers = cellfun(extractNumbers, T{:,i}, 'UniformOutput', false);        
        % Convert the cell array of numeric arrays to a matrix
        numbersMatrix = cell2mat(numbers);
        T2.(T.Properties.VariableNames{i}) = table(numbersMatrix(:,1),numbersMatrix(:,2),'VariableNames',{'Total','Self'});
    end
    fullPathOnlySynthesis = fullPath;
end

% Utilization Mapping
utilizationPlacedFilePath = fullfile(projectDirectory,'efinity_prj','outflow', [hdlSubsystem '.place.rpt']);

if exist(utilizationPlacedFilePath,'file') 
    [fid, fullPath] = checkAndOpenFile(utilizationPlacedFilePath);
    toolVersionLine = fetchMatchedLine(fid, 'Version: ' ,false);
    toolVersion = regexp(toolVersionLine, '\d+\.\d+|\d+', 'match','once');
    if isempty(toolVersion)
        error('Could not extract toolversion from file: \n\t%s.',utilizationPlacedFilePath)
    end
    searchStringTable = getSearchStrings('Utilization','Efinix Efinity',toolVersion,device_info.family,false);
    data = getDataFromFile(fid,searchStringTable);
    fclose(fid);
    switch device_info.family
        case 'Trion'
            Resource = {...
                'XLRs';...
                '   LUTs/Adders';...
                '   Registers';...
                'Memory Blocks';...
                'Multipliers';...
                }; 
        case 'Titanium'
            Resource = {...
                'XLRs';...
                '   LUT4';...
                '   LUT4 + FF';...
                '   COMB4';...
                '   COMB4 + FF';...
                '   Adder';...
                '   Adder + FF';...
                '   SRL8';...
                '   SRL8+FF';...
                '   FF';...
                '   Routing';...
                'Memory Blocks';...
                'DSP Blocks';...
                };
        case 'Topaz'
            Resource = {...
                'XLRs';...
                '   LUT4';...
                '   LUT4 + FF';...
                '   COMB4';...
                '   COMB4 + FF';...
                '   Adder';...
                '   Adder + FF';...
                '   SRL8';...
                '   SRL8+FF';...
                '   FF';...
                '   Routing';...
                'Memory Blocks';...
                'DSP Blocks';...
                };
    end
    dataNum = str2double(reshape([data{:}],3,[])');
    Usage = dataNum(:,1);
    Available = dataNum(:,2);
    Utilization = dataNum(:,3);
    resourceUtilization = table(Resource,Usage,Available,Utilization);
    resourceUtilization.Properties.Description = fileread(fullPath);  
    resourceUtilization.Properties.UserData = T2;
else
    resourceUtilization = T2;
    resourceUtilization.Properties.Description = fileread(fullPathOnlySynthesis);
end

% Timing
timingFilePath = fullfile(projectDirectory,'efinity_prj','outflow', [hdlSubsystem '.timing.rpt']);
timingInformation = [];

if exist(timingFilePath,'file')    
    [fid, fullPath] = checkAndOpenFile(timingFilePath);
    searchStringTable = getSearchStrings('Timing','Efinix Efinity',toolVersion,device_info.family,false);
    data = getDataFromFile(fid,searchStringTable);
    fclose(fid);
    clockPeriodRequired = str2double(data{1}{1}); % first number of 2. in ns
    clockPeriodePossible = str2double(data{2}{1}); % first number of 2. in ns
    dataDelay = str2double(data{4}{1}); % first number of 3. in ns
    slack = str2double(data{3}{1}); % first number of 1. in ns
    clockFreqRequired = str2double(data{1}{2}); % in MHz
    clockFreqPossible = str2double(data{2}{2}); % in MHz
    Timing = {...
        'Clock Period Required';...
        'Clock Frequency Required';...
        'Clock Period Possible';...
        'Clock Frequency Possible';...
        'Data Delay';...
        'Slack';...
        };
    Value = [clockPeriodRequired;clockFreqRequired;clockPeriodePossible;clockFreqPossible;dataDelay;slack];
    Unit = {'ns';'MHz';'ns';'MHz';'ns';'ns'};
    timingInformation = table(Timing,Value,Unit);
    timingInformation.Properties.Description = fileread(fullPath);
else
    warning('File %s does not exist.\nSet a Target Frequency and also run Implementation.',timingFilePath);
end

end

function [fid, fullPath] = checkAndOpenFile(fullPath)
    file = java.io.File(fullPath);
    if ~file.isAbsolute()
        fullPath = ['.' filesep fullPath];
    end
    fid = fopen(fullPath);
    if fid == -1
        error('No such file:\n\t%s',fullPath)
    end
end

function data = getDataFromFile(fid,searchStringTable)
    data = cell(nnz(searchStringTable.RegExpNum > 0),1);
    dataIdx = 1;
   for i = 1:height(searchStringTable)
       if searchStringTable.RegExpNum(i) == -1
           rewindFile = true;
       else
           rewindFile = false;
       end
       strLine = fetchMatchedLine(fid, searchStringTable.SearchStr{i} ,rewindFile);
       strLine = strrep(strLine,searchStringTable.SearchStr{i},'');
       if searchStringTable.RegExpNum(i) > 0
           [regexpStr, outKey] = regexpLibrary(searchStringTable.RegExpNum(i));
           data{dataIdx} = regexp(strLine,regexpStr,outKey);
           dataIdx = dataIdx + 1;
       end
   end
end

function searchStringTable = getSearchStrings(infoType,toolUsed,toolVersion,chipFamily,onlySynthesis)

    chipFamiliesEfinity = {'Trion', 'Titanium', 'Topaz'};
    
    toolVersionNum = str2double(toolVersion);
    
    switch toolUsed
        case 'Efinix Efinity'
            if ~any(strcmp(chipFamiliesEfinity,chipFamily))
                warning('Chip Family %s was not tested and could fail.',chipFamily)
            end
            switch infoType                   
                case 'Utilization'
                    switch chipFamily
                        case {'Trion'}
                            if toolVersionNum == 2026.1  % only these versions tested
                                if onlySynthesis
                                    tableType = 2;
                                else
                                    tableType = 1;
                                end
                            else
                                warning('Tool version %s is not tested and could fail for getting Utilization information.',toolVersion);
                                if onlySynthesis
                                    tableType = 2;
                                else
                                    tableType = 1;
                                end
                            end
                            if tableType == 1 % for utilization_placed.rpt
                                searchStringTable = {...
                                    '---------- Resource Summary (begin)'   , -1;... 
                                    'Logic Elements: '                      , 4;...
                                    '	LE: LUTs/Adders: '                  , 4;...
                                    '	LE: Registers: '                    , 4;...
                                    'Memory Blocks: '                       , 4;...
                                    'Multipliers: '                         , 4;... 
                                    };
                            elseif tableType == 2 % for utilization_synth.rpt
                                % do not have this info, just go with the existing mapping utilization
                            end
                        case {'Titanium'}
                            if toolVersionNum == 2026.1  % only these versions tested
                                if onlySynthesis
                                    tableType = 2;
                                else
                                    tableType = 1;
                                end
                            else
                                warning('Tool version %s is not tested and could fail for getting Utilization information.',toolVersion);
                                if onlySynthesis
                                    tableType = 2;
                                else
                                    tableType = 1;
                                end
                            end
                            if tableType == 1 % for utilization_placed.rpt
                                searchStringTable = {...
                                    '---------- Resource Summary (begin)'   , -1;... 
                                    'XLRs: '                                , 4;...
                                    '	XLRs needed for LUT4: '            , 4;...
                                    '	XLRs needed for LUT4 + FF: '       , 4;...
                                    '	XLRs needed for COMB4: '            , 4;...
                                    '	XLRs needed for COMB4 + FF: '       , 4;...
                                    '	XLRs needed for Adder: '            , 4;...
                                    '	XLRs needed for Adder + FF: '       , 4;... 
                                    '	XLRs needed for SRL8: '             , 4;...  
                                    '	XLRs needed for SRL8 + FF: '        , 4;...
                                    '	XLRs needed for FF: '               , 4;...
                                    '	XLRs needed for Routing: '          , 4;...  
                                    'Memory Blocks: '                       , 4;...
                                    'DSP Blocks: '                          , 4;...
                                    };
                            elseif tableType == 2 % for utilization_synth.rpt
                                % do not have this info, just go with the existing mapping utilization
                            end
                        case {'Topaz'}
                            if toolVersionNum == 2026.1  % only these versions tested
                                if onlySynthesis
                                    tableType = 2;
                                else
                                    tableType = 1;
                                end
                            else
                                warning('Tool version %s is not tested and could fail for getting Utilization information.',toolVersion);
                                if onlySynthesis
                                    tableType = 2;
                                else
                                    tableType = 1;
                                end
                            end
                            if tableType == 1 % for utilization_placed.rpt
                                searchStringTable = {...
                                    '---------- Resource Summary (begin)'   , -1;... 
                                    'XLRs: '                                , 4;...
                                    '	XLRs needed for LUT4: '            , 4;...
                                    '	XLRs needed for LUT4 + FF: '       , 4;...
                                    '	XLRs needed for COMB4: '            , 4;...
                                    '	XLRs needed for COMB4 + FF: '       , 4;...
                                    '	XLRs needed for Adder: '            , 4;...
                                    '	XLRs needed for Adder + FF: '       , 4;... 
                                    '	XLRs needed for SRL8: '             , 4;...  
                                    '	XLRs needed for SRL8 + FF: '        , 4;...
                                    '	XLRs needed for FF: '               , 4;...
                                    '	XLRs needed for Routing: '          , 4;...  
                                    'Memory Blocks: '                       , 4;...
                                    'DSP Blocks: '                          , 4;...
                                    };
                            elseif tableType == 2 % for utilization_synth.rpt
                                % do not have this info, just go with the existing mapping utilization
                            end
                    end
        case 'Timing'
                    if toolVersionNum == 2026.1  % only these versions tested
                        tableType = 1;
                    else
                        warning('Tool version %s is not tested and could fail for getting Timing information.',toolVersion);
                        tableType = 1;                     
                    end
                    if tableType == 1
                        searchStringTable = {...
                            'User target constrained clocks', -1;...
                            '    clk '                         , 9;...
                            'Maximum possible analyzed clocks frequency', -1;...
                            '    clk '                         , 9;...
                            'Path Detail Report'            , -1;...
                            'Slack '                        , 9;...
                            'Delay '                        , 9;...
                            };
                    end
            end
    end
    
    searchStringTable = cell2table(searchStringTable);
    searchStringTable.Properties.VariableNames = {'SearchStr','RegExpNum'};

end
