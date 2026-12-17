function [status, cmdout] = runImplementation(pathProjectXML, toolpath, printStatus)

if nargin < 3
    printStatus = true;
end

[projectDirectory, xmlFileName] = fileparts(pathProjectXML);
currentDirectory = pwd;
cd(projectDirectory);

fh = fopen('run_implementation.sh','wt');
fprintf(fh,'#!/usr/bin/bash\n');

setupCommand = fullfile(toolpath,'bin','setup.sh');
fprintf(fh,'source %s\n',setupCommand);

% Construct absolute path to clockConstraints.sdc
%sdcAbsolutePath = fullfile(currentDirectory, 'hdlsrc', xmlFileName, 'clockConstraints.sdc');
% Update line 19 in runImplementation.m:
%implementationCommand = sprintf('efx_run.py %s.xml --flow pnr --pnr_opts "sdc_file=%s"', xmlFileName, sdcAbsolutePath);
implementationCommand = sprintf('efx_run.py %s.xml --flow pnr',xmlFileName);
fprintf(fh,'%s\n',implementationCommand);

fclose(fh);
if printStatus
    fprintf('Start implementation.\n\n');
end

[status,cmdout] = system('/usr/bin/bash run_implementation.sh');
cd(currentDirectory) 

if printStatus
    if status ~= 0
        error(cmdout);
    else
        disp(cmdout);
        fprintf('Implementation done.\n');
    end
end

