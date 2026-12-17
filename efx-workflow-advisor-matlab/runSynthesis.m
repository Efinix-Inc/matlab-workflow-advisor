function [status, cmdout] = runSynthesis(pathProjectXML, toolpath, printStatus)

if nargin < 3
    printStatus = true;
end

[projectDirectory, xmlFileName] = fileparts(pathProjectXML);
currentDirectory = pwd;
cd(projectDirectory);

fh = fopen('run_synthesis.sh','wt');
fprintf(fh,'#!/usr/bin/bash\n');

setupCommand = fullfile(toolpath,'bin','setup.sh');
fprintf(fh,'source %s\n',setupCommand);

synthesisCommand = sprintf('efx_run.py %s.xml --flow map',xmlFileName);
fprintf(fh,'%s\n',synthesisCommand);

fclose(fh);
if printStatus
    fprintf('Start synthesis.\n\n');
end
[status,cmdout] = system('/usr/bin/bash run_synthesis.sh');
cd(currentDirectory) 
if printStatus
    if status ~= 0
        error(cmdout);
    else
        disp(cmdout);
        fprintf('Synthesis done.\n');
    end
end


