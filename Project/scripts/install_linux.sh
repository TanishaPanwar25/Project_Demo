#!/bin/bash

set -e

echo "Detecting Linux Distribution..."

if [ -f /etc/os-release ]; then
    . /etc/os-release
else
    echo "Cannot detect OS"
    exit 1
fi

echo "Detected: $ID"

apt_update_install() {

    apt-get update

    apt-get install -y \
    wget \
    curl \
    gnupg \
    systemd
}

install_ubuntu() {

    echo "Installing MongoDB for Ubuntu..."

    apt_update_install

    rm -f /usr/share/keyrings/mongodb-server-8.2.gpg

    curl -fsSL https://pgp.mongodb.com/server-8.2.asc \
    | gpg --dearmor \
    -o /usr/share/keyrings/mongodb-server-8.2.gpg

    echo "deb [ signed-by=/usr/share/keyrings/mongodb-server-8.2.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/8.2 multiverse" \
    > /etc/apt/sources.list.d/mongodb-org-8.2.list

    apt-get update

    apt-get install -y mongodb-org

    systemctl enable mongod

    systemctl start mongod
}

install_debian() {

    echo "Installing MongoDB for Debian..."

    apt_update_install

    rm -f /usr/share/keyrings/mongodb-server-8.2.gpg

    curl -fsSL https://pgp.mongodb.com/server-8.2.asc \
    | gpg --dearmor \
    -o /usr/share/keyrings/mongodb-server-8.2.gpg

    echo "deb [ signed-by=/usr/share/keyrings/mongodb-server-8.2.gpg ] https://repo.mongodb.org/apt/debian bookworm/mongodb-org/8.2 main" \
    > /etc/apt/sources.list.d/mongodb-org-8.2.list

    apt-get update

    apt-get install -y mongodb-org

    systemctl enable mongod

    systemctl start mongod
}

case "$ID" in

ubuntu)
    install_ubuntu
    ;;

debian)
    install_debian
    ;;

*)
    echo "Unsupported Linux Distribution: $ID"
    exit 1
    ;;

esac

sleep 5

systemctl is-active mongod

echo "MongoDB Started Successfully"