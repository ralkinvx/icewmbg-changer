#!/usr/bin/env bash
tool_dir="$HOME/.icewmbg-changer"
config_file="${tool_dir}/CONFIG"

config_options=("[backgrounds-dir]" "[background]" "[placeholder]" "[scaling]")

existing_bgdir=""
existing_bg=""
existing_ph=""

is_reconfigure=0

if [[ -t 1 ]]; then
	green=$'\033[32m'
	yellow=$'\033[33m'
	red=$'\033[91m'
	reset=$'\033[0m'
else
	green=
	yellow=
	red=
	reset=
fi

create_dir() {
	if [ -d "$tool_dir" ]; then
		return 0
	fi

	echo No config dir \("$tool_dir"\) found.
	sleep 0.5
	echo Creating config dir...
	sleep 2

	mkdir "$HOME/.icewmbg-changer"
	mkdir "$HOME/.icewmbg-changer/backgrounds"
}

read_assign() {

	while read -r reader || [[ -n $reader ]]; do

		regex='"(.*)"'

		if [[ $reader == "$2"* ]] && [[ $reader =~ $regex ]]; then
			local -n target="$3"
			# shellcheck disable=SC2034
			target="${BASH_REMATCH[1]}"
			break
		fi

	done <"$1"
}

create_config() {
	if [ -f "$config_file" ]; then
		sleep 2
		echo Config file exists: "$config_file"
		sleep 0.5
		echo Reading values...

		read_assign "$config_file" "[backgrounds-dir]" "existing_bgdir"
		read_assign "$config_file" "[background]" "existing_bg"
		read_assign "$config_file" "[placeholder]" "existing_ph"
		read_assign "$config_file" "[scaling]" "existing_sc"

		sleep 2
		echo
		read -r -p "There's an existing icewmbg-changer. Would you like to reconfigure it? [y/N]: " reconfigure

		if [ "${reconfigure,,}" == "n" ] || [ "$reconfigure" == "" ]; then
			echo
			read -r -s -p "Process has been cancelled by the user. Press Enter to exit..."
			exit
		elif [ "${reconfigure,,}" == "y" ]; then
			is_reconfigure=1
			clear
			return 0
		else
			echo
			read -r -s -p "Process has been cancelled by the user. Press Enter to exit..."
			exit
		fi
	fi

	echo No config file \("$config_file"\) found.
	echo Creating config file...

	touch "$config_file"
}

config_writer() {

	temp_file=$(mktemp "$1"-XXXXX)
	is_argument_written=0

	if [ ! -s "$1" ]; then
		printf '%s\n' "$2 = \"$3\"" >>"$temp_file"

	else
		while read -r config_reader || [ -n "$config_reader" ]; do

			if [[ $config_reader == "$2"* ]]; then
				config_reader="$2 = \"$3\""
				printf '%s\n' "$config_reader" >>"$temp_file"
				is_argument_written=1
				continue
			fi

			printf '%s\n' "$config_reader" >>"$temp_file"

		done <"$1"

		if [ $is_argument_written == 0 ]; then
			printf '%s\n' "$2 = \"$3\"" >>"$temp_file"
		fi
	fi

	mv "$temp_file" "$1"
}

clear
echo "${green}Welcome to icewmbg-changer!"
echo "This script will help you quickly configure and setup icewmbg-changer."
echo
echo You can always change your configuration manually by modifying the config file at \""$HOME"/.config/icewmbg-changer/CONFIG\".
echo
read -r -s -p "Press ENTER to proceed to configuration...${reset}"

clear

create_dir
create_config

if [ ! -f "$tool_dir/PLACEHOLDER" ] && [ ! -f "$tool_dir/BACKGROUND" ] && [ ! -f "$tool_dir/IN_PROGRESS" ]; then
	touch "$tool_dir/BACKGROUND"
fi

