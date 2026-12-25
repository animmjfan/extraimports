# extraimports

A simple framework for temporarily importing a preset of variables into a existing or new shell

## Table of Contents

- [Usage](#usage)
    - [Command-Line Help Page](#command-line-help-page)
    - [Writing the config + presets](#writing-the-config-presets)
        - [Locations](#locations)
        - [config](#config)
        - [presets](#presets)
    - [Examples](#examples)
        - [Modified config example](#modified-config-example)
        - [Preset example](#preset-example)
- [Installation](#installation)
    - [Optional operands](#optional-operands)
    - [How to run to script](#how-to-run-to-script)
- [Known issues](#known-issues)

## Usage

Simply run the script and supply an option.

### Command-Line Help Page

```
This script must be ran with an option.
Options include:
  help - shows this help page
  list - lists avaiable extraimports
  apply (extraimport_name) - applies extraimport named extraimport_name
  newsh (extraimport_name) [shell] - applies and runs extraimport named extraimport_name in a new shell with optional name of shell to skip menu
  run - alias of newsh

Note: extraimports definitions are defined in ~/.extraimports or ~/.extraimports.d"
```

### Writing the config + presets

#### Locations

> [!NOTE]
> Listed in order in which paths are loaded

| Path | Stores configs | Stores presets | Name | Notes
| --- | --- | --- | --- | --- |
| `~/.extraimports` | :white_check_mark: | :white_check_mark: | Main config \(file\) / config \(file\) | During install the local extraimports_config is stripped of it's first line and copied to here |
| `~/.extraimports.d/` | :x:[^1] | :white_check_mark: | Presets directory | 1. This is the proper place where presets should be stored.<br/>2. Technically, config could be put in a file in this folder but it is heavily discouraged due to possible conflict between preset files if they stored configs |
| `./extraimports_config` | :white_check_mark: | :white_check_mark: | Local config \(file\) / config \(file\) | Skipped when disable_pwd_config_checking is true |

[^1]: You could store configs in preset files but you really shouldn't

#### config

> [!CAUTION]
> Please put config variables in the main config file \(`~/.extraimports`\) or the directory config file \(`./extraimports_config`\) instead of some random file in the presets directory

> [!NOTE]
> When "config \(file\)" is mentioned it may refer to either the local config file or the main config file

The following variables can be defined

| Variable | Default Value | Description |
| --- | --- | --- |
| function_exclude_list | (get_available check_if_available helppage) | A set of functions that are to be excluded from the `extraimports list` command|
| file | eis | File name for the file that is created to be imported when using `extraimports apply` |
| disable_pwd_config_checking[^2] | false | Disables the checking for the local config file when true |

[^2]: Does nothing when set in the local config file \(obviously\)

#### presets

> [!NOTE]
> Presets can be stored in either the main config file or in "preset files" in the preset directory

"Presets" are just bash functions that store lines that `export` variables. The name of the function is the name of the preset.

Certain internal function names \(`get_available`, `check_if_available` and `helppage`\) are excluded by default and that list is controlled by the `function_exclude_list` variable  
Note: removing a function from this list will not make that function a valid name. Internal functions are reserved by the script and using them as names for presets may break the script.

For an example of a preset, check the Examples section below

### Examples

#### Modified config example

> `~/.extraimports`
---
```
### global config file
## overwrite variables used in extraimports such as function_exclude_list or file to name a few but don't use export
## note: you can also define functions here if you prefer

file=extraimportsource
```

```
$ extraimports apply test
$ ls
<...>
extraimportsource
<...>
$ . extraimportsource
$ ls
<...>
```
Notice how the "eis" file is instead called "extraimportsource" after the config change  
\(yes eis stands for extraimportsource\)

#### Preset example

> `~/.extraimports.d/test.sh`
---
```
test() {
    export abc123=123abc
    export 123abc=abc123
    export test12=11
}
```

```
$ extraimports list
test
$ extraimports newsh test bash
$ echo $abc123
123abc
$ echo $123abc
abc123
$ echo $test12
11
```

## Installation

### Optional operands

```
This script takes optional arguments.

Arguments include:
  -h --help        - shows this help page
  -p --installDIR  - where to install the main script. (takes an operand) (default: ~/.local/bin)
  -y --yes         - automatically accept all yes/no prompts
  -q --quiet       - silence all standard (INFO) output (warnings, errors, and input will stil be outputed)
  -s --silent      - silence all output including errors (assumes --yes)

Note: currently other files are always copied to user home directory.
```

### How to run to script

Run the script!

ok actually:

```
chmod +x Install.sh
./Install.sh
```

To install to another location use the `--installDIR` operand

## Known issues

1. Using `apply` in fish doesn't work because `. eis` fails due to different syntax in export.
> Work around: Just use `newsh` or its alias `run`
