#!/bin/bash
repo=https://raw.githubusercontent.com/Sudo-Suoh/shxmm3r/refs/heads/beta/
stable=https://github.com/Sudo-Suoh/shxmm3r/blob/main/
downloadfile() {
    file="$1"
	curl -LOf "$repo/$1"
}
runfile() {
	echo "running beta file $1"
	/bin/bash "$1"
}
betaupdate() {
	#skidded from MY own script btw
	read -p "enter drive in this format [/dev/sdX]  " drive
	pwd2=$(pwd)
	if [[ "$drive" == *"mmcblk" ]]; then
	  p="${drive}p"
	else
	  p="$drive"
	fi
	sudo mount ${p}1 /mnt
	rm -rf /mnt/root/noarch/usr/sbin/sh1mmer_main.sh
	downloadfile "sh1mmer_main.sh"
	sudo cp "${pwd2}/sh1mmer_main.sh" "/mnt/root/noarch/usr/sbin/sh1mmer_main.sh"
}
revert() {
	pwd2=$(pwd)
	read -p "enter drive in this format [/dev/sdX]  " drive
	wget -q --show-progress "${stable}/sh1mmer_main.sh"
    sudo chmod +x sh1mmer_main.sh
	pwd2=$(pwd)
	if [[ "$drive" == *"mmcblk" ]]; then
		p="${drive}p"
	else
        p="$drive"
	fi
	sudo mount ${p}1 /mnt
	rm -rf /mnt/root/noarch/usr/sbin/sh1mmer_main.sh
	sudo cp "${pwd2}/sh1mmer_main.sh" "/mnt/root/noarch/usr/sbin/sh1mmer_main.sh"
}
menu() {
	echo "shxmm3r beta tester script"
	echo "-_.._-_.._-_.._-_.._-_.._-_.._-"
	echo "1. update usb with beta script"
	echo "2. run script file on device (NOT INSIDE A CHROOT EXPECT ISSUES)"
	echo "3. revert to stable version"
    echo "4. exit"
    read -p "-->    " option
    case "$option" in
    [1]) betaupdate ;;
    [2]) read -p "enter repo file to download (sh1mmer_main.sh is what you want most of the time)  " file && downloadfile "$file" && sudo bash "$file" ;;
    [3]) revert ;;
    [4]) stuff="two" ;;
    esac
}
clear
stuff="one"
while [[ "$stuff" == "one" ]]; do
menu
clear
done