if [ -f "$config_file" ]; then

	if [ $is_reconfigure == 1 ]; then
		sleep 0.5
		echo Reading current configuration...
		sleep 3
	fi

	line_no=0

	while read -r line; do
		if [[ $line == \#* ]]; then
			continue
		fi

		((line_no += 1))

		for ((i = 0; i < ${#config_options[*]}; i++)); do
			if ! [[ $line == "${config_options[$i]}"* ]]; then
				continue
			fi

			value=0
			regex='"(.*)"'

			if [[ $line =~ $regex ]] && [[ $line == "[backgrounds-dir]"* ]]; then
				value="${BASH_REMATCH[1]}"
				echo "$value"
			fi
		done
	done <"$config_file"

fi

clear
echo \[1/4\] Where would you like to store your backgrounds?
echo Store your backgrounds directly in here, this will NOT create a new directory.
echo

if [ $is_reconfigure == 1 ]; then
	echo You can use \"!default\" to use the default path.
	echo
fi

home_var="$HOME"
def_bg_path="$HOME/.icewmbg-changer/backgrounds"

if [ $is_reconfigure == 0 ]; then
	sleep 1
	read -r -p "Please enter a valid path (press Enter to use the default path $def_bg_path): " bg_path
elif [ $is_reconfigure == 1 ]; then
	sleep 1
	read -r -p "Please enter a valid path (press Enter to keep the existing path): " bg_path
fi

if [[ ${bg_path} == "\$HOME"* ]]; then
	bg_path="$home_var${bg_path#\$HOME}"
elif [[ ${bg_path} == "\$home"* ]]; then
	bg_path="${home_var,,}${bg_path#\$home}"
fi

valid_path=0

while [ "$valid_path" -eq 0 ]; do

	if [ -z "$bg_path" ] && [ $is_reconfigure == 0 ]; then
		echo
		printf "${green}"' - Using the default background path: %s\n'"${reset}" "$def_bg_path"
		bg_path=$def_bg_path
		valid_path=1
		config_writer "$config_file" "${config_options[0]}" "$bg_path"
	elif [ -z "$bg_path" ] && [ $is_reconfigure == 1 ] && [ ! -z "$existing_bgdir" ]; then
		echo
		echo "${green} - Using the existing background path.${reset}"
		bg_path=$existing_bgdir
		valid_path=1
	elif [ -d "$bg_path" ]; then
		echo
		printf "${green} - Path exists and set: %s\n${reset}" "$bg_path"
		valid_path=1
		config_writer "$config_file" "${config_options[0]}" "$bg_path"
	elif [ "$bg_path" == "!default" ] && [ $is_reconfigure == 1 ]; then
		echo
		printf "${green} - Using the default background path: %s\n${reset}" "$def_bg_path"
		bg_path=$def_bg_path
		config_writer "$config_file" "${config_options[0]}" "$bg_path"
		valid_path=1
	else
		tput cuu1
		tput el
		if [ $is_reconfigure == 1 ]; then
			read -r -p "${red} - Path \"$bg_path\" is invalid, enter a valid path (press Enter to keep the existing path, if it's valid): ${reset}" bg_path
		else
			read -r -p "${red} - Path \"$bg_path\" is invalid, enter a valid path (press Enter to use the default path $def_bg_path): ${reset}" bg_path
		fi
	fi
done

sleep 3
clear
echo \[2/4\] Which file would you like to set the background as? \(include file extension\)
echo Allows \$HOME or \$home and any existing common image on any directory. If the directory is outside the directory set in the config file, image will be copied to there.
echo


if [ $is_reconfigure == 0 ]; then
	sleep 1
	read -r -p "Please enter an existing file's name: " bg_fname
elif [ $is_reconfigure == 1 ]; then
	sleep 1
	read -r -p "Please enter an existing file's name (press Enter to keep the existing one): " bg_fname
fi

if [[ ${bg_fname} == "\$HOME"* ]]; then
	bg_fname="$home_var${bg_fname#\$HOME}"
elif [[ ${bg_fname} == "\$home"* ]]; then
	bg_fname="${home_var,,}${bg_fname#\$home}"
fi

valid_background_name=0

while [ "$valid_background_name" -eq 0 ]; do
	if [ -f "$bg_path/$bg_fname" ]; then
		echo
		echo "${green} - $bg_path/$bg_fname exists and set.${reset}"
		config_writer "$config_file" "${config_options[1]}" "$bg_fname"
		valid_background_name=1
	elif [ -d "${bg_fname%/*}" ] && [ -f "${bg_fname}" ]; then
		echo
		echo "${green} - Directory outside the directory on config and file exists. File will be copied to the configured folder.${reset}"
		cp -i -- "$bg_fname" "$bg_path"
		config_writer "$config_file" "${config_options[1]}" "${bg_fname##*/}"
		valid_background_name=1
	elif [ -z "$bg_fname" ] && [ ! -z "$existing_bg" ]; then
		echo
		echo "${green} - Keeping the current configuration.${reset}"
		bg_fname=$existing_bg
		valid_background_name=1
	else
		tput cuu1
		tput el
		read -r -p "${red} - File \"$bg_fname\" doesn't exist, enter a path to an existing image or image name on the configured backgrounds folder: ${reset}" bg_fname
	fi
done

sleep 3
clear
echo \[3/4\] Which file would you like to set the placeholder as? \(include file extension\)
echo Allows \$HOME or \$home and any existing common image on any directory. If the directory is outside the directory set in the config file, image will be copied to there.
echo
sleep 1

if [ $is_reconfigure == 0 ]; then
	sleep 1
	read -r -p "Please enter an existing file's name: " ph_fname
elif [ $is_reconfigure == 1 ]; then
	sleep 1
	read -r -p "Please enter an existing file's name (press Enter to keep the existing one): " ph_fname
fi

if [[ ${ph_fname} == "\$HOME"* ]]; then
	ph_fname="$home_var${ph_fname#\$HOME}"
elif [[ ${ph_fname} == "\$home"* ]]; then
	ph_fname="${home_var,,}${ph_fname#\$home}"
fi

valid_placeholder_name=0

while [ "$valid_placeholder_name" -eq 0 ]; do
	if [ -f "$bg_path/$ph_fname" ]; then
		echo
		echo "${green} - $bg_path/$ph_fname exists and set.${reset}"
		config_writer "$config_file" "${config_options[2]}" "$ph_fname"
		valid_placeholder_name=1
	elif [ -d "${ph_fname%/*}" ] && [ -f "${ph_fname}" ]; then
		echo
		echo "${green} - Directory outside the directory on config and file exists. File will be copied to the configured folder.${reset}"
		cp -i -- "$ph_fname" "$bg_path"
		config_writer "$config_file" "${config_options[2]}" "${ph_fname##*/}"
		valid_placeholder_name=1
	elif [ -z "$ph_fname" ] && [ ! -z "$existing_bg" ]; then
		echo
		echo "${green} - Keeping the current configuration.${reset}"
		ph_fname=$existing_ph
		valid_placeholder_name=1
	else
		tput cuu1
		tput el
		read -r -p "${red} - File \"$ph_fname\" doesn't exist, enter an existing file's name: ${reset}" ph_fname
	fi
done

sleep 3
clear
read -r -p "[4/4] Should IceWM scale the background images to fit the screen? [Y/n]: " scaling
sleep 1

valid_input=0

while [ "$valid_input" -eq 0 ]; do
	if [ "${scaling,,}" == "y" ] || [ -z "$scaling" ]; then
		echo
		echo "${green} - Images will be scaled to fit to the screen. ${reset}"
		config_writer "$config_file" "${config_options[3]}" "true"
		valid_input=1
	elif [ "${scaling,,}" == "n" ]; then
		echo
		echo "${green} - Images will not be scaled.${reset}"
		config_writer "$config_file" "${config_options[3]}" "false" 
		valid_input=1
	else
		read -r -p "${red} - Please only answer with y or n: ${reset}" scaling
	fi
done

sleep 3
clear
echo Writing the new values to "$config_file"...
sleep 0.5

if [ -f "$HOME/.icewm/keys" ]; then
	temp_keys=$(mktemp "$HOME/.icewm/keys"-XXXXX)
	line_written=0

	while read -r read_keys || [ -n "$read_keys" ]; do
		if [ "${read_keys##*\ }" == "icewmbg-changer" ]; then
			line_written=1
		fi
		printf '%s\n' "$read_keys" >>"$temp_keys"

	done <"$HOME/.icewm/keys"

	if [ $line_written == 0 ]; then
		printf '%s\n' "key \"Super+Alt+x\" icewmbg-changer" >>"$temp_keys"
	fi

	mv "$temp_keys" "$HOME/.icewm/keys"
	echo Configuring IceWM\'s keybinds...
	sleep 0.5
else
	touch "$HOME/.icewm/keys"
	printf '%s\n' "key \"Super+Alt+x\" icewmbg-changer" >>"$HOME/.icewm/keys"
	echo Configuring IceWM\'s keybinds...
	sleep 0.5
fi

if [ -d "$HOME/.local/bin" ]; then
	cp "icewmbg-changer" "$HOME/.local/bin"
	echo "Copying the script to $HOME/.local/bin..."
	sleep 0.5
else
	mkdir "$HOME/.local/bin"
	cp "icewmbg-changer" "$HOME/.local/bin"
	echo "Copying the script to $HOME/.local/bin..."
	sleep 0.5
fi

echo Starting icewmbg-changer...
icesh keys
icewmbg-changer

if [ -f "$tool_dir/BACKGROUND" ]; then
	icewmbg-changer 2>/dev/null
fi

sleep 3
clear

if [ "$is_reconfigure" == 1 ]; then
	echo Reconfiguration completed.
	sleep 2
else
	sleep 3
	echo "Setup completed."
	sleep 3
	echo
	echo "Toggle script does not erase your existing prefoverride file completely, however in case of a loss of your settings, a \"prefoverride.bak\" file of your settings will be created."
	echo "Regardless of whether you had a prefoverride before, backup will be created on your second time toggling the script. If you haven't touched the prefoverride before, you can ignore it as it only contains the settings from the first toggle of the script."
	echo "You can find all the desktop background configuration that can be done with prefoverride on${yellow} https://ice-wm.org/man/icewm-preferences#:~:text=DESKTOP%20BACKGROUND ${reset}and ${yellow}https://ice-wm.org/man/icewm-prefoverride${reset}."
	echo
	echo "Default keybind to toggle the background is Super+Alt+X. You can edit this in \"$HOME/.icewm/keys\" file. (see ${yellow}https://ice-wm.org/man/icewm-keys${reset})"
	sleep 2
fi
read -r -p "Press Enter to exit..."
clear
exit
