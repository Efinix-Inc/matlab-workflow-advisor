function [status, cmdout] = runOpenProject(pathProjectXML, toolpath, printStatus)

if nargin < 3
    printStatus = true;
end

[projectDirectory, xmlFileName] = fileparts(pathProjectXML);
currentDirectory = pwd;
cd(projectDirectory);

fh = fopen('run_openproject.sh','wt');
fprintf(fh,'#!/usr/bin/bash\n');


setupCommand = fullfile(toolpath, 'bin', 'setup.sh');
fprintf(fh, 'source "%s"\n', setupCommand);

envSetupCommand = sprintf("export LD_LIBRARY_PATH=%s", toolpath);
fprintf(fh,'%s\n', envSetupCommand);

synthesisCommand = sprintf('efinity --project %s.xml',xmlFileName);
fprintf(fh,'%s\n',synthesisCommand);

if printStatus
    fprintf('Open Project in Efinity.\n\n');
end

[status, cmdout] = system('source run_openproject.sh');

%system('x-terminal-emulator -e "echo Hello, world!" &');

%[status,cmdout] = system('x-terminal-emulator -e "source run_openproject.sh &"');
cd(currentDirectory) 
if printStatus
    if status ~= 0
        error(cmdout);
    else
        disp(cmdout);
        fprintf('Project opens.\n');
    end
end


