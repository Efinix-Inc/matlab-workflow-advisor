% Version: 1.0.2
function efinixWorkflowAdvisor(~)

    sessionStart = datetime('now', ...
        'Format', 'yyyy-MM-dd HH:mm:ss');
    fprintf('Session started: %s\n', char(sessionStart));
    fprintf('Please continue in the newly-opened Efinix Workflow Advisor window.\n');

    % Create the main UI figure
    fig = uifigure('Name', 'Efinix Workflow Advisor', 'Position', [100 100 1220 750]);

    % Add logo to EWF UI
    scriptDir = fileparts(mfilename('fullpath'));
    logoPath = fullfile(scriptDir, 'private', 'efinix-logo.png');
    if isfile(logoPath)
        uiimage(fig, ...
            'ImageSource', logoPath, ...
            'Position', [20 715 150 30], ...
            'ScaleMethod', 'fit');
    end

    % Variables for paths and selections
    efinityPath = '';
    selectedFamily = '';
    selectedDevice = '';
    selectedTimingModel = '';
    pathProjectXML = '';

    % Persistent    for jsonData
    persistent jsonData;

    % Load existing settings from a .mat file if it exists
    matFileName = 'efinitySettings.mat';
    if isfile(matFileName)
        data = load(matFileName, 'efinityPath', 'selectedFamily', 'selectedDevice', 'selectedTimingModel');
        efinityPath = data.efinityPath;
        selectedFamily = data.selectedFamily;
        selectedDevice = data.selectedDevice;
        selectedTimingModel = data.selectedTimingModel;
    end

    % Step 1: Model Selection
    modelSelectionPanel = uipanel(fig, 'Title', 'Step 1: Model Selection', 'Position', [20 590 410 110]);
    
    modelDropDown = uidropdown(modelSelectionPanel, ...
        'Position', [10 50 390 22], ...
        'ValueChangedFcn', @modelDropDownValueChanged);

    openFileButton = uibutton(modelSelectionPanel, 'push', ...
        'Position', [10 15 390 22], ...
        'Text', 'Open Model File', ...
        'ButtonPushedFcn', @openFileButtonPushed);

    % Step 2: HDL Parameters and Code Generation
    hdlParametersPanel = uipanel(fig, 'Title', 'Step 2: HDL Parameters and Code Generation', 'Position', [20 365 410 210]);

    hdlSubsystemLabel = uilabel(hdlParametersPanel, 'Position', [10 150 120 22], 'Text', 'HDL Subsystem:');
    hdlSubsystemField = uieditfield(hdlParametersPanel, 'text', ...
        'Position', [140 150 250 22], ...
        'Enable', 'off', ...
        'ValueChangedFcn', @(src, event) setHDLParameter('HDLSubsystem', src.Value));

    projectFolderLabel = uilabel(hdlParametersPanel, 'Position', [10 120 120 22], 'Text', 'Project Folder:');
    projectFolderField = uieditfield(hdlParametersPanel, 'text', ...
        'Position', [140 120 250 22], ...
        'Enable', 'off', ...
        'ValueChangedFcn', @(src, event) setHDLParameter('ProjectFolder', src.Value));

    targetFrequencyLabel = uilabel(hdlParametersPanel, 'Position', [10 90 120 22], 'Text', 'Target Frequency:');
    targetFrequencyField = uieditfield(hdlParametersPanel, 'numeric', ...
        'Position', [140 90 250 22], ...
        'Enable', 'off', ...
        'ValueChangedFcn', @(src, event) setHDLParameter('TargetFrequency', src.Value));

    targetLanguageLabel = uilabel(hdlParametersPanel, 'Position', [10 60 120 22], 'Text', 'Target Language:');
    targetLanguageDropDown = uidropdown(hdlParametersPanel, ...
        'Position', [140 60 250 22], ...
        'Items', {'VHDL', 'Verilog'}, ...
        'Enable', 'off', ...
        'ValueChangedFcn', @(src, event) setHDLParameter('TargetLanguage', src.Value));

    openConfigDialogButton = uibutton(hdlParametersPanel, 'push', ...
        'Position', [10 25 190 22], ...
        'Text', 'Open Configuration Parameters', ...
        'ButtonPushedFcn', @openConfigDialog);

    generateHDLButton = uibutton(hdlParametersPanel, 'push', ...
        'Position', [210 25 180 22], ...
        'Text', 'Generate HDL Code', ...
        'ButtonPushedFcn', @generateHDLCode);

    % Step 3: Efinity Setup and Project Creation
    efinitySetupPanel = uipanel(fig, 'Title', 'Step 3: Efinity Setup and Project Creation', 'Position', [20 160 410 190]);

    efinityPathLabel = uilabel(efinitySetupPanel, 'Position', [10 130 80 22], 'Text', 'Efinity Path:');
    efinityPathField = uieditfield(efinitySetupPanel, 'text', ...
        'Position', [100 130 210 22], ...
        'Value', efinityPath, ...
        'ValueChangedFcn', @(src, event) validateAndSaveEfinityPath(src.Value));

    browseButton = uibutton(efinitySetupPanel, 'push', ...
        'Position', [320 130 70 22], ...
        'Text', 'Browse', ...
        'ButtonPushedFcn', @browseEfinityPath);

    % Labels for the dropdowns
    fpgaFamilyLabel = uilabel(efinitySetupPanel, 'Position', [10 100 120 22], 'Text', 'FPGA Family:');
    fpgaDeviceLabel = uilabel(efinitySetupPanel, 'Position', [140 100 120 22], 'Text', 'FPGA Device:');
    timingModelLabel = uilabel(efinitySetupPanel, 'Position', [270 100 120 22], 'Text', 'Timing Model:');

    % Dropdowns for family, device, and timing model
    fpgaFamilyDropDown = uidropdown(efinitySetupPanel, ...
        'Position', [10 70 120 22], ...
        'ValueChangedFcn', @(src, event) updateDeviceDropDown(src.Value));

    fpgaDeviceDropDown = uidropdown(efinitySetupPanel, ...
        'Position', [140 70 120 22], ...
        'ValueChangedFcn', @(src, event) saveSelectedDevice(src.Value));

    timingModelDropDown = uidropdown(efinitySetupPanel, ...
        'Position', [270 70 120 22], ...
        'ValueChangedFcn', @(src, event) saveTimingModel(src.Value));

    % Buttons for opening a PDF, creating and opening a project
    openPDFButton = uibutton(efinitySetupPanel, 'push', ...
        'Position', [10 30 120 22], ...
        'Text', 'Open Device Guide', ...
        'ButtonPushedFcn', @openSelectorGuide);

    createProjectButton = uibutton(efinitySetupPanel, 'push', ...
        'Position', [140 30 120 22], ...
        'Text', 'Create Project', ...
        'ButtonPushedFcn', @generateEfinityXML);

    openProjectButton = uibutton(efinitySetupPanel, 'push', ...
        'Position', [270 30 120 22], ...
        'Text', 'Open Project', ...
        'ButtonPushedFcn', @openProject);

    % Step 4: Efinity Synthesis and Implementation
    synthesisImplementationPanel = uipanel(fig, 'Title', 'Step 4: Efinity Synthesis and Implementation', 'Position', [20 20 410 130]);

    runSynthesisButton = uibutton(synthesisImplementationPanel, 'push', ...
        'Position', [10 60 180 22], ...
        'Text', 'Run Synthesis', ...
        'ButtonPushedFcn', @runSynthesisCB);

    runImplementationButton = uibutton(synthesisImplementationPanel, 'push', ...
        'Position', [210 60 180 22], ...
        'Text', 'Run Implementation', ...
        'ButtonPushedFcn', @runImplementationCB);

    % updateResultsPanel = uipanel(fig, 'Title', 'Step 4: Update Results', 'Position', [20 100 410 140]);
    
    updateResultsButton = uibutton(synthesisImplementationPanel, 'push', ...
        'Position', [10 20 380 22], ...
        'Text', 'Update Results', ...
        'ButtonPushedFcn', @updateResultsCallBack);

    % Output Section
    outputPanel = uipanel(fig, 'Title', 'Output', 'Position', [450 20 750 710]);
    outputTextArea = uitextarea(outputPanel, ...
        'Position', [10 200 730 480], ...
        'Editable', 'off');

    % Print session date/time
    updateOutputTextArea(sprintf( ...
        'Session started: %s', char(sessionStart)));

    % Create uitable for resource utilization
    resourceUtilizationTable = uitable(outputPanel, ...
        'Position', [10 10 400 180], ...
        'ColumnName', {'Resource','Usage','Available','Utilization'}, ... % Adjust column names as necessary
        'RowName', []);
    
    % Create uitable for timing information
    timingInformationTable = uitable(outputPanel, ...
        'Position', [420 10 320 180], ...
        'ColumnName', {'Timing','Value','Unit'}, ... % Adjust column names as necessary
        'RowName', []);
    % Leave the export action below the result tables.
    outputTextArea.Position = [10 235 730 445];
    resourceUtilizationTable.Position = [10 50 400 175];
    timingInformationTable.Position = [420 50 320 175];
    exportResultsButton = uibutton(outputPanel, 'push', ...
        'Position', [10 10 730 25], ...
        'Text', 'Export Output and Results', ...
        'ButtonPushedFcn', @exportOutputAndResults);

    % Populate the drop-down with open models and set current model as default

    updateDropDown();

    % Load FPGA families and devices if path is valid
    if ~isempty(efinityPath)
        validateAndSaveEfinityPath(efinityPath);
    end

    % Function to update the drop-down menu
    function updateDropDown()
        openModels = find_system('type', 'block_diagram', 'BlockDiagramType', 'model');
        modelDropDown.Items = [openModels; {'Select a model file...'}];
        
        currentModel = bdroot;
        if ismember(currentModel, openModels)
            modelDropDown.Value = currentModel;
            updateOutputTextArea(sprintf('Current Model: %s\n', currentModel));
            updateHDLParameters(currentModel);
            enableHDLFields(true);
        else
            modelDropDown.Value = 'Select a model file...';
            enableHDLFields(false);
        end
    end

    % Callback for model drop-down value change
    function modelDropDownValueChanged(src, ~)
        invalidateProject();
        selectedModel = src.Value;
        if ~strcmp(selectedModel, 'Select a model file...')
            updateOutputTextArea(sprintf('Selected Model: %s\n', selectedModel));
            updateHDLParameters(selectedModel);
            enableHDLFields(true);
        else
            updateOutputTextArea(sprintf('Select a model.\n'));
            enableHDLFields(false);
        end
    end

    % Open file dialog to select a Simulink model
    function openFileButtonPushed(~, ~)
        [file, path] = uigetfile('*.slx', 'Select a Simulink model');
        if isequal(file, 0)
            updateOutputTextArea(sprintf('No file selected\n'));
        else
            modelName = fullfile(path, file);
            open_system(modelName);
            invalidateProject();
            updateDropDown();
        end
    end

    % Update HDL parameters based on the selected model
    function updateHDLParameters(modelName)
        try
            hdlSubsystemField.Value = hdlget_param(modelName, 'HDLSubsystem');
            projectFolderField.Value = hdlget_param(modelName, 'ProjectFolder');
            targetFrequencyField.Value = hdlget_param(modelName, 'TargetFrequency');
            targetLanguageDropDown.Value = hdlget_param(modelName, 'TargetLanguage');
        catch ME
            hdlSubsystemField.Value = 'N/A';
            projectFolderField.Value = 'N/A';
            targetFrequencyField.Value = 0;
            targetLanguageDropDown.Value = 'VHDL';
            updateOutputTextArea(sprintf( ...
                'Failed to read HDL settings for "%s": %s', ...
                modelName, ME.message));
        end
    end

    % Enable or disable HDL fields
    function enableHDLFields(enable)
        fields = [hdlSubsystemField, projectFolderField, targetFrequencyField, targetLanguageDropDown, openConfigDialogButton, generateHDLButton];
        for i = 1:numel(fields)
            fields(i).Enable = enable;
        end
    end

    % Set HDL parameters
    function setHDLParameter(paramName, paramValue)
        selectedModel = modelDropDown.Value;
        if ~strcmp(selectedModel, 'Select a model file...')
            try
                hdlset_param(selectedModel, paramName, paramValue);
                invalidateProject();
                updateOutputTextArea(sprintf('Set "%s" to "%s.\n', paramName, num2str(paramValue)));
            catch ME
                updateOutputTextArea(sprintf('Error - Failed to set parameter:\n'));
                updateOutputTextArea(ME.message);
                % uialert(fig, ['Failed to set parameter: ', ME.message], 'Error');
            end
        else
            updateOutputTextArea(sprintf('Error: No model selected to set parameters.\n'));
            % uialert(fig, 'No model selected to set parameters.', 'Error');
        end
    end

    % Open Configuration Parameters dialog
    function openConfigDialog(~, ~)
        selectedModel = modelDropDown.Value;
        if ~strcmp(selectedModel, 'Select a model file...')
            cs = getActiveConfigSet(selectedModel);
            cs.openDialog;
            while true
                h = cs.getDialogHandle;
                if isempty(h)
                    break;
                end
                pause(0.1);
            end
            invalidateProject();
            updateHDLParameters(selectedModel);
        else
            updateOutputTextArea(sprintf('Error: No model selected to configure.\n'));
            % uialert(fig, 'No model selected to configure.', 'Error');
        end
    end

    % Generate HDL code
    function generateHDLCode(~, ~)
        invalidateProject();
        selectedModel = modelDropDown.Value;
        if ~strcmp(selectedModel, 'Select a model file...')
            try
                hdlSubsystem = hdlSubsystemField.Value;
                if isempty(hdlSubsystem) || strcmp(hdlSubsystem, 'N/A')
                    updateOutputTextArea(sprintf('Error: Please specify a valid HDL Subsystem.\n'));
                    % uialert(fig, 'Please specify a valid HDL Subsystem.', 'Error');
                else
                    diaryFile = [tempname, '.txt'];
                    t = timer('ExecutionMode', 'fixedRate', 'Period', 0.5, ...
                        'TimerFcn', @(~, ~) updateTextArea(outputTextArea, diaryFile));
                    cleanupGuard = onCleanup(@() cleanupHDLGeneration(t, diaryFile)); %#ok<NASGU>
                    diary(diaryFile);
                    start(t);
                    makehdl(hdlSubsystem);
                    diary off;
                    updateTextArea(outputTextArea, diaryFile);
                end
            catch ME
                updateOutputTextArea(sprintf('Error - Failed to generate HDL code:\n'));
                updateOutputTextArea(ME.message);
                % uialert(fig, ['Failed to generate HDL code: ', ME.message], 'Error');
            end
        else
            updateOutputTextArea(sprintf('Error: No model selected for HDL code generation.\n'));
            % uialert(fig, 'No model selected for HDL code generation.', 'Error');
        end
    end

    % Browse for Efinity path
    function browseEfinityPath(~, ~)
        pathName = uigetdir('', 'Select Efinity Tool Directory');
        if pathName ~= 0
            efinityPathField.Value = pathName;
            validateAndSaveEfinityPath(pathName);
        end
    end

    % Validate Efinity path and save settings
    function validateAndSaveEfinityPath(path)
        
        if isfolder(path) 
            invalidateProject();
            efinityPath = path;
            try
                existingLdPath = getenv('LD_LIBRARY_PATH');
                efinityLib1 = fullfile(efinityPath, 'lib');
                efinityLib2 = fullfile(efinityPath, 'lib', 'python3.11', 'site-packages', 'devicedb');
                setenv('LD_LIBRARY_PATH', [efinityLib1 ':' efinityLib2 ':' existingLdPath]);
            catch
            end
            try
                terminate(pyenv); 
            catch
            end
            pyFile = '';
            if ispc
                candidate = fullfile(efinityPath, 'python311', 'Lib', ...
                    'site-packages', 'devicedb', 'pydevicedb.py');
                if isfile(candidate)
                    pyFile = candidate;
                end
            else
                matches = dir(fullfile(efinityPath, 'lib', '**', 'pydevicedb.py'));
                if ~isempty(matches)
                    pyFile = fullfile(matches(1).folder, matches(1).name);
                end
            end
            if isfile(pyFile)
                loadDeviceMap(efinityPath);
            else
                updateOutputTextArea(sprintf('Error: pydevicedb.py not found in Efinity path.\n'));
            end
        else
            updateOutputTextArea(sprintf('Error: Invalid Efinity path.\n'));
        end

        
    end

    % Save Efinity path and selections to a .mat file
    function saveEfinityPath(path)
        save(matFileName, 'efinityPath', 'selectedFamily', 'selectedDevice', 'selectedTimingModel');
       updateOutputTextArea(sprintf('Efinity path set to %s\n', path));
    end

    % Load device map and populate drop-downs
    function loadDeviceMap(efinityPath)
        try
            if ispc 
                sitePackages = fullfile(efinityPath, 'python311', 'Lib', 'site-packages', 'devicedb');
                
            else 
                spDir = dir(fullfile(efinityPath, 'lib', '**', 'site-packages', 'devicedb'));

                if ~isempty(spDir)
                    sitePackages = fullfile(spDir(1).folder, spDir(1).name);
                else
                    sitePackages = fullfile(efinityPath, 'lib', 'python3.11', 'site-packages', 'devicedb');
                end
            end
            % Add site-packages to Python sys.path if not already present
            feval('py.importlib.import_module', 'sys');
            feval('py.importlib.import_module', 'os');
            sysMod = py.importlib.import_module('sys');
            
            originalStdout = sysMod.stdout;
            originalStderr = sysMod.stderr;
            pythonOutputGuard = onCleanup(@() restorePythonOutput( ...
                sysMod, originalStdout, originalStderr)); %#ok<NASGU>
            % Import explicitly rather than relying on an already loaded submodule.
            mockMod = py.importlib.import_module('unittest.mock');
            filenoMock = mockMod.Mock(pyargs('return_value',int32(1)));
            kwargs = pyargs('fileno', filenoMock);
            fakeStdout = mockMod.MagicMock(kwargs);
            
            sysMod.stdout = fakeStdout;
            sysMod.stderr = fakeStdout;


            currentPath = char(sysMod.path);
            %updateOutputTextArea(sprintf('%s\n', currentPath));
            pyStdLib = fullfile(efinityPath, 'lib', 'python3.11');

            if sysMod.path.count(pyStdLib) == 0
                sysMod.path.append(pyStdLib);
            end
            %updateOutputTextArea(sprintf('%s\n', char(py.sys.path)));
            if sysMod.path.count(sitePackages) == 0
                sysMod.path.append(sitePackages);             
            end
            dbModule = py.importlib.import_module('pydevicedb');
            db = dbModule.EFXDeviceDatabase();
            osMod = py.importlib.import_module('os');
            osMod.environ.update(pyargs('EFINITY_HOME', efinityPath));
            archRoot = fullfile(efinityPath, 'arch');
            p = py.pathlib.Path(archRoot);
            %updateOutputTextArea(sprintf('%s\n', p));

            db.SetFamilyDeviceFilePath(p);

            xmlPath = fullfile(archRoot, 'devicefamilies.xml');
            xmlFile = py.pathlib.Path(xmlPath);
            loaded = db.LoadFamilyData(xmlFile);
            if ~logical(loaded)
                error('EfinixAdvisor:FamilyLoadFailed', ...
                    'Efinity could not load family data using: %s', xmlPath);
            end

            pyFamilies = db.GetVisibleFamilyNames();
            families = cell(pyFamilies);

            if isempty(families)
                updateOutputTextArea('Warning: No FPGA families found! ');
                fpgaFamilyDropDown.Items = {'No families found'};
                fpgaFamilyDropDown.Value = 'No families found';
                fpgaDeviceDropDown.Items = {'None available'};
                fpgaDeviceDropDown.Value = 'None available';
                timingModelDropDown.Items = {'None available'};
                timingModelDropDown.Value = 'None available';
                selectedFamily = '';
                selectedDevice = '';
                selectedTimingModel = '';
                jsonData = struct('families', struct());
                return;
            end

            % Build the jsonData struct for drop-downs
            jsonData = struct();
            jsonData.families = struct();
        
            for i = 1:length(families)
                fam = char(families{i});
                pyDevices = db.GetVisibleDeviceMarketingNames(fam);
                devices = cellfun(@char, cell(pyDevices), 'UniformOutput', false);

                familyStruct = struct();
                familyStruct.deviceList = devices;    
                familyStruct.timingModels = struct();  
                
                for j = 1:length(devices)
                    currentDevice = devices{j};       
                    
                    pyTiming = db.GetTimingModelNames(fam, currentDevice);
                    timingModel = cellfun(@char, cell(pyTiming), 'UniformOutput', false);
                    
                    familyStruct.timingModels.(currentDevice) = timingModel;
                end
                jsonData.families.(fam) = familyStruct;
            end
        
            % Populate MATLAB GUI Drop-down
            cleanFamilies = fieldnames(jsonData.families);
            %cleanFamilies = cellfun(@char, cell(families), 'UniformOutput', false);%change the python list into MATLAB char cell array

            fpgaFamilyDropDown.Items = cleanFamilies;
            if ismember(selectedFamily, cleanFamilies)
                fpgaFamilyDropDown.Value = selectedFamily;
                updateDeviceDropDown(selectedFamily);
            else
                fpgaFamilyDropDown.Value = cleanFamilies{1};
                updateDeviceDropDown(cleanFamilies{1});
            end

        catch ME
            updateOutputTextArea(sprintf('Error - Failed to load device map via Python:'));
            updateOutputTextArea(ME.message);
            if ~isempty(ME.stack)
                fprintf('Database error in %s at line %d\n', ...
                    ME.stack(1).name, ME.stack(1).line);
            end
            % uialert(fig, ['Failed to load device map: ', ME.message], 'Error');
        end
    end

    % Update device drop-down based on selected family
    function updateDeviceDropDown(family)
        invalidateProject();
        selectedFamily = family;
        devices = jsonData.families.(family).deviceList;

        if isempty(devices)
            fpgaDeviceDropDown.Items = {'None available'};
            fpgaDeviceDropDown.Value = 'None available';
            selectedDevice = ''; 
        else
            fpgaDeviceDropDown.Items = devices;
            if ismember(selectedDevice, devices)
                fpgaDeviceDropDown.Value = selectedDevice;
                selectedDevice = fpgaDeviceDropDown.Value; % Explicitly sync selectedDevice here
            else
                fpgaDeviceDropDown.Value = devices{1};
                selectedDevice = devices{1}; % Sync fallback pointer
            end
        end

        if ~isempty(selectedDevice) && isfield(jsonData.families.(family).timingModels, selectedDevice)
            % Extract the cell array of timing models for this specific chip profile
            timingModel = jsonData.families.(family).timingModels.(selectedDevice);
        else
            timingModel = {};
        end

        if isempty(timingModel) 
            timingModelDropDown.Items = {'None available'};
            timingModelDropDown.Value = 'None available';
            selectedTimingModel = ''; 
        else
            timingModelDropDown.Items = timingModel;
            if ismember(selectedTimingModel, timingModel)
                timingModelDropDown.Value = selectedTimingModel;
            else
                timingModelDropDown.Value = timingModel{1};
                selectedTimingModel = timingModel{1};
            end
        end

        saveEfinityPath(efinityPath);
    end

    % Save the selected FPGA device
    function saveSelectedDevice(device)
        invalidateProject();
        selectedDevice = device;
        
        if isfield(jsonData.families.(selectedFamily).timingModels, selectedDevice)
            timingModel = jsonData.families.(selectedFamily).timingModels.(selectedDevice);
        else
            timingModel = {};
        end

        if isempty(timingModel) 
            timingModelDropDown.Items = {'None available'};
            timingModelDropDown.Value = 'None available';
            selectedTimingModel = ''; 
        else
            timingModelDropDown.Items = timingModel;
            if ismember(selectedTimingModel, timingModel)
                timingModelDropDown.Value = selectedTimingModel;
            else
                timingModelDropDown.Value = timingModel{1};
                selectedTimingModel = timingModel{1};
            end
        end

        saveEfinityPath(efinityPath);
    end

    % Save the selected timing model
    function saveTimingModel(timingModel)
        invalidateProject();
        selectedTimingModel = timingModel;
        saveEfinityPath(efinityPath);
    end

