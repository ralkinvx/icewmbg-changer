#!/usr/bin/env bash
echo "This uninstaller will delete \"~/.icewmbg-changer\" and installed icewmbg-changer from \"~/.local/bin\""
echo "You may need to reconfigure ~/.icewm/keys and prefoverride files after uninstallation."
echo
read -r -p "Continue? [y/N]: " continue
echo

if [ "${continue,,}" == "y" ]; then
	if ! rm -r -- "$HOME/.icewmbg-changer" || ! rm -- "$HOME/.local/bin/icewmbg-changer"; then
		echo Failed to uninstall icewmbg-changer.
		read -r -s -p "Press Enter to exit."
		echo
		exit
	fi
	echo icewmbg-changer has been uninstalled.
	echo Restarting icewmbg...
	icewmbg -r
	read -r -s -p "Press Enter to exit."
	echo
	exit
else
	echo Uninstallation has been canceled.
	read -r -s -p "Press Enter to exit."
	echo
	exit
fi