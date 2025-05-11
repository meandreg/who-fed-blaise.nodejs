#!/bin/bash

set -x
timestamp=$(date "+%Y%m%dT%H%M%S")
user="wfb"
hostname="wfb"
database="wfb"
envfile="raspberry-wfb.env"
sqlfile="wfbdb.sql"
keyfile="$HOME/.ssh/id_ed25519.pub"
wfbfiles="Defaults.mjs Feeding.mjs Function.mjs Labels.mjs Logger.mjs Response.mjs server.js package.json NotifyAPN.mjs WFB-APN_Y74W2Z3S2X.p8"

logsudoinstall="$0.sudoinstall.${timestamp}.log"

# Executed locally

function scpadmin() {
    scp ${keyfile} ${sqlfile} $0 scp://${hostname}
    sshadmin chmod +x $0
}

function sshadmin() {
    ssh ${hostname} $*
}

function sshadminraspberry() {
    sshadmin $0 $*
}

function sshinstall() {
    scpadmin
    sshadminraspberry sudoinstall 
    sshdeploy
}

function scpuser() {
    scp $0 ${envfile} ${wfbfiles} scp://${user}@${hostname}
    sshuser chmod +x $0 ${envfile}
}

function sshuser() {
    ssh ${user}@${hostname} $*
}

function sshuserraspberry() {
    sshuser $0 $*
}

function sshdeploy() {
    sshadminraspberry sudouseradd
    scpuser
    sshuserraspberry npminstall
    sshuserraspberry nodeserver
}

# Executed from admin user

function sudoaptget() {
    sudo apt-get -y $*
}

function sudoinstall() {
    sudoaptget update
    sudoaptget -y install nodejs npm mariadb-server
    mariadbinit
    #sudoaptget -y install npm
    #sudoaptget -y install mariadb-server
    #sshaptget -y install openssh-server
}

function mariadbinit() {
    sudo mariadb <${sqlfile}
}

function sudouseradd() {
    grep ${user} /etc/passwd && sudo userdel -r ${user}
    sudo useradd -r ${user} --create-home --shell /usr/bin/bash 
    sudo mkdir /home/${user}/.ssh
    sudo chmod 700 /home/${user}/.ssh
    sudo chown ${user}:${user} /home/${user}/.ssh
    sudo cp $(basename ${keyfile}) /home/${user}/.ssh/authorized_keys
    sudo chmod 600 /home/${user}/.ssh/authorized_keys
    sudo chown ${user}:${user} /home/${user}/.ssh/authorized_keys
    sudo sed -i -e $'$a\\\n. ./'${envfile} /home/${user}/.bashrc
}

# Execute as wfb

function npminstall() {
    npm install mariadb --save
    npm install apn --save
    npm install winston --save
    npm install winston-daily-rotate-file --save
}

function nodeserver() {
    node server.js &
    tail -f wfb*.log
}

$*

