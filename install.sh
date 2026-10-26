#!/bin/bash

##### used to install the script globally
##### what will be copied:
### extraimports          -> $installDIR/extraimports
### extraimports_config   -> ~/.extraimports
##### what will be created:
### (everything that is copied)
### ~/.extraimports.d
##### Note: $installDIR defaults to ~/.local/bin/ but can set with an argument
##### With that done: let's start!

helppage() {
local helpstring="This script takes optional arguments.

Arguments include:
  -h --help        - shows this help page
  -p --installDIR  - where to install the main script. (takes an operand) (default: ~/.local/bin)
  -y --yes         - automatically accept all yes/no prompts
  -q --quiet       - silence all standard (INFO) output (warnings, errors, and input will stil be outputed)
  -s --silent      - silence all output including errors (assumes --yes)

Note: currently other files are always copied to user home directory."
	case $1 in
		invalidoption)
			local prelude="Invalid: $2
"
			;;
		manualhelp)
			local prelude=""
			;;
	esac
	local result="$prelude""$helpstring"
	echo "$result"
}

output() {
	local type=$1
	local body=$2
	if   [ $type -eq "info" ]
	then
		local prelude="INFO: "
		if $quiet || $silent
		then
			return
		fi
	elif [ $type -eq "err" ]
	then
		local prelude="ERR: "
		if $silent
		then
			return
		fi
	elif [ $type -eq "warn" ]
	then
		local prelude="WARNING: "
		if $silent
		then
			return
		fi
	else
		echo "INTERNAL SCRIPTING ERROR: OUTPUT TYPE NOT SET!!"
		exit 11;
	fi
	local result="$prelude""$body"
	echo -e "$result"
}

input() {
	local autoexit=false
	local resType=return
	local prompt="NO PROMPT SET!! PLEASE FIX!!"
	local defaultTo=n
	for var in $@
	do local $var
	done
	if $autoYes
	then
		if   [[ "$resType" == "return" ]]
		then true
		elif [[ "$resType" == "output" ]]
		then echo "y"
		elif [[ "$resType" == "discard" ]]
		then return
		else echo "INTERNAL SCRIPTING ERROR: resType INVALID!!"
		fi
	fi
	read -p "$prompt" userChoice
	case $defaultTo in
		"y")
			if [[ $userChoice != "n" ]]
			then local res="y"
			else local res="n"
			fi
			;;
		"n")
			if [[ $userChoice != "y" ]]
			then local res="n"
			else local res="y"
			fi
			;;
	esac
	unset userChoice
	if [[ $autoexit != false ]]
	then
		if [[ "$autoexit" == "$res" ]]
		then exit 1
		fi
	fi
	case $resType in
		"return")
			if [[ "$res" == "y" ]]
			then true
			else false
			fi
			;;
		"output")
			echo "$res"
			;;
		"discard")
			return
			;;
		*)
			echo "INTERNAL SCRIPTING ERROR: resType INVALID!!"
			;;
	esac
}

check() {
	if [[ $? != 0 ]]
	then
		output err "Failed!!"
		exit 1
	fi
}

run() {
	local cmd="$1"
	if $silent
	then 
		cmd=${cmd}" &>/dev/null"
	fi
	${cmd}
}

##### default assignments start
installDIR=$HOME/.local/bin/
autoYes=false
quiet=false
silent=false
##### default assignments end

##### where arguments get parsed start
for arg in $*
do
	if $treatNextArgDifferently
	then
		installDIR=$arg
		unset treatNextArgDifferently
		continue
	fi
	case $arg in
		"--help" | "-h")
			helppage manualhelp
			;;
		"--installDIR" | "-p")
			treatNextArgDifferently=true
			;;
		"--yes" | "-y")
			autoYes=true
			;;
		"--quiet" | "-q")
			quiet=true
			;;
		"--silent" | "-s")
			silent=true
			autoYes=true
			;;
		*)
			helppage invalidoption $arg
			exit 1
			;;
	esac
done
##### where arguments get parsed end

##### check installDIR start
if [[ -e $installDIR ]]
then
	if [[ -d $installDIR ]]
	then
		# is a directory (GOOD)
		output info "installDIR valid."
	else
		# is a file (BAD)
		output err "installDIR is a file!!"
		exit 1
	fi
else
	# does not exist (MEH)
	output warn "installDIR not found!"
	input defaultTo=y resType=discard autoexit=n prompt="Create installDIR? (${installDIR}) [Y/n]: "
	output info "Creating..."
	if $silent
	then 
		mkdir -p $installDIR &>/dev/null
	else
		mkdir -p $installDIR
	fi
	check
	output info "Done."
fi
##### check installDIR end

##### installation start
output info "Copying main script..."
if [[ -f "${installDIR}/extraimports" ]]
then
	output warn "Main file already exists!"
	if input defaultTo=n resType=return prompt="Replace? [y/N]: "
	then
		run "cp ./extraimports ${installDIR}"
		check
		ouput info "Done."
	else output info "Skipped."
	fi
fi
output info "Copying config file..."
if [[ -f "${HOME}/.extraimports" ]]
then
	output warn "Config file already exists!"
	if input defaultTo=y resType=return prompt="Skip? [Y/n]: "
	then output info "Skipped."
	else
		run "cp ./extraimports_config $HOME/.extraimports"
		check
		ouput info "Done."

		output info "Patching config file..."
		run "sed -i '1d' $HOME/.extraimports"
		check
		output info "Done."
	fi
fi
output info "Creating config directory..."
if [[ -d "${HOME}/.extraimports.d" ]]
then output warn "Config directory already exists! Skipped."
else
	run "mkdir -p $HOME/.extraimports.d/"
	check
	ouput info "Done."
fi
output info "Complete."
exit 0
##### installation end