%    % Open the local selector guide PDF
%    function openSelectorGuide_localcopy(~, ~)
%
%        switch lower(selectedFamily)
%            case 'titanium'
%                pdfFile = 'titanium-selector-guide-v3.7.pdf';
%            case 'topaz'
%                pdfFile = 'topaz-selector-guide-v1.7.pdf';
%            case 'trion'
%                pdfFile = 'trion-selector-guide-v3.6.pdf';
%            otherwise
%                updateOutputTextArea(sprintf( ...
%                    'No selector guide configured for family "%s".', selectedFamily));
%                return;
%        end
%        scriptDir = fileparts(mfilename('fullpath'));
%        fullPdfPath = fullfile(scriptDir, 'reference', pdfFile);
%        if ~isfile(fullPdfPath)
%            fullPdfPath = fullfile(scriptDir, pdfFile);
%        end
%       
%        if isfile(fullPdfPath)
%            open(fullPdfPath);
%        else
%            updateOutputTextArea(sprintf('Error - PDF file "%s" not found:\n',pdfFile));
%            % uialert(fig, ['PDF file not found: ', pdfFile], 'Error');
%        end
%    end

    % Open the URL to selector guide PDF
	function openSelectorGuide(~, ~)
		switch lower(strtrim(selectedFamily))
			case 'titanium'
				guideUrl = 'https://www.efinixinc.com/support/docsdl.php?s=ef&pn=TiSEL';
			case 'topaz'
				guideUrl = 'https://www.efinixinc.com/support/docsdl.php?s=ef&pn=TzSEL';
			case 'trion'
				guideUrl = 'https://www.efinixinc.com/support/docsdl.php?s=ef&pn=TRIONSEL';
			otherwise
				updateOutputTextArea(sprintf( ...
					'No selector guide configured for family "%s".', selectedFamily));
				return;
		end

		try
			status = web(guideUrl, '-browser');
			if status ~= 0
				updateOutputTextArea(sprintf( ...
					'Could not open the browser. Open this link manually:\n%s', guideUrl));
			end
		catch ME
			updateOutputTextArea(sprintf( ...
				'Could not open the browser: %s\nLink: %s', ME.message, guideUrl));
		end
	end

    % Generate Efinity XML
    function generateEfinityXML(~, ~)
        invalidateProject();
        device_info.family = selectedFamily;
        device_info.device = selectedDevice;
        device_info.timing_model = selectedTimingModel;
        try
            pathProjectXML = runGenEfinityXML(modelDropDown.Value, device_info);
            updateOutputTextArea(['Efinity XML generated at ', pathProjectXML]);
        catch ME
            updateOutputTextArea(sprintf('Error - Failed to generate Efinity XML:\n'));
            updateOutputTextArea(ME.message);
            % uialert(fig, ['Failed to generate Efinity XML: ', ME.message], 'Error');
        end
    end

    % Open the created Efinity project
    function openProject(~, ~)
        try
            if ~isempty(pathProjectXML) && ~isempty(efinityPath)
                updateOutputTextArea(sprintf('Open Project in Efinity.\n\n'));
                [status,cmdout] = runOpenProject(pathProjectXML, efinityPath, false);
                if status ~= 0
                    updateOutputTextArea('Error:\n');
                    updateOutputTextArea(cmdout);
                else
                    updateOutputTextArea(cmdout);
                    % updateOutputTextArea(sprintf('Project opens.\n'));
                end
            else
                updateOutputTextArea(sprintf('Error: Project XML path or Efinity path is not set.\n'))
                % uialert(fig, 'Project XML path or Efinity path is not set.', 'Error');
            end
        catch ME
            updateOutputTextArea(sprintf('Error - Failed to open project:\n'));
            updateOutputTextArea(ME.message);
            % uialert(fig, ['Failed to open project: ', ME.message], 'Error');
        end
    end

    % Run Synthesis
    function runSynthesisCB(~, ~)
        try
            if ~isempty(pathProjectXML) && ~isempty(efinityPath)
                updateOutputTextArea(sprintf('Start synthesis.\n\n'))
                [status,cmdout] = runSynthesis(pathProjectXML, efinityPath, false);
                if status ~= 0
                    updateOutputTextArea(sprintf('Error:\n'));
                    updateOutputTextArea(cmdout);
                else
                    updateOutputTextArea(cmdout);
                    updateOutputTextArea(sprintf('\nSynthesis done.\n'))
                end
            else
                updateOutputTextArea(sprintf('Error: Project XML path or Efinity path is not set.\n\n'));
                % uialert(fig, 'Project XML path or Efinity path is not set.', 'Error');
            end
        catch ME
            updateOutputTextArea(sprintf('Error - Failed to run synthesis:\n')); 
            updateOutputTextArea(ME.message);
            % uialert(fig, ['Failed to run synthesis: ', ME.message], 'Error');
        end
    end

    % Run Implementation
    function runImplementationCB(~, ~)        
        try
            if ~isempty(pathProjectXML) && ~isempty(efinityPath)
                updateOutputTextArea(sprintf('Start implementation.\n\n'))
                [status,cmdout] = runImplementation(pathProjectXML, efinityPath, false);
                if status ~= 0
                    updateOutputTextArea(sprintf('Error:\n'));
                    updateOutputTextArea(cmdout);
                else
                    updateOutputTextArea(cmdout);
                    updateOutputTextArea(sprintf('\nImplementation done.\n'))
                end
            else
                updateOutputTextArea(sprintf('Error: Project XML path or Efinity path is not set.\n\n'));
                % uialert(fig, 'Project XML path or Efinity path is not set.', 'Error');
            end
        catch ME
            updateOutputTextArea(sprintf('Error - Failed to run implementation:\n'))
            updateOutputTextArea(ME.message);
            % uialert(fig, ['Failed to run implementation: ', ME.message], 'Error');
        end
    
    end

    % Callback for Update Results
    function updateResultsCallBack(~, ~)
        selectedModel = modelDropDown.Value;
        device_info.family = selectedFamily;
        device_info.device = selectedDevice;
        device_info.timing_model = selectedTimingModel;
        if ~strcmp(selectedModel, 'Select a model file...')
            try
                [resourceUtilization, timingInformation] = runGetReportInfo(selectedModel, device_info);
                updateOutputTextArea(sprintf('Update results successful.\n'));
    
                % Update the uitable with resource utilization data
                resourceUtilizationTable.Data = resourceUtilization;
    
                % Update the uitable with timing information data
                timingInformationTable.Data = timingInformation;
    
            catch ME
                updateOutputTextArea(sprintf('Failed to update results:\n'));
                updateOutputTextArea(ME.message);
                
                                    
    
            if ~isempty(ME.stack)
        
                failedLine = ME.stack(1).line;
                failedFile = ME.stack(1).name;
        
        
                fprintf('Error occurred in file: %s at line: %d\n', failedFile, failedLine);
        
           else
                fprintf('Error: %s (No stack trace available)\n', ME.message);
           end
           
            end
        else
            updateOutputTextArea(sprintf('No model selected to update results.\n'));
        end
    end

    % Export the currently displayed log and result tables as UTF-8 text.
    function exportOutputAndResults(~, ~)
        timestamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        defaultName = ['EfinixWorkflow_Report_' timestamp '.txt'];
        [fileName, folder] = uiputfile( ...
            {'*.txt', 'Text files (*.txt)'}, ...
            'Export Output and Results', defaultName);
        if isequal(fileName, 0)
            return;
        end
        reportPath = fullfile(folder, fileName);

        try
            [fid, message] = fopen(reportPath, 'w', 'n', 'UTF-8');
            if fid == -1
                error('EfinixAdvisor:ExportFailed', '%s', message);
            end
            fileGuard = onCleanup(@() fclose(fid));

            fprintf(fid, 'Efinix Workflow Advisor Report\n');
            fprintf(fid, '==============================\n');
            fprintf(fid, 'Session started: %s\n', char(sessionStart));
            fprintf(fid, 'Exported: %s\n', char(datetime('now', ...
                'Format', 'yyyy-MM-dd HH:mm:ss')));
            fprintf(fid, 'Model: %s\n', modelDropDown.Value);
            fprintf(fid, 'Efinity path: %s\n', efinityPath);
            fprintf(fid, 'FPGA family: %s\n', selectedFamily);
            fprintf(fid, 'FPGA device: %s\n', selectedDevice);
            fprintf(fid, 'Timing model: %s\n', selectedTimingModel);
            fprintf(fid, 'Project XML: %s\n', pathProjectXML);
            fprintf(fid, '\nOUTPUT\n------\n');

            lines = string(outputTextArea.Value);
            for k = 1:numel(lines)
                fprintf(fid, '%s\n', char(lines(k)));
            end
            writeResultsTable(fid, 'RESOURCE UTILIZATION', resourceUtilizationTable);
            writeResultsTable(fid, 'TIMING INFORMATION', timingInformationTable);

            % Check write errors before closing and announcing success.
            [writeMessage, writeError] = ferror(fid);
            if writeError ~= 0
                error('EfinixAdvisor:ExportWriteFailed', '%s', writeMessage);
            end
            clear fileGuard;
            updateOutputTextArea(sprintf('Report exported to: %s', reportPath));
        catch ME
            updateOutputTextArea(sprintf( ...
                'Failed to export report: %s', ME.message));
        end
    end

    function writeResultsTable(fid, titleText, tableHandle)
        fprintf(fid, '\n%s\n', titleText);
        fprintf(fid, '%s\n', repmat('-', 1, length(titleText)));
        tableData = tableHandle.Data;
        if isempty(tableData)
            fprintf(fid, 'No results available.\n');
            return;
        end
        if istable(tableData)
            tableData = table2cell(tableData);
        elseif ~iscell(tableData)
            tableData = num2cell(tableData);
        end
        headers = string(tableHandle.ColumnName);
        fprintf(fid, '%s\n', char(strjoin(headers(:).', sprintf('\t'))));
        for row = 1:size(tableData, 1)
            values = strings(1, size(tableData, 2));
            for col = 1:size(tableData, 2)
                value = tableData{row, col};
                if isempty(value)
                    values(col) = "";
                elseif isnumeric(value) || islogical(value)
                    values(col) = string(mat2str(value));
                else
                    values(col) = strjoin(string(value(:)), ' ');
                end
                % Keep table cells on a single line in the text report.
                values(col) = regexprep(values(col), '[\t\r\n]+', ' ');
            end
            fprintf(fid, '%s\n', char(strjoin(values, sprintf('\t'))));
        end
    end

    % Shared state and cleanup helpers.
    function invalidateProject()
        pathProjectXML = '';
        resourceUtilizationTable.Data = {};
        timingInformationTable.Data = {};
    end

    function restorePythonOutput(sysMod, originalStdout, originalStderr)
        sysMod.stdout = originalStdout;
        sysMod.stderr = originalStderr;
    end

    function cleanupHDLGeneration(t, diaryFile)
        % Independently attempt all cleanup actions even if one fails.
        try
            diary off;
        catch ME
            warning('EfinixAdvisor:DiaryCleanup', '%s', ME.message);
        end
        try
            if isvalid(t)
                stop(t);
                delete(t);
            end
        catch ME
            warning('EfinixAdvisor:TimerCleanup', '%s', ME.message);
        end
        try
            if isfile(diaryFile)
                delete(diaryFile);
            end
        catch ME
            warning('EfinixAdvisor:FileCleanup', '%s', ME.message);
        end
    end

    function updateTextArea(txtArea, diaryFile)
        % Read the current content of the diary file
        if isvalid(txtArea) && exist(diaryFile, 'file')
            fileContent = fileread(diaryFile);
    
            % Remove sequences like [<control_char>...]<control_char>]
            fileContent = regexprep(fileContent, '(\[\x08)|(\]\x08)', '');
    
            % Convert HTML links to plain text for display
            fileContent = regexprep(fileContent, '<a href="matlab:(.*?)">(.*?)</a>', '$2');
    
            % Update the text area
            txtArea.Value = splitlines(fileContent);
    
            % Auto-scroll to the bottom
            scroll(txtArea, 'bottom');
    
            drawnow;
        end
    end
    function updateOutputTextArea(textToAdd)
        if exist("outputTextArea","var") && isvalid(outputTextArea)
            outputTextArea.Value = [outputTextArea.Value; textToAdd];
            scroll(outputTextArea, 'bottom');        
            drawnow;
        end
    end
end