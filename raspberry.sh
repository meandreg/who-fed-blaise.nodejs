#!/bin/bash
#set -x
echo "$0 $*"

parameters="$*"
os=$(hostnamectl 2>/dev/null | grep "Operating System" | cut -f3 -d' ')

function isonraspbian() {
    [ "${os}" == "Raspbian" ] && return 0 || return 1 
}

script="RASPBERRY"
admin=${USER}
keyfile="wfb.pub"
servicefile="wfb.service"
[ "${wfbuser}" == "wfb" ] && service="wfb" || service="wfb${wfbuser}"
sshport=22

usage="[-a/--admin ADMIN (${admin})]
        [-k/--key PUBLIC_KEYFILE (${keyfile})]
        [-s/--service SERVICE (${service})]
        [--sshport SSH_PORT (${sshport})]
        ${usage}"

function usage() {
    echo "$0 $usage"
}

function initraspberry() {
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
                debug "unused parameter $param $1"; shift
                ;;
            *)
                [ "$function" == "" ] && function="$param" || function="$function $param";
                debug "Function = $function";
                ;;
        esac
    done
    
    adminfiles="$0 utils.sh ${sourcedir}/${servicefile} ${secretsdir}/${keyfile}"
    admindir=${tempdir}/admin
    mkdir ${admindir} || error "Failed to create ${admindir}"
}

function adminprops() {
    splitline
    echo "
admin=${admin}
keyfile=$(basename ${keyfile})
service=${service}
servicefile=$(basename ${servicefile})
sshport=${sshport}
">${admindir}/.wfb.sh
    chmod +x ${admindir}/.wfb.sh
    debugfile ${admindir}/.wfb.sh
}

# Executed locally

function copyadmin() {
    splitline
    info "Copy Raspbery admin files to temporary admin directory \${TMPDIR}/wfb-.../admin"
    cp ${adminfiles} ${databasefiles} ${admindir} || error "Failed to copy ${adminfiles} ${databasefiles} to ${admindir}"
    info "Copied admin files to ${admindir}"
    cd ${admindir} || error "Failed to move to ${admindir}"
    adminprops
}

function scpadmin() {
    splitline
    info "Copy temporary directory, \${TMPDIR}/wfb-.../app, to scp://${admin}@${hostname}:${sshport}"
    scp -r ${tempdir}/app  ${tempdir}/admin scp://${admin}@${hostname}:${sshport} || error "Failed to copy ${tempdir} to scp://${admin}@${hostname}:${sshport}"
}

function sshadmin() {
    splitline
    info "Execute on Rasperry : $*"
    ssh -p ${sshport} -l ${admin} ${hostname} "$*" || error "Failed to ssh to ssh -p ${sshport} -l ${admin} ${hostname} \"$*\""
}

function sshadminraspberry() {
    sshadmin "echo toto; echo tutu; cd admin; $0 $*"
}

function install() {
    copyadmin
    serviceconfig
    scpadmin
    sshadminraspberry usage
    #sshdeploy
}

function serviceconfig() {
    envsetting ${admindir}/${servicefile} "wfbuser" 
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
    sudo mariadb <app/${sqlddl}
    sudo mariadb --database=${database} <app/${sqlinit}
}

function sudouseradd() {
    isadminonraspbian 
    grep ${wfbuser} /etc/passwd && sudo userdel -r ${wfbuser}
    sudo useradd -r ${wfbuser} --create-home --shell /usr/bin/bash 
    sudo mkdir /home/${wfbuser}/.ssh
    sudo chmod 700 /home/${wfbuser}/.ssh
    sudo chown ${wfbuser}:${wfbuser} /home/${wfbuser}/.ssh
    sudo cp admin/${keyfile} /home/${wfbuser}/.ssh/authorized_keys
    sudo chmod 600 /home/${wfbuser}/.ssh/authorized_keys
    sudo chown ${wfbuser}:${wfbuser} /home/${wfbuser}/.ssh/authorized_keys
    #sudo sed -i -e $'$a\\\n. ./'${envfile} /home/${wfbuser}/.bashrc
}

function sudocreateservice() {
    isadminonraspbian
    sudo mv admin/wfb.service /etc/systemd/system/${service}.service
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

isonraspbian; if [ $? -eq 0 ]
then
    . ./utils.sh
    script="ONRASPBERRY"
    admindir=${HOME}/admin
    . ${admindir}/.wfb.sh
    appdir=${HOME}/app
    . ${appdir}/.wfb.sh
    function=${parameters}
    echo $function
    ${function}
else 
    . ./config.sh 
    config --mariadbhome /run/mysqld ${parameters} 
    initraspberry $parameters
    $function
fi
