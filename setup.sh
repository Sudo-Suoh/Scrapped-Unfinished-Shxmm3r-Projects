#!/bin/bash
arch=$(uname -m)
enable_rw_mount() {
	local rootfs="$1"
	local offset="${2-0}"

	if ! is_ext2 "$rootfs" $offset; then
		echo "enable_rw_mount called on non-ext2 filesystem: $rootfs $offset" 1>&2
		return 1
	fi

	local ro_compat_offset=$((0x464 + 3))
	printf '\000' |
		dd of="$rootfs" seek=$((offset + ro_compat_offset)) \
			conv=notrunc count=1 bs=1 2>/dev/null
}
is_ext2() {
	local rootfs="$1"
	local offset="${2-0}"

	local sb_magic_offset=$((0x438))
	local sb_value=$(dd if="$rootfs" skip=$((offset + sb_magic_offset)) \
		count=2 bs=1 2>/dev/null)
	local expected_sb_value=$(printf '\123\357')
	if [ "$sb_value" = "$expected_sb_value" ]; then
		return 0
	fi
	return 1
}
repo="https://github.com/Sudo-Suoh/shxmm3r/releases/download/legacy/"

downloadshxmm3r() {
	wget -q --show-progress "https://github.com/Sudo-Suoh/shxmm3r/releases/download/legacy/${board}.bin" -O shxmm3r.bin
}
firsttimesetup() {
    clear
	read -p "enter board name for using shxmm3r on: " board
	if [[ "$board" == "" ]]; then
	  read -p "type your board instead of nothing: " board
	fi
	clear
	echo "SHXMM3R ON LINUX"
	echo "FIRST TIME SETUP"
	echo "welcome to shxmm3r-on-linux"
	echo "this is meant for testing and can be used for personal use"
	echo "this script will explain everything you need to know about shxmm3r-on-linux to get it setup"
	read -p "press enter to continue  "
	clear
	echo "See shims are split up to different partitions (think of it as fractions but for linux, or image)"
	echo "Partition 1: Stateful"
	echo "in order for a shim to boot /dev_image/etc/lsb_factory on the stateful partition needs to exist"
	echo "Parititon 2: Kernel"
	echo "This holds modules and drivers neccasary for shims to boot"
    echo "(correct me if im wrong)"
	echo "Paritition 3: ROOT-A"
	echo "the linux distro that a shim is, it contains all the scripts neccasary for a shim to function"
	echo "/usr/sbin/factory_install.sh is the script used when booting a shim"
	echo "but fun fact sh1mmer, shxmm3r, and prism due to being based off sh1mmer they use /usr/sbin/sh1mmer_main.sh"
	echo "(correct me if im wrong about prism using sh1mmer_main)"
	read -p "press enter to continue  "
	clear
	echo "Now why does this matter well it's actually POSSIBLE to boot a shim off a linux machine"
	echo "we can chroot into a shim which chroot means to CHange the ROOT to a another one which includes a shim :D"
	echo "if we run /usr/sbin/sh1mmer_main.sh inside a shim... then in a way we kinda booted the shim"
	echo "with some mounting we can chroot into anywhere really"
	echo "but for these purposes we will chroot into shxmm3r"
	echo "also make sure to use the unchroot script inside this repo to unmount everything and be done with the enviroment"
	echo "in the future when alpine linux support releases you'll be able to change the shim's storage space but for now we'll stick with 3GB"
	read -p "press enter to continue  "
	clear
	echo "make sure you have growpart and e2fsprogs installed if not go back from script and install ok"
	read -p "ok?  "
	read -p "we have to install shxmm3r ok?  "
    downloadshxmm3r "$board"
    sudo truncate -s 3072 "shxmm3r.bin" #if you want more space then edit this value in mb
    loop=$(sudo losetup -fP --show "shxmm3r.bin")
    sudo growpart "${loop}" 4
    sudo resize2fs "${loop}p4"
    sudo losetup -d "${loop}"
    read -p ""
    clear
    echo "setup finished :D"
    touch finished
    echo "run again to run shxmm3r"
}
runshxmm3r() {
  if ! ls "shxmm3r.bin"; then
    echo "shxmm3r.bin doesn't exist! redownload/build shxmm3r then add the file here and rename it under shxmm3r.bin"
    exit 0
  fi
  loop=$(sudo losetup -fP --show "shxmm3r.bin")
  echo "$loop REMEMBER THIS IT IS NEEDED TO UNMOUNT"
  echo "... or you can just reboot :L"
  mkdir roota 2>/dev/null
  echo "mounting stuff"
  enable_rw_mount "${loop}p4"
  sudo mount "${loop}p4" roota/
  sudo mount --make-rslave --rbind "/dev" "roota/dev"
  sudo mount --make-rslave --rbind "/proc" "roota/proc"
  sudo mount --make-rslave --rbind "/dev" "roota/dev"
  sudo mount --make-rslave --rbind "/proc" "roota/proc"
  sudo mount --make-rslave --rbind "/sys" "roota/sys"
  if ! ls roota/.copy; then
    echo "copying additional files"
    mkdir stateful 2>/dev/null
    sudo mount "${loop}p1" stateful
    cp -r stateful/root/noarch/. roota/.
    cp -r stateful/root/$arch/. roota/.
    touch roota/.copy
  fi
  chroot roota /usr/sbin/sh1mmer_main.sh
}
if ! ls finished 2>/dev/null; then
  firsttimesetup
else
  runshxmm3r
fi
