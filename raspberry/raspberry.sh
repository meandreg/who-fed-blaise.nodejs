#!/bin/bash

set -x
timestamp=$(date "+%Y%m%dT%H%M%S")
user="wfb"
hostname="91.64.62.180"
sshport=8022
database="wfb"
sourcedir=".."
#envfile="raspberry-wfb.env"
sqlfile="wfbdb.sql"
pidfile="wfb.pid"
logfile="wfb.log"
keyfile="$HOME/.ssh/id_ed25519.pub"
wfbfiles="${sourcedir}/*.mjs ${sourcedir}/server.js ${sourcedir}/package.json *.properties ${sourcedir}/WFB-APN_Y74W2Z3S2X.p8 ${sourcedir}/wfb.sh ${sourcedir}/mariadb.sh"

logsudoinstall="$0.sudoinstall.${timestamp}.log"

# Executed locally

function scpadmin() {
    scp ${keyfile} ${sourcedir}/${sqlfile} $0 scp://${hostname}:${sshport}
    sshadmin chmod +x $0
}

function sshadmin() {
    ssh -p ${sshport} ${hostname} $*
}

function sshadminraspberry() {
    sshadmin $0 $*
}

function sshinstall() {
    scpadmin
    sshadminraspberry sudoinstall 
    sshadminraspberry sudouseradd
    sshuserraspberry npminstall
    sshdeploy
}

function scpuser() {
    scp $0 ${wfbfiles} scp://${user}@${hostname}:${sshport}
    sshuser chmod +x $0 wfb.sh mariadb.sh
}

function sshuser() {
    ssh -p ${sshport} ${user}@${hostname} $*
}

function sshuserraspberry() {
    sshuser $0 $*
}

function sshdeploy() {
    scpuser
    sshuserraspberry ./wfb.sh restart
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
    #sudo sed -i -e $'$a\\\n. ./'${envfile} /home/${user}/.bashrc
}

# Execute as wfb

function npminstall() {
    npm install mariadb --save
    npm install apn --save
    npm install winston --save
    npm install winston-daily-rotate-file --save
}

$*
