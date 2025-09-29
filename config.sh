#!/bin/bash
. ./utils.sh

script="WFB-CONFIG"

secretsdir=$HOME/.wfb
sourcedir="$(pwd)"

#set -x
apnprops="${secretsdir}/apn.properties"
apnkey="${secretsdir}/apn.p8"
apnproduction=true
database="wfb"
environment=production
hostname=wfb
loglevel="warning"
logtransport="console"
mariadbuser=mysql
mariadbhome=/run/mysql
mariadbprops="${sourcedir}/mariadb.properties"
reset="true"
scriptlog=3
sqlddl="${sourcedir}/wfb.sql"
sqlinit="${secretsdir}/init.sql"
testprops="${sourcedir}/test.properties"
wfbuser="wfb"
wfbport=80
wfbprops="${sourcedir}/wfb.properties"

usage="
        [--apnkey APN_KEY_FILE (${apnkey})]
        [--apnprops APN_PROPERTIES (${apnprops})]
        [--sourcedir APPLICATION_DIRECTORY (${sourcedir})]
        [-d/--database DATABASE (${database})] 
        [-e/--environment ENVIRONMENT (${environment})]
        [-h/--hostname HOSTNAME (${hostname})]
        [--loglevel LOG_LEVEL (${loglevel})]
        [--logtransport LOG_TRANSPORT (${logtransport})]
        [--mariadbuser MARAIDB_USER (${mariadbuser})]
        [--mariadbhome MARIADB_HOME (${mariadbhome})]
        [--mariadbprops MARIADB_PROPERTIES (${mariadbprops})]
        [-p/--port PORT (${wfbport})] 
        [--reset RESET true/false (${reset})]
        [--secretsdir SECRETS_DIRECTORY (${secretsdir})]
        [--scriptlog SCRIPT_LOG (0=none, 1=error, 2=warning, 3=info, 4=debug) (${scriptlog})]
        [--set SET]
        [--sqlddl DDL_SQL_FILE (${sqlddl})]
        [--sqlinit INIT_SQL_FILE (${sqlinit})]
        [--testprops TEST_PROPERTIES (${testprops})]
        [-u/--user USER (${wfbuser})]
        [--wfbprops WFB_PROPERTIES (${wfbprops})]
        "

function copyapplication() {
    cp ${applicationfiles} ${databasefiles} ${apnfiles} ${appdir} || error "Failed to copy to ${appdir}"
    cd ${appdir} || error "Failed to move to ${appdir}"
    wfbprops=$(basename ${wfbprops})
    mariadbprops=$(basename ${mariadbprops})
    apnprops=$(basename ${apnprops})
    envprops
}

