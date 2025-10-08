#!/bin/bash

# restore original state after script
original_cwd=$(pwd)
cleanup() {
    # Change back to the original directory upon exit
    cd "$original_cwd"
    exit
}
trap cleanup EXIT

SERVICE_NAME=${1:-texman}
CONTAINER_NAME=$SERVICE_NAME
PORT=${2:-8080}
INSTALL_PATH=${3:-~/$SERVICE_NAME}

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
    echo "podman installed."
}

install_texman() {
    # setup texman folder
    echo "PORT: $PORT"
    echo "SERVICE_NAME: $SERVICE_NAME"
    echo "INSTALL_PATH: $INSTALL_PATH"
    while [ -f $INSTALL_PATH ]; do
        # create new folder if file already exists
        random_string=$(cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w 12 | head -n 1)
        INSTALL_PATH=~/${SERVICE_NAME}_$randomstring
    done
    TEXMAN_FOLDER=$INSTALL_PATH
    mkdir -p $TEXMAN_FOLDER

    # setup .config folder
    CONFIG_FOLDER=$TEXMAN_FOLDER/.config
    echo "Setting up CONFIG_FOLDER $CONFIG_FOLDER."
    sudo rm -rf $CONFIG_FOLDER
    mkdir -p $CONFIG_FOLDER
    cp -r . $CONFIG_FOLDER
    echo "CONFIG_FOLDER set up."

    # setup .settings folder
    SETTINGS_FOLDER=$TEXMAN_FOLDER/.settings
    echo "Setting up SETTINGS_FOLDER $SETTINGS_FOLDER."
    sudo rm -rf $SETTINGS_FOLDER
    # mkdir -p $SETTINGS_FOLDER
    # cp settings.json $SETTINGS_FOLDER
    echo "SETTINGS_FOLDER set up."

    # write password
    echo "Generate and store new password"
    head /dev/urandom | tr -dc 'a-z0-9' | head -c 16 > $CONFIG_FOLDER/password
    sudo chown root:root $CONFIG_FOLDER/password
    sudo chmod 600 $CONFIG_FOLDER/password
    echo "Store PORT $PORT."
    echo $PORT > $CONFIG_FOLDER/port

    # prepare service file
    SERVICE_FILE=$CONFIG_FOLDER/service-file
    echo "Configure SERVICE_FILE $SERVICE_FILE."
    sudo chown root:root $SERVICE_FILE
    sudo chmod 700 $SERVICE_FILE
    # add path to .sh to the service file / run as user
    echo "command_user=$USER" >> $SERVICE_FILE
    echo "CONTAINER_NAME=$CONTAINER_NAME" >> $SERVICE_FILE

    # prepare service symlink
    SERVICE_SYMLINK=/etc/init.d/$SERVICE_NAME
    echo "Setting up SERVICE_LINK $SERVICE_LINK."
    sudo rm -f $SERVICE_SYMLINK
    sudo ln -s $SERVICE_FILE $SERVICE_SYMLINK
    # only root should write / otherwise user could inject su code
    sudo chmod 744 $SERVICE_FILE
	
    echo "Setup files installed."
}

start_texman_service() {
    # start texman
    sudo rc-update add $SERVICE_NAME default
    sudo rc-service $SERVICE_NAME restart
    echo "Service $SERVICE_NAME started."
}

# install docker (rerequisites)
install_docker
# install texman service
install_texman
# set up the podman container
cd $CONFIG_FOLDER
sh update-container.sh $CONTAINER_NAME
# start the texman service
start_texman_service
