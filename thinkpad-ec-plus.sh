#!/bin/bash

make_clear() {
    echo -e "\n\e[36m${1}\e[0m\n"
}

make_clear "Installing dependencies..."
if [ -n "$(command -v apt-get)" ]; then
    sudo apt-get update
    sudo apt-get install make git
elif [ -n "$(command -v zypper)" ]; then
    sudo zypper in git mtools libressl-devel
elif [ -n "$(command -v dnf)" ]; then
    sudo dnf install git mtools openssl-devel
    # sudo dnf group install "C Development Tools and Libraries"
    # WTF is the previous line supposed to do hamishcoleman? It doesn't seem to be needed tho.
elif [ -n "$(command -v apt)" ]; then
    make_clear "Your dependencies are FOR SOME REASON handled in the Makefile if you use Debian, so they installed later, dw about now."
else
    make_clear "No considered for package managers were detected, dependencies could not be installed, some things may not work."
fi

make_clear "Cloning the GitHub repository..."
git clone https://github.com/hamishcoleman/thinkpad-ec

make_clear "Setting the path to './thinkpad-ec', entering the cloned repository..."
cd ./thinkpad-ec

if [ -n "$(command -v apt)" ]; then
    make_clear "Tada! Now it's your time to get your dependencies installed Debian user, via the Makefile for some damn reason!"
    sudo make build-deps
fi

make_clear "Listing make targets, pick your model name from the list..."
make list_laptops

make_clear "Collecting your choice from the list and making it..."

read -p "Enter your pick from the list (don't include the '\t-' part): " CHOICE_FROM_LIST

make "${CHOICE_FROM_LIST}"

sudo chmod 777 "${CHOICE_FROM_LIST}"

if [ -n "$(command -v realpath)" ]; then
    ABSOLUTE_PATH=$(realpath "./${CHOICE_FROM_LIST}")
elif [ -n "$(command -v readlink)" ]; then
    ABSOLUTE_PATH=$(readlink -f "./${CHOICE_FROM_LIST}")
else 
    make_clear "No tool to convert to absolute path found, using relative path."
    ABSOLUTE_PATH="./${CHOICE_FROM_LIST}"
fi

make_clear "Now it's time to flash the image you have patched to a storage drive."
make_clear "The image can be found at the path '${ABSOLUTE_PATH}'."
make_clear "You can use GUI applications like Impression(https://flathub.org/en/apps/io.gitlab.adhami3310.Impression), be aware that user error may be dangerous..."
make_clear "or you can use terminal commands such as the one below, please replace 'sdX' with the correct name for the drive:"
make_clear "sudo dd if=\"${ABSOLUTE_PATH}\" of=/dev/sdX bs=4M status=progress conv=fsync"
make_clear "When you're done, you can remove all remenants by using the script 'remove-thinkpad-ec-folder.sh'."