function readparameters() {
    while [ $# -ne 0 ] 
    do
        param=$1
        shift
        case $param in
            "--apnprop")
                apnprop=$1; shift
                debug "APN properties file = ${apnprop}"
                ;; 
             "--apnkey")
                apnkey=$1; shift
                debug "APN P8 key file = ${apnkey}"
                ;; 
            "--sourcedir")
                sourcedir=$1; shift
                debug "Source directory = ${sourcedir}"
                ;; 
            "-d"|"--database")
                database=$1; shift
                debug "Database = $database"
                ;; 
            "-e"|"--environment")
                environment=$1; shift
                debug "Environment = ${environment}"
                ;; 
            "-h"|"--hostname")
                hostname=$1; shift
                debug "Hostname = ${hostname}"
                ;; 
            "--loglevel")
                loglevel=$1; shift
                debug "Log level = $loglevel"
                ;;
            "--logtransport")
                logtransport=$1; shift
                debug "Log transport = $logtransport"
                ;;
             "-p"|"--port")
                wfbport=$1; shift
                debug "Port = $wfbport"
                ;; 
            "--reset")
                reset=$1; shift
                debug "Reset = $reset"
                [ "${reset}" != "true" -o "${reset}" != "false" ] && exit -1
                ;;
            "--scriptlog")
                scriptlog=$1; shift
                debug "Script log level = $scriptlog"
                ;;
            "--secretsdir")
                secretsdir=$1; shift
                debug "Secrets directory = ${secretsdir}"
                ;; 
            "--set")
                set=$1; shift
                debug "set $set"
                set $set
                ;; 
            "--sqlddl")
                sqlddl=$1; shift
                debug "DDL SQL file = ${sqlddl}"
                ;;
            "--sqlinit")
                sqlinit=$1; shift
                debug "Init SQL file = ${sqlinit}"
                ;;
            "-u"|"--user")
                wfbuser=$1; shift
                debug "User = $wfbuser"
                if [ "${wfbuser}" != "wfb" ]
                then
                    database="wfb${wfbuser}"
                    environment="wfb${wfbuser}"
                    wfbport=81
                    apnproduction="false"
                fi
                ;; 
            *)
                error "Invalid parameter $param $1"; shift
                ;;
        esac
    done

    [ "$(echo ${TMPDIR} | grep ${HOME})" != "" ] && error "${TMPDIR} is a sub-directory of ${HOME}"

    if [ "${reset}" == "true" ]; then
        warning "Delete WFB temporary directories ${TMPDIR}/wfb-\*"
        rm -rf ${TMPDIR}/wfb-*
    fi

    if [ "${reset}" == "false" ]; then
        if [ $(${TMPDIR}/wfb-*|wc -l) -eq 0 ]; then
            warning "No existing temporary directory"
            reset=true
        else
            tempdir=$(ls -td ${TMPDIR}/wfb-*|head -1)
            info "Temporary directory is ${tempdir}"
        fi
    fi

    if [ "${reset}" == "true" ]; then
        tempdir=$(mktemp -d -t "wfb-")
        info "Created temporary directory ${tempdir}"
    fi
    
    appdir=${tempdir}/app
    mkdir ${appdir} || error "Failed to create directory ${appdir}"
    
    applicationfiles="${sourcedir}/*.mjs ${sourcedir}/server.js  ${sourcedir}/*.sh  ${sourcedir}/*.properties ${sourcedir}/package.json"
    databasefiles="${sqlddl} ${sqlinit}"
    apnfiles="${apnprops} ${apnkey}"
}

function usage() {
    splitline
    info "$0 ${usage}"
}

function envprops() {
    splitline
    echo "
apnprops=$(basename ${apnprops})
apnkey=$(basename ${apnkey})
apnproduction=${apnproduction}
sourcedir=${sourcedir}
database=${database}
environment=${environment}
hostname=${hostname}
loglevel=${loglevel}
logtransport=${logtransport}
mariadbuser=${mariadbuser}
mariadbhome=${mariadbhome}
mariadbprops=$(basename ${mariadbprops})
reset=${reset}
secretsdir=${secretsdir}
scriptlog=${scriptlog}
sqlddl=$(basename ${sqlddl})
sqlinit=$(basename ${sqlinit})
testprops=$(basename ${testprops})
appdir=${appdir}
wfbuser=${wfbuser}
wfbport=${wfbport}
wfbprops=$(basename ${wfbprops})
">${tempdir}/.wfb.sh
    chmod +x ${tempdir}/.wfb.sh
    debugfile ${tempdir}/.wfb.sh
}

function wfbconfig() {
    envsetting ${wfbprops} "wfbport" "loglevel" "logtransport"
}

function mariadbconfig() {
    envsetting ${sqlddl} "wfbuser" "database"
    envsetting ${sqlinit} "wfbuser" "database"
    envsetting ${mariadbprops} "mariadbuser" "mariadbhome" "database"
}

function apnconfig() {
    [ "$environment" != "production" ] && apnproduction="false"
    envsetting ${apnprops} "apnproduction"
}

function testconfig() {
    envsetting ${testprops} "hostname" "wfbport"
}

readparameters $*
copyapplication
wfbconfig
mariadbconfig
apnconfig
testconfig
