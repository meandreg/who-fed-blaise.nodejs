#!/bin/bash
#set -x

parameters="$*"
. ./install-utils.sh
. ./install-package.sh

script="INSTALL-TORASPBERRY"

function usage() {
    echo "$0 $usage"
}

function parseraspberry() {

    parsecommon $* 

    admin=${USER}
    keyfile="wfb.pub"
    servicefile="wfb.service"
    [ "${wfbuser}" == "wfb" ] && service="wfb" || service=wfb${wfbuser}
    sshport=22

    usage="[-a/--admin ADMIN (${admin})]
        [-k/--key PUBLIC_KEYFILE (${keyfile})]
        [-s/--service SERVICE (${service})]
        [--sshport SSH_PORT (${sshport})]
        ${usage}"
        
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
                parameters="$parameters --key $(basename ${keyfile})"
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
            "--onraspberry")
                onraspberry=$1; shift
                debug "onraspberry = ${onraspberry}"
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
    
    [ "${reset}" == "true" ] && reset || retry

    adminfiles="$0 install*.sh ${sourcedir}/${servicefile} ${secretsdir}/${keyfile}"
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
    info "Copy Raspbery admin files to temporary admin directory \${TMPDIR}/${tmpbase}/admin"
    cp ${adminfiles} ${databasefiles} ${admindir} || error "Failed to copy ${adminfiles} ${databasefiles} to ${admindir}"
    info "Copied admin files to \${TMPDIR}/${tmpbase}/admin"
    cd ${admindir} || error "Failed to move to ${admindir}"
    adminprops
}

function scpadmin() {
    splitline
    info "Delete on ${hostname} existing /tmp/${tmpprefix}* directory"
    ssh -l ${admin} -p ${sshport} ${hostname} "rm -rf /tmp/${tmpprefix}*" || error "Failed to delete on ${hostname} existing /tmp/${tmpprefix}* directory"
    info "Copy temporary directory, \${TMPDIR}/${tmpbase}, to ~://${admin}@${hostname}:${sshport}//tmp"
    scp -r ${tmpdir} scp://${admin}@${hostname}:${sshport}//tmp || error "Failed to copy ${tmpbase} to scp://${admin}@${hostname}:${sshport}//tmp"
}

function onraspberry() {
    splitline
    info "On Raspberry..."
    ssh -l ${admin} -p ${sshport} ${hostname} "sudo /tmp/${tmpbase}/admin/install-onraspberry.sh ${onraspberry}" || error "Failed to execute install-onraspberry"
}

function serviceconfig() {
    envsetting ${admindir}/${servicefile} "wfbuser" 
}

function toraspberry() {
    package
    copyadmin
    serviceconfig
    scpadmin
    onraspberry
}

parseraspberry --mariadbhome /run/mysqld --dbhost 127.0.0.1 ${parameters} --sqlbefore "${sourcedir}/wfb0.raspberry.sql"

toraspberry