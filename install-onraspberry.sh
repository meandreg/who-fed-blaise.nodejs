#!/bin/bash
#set -x

[ $# -eq 0 ] && parameters=adminconfig || parameters="$*"
script="INSTALL-ONRASPBERRY"
os=$(hostnamectl 2>/dev/null | grep "Operating System" | cut -f3 -d' ')
if [ "${os}" != "Raspbian" ] 
then
    echo "${script} : ERROR ----> Is not running on Raspbian (${os})"
    exit -1
fi

command=$0
tmpdir=$(dirname $(dirname ${command}))
tmpbase=$(basename ${tmpdir})
appdir=${tmpdir}/app
admindir=${tmpdir}/admin
sqldir=${tmpdir}/sql

. ${admindir}/install-utils.sh
. ${appdir}/.wfb.sh
. ${admindir}/.wfb.sh

info "Install environment ${environment} on ${wfbuser}"

debug "Grant read access to /tmp/${tmpbase} to all"
chmod a+x,a+r /tmp/${tmpbase} /tmp/${tmpbase} /tmp/${tmpbase} 
[ $? -ne 0 ] && error "Failed to grant read access to /tmp/${tmpbase} to all"


function suuser() {
    sudo su - ${wfbuser} -c "$*"
}

function suuserraspberry() {
    suuser ${admindir}/install-onwfbuser.sh $*
}

function sudoaptinstall() {

    if [ $(apt list $1 | grep "installed" | wc -l) -eq 1 ]; then
        info "$1 already installed" 
    else
        sudo apt install $1
        [ $? -ne 0 ] && error "Failed to install ${pacakge}"
    fi
}

function sudoinstall() {
    #sudoaptget update
    for package in nodejs npm mariadb-server jq
    do
        sudoaptinstall ${package}
    done
    #sudoaptget install zsh zsh-autosuggestions zsh-syntax-highlighting
    #sudo curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh
}

function sudomariadbinit() {
    for f in ${sqldir}/*
    do 
        info "Init mariadb with ${f}"
        cat ${f} | sudo mariadb >>${sqldir}/init.log 2>&1
    done 
}

function sudouseradd() {
    if [ $(grep ${wfbuser} /etc/passwd | wc -l) -eq 0 ]; then
        debug "User ${wfbuser} does not exist" 
    else 
        info "Delete user ${wfbuser}"
        sudo userdel -rf ${wfbuser}
    fi
    info "Create user ${wfbuser}"
    sudo useradd -r ${wfbuser} --create-home --shell /usr/bin/bash 
    [ $? -ne 0 ] && error "Failed to create user ${wfbuser}"
    
    debug "Create /home/${wfbuser}/.ssh dir"
    sudo mkdir /home/${wfbuser}/.ssh
    [ $? -ne 0 ] && error "Failed to create directory /home/${wfbuser}/.ssh"
    sudo chmod 700 /home/${wfbuser}/.ssh
    sudo chown ${wfbuser}:${wfbuser} /home/${wfbuser}/.ssh

    debug "Copy cp ${admindir}/${keyfile} in /home/${wfbuser}/.ssh/authorized_keys"
    sudo cp ${admindir}/${keyfile} /home/${wfbuser}/.ssh/authorized_keys
    [ $? -ne 0 ] && error "Failed to copy ${admindir}/${keyfile} in /home/${wfbuser}/.ssh/authorized_keys"
    sudo chmod 600 /home/${wfbuser}/.ssh/authorized_keys
    sudo chown ${wfbuser}:${wfbuser} /home/${wfbuser}/.ssh/authorized_keys

    debug "Grant read & execute to ${admindir}/*.sh"
    chmod a+x,a+r ${admindir}/*.sh 
    [ $? -ne 0 ] && error "Failed to grant read & execute access to ${admindir}/*.sh"
}

function sudocpapp() {
    debug "Copy ${appdir}/* in /home/${wfbuser}"
    sudo cp ${appdir}/* ${appdir}/.wfb.sh /home/${wfbuser}
   [ $? -ne 0 ] && error "Failed to copy ${appdir}/* in /home/${wfbuser}"
    sudo chown ${wfbuser}:${wfbuser} /home/${wfbuser}/*
    sudo chmod 400 /home/${wfbuser}/*
    sudo chmod u+x /home/${wfbuser}/*.sh
    sudo chmod u+w /home/${wfbuser}/package.json
    #sudo sed -i -e $'$a\\\n. ./'${envfile} /home/${wfbuser}/.bashrc
}

function sudocreateservice() {
    sudo cp ${admindir}/wfb.service /etc/systemd/system/${service}.service
    sudo systemctl enable ${service}
}

function adminconfig() {
    sudoinstall
    sudomariadbinit
    sudouseradd
    sudocpapp
    suuserraspberry userconfig
    sudocreateservice
}

function clean() {
    info "Clean temporary installation directory /tmp/${tmpbase}"
    rm -rf /tmp/${tmpbase}
}

$parameters