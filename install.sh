#!/bin/bash

# restore original state after script
original_cwd=$(pwd)
cleanup() {
    # Change back to the original directory upon exit
    cd "$original_cwd"
    exit
}
trap cleanup EXIT

INSTALL_PATH=${1:-~/texman}

# install docker rootless
install_docker() {
    # https://virtualzone.de/posts/alpine-docker-rootless/
    # sudo apk update
    sudo apk add podman shadow-uidmap fuse-overlayfs iproute2
    sudo rc-update add cgroups
    # sudo rc-service cgroups restart
    # ???
    sudo modprobe tun
    sudo su -c "echo tun >> /etc/modules"
    # add user ids
    sudo usermod --add-subuids 100000-165535 --add-subgids 100000-165535 "$USER"
    echo "podman installed"
}

install_texman() {
    # setup texman folder
    echo "INSTALL_PATH: $INSTALL_PATH"
    while [ -f $INSTALL_PATH ]; do
        # create new folder if file already exists
        random_string=$(cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w 12 | head -n 1)
        INSTALL_PATH=~/texman_$randomstring
    done
    TEXMAN_FOLDER=$INSTALL_PATH
    mkdir -p $TEXMAN_FOLDER

    # setup .config folder
    CONFIG_FOLDER=$TEXMAN_FOLDER/.config
    sudo rm -rf $CONFIG_FOLDER
    mkdir -p $CONFIG_FOLDER
    cp -r ./ $CONFIG_FOLDER
    cd $CONFIG_FOLDER

    # setup settings folder
    SETTINGS_FOLDER=$TEXMAN_FOLDER/.settings
    sudo rm -rf $SETTINGS_FOLDER
    # mkdir -p $SETTINGS_FOLDER
    # cp settings.json $SETTINGS_FOLDER

    # write password
    head /dev/urandom | tr -dc 'a-z0-9' | head -c 16 > $CONFIG_FOLDER/password

    # prepare service file
    SERVICE_FILE=$CONFIG_FOLDER/texman
    RUN_FILE=$CONFIG_FOLDER/run-podman.sh
    # add path to run-docker.sh to the service file / run as user
    echo "command=$RUN_FILE" >> $SERVICE_FILE
    echo "command_user=$USER" >> $SERVICE_FILE
    echo "command_args=$CONFIG_FOLDER" >> $SERVICE_FILE

    # prepare service symlink
    SERVICE_SYMLINK='/etc/init.d/texman'
    sudo rm -f $SERVICE_SYMLINK
    sudo ln -s $SERVICE_FILE $SERVICE_SYMLINK
    # only root should write / otherwise user could inject su code
    sudo chmod 744 $SERVICE_FILE
	
    echo "setup files installed"

    # TODO: add certificate
    # sleep 5
    # sudo rm -f /usr/local/share/ca-certificates/localhost.crt
    # sudo ln -s $SETTINGS_FOLDER/localhost.crt /usr/local/share/ca-certificates/localhost.crt
    # sudo update-ca-certificates
}

start_texman() {
    # start texman
    sudo rc-update add texman default
    sudo rc-service texman restart
    echo "texman started"
}

# execute
install_docker && install_texman && start_texman
