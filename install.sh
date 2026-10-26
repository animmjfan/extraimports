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
  -q --quiet       - silence all standard output (assumes --yes)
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
			autoYes=true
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
	input defaultTo=y resType=return autoexit=n prompt="Create installDIR? (${installDIR}) [Y/n]: "
	output info "Creating..."
	if $silent
	then 
		mkdir $installDIR &>/dev/null
	else
		mkdir $installDIR
	fi
	if [[ $? != 0 ]]
	then
		output err "Failed to create!!"
		exit 1
	fi
fi
##### check installDIR end
