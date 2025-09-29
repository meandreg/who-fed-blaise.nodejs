#!/bin/bash

parameters=$*

script="RASPBERRY"
os=$(hostnamectl 2>/dev/null | grep "Operating System" | cut -f3 -d' ')

if isonraspbian() {
    return [ ${os} == "Raspbian" ]
}

if [ isonraspbian ]
then
    workdir=${HOME}
else
    workdir=$(ls -td ${TMPDIR}/wfb-*|head -1)
fi
. ${workdir}/.wfb.sh
. ${workdir}/utils.sh

admin=${USER}
admindir=${tempdir}/admin
keyfile="wfb.pub"
[ "${wfbuser}" == "wfb" ] && service="wfb" || service="wfb${wfbuser}"
sshport=22

usage="[-a/--admin ADMIN (${admin})]
        [-k/--key PUBLIC_KEYFILE (${keyfile})]
        [-s/--service SERVICE (${service})]
        [--sshport SSH_PORT (${sshport})]
        "

function usage() {
    echo "$0 $usage"
}

function readparameters() {
    parameters=""
    while [ $# -ne 0 ] 
    do
        param=$1
        shift
        case $param in
            "-a"|"--admin")
                admin=$1; shift
                debug "Admin = $admin"
                ;;
            "-k"|"--key")
                keyfile=$1; shift
                debug "Private key file = $keyfile"
                parameters="$parameters --key $(basename ${key})"
                ;;
            "-s"|"--service")
                service=$1; shift
                debug "Service = $service"
                parameters="$parameters --service ${service}"
                ;; 
             "--sshport")
                sshport=$1; shift
                debug "SSH port = $sshport"
                ;; 
            -*)
                error "Invalid parameter $param $1";
                ;;
            *)
                [ "$function" == "" ] && function="$param" || function="$function $param";
                debug "Function = $function";
                ;;
        esac
    done

    adminfiles="$0 ${applicationdir}/wfb.service ${secretsdir}/${keyfile}"
}

# Executed locally

function copyadmin() {
    admindir=${tempdir}/admin
    if [ ! -x ${admindir} ]; then
        mkdir ${admindir} || error "Failed to create ${admindir}"
    fi
    cp ${adminfiles} ${databasefiles} ${admindir} || error "Failed to copy ${adminfiles} ${databasefiles} to ${admindir}"
}

function scpadmin() {
    scp -r ${userdir} ${admindir} scp://${admin}@${hostname}:${sshport}
}

function sshadmin() {
    ssh -p ${sshport} -l ${admin} ${hostname} $* 
}

function sshadminraspberry() {
    sshadmin admin/$0 $* ${parameters}
}

function install() {
    copyadmin
    scpadmin
    sshadminraspberry adminconfig
    #sshdeploy
}

# ---------------------------------------------------------
# Executed from admin user

function isadminonraspbian() {
    if [ ${os} == "Raspbian" ] && [ "${admin}" == "${USER}" ] 
    then
        return 0
    else
        error "User ${USER} is not ${admin} running on raspbian (${os})"
        exit -1
    fi
}

function suuser() {
    sudo su -c 'su - ${wfbuser} -c "$*"'
}

function sudoaptget() {
    isadminonraspbian
    sudo apt-get -y $*
}

function sudoinstall() {
    isadminonraspbian
    sudoaptget update
    sudoaptget install nodejs npm mariadb-server jq 
    #sudoaptget install zsh zsh-autosuggestions zsh-syntax-highlighting
    #sudo curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh
}

function sudomariadbinit() {
    isadminonraspbian
    sudo mariadb <${sqlddl}
    sudo mariadb --database=${database} <${sqlinit}
}

function sudouseradd() {
    isadminonraspbian 
    grep ${wfbuser} /etc/passwd && sudo userdel -r ${wfbuser}
    sudo useradd -r ${wfbuser} --create-home --shell /usr/bin/bash 
    sudo mkdir /home/${wfbuser}/.ssh
    sudo chmod 700 /home/${wfbuser}/.ssh
    sudo chown ${wfbuser}:${wfbuser} /home/${wfbuser}/.ssh
    sudo cp $(basename ${keyfile}) /home/${wfbuser}/.ssh/authorized_keys
    sudo chmod 600 /home/${wfbuser}/.ssh/authorized_keys
    sudo chown ${wfbuser}:${wfbuser} /home/${wfbuser}/.ssh/authorized_keys
    #sudo sed -i -e $'$a\\\n. ./'${envfile} /home/${wfbuser}/.bashrc
}

function sudocreateservice() {
    isadminonraspbian
    envsetting ${service} "wfbuser"
    sudo mv wfb.service /etc/systemd/system/${service}.service
    sudo systemctl enable ${service}
}

function adminconfig() {
    isadminonraspbian
    sudoinstall
    sudomariadbinit
    sudouseradd
    sudocreateservice
}

function clean() {
    isadminonraspbian
    rm *.pub *.sql *.service $0
}

# ---------------------------------------------------------
# Execute as wfb

function isuseronraspbian() {
    if [ ${os} == "Raspbian" ] && [ "${wfbuser}" == "${USER}" ] 
    then
        return 0
    else
        error "User ${USER} is not wfb ${wfbuser} running on Raspbian (${os})"
        exit -1
    fi
}

function userconfig() {
    isuseronraspbian
    chmod +x *.sh
    npminstall
}

function npminstall() {
    isuseronraspbian
    npm install mariadb --save
    npm install apn --save
    npm install winston --save
    npm install winston-daily-rotate-file --save
}

# ---------------------------------------------------------

readparameters $parameters
$function
