#!/bin/bash

CONTAINER_NAME=$1
CONFIG_FOLDER=$2
cd $CONFIG_FOLDER

exec &> update-container.log

PASSWORD=$(cat ./password)
PORT=$(cat ./port)

echo "Run podman container $CONTAINER_NAME."
echo "PORT $PORT."
echo "CONFIG_FOLDER $CONFIG_FOLDER."

EXT_PROJECTS_FOLDER=$(readlink -f ../projects)
mkdir -p $EXT_PROJECTS_FOLDER
INT_PROJECTS_FOLDER=/workdir
EXT_SETTINGS_FOLDER=$(readlink -f ../.settings)
mkdir -p $EXT_SETTINGS_FOLDER
INT_SETTINGS_FOLDER=/root/.local/share/code-server/

if podman ps -a --format '{{.Names}}' | grep -q "^$CONTAINER_NAME$"; then
    echo "Removing existing container $CONTAINER_NAME."
    podman stop $CONTAINER_NAME
    podman rm $CONTAINER_NAME
fi
podman create --name $CONTAINER_NAME --net=host -e "PASSWORD=$PASSWORD" -e="PORT=$PORT" -v $EXT_PROJECTS_FOLDER:$INT_PROJECTS_FOLDER -v $EXT_SETTINGS_FOLDER:$INT_SETTINGS_FOLDER --mount type=tmpfs,tmpfs-size=1000000000,dst=/temp_disk nicholasbrandt/texman
