#!/bin/bash
clear
export WORKDIR=/usr/src/kernel_buildkit
export ROOTDISKPART_DC=sda2
export DEFCONFIG_NAME=geralt-sku6_defconfig
export REPO_NAME=geralt-ciri-sku6_mainline
export PROJNAME=kernel_mainline
export WHIPTAIL_TITLE="Buildkit for $PROJNAME - device: geralt sku6"
touch /tmp/running_script

check_existing_localrepo() {
if [ ! -f "$WORKDIR/$PROJNAME/Makefile" ]; then
    whiptail --title "Missing local repository" \
         --msgbox "Can't find kernel source folder" 10 50               
    menu
fi
                           }

edit_menuconfig() {
        cd $WORKDIR/$PROJNAME
        make O=./out CC=clang LLVM=1 LLVM_IAS=1 ARCH=arm64 LOCALVERSION=-geralt-sku6_linux -j$(nproc) KCONFIG_CONFIG=$DEFCONFIG_NAME menuconfig < /dev/tty > /dev/tty 2>&1
        read -p "Press Enter to go to the main menu"
	    menu
                  }

edit_text() {
        cd $WORKDIR/$PROJNAME
        nano ./arch/arm64/configs/$DEFCONFIG_NAME < /dev/tty > /dev/tty 2>&1
        menu
            }

get_repo_local() {
cd $WORKDIR
rm -rf $PROJNAME
git clone https://github.com/dede94445/$REPO_NAME.git --depth=1 $PROJNAME

if [ ! -f "$WORKDIR/$PROJNAME/Makefile" ]; then
    whiptail --title "Error" \
         --msgbox "Can't download kernel sources from repository" 10 50
    exit
fi

mkdir -p $WORKDIR/artifacts
menu
       }

kernel_build() {
check_existing_localrepo
clear
export CMDLINE_DC="console=tty1 earlycon=tty1 fbcon=rotate:3 loglevel=7 init=/sbin/init root=$ROOTDISKPART_DC rootwait rw"
cd $WORKDIR/$PROJNAME
if [ -f "$WORKDIR/$PROJNAME/patches/*.patch" ]; then
    for i in $(ls ./patches); do patch -p1 < ./patches/$i && rm ./patches/$i; done
fi
make O=./out CC=clang LLVM=1 LLVM_IAS=1 ARCH=arm64 LOCALVERSION=-geralt-sku6_linux -j$(nproc) $DEFCONFIG_NAME
make O=./out CC=clang LLVM=1 LLVM_IAS=1 ARCH=arm64 LOCALVERSION=-geralt-sku6_linux -j$(nproc)
make O=./out CC=clang LLVM=1 LLVM_IAS=1 ARCH=arm64 LOCALVERSION=-geralt-sku6_linux -j$(nproc) tar-pkg

read -p "Press Enter to go to the main menu"
if [ ! -f "$WORKDIR/$PROJNAME/out/arch/arm64/Image" ]; then
    echo "Error"
    read -p "Press Enter to go to the main menu"
    menu
fi
mkdepthcharge -o $WORKDIR/artifacts/KERN-A.img --compress lzma --cmdline $CMDLINE_DC  --vmlinuz $WORKDIR/$PROJNAME/out/arch/arm64/boot/Image $WORKDIR/$PROJNAME/out/arch/arm64/boot/dts/mediatek/mt8188-geralt-ciri-sku6.dtb
cp -ax $WORKDIR/$PROJNAME/out/*.tar $WORKDIR/artifacts/
whiptail --title "Operation completed" \
         --msgbox "Check the artifacts in your home directory under the project folder" 10 50
                }

edit_defconfig() {
check_existing_localrepo
select_toolediting_defcfg=$(whiptail \
    --title "$WHIPTAIL_TITLE" \
    --menu "Select an option:" \
    15 60 5 \
    "1" "Edit using menuconfig tool" \
    "2" "Edit using text editor" \
    "3" "Main menu" \
    3>&1 1>&2 2>&3)

case "$select_toolediting_defcfg" in
    1) edit_menuconfig ;;
    2) edit_text ;;
    3) menu ;;
esac
                }

menu() {
select_menu=$(whiptail \
    --title "$WHIPTAIL_TITLE" \
    --menu "Select an option:" \
    15 60 5 \
    "0" "Get kernel sources from git repository" \
    "1" "Apply patches, build kernel and get flashable boot image" \
    "2" "Edit defconfig geralt sku6" \
    "99" "Exit" \
    3>&1 1>&2 2>&3)

case "$select_menu" in
    0) get_repo_local ;;
    1) kernel_build ;;
    2) edit_defconfig ;;
    99) exit 0 ;;
esac
       }

menu