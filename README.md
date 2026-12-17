# EFINIX® Workflow Advisor for MATLAB®

## Table of Contents

- [1. Overview](#1-overview)
- [2. Prerequisites](#2-prerequisites)
- [3. Linux Environment Setup](#3-linux-environment-setup)
- [4. Launch the Efinix Workflow Advisor](#4-launch-the-efinix-workflow-advisor)
  - [4.1 Startup Behavior](#41-startup-behavior)
- [5. Simulink Model Selection](#5-simulink-model-selection)
- [6. HDL Parameters and Code Generation](#6-hdl-parameters-and-code-generation)
  - [6.1 Review the HDL settings](#61-review-the-hdl-settings)
  - [6.2 Open Configuration Parameters](#62-open-configuration-parameters)
  - [6.3 Generate HDL](#63-generate-hdl)
- [7. Efinity Setup and Project Creation](#7-efinity-setup-and-project-creation)
  - [7.1 Select The Installation Directory](#71-select-the-installation-directory)
  - [7.2 Select The Target FPGA](#72-select-the-target-fpga)
  - [7.3 Open The Selector Guide (Optional)](#73-open-the-selector-guide-optional)
  - [7.4 Create The Project](#74-create-the-project)
  - [7.5 Open The Project (Optional)](#75-open-the-project-optional)
- [8. Synthesis, Implementation, and Results](#8-synthesis-implementation-and-results)
- [9. Update Results Tables](#9-update-results-tables)
- [10. Saved Settings and Session Behavior](#10-saved-settings-and-session-behavior)
- [11. Export Output and Results](#11-export-output-and-results)
- [Appendix A - Files and Folders Referenced by the Efinix® Workflow Advisor](#appendix-a---files-and-folders-referenced-by-the-efinix-workflow-advisor)
- [Appendix B - Troubleshooting and Debug Methods](#appendix-b---troubleshooting-and-debug-methods)
- [Appendix C - Known Limitations](#appendix-c---known-limitations)
- [Important Links](#important-links)
- [Trademarks & Disclaimer](#trademarks--disclaimer)

## 1. Overview

Efinix® Workflow Advisor is a MathWorks® MATLAB® Graphical User Interface (GUI) for moving a Simulink design through the HDL generation and the Efinity® build workflow.

## 2. Prerequisites

This example uses the following system setup:

1. A Host System with
   - Ubuntu 22.04.5 LTS
   - EFINIX® Efinity® IDE 2026.1.132 Release
   - MATLAB® R2025b Update-3 Installation

      Check [Important Links](#important-links) for the download pages.

2. The Efinix Workflow directory structure:

      ```text
      efinix-workflow-advisor/
      |
      +---- README.md
      +---- LICENSE
      +---- VERSION
      +---- docs/images
      |
      +---- efx-workflow-advisor-matlab/
            |
            +---- efinixWorkflowAdvisor.m (Efinix® Workflow Advisor)
            +---- runGenEfinityXML.m *
            +---- runOpenProject.m *
            +---- runSynthesis.m *
            +---- runImplementation.m *
            +---- runGetReportInfo.m *
            +---- private/
            |           +---- fetchMatchedLine.m *
            |           +---- regexpLibrary.m *
            |           +---- efinix-logo.png
            |
            +---- PI_ControllerMdl_share.slx (Example Simulink Project)

      * Required helper function files.
      ```

3. Important functions required to execute Efinix® Workflow Advisor are listed in the table below:

   | Requirement | Purpose |
   | --- | --- |
   | MATLAB® and Simulink | Run the advisor and open the model. |
   | HDL Coder with appropriate licensing | Read HDL settings and generate HDL. |
   | EFINIX® Efinity installation | Supply the FPGA database and build tools. |
   | Compatible Python configured in MATLAB® | Access Efinity's `pydevicedb` module. |
   | A model suitable for HDL generation | Supply the subsystem to convert into hardware. |

4. The following table explains the Workflow Stages in sequence:

   | Section | Workflow Stage | 
   | --- | --- |
   | 4. Launch the Efinix Workflow Advisor | Launch the Efinix® Workflow Advisor (efinixWorkflowAdvisor.m) in MATLAB®. |
   | 5. Simulink Model Selection | Select and load a Simulink model. |
   | 6. HDL Parameters and Code Generation | Configure and generate HDL. |
   | 7.1 Select The Installation Directory | Select the Efinity® installation folder. |
   | 7.2 Select The Target FPGA | Select the Efinix® FPGA family, device, and timing model.|
   | 7.3 Open The Selector Guide | Open the online Efinix® FPGA Device Selector Guide. |
   | 7.4 Create The Project | Create an Efinity® project. |
   | 7.5 Open The Project (Optional) | Open the generated project in the Efinity® IDE. |
   | 8. Synthesis, Implementation, and Results | Run synthesis and implementation. |
   | 9. Update Results Tables | Update and review the results. |
   | 10. Saved Settings and Session Behavior | Save and reload session settings. |
   | 11. Export Output and Results | Export log output and result tables to a text file. |

   There are also three Appendix sections to provide useful insights and debug methods:
   - Appendix A - Files and Folders Referenced by Efinix® Workflow Advisor
   - Appendix B - Troubleshooting and Debug Methods
   - Appendix C - Known Limitations

## 3. Linux Environment Setup

If the Efinix® Workflow Advisor is not working properly, i.e. the drop-down lists are not loaded and showing the values correctly. 
You may need to run the Linux Environment Setup shown below, the setup resolves a shared-library loading error in the tested environment:

Close MATLAB®, open a Linux terminal, and run:

```bash
## Run in Linux Terminal
source /<efinity_installation_dir>/efinity/2026.1/bin/setup.sh
export EFINITY_HOME="/<efinity_installation_dir>/efinity/2026.1"
export LD_LIBRARY_PATH="$EFINITY_HOME/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_PRELOAD="/<cpp_runtime_dir>/libstdc++.so.6"

## Launch MATLAB
matlab
```

Where <cpp_runtime_dir> is the directory containing a compatible libstdc++.so.6. The library must provide GLIBCXX_3.4.32.

For example:
```bash
## Run in Linux Terminal
source /home/user/efinity/2026.1/bin/setup.sh
export EFINITY_HOME="/home/user/efinity/2026.1"
export LD_LIBRARY_PATH="$EFINITY_HOME/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_PRELOAD="/tools/mathworks/R2025b.U3/libstdc++.so.6"

## Launch MATLAB
matlab
```

## 4. Launch the Efinix Workflow Advisor

1. Set MATLAB's **Current Folder** to the directory containing `efinixWorkflowAdvisor.m`, or add the directory to the MATLAB® search path.
2. In the MATLAB® Command Window, run:

   ```matlab
   % Run in MATLAB Command Window:

   efinixWorkflowAdvisor
   ```

![launch_efinixwf1](docs/images/1-launch-efinixworkflow.png)

The Efinix® Workflow Advisor window will be launched, it contains four workflow panels on the left and an **Output** panel on the right. Resource and timing tables appear beneath the output messages.

![launch_efinixwf2](docs/images/2-efinixwf-blank.png)

### 4.1 Startup Behavior

If an existing saved MATLAB® settings file `efinitySettings.mat` is found in MATLAB's current folder, Efinix® Workflow Advisor loads the `.mat` file and applies the previously saved settings. If the file is not available, Efinix® Workflow Advisor starts fresh and requires the user to enter settings.

## 5. Simulink Model Selection

| Control | User action | Result |
| --- | --- | --- |
| Model dropdown | Select an already loaded model. | Reads its HDL settings and enables the HDL controls. |
| **Open Model File** | Browse to an `.slx` file. | Opens the model in Simulink and refreshes the dropdown. |

For example, select:

```text
/<user_preferred_dir>/efx-workflow-advisor-matlab/PI_ControllerMdl_share.slx
```

After opening a file, confirm that the intended model is selected in the dropdown. Without a selected model, the HDL fields and HDL-generation buttons are disabled.

![launch_simulink](docs/images/4-slxhdl.png)

## 6. HDL Parameters and Code Generation

### 6.1 Review the HDL settings

| Field | Meaning |
| --- | --- |
| **HDL Subsystem** | Full Simulink path of the subsystem to generate HDL from, such as `example_model/DUT`. |
| **Project Folder** | The model's HDL project-folder setting. |
| **Target Frequency** | The model's HDL target-frequency setting. The advisor does not display a unit. |
| **Target Language** | VHDL or Verilog. |

The script does not explicitly save the Simulink model. Save the model in Simulink if you want to retain the changes.

If the fields show `N/A` or frequency `0` immediately after selecting a model, reading its HDL settings may have failed. These are fallback values in the script.

### 6.2 Open Configuration Parameters

1. Click **Open Configuration Parameters**.
2. Review or adjust additional model settings.
3. Close the configuration dialog.

The advisor refreshes the displayed HDL settings after the dialog closes.

### 6.3 Generate HDL

1. Confirm that **HDL Subsystem** contains a valid subsystem path.
2. Click **Generate HDL Code**.
3. Review the messages in the Output panel.
4. Wait for generation to finish before proceeding.

The advisor calls:

```matlab
makehdl(hdlSubsystem)
```

An empty subsystem or `N/A` is rejected. Generated HDL filenames and locations depend on the model's HDL configuration.

Example result of HDL Code Generation:

   ![hdlgen](docs/images/5-ewfhdlgen.png)

**Hardware Description Language (HDL) Language Selection [VHDL or Verilog]:**

   ![hdlgen](docs/images/5-ewfhdlgen-languages.png)

**Generated HDL Report for VHDL:**

   ![hdlgen](docs/images/6-hdlreport_vhdl.png)

**Generated HDL Report for Verilog:**

   ![hdlgen](docs/images/6-hdlreport_verilog.png)

## 7. Efinity Setup and Project Creation

### 7.1 Select The Installation Directory

Enter the Efinity installation root in **Efinity Path**, or click **Browse** and select it.

Example:

```text
/<efinity_installation_dir>/efinity/2026.1
```

Select the installation root rather than its `bin`, `lib`, or `arch` subfolder.

The script attempts to:

1. Locate `pydevicedb.py`.
2. Import the Efinity Python device database.
3. Set the database directory to `<Efinity path>/arch`.
4. Request loading of `<Efinity path>/arch/devicefamilies.xml`.
5. Query visible families, devices, and timing models.
6. Populate the FPGA dropdowns.

Example of loading the Efinity® installation path and FPGA information:

![efinitydir](docs/images/7-efinixsel.png)

### 7.2 Select The Target FPGA

Choose the dropdowns in this order:

1. **FPGA Family**.

   ![fpgasel](docs/images/8-fpgafam.png)

2. **FPGA Device**.

   ![fpgasel](docs/images/9-fpgadev.png)

3. **Timing Model**.

   ![fpgasel](docs/images/10-fpgatime.png)

Changing the family refreshes the device and timing-model choices. Changing the device refreshes its timing models.

### 7.3 Open The Selector Guide (Optional)

Click **Open Device Guide** to view an Efinix® FPGA Device Selector Guide in your web browser. The Selector Guides are downloadable PDFs hosted on the Efinix® website.

![selector_guide](docs/images/11-selguide.png)

### 7.4 Create The Project

1. Confirm the model and FPGA selections.
2. Click **Create Project**.
3. Look for the message showing the generated project XML path.


### 7.5 Open The Project (Optional)

Click **Open Project** to request opening the generated project in Efinity®.

The advisor calls `runOpenProject` with the stored project XML path and Efinity® installation path. Both must be nonempty. Review the Output panel for errors.

Example of Create Project and Open Project in Efinity® IDE GUI:

![create_open_project](docs/images/12-create_open_prj.png)

In the Efinity® IDE GUI, user may still run the Simulation -> Synthesis -> Place & Route processes by clicking the respective buttons normally.

![efinity_done](docs/images/13-efinixdone.png)

## 8. Synthesis, Implementation, and Results

If the Efinity® IDE is launched, close the IDE before executing this section. Wait for each operation to complete before starting the next.

| Order | Button | Behavior |
| --- | --- | --- |
| 1 | **Run Synthesis** | Calls `runSynthesis`; displays `Synthesis done.` when the helper returns status `0`. |
| 2 | **Run Implementation** | Calls `runImplementation`; displays `Implementation done.` when the helper returns status `0`. |
| 3 | **Update Results** | Calls `runGetReportInfo` and fills the resource and timing tables. |

Example of Running Synthesis and Implementation

![synthesis_implementation](docs/images/14-synth_implem_done.png)

## 9. Update Results Tables

| Table | Columns |
| --- | --- |
| Resource utilization | Resource, Usage, Available, Utilization |
| Timing information | Timing, Value, Unit |

Results are refreshed manually. Click **Update Results** after the relevant build outputs are available. The script does not automatically refresh results after a build.

Example of Updating the Results:

![update_result](docs/images/15-updateresult.png)

## 10. Saved Settings and Session Behavior

The script saves the following to `efinitySettings.mat` in MATLAB's current folder:

```text
Efinity installation path
FPGA family
FPGA device
Timing model
```

It does not store the selected model or generated project XML path in that settings file.

Consequences:

- Launching from another current folder may use different saved settings.
- After reopening the advisor, click **Create Project** again to establish the project path used by the opening and build buttons.
- After changing the model, FPGA target, or generated HDL, click **Create Project** again before building.

## 11. Export Output and Results

Use **Export Output and Results** to save the currently displayed output
messages and result tables to a text file.

1. Complete the required synthesis and implementation operations.
2. Click **Update Results** to refresh the resource and timing tables.
3. Click **Export Output and Results**, located below the result tables.
4. In the save dialog, select a folder and enter a filename, or keep the
   default time-stamped filename:

   ```text
   EfinixWorkflow_Report_<date>_<time>.txt
   ```
   ![save_output](docs/images/16-saveoutput.png)


5. Example of the saved Output Text File:

   ![txt_file](docs/images/17-savedoutputtxtfile.png)

## Appendix A - Files and Folders Referenced by the Efinix® Workflow Advisor

| File or folder | Location or search behavior | Purpose |
| --- | --- | --- |
| `efinitySettings.mat` | MATLAB's current folder | Saved Efinity path and FPGA selections. |
| `*.slx` | Selected with the file browser | Simulink model. |
| `pydevicedb.py` on Linux | Recursive search under `<Efinity path>/lib` | Python device database interface. |
| `pydevicedb.py` on Windows | `<Efinity path>/python311/Lib/site-packages/devicedb/` | Python device database interface. |
| Titanium Selector Guide | [Online PDF](https://www.efinixinc.com/support/docsdl.php?s=ef&pn=TiSEL) | Optional device reference. |
| Topaz Selector Guide | [Online PDF](https://www.efinixinc.com/support/docsdl.php?s=ef&pn=TzSEL) | Optional device reference. |
| Trion Selector Guide | [Online PDF](https://www.efinixinc.com/support/docsdl.php?s=ef&pn=TRIONSEL) | Optional device reference. |
| Generated project XML | Returned by `runGenEfinityXML` | Project used for opening and building. |

**Note:** The script also refers to `<Efinity path>/lib`, `<Efinity path>/lib/python3.11`, and a `site-packages/devicedb` folder when preparing library and Python search paths. Some paths assume Python 3.11.

## Appendix B - Troubleshooting and Debug Methods

Check both the advisor's Output panel and MATLAB's Command Window.

| Symptom | Suggested check |
| --- | --- |
| Advisor or helper function not found | Confirm the advisor and required helper files are on the MATLAB® search path. |
| HDL settings show `N/A` | Read the error in the Output panel and verify the selected model and HDL Coder configuration. |
| Invalid Efinity path or `pydevicedb.py` not found | Select the Efinity installation root and verify its Python package layout. |
| `libdevicedb.so` cannot be found | Include the Efinity `lib` directory in `LD_LIBRARY_PATH` before launching MATLAB®. |
| `GLIBCXX_3.4.32` not found | Apply the compatible C++ runtime setup in Section 3 before launching MATLAB®. |
| Family-data loading fails or FPGA lists are empty | Check the reported database path, Python errors, and Efinity database/API compatibility. |
| Project XML path or Efinity path is not set | Confirm the Efinity path and click **Create Project**. Recreate the project after changing the model or FPGA target. |
| Synthesis, implementation, or results update fails | Review the Output panel and MATLAB® Command Window. Check the relevant helper function and Efinity build reports. |

Commands to check for a helper function's location:

```matlab
which runGenEfinityXML -all
which runOpenProject -all
which runSynthesis -all
which runImplementation -all
which runGetReportInfo -all
```

## Appendix C - Known Limitations

| Limitation | Practical implication |
| --- | --- |
| Workflow order is not fully enforced by button states. | Follow the documented sequence and check messages before proceeding. |
| Model changes made outside the advisor are not automatically tracked. | Regenerate HDL and recreate the project after making external design or configuration changes. |
| HDL diary updates replace output contents. | Earlier messages may disappear during HDL generation; copy important messages before starting another run. |
| Build and report details are delegated to external helpers. | Review the helpers before documenting exact artifacts, report locations, or build stages. |
| Build and project-opening helpers target Linux (`bash` and `setup.sh`). | Full end-to-end execution (Open Project, Synthesis, Implementation) is currently supported on Linux (Ubuntu). Windows is not yet supported for these stages. |


## Important Links

* [EFINIX® Efinity Support Center](https://www.efinixinc.com/support/index.php)
* [EFINIX® Efinity 2026.1.132 IDE and RISC-V IDE Downloads](https://www.efinixinc.com/support/efinity.php)
* [MathWorks® MATLAB and Simulink](https://www.mathworks.com/products/matlab.html)
* [Canonical Ubuntu 22.04.5 LTS](https://ubuntu.com/)


## Trademarks & Disclaimer

EFINIX®, Efinity®, Titanium™, Topaz™, and Trion® are trademarks or registered trademarks of Efinix, Inc.

MathWorks®, MATLAB®, and Simulink® are registered trademarks of The MathWorks, Inc. Ubuntu® is a registered trademark of Canonical Ltd. All other trademarks are the property of their respective owners.

**Disclaimer:** The images in this document are intended for reference purposes only. They may not represent the exact appearance, behavior, or responses of the software during actual operation.
