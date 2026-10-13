#!/bin/bash
#set -x 

. ./install-utils.sh

script="INSTALL-PACKAGE"

secretsdir=$HOME/.wfb
sourcedir="$(pwd)"

#set -x
apnprops="${secretsdir}/apn.properties"
apnkey="${secretsdir}/apn.p8"
apnprod=true
apnaddress="api.push.apple.com"
command=""
database="wfb"
environment=production
hostname=localhost
loglevel="warning"
logtransport="console"
dbhost=localhost
dbport=3306
dbuser=wfb
#mariadbuser=mysql
mariadbhome=/run/mysqld
mariadbprops="${sourcedir}/mariadb.properties"
network="wfb"
reset="true"
scriptlog=3
#sqlddl="${sourcedir}/wfb.sql"
#sqlinit="${secretsdir}/init.sql"
sqlfiles="${sourcedir}/wfb1-v1.sql ${sourcedir}/wfb2-v2.sql"
testprops="${sourcedir}/test.properties"
version="2"
wfbuser="wfb"
wfbport=8888
wfbprops="${sourcedir}/wfb.properties"
tmpprefix="wfb-"

usage="
        [--apnkey APN_KEY_FILE (${apnkey})]
        [--apnprod APN_PRODUCTION (${apnprod})]
        [--apnprops APN_PROPERTIES (${apnprops})]
        [--sourcedir APPLICATION_DIRECTORY (${sourcedir})]
        [-d/--database DATABASE (${database})] 
        [-e/--environment ENVIRONMENT (${environment})]
        [-h/--hostname HOSTNAME (${hostname})]
        [--loglevel LOG_LEVEL (${loglevel})]
        [--logtransport LOG_TRANSPORT (${logtransport})]
        [--dbhost MARIADB_HOST (${dbhost})]
        [--dbport MARIADB_PORT (${dbport})]
        [--dbuser MARIADB_USER (${dbuser})]
        [--dbpassword MARIADB_PASSWORD (${dbpassword})]
        [--mariadbhome MARIADB_HOME (${mariadbhome})]
        [--mariadbprops MARIADB_PROPERTIES (${mariadbprops})]
        [-p/--port PORT (${wfbport})] 
        [--reset RESET true/false (${reset})]
        [--secretsdir SECRETS_DIRECTORY (${secretsdir})]
        [--scriptlog SCRIPT_LOG (0=none, 1=error, 2=warning, 3=info, 4=debug) (${scriptlog})]
        [--set SET]
        [--sqlafter SQL_FILE_AFTER]
        [--sqlbefore SQL_FILE_BEFORE]
        [--sqlfiles SQL_FILES (${sqlfiles})]
        [--testprops TEST_PROPERTIES (${testprops})]
        [-u/--user USER (${wfbuser})]
        [-v/--version VERSION (${version})]
        [--wfbprops WFB_PROPERTIES (${wfbprops})]
        [COMMAND]
        "

function copyapplication() {
    splitline
    info "Copy application files to temporary application directory \${TMPDIR}/wfb-.../app"
    cp ${applicationfiles} ${apnfiles} ${testfiles} ${appdir} || error "Failed to copy to ${appdir}"

    info "Copied application files to ${appdir}"

    info "Copy database files to temporary sql directory ${sqldir}"
    i=0
    for f in ${sqlfiles} 
    do
        i=`expr $i + 1`
        cp ${f} ${sqldir}/${i}.sql || error "Failed to copy ${f} to ${sqldir}/${i}.sql"
    done
    #cp ${sqlddl} ${sqldir}/1.sql || error "Failed to copy ${sqlddl} to ${sqldir}/1.sql"
    #cp ${sqlinit} ${sqldir}/2.sql || error "Failed to copy ${sqlinit} to ${sqldir}/2.sql"
    info "Copied database files to ${sqldir}"

    cd ${appdir} || error "Failed to move to ${appdir}"
}

function fullpath() {
    if [ "$(echo $1 | cut -c 1)" == "/" ]; then
        echo $1
    else
        echo $(pwd)/$1
    fi
}

function parsecommon() {

    echo "Parameters : $*"
    while [ $# -ne 0 ] 
    do
        param=$1
        shift
        case $param in
            "--apnprod")
                apnprod=$1; shift
                debug "APN production = ${apnprod}"
                case $apnprod in
                    "true")
                        apnaddress="api.push.apple.com"
                        ;;
                    "false")
                        apnaddress="api.sandbox.push.apple.com"
                        ;;
                    *)
                        error "Invalid APN PRODUCTION : ${apnprod}"
                esac 
                ;;
            "--apnprops")
                apnprops=$1; shift
                debug "APN properties file = ${apnprops}"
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
                if [ "${environment}" != "production" ]
                then
                    wfbuser="wfb${environment}"
                    debug "WFB User = ${wfbuser}"
                    database="${wfbuser}"
                    debug "Database = ${database}"
                    dbuser="${wfbuser}"
                    debug "DB User = ${dbuser}"
                    wfbport=8090
                    apnprod="false"
                    apnaddress="api.sandbox.push.apple.com"
                fi
                ;; 
            "-h"|"--hostname")
                hostname=$1; shift
                debug "Hostname = ${hostname}"
                ;; 
            "-?"|"--help")
                usage
                ;;
            "--loglevel")
                loglevel=$1; shift
                debug "Log level = $loglevel"
                ;;
            "--logtransport")
                logtransport=$1; shift
                debug "Log transport = $logtransport"
                ;;
            "--dbhost")
                dbhost=$1; shift
                debug "DB host = $dbhost"
                ;;
            "--dbport")
                dbport=$1; shift
                debug "DB port = $dbport"
                ;;
            "--dbuser")
                dbuser=$1; shift
                debug "DB user = $dbuser"
                ;;
              "--dbpassword")
                dbpassword=$1; shift
                debug "DB password set"
                ;;
             "--mariadbprops")
                mariadbprops=$1; shift
                debug "Mariadb properties = $mariadbprops"
                ;;
            "--mariadbhome")
                mariadbhome=$1; shift
                mariadbsocketpath=${mariadbhome}/mysqld.sock
                debug "Mariadb home = $mariadbhome"
                debug "Mariadb socketpath = $mariadbsocketpath"
                ;;
            "--mariadbsocketpath")
                mariadbsocketpath=$1; shift
                debug "Mariadb socketpath = $mariadbsocketpath"
                ;;
             "-p"|"--port")
                wfbport=$1; shift
                debug "Port = $wfbport"
                ;; 
            "--reset")
                reset=$1; shift
                debug "Reset = $reset"
                [ "${reset}" != "false" ] && error "Invalid reset value : ${reset}"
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
            "--sqlfiles")
                sqlfiles="$1"; shift
                debug "SQL files = ${sqlfiles}"
                ;;
             "--sqlafter")
                sqlafter=$1; shift
                sqlfiles="${sqlfiles} ${sqlafter}"
                debug "SQL after = ${sqlafter}"
                debug "SQL files = ${sqlfiles}"
                ;;
             "--sqlbefore")
                sqlbefore=$1; shift
                sqlfiles="${sqlbefore} ${sqlfiles}"
                debug "SQL files = ${sqlfiles}"
                ;;
            "-u"|"--user")
                wfbuser=$1; shift
                debug "User = $wfbuser"
                ;;
            "-v"|"--version")
                version=$1; shift
                debug "Version = $version"
                ;; 
            -*)
                debug "Unused parameter $param $1 in install-package.sh"; shift
                ;;
            *)
                command="${command}";
                info "Command = ${command}"
                ;;
        esac
    done

    applicationfiles="${sourcedir}/*.mjs ${sourcedir}/*.js  ${sourcedir}/*.sh  ${sourcedir}/*.properties ${sourcedir}/package.json ${sourcedir}/role.properties"
    #databasefiles="${sqlddl} ${sqlinit}"
    apnfiles="${apnprops} ${apnkey}"
    testfiles="${testprops}"

    wfbprops=$(basename ${wfbprops})
    mariadbprops=$(basename ${mariadbprops})
    apnprops=$(basename ${apnprops})
    testprops=$(basename ${testprops})
    #sqlddl=$(basename ${sqlddl})
    #sqlinit=$(basename ${sqlinit})
}

function retry() {
    [ $(ls -d ${TMPDIR}/${tmpprefix}*|wc -l) -eq 0 ] && error "No existing temporary directory"

    tmpdir=$(ls -td ${TMPDIR}/${tmpprefix}*|head -1)
    tmpbase=$(basename "${tmpdir}")
    info "Temporary directory is ${tmpbase}"
    [ ! -d ${tmpdir} ] && error "Directory does not exist : ${tmpdir}"

    appdir=${tmpdir}/app
    [ ! -d ${appdir} ] && error "Directory does not exist : ${appdir}"
    admindir=${tmpdir}/admin
    [ ! -d ${admindir} ] && error "Directory does not exist : ${admindir}"
    sqldir=${tmpdir}/sql
    [ ! -d ${sqldir} ] && error "Directory does not exist : ${sqldir}"
}

function reset() {
    [ "$(echo ${TMPDIR} | grep ${HOME})" != "" ] && error "${TMPDIR} is a sub-directory of ${HOME}"

    warning "Delete WFB temporary directories ${TMPDIR}/${tmpbase}\*"
    rm -rf ${TMPDIR}/${tmpprefix}*

    tmpdir=$(mktemp -d -t "${tmpprefix}")
    info "Created temporary directory ${tmpbase}"
    
    tmpbase=$(basename "${tmpdir}")
    appdir=${tmpdir}/app
    admindir=${tmpdir}/admin
    sqldir=${tmpdir}/sql

    mkdir ${appdir} || error "Failed to create directory ${appdir}"
    info "Created application directory ${appdir}"

    mkdir ${admindir} || error "Failed to create directory ${admindir}"
    info "Created application directory ${admindir}"

    mkdir ${sqldir} || error "Failed to create directory ${sqldir}"
    info "Created application directory ${sqldir}"

    envprops
}

function usage() {
    splitline
    info "$0 ${usage}"
    exit
}

function envprops() {
    splitline
    echo "
apnprops=$(basename ${apnprops})
apnkey=$(basename ${apnkey})
apnprod=${apnprod}
#appdir=$(basename ${appdir})
command=${command}
sourcedir=${sourcedir}
database=${database}
environment=${environment}
hostname=${hostname}
loglevel=${loglevel}
logtransport=${logtransport}
dbuser=${dbuser}
mariadbhome=${mariadbhome}
mariadbprops=${mariadbprops}
reset=${reset}
secretsdir=${secretsdir}
scriptlog=${scriptlog}
sqlfiles=\"${sqlfiles}\"
testprops=${testprops}
version=${version}
wfbuser=${wfbuser}
wfbport=${wfbport}
wfbprops=${wfbprops}
">${appdir}/.wfb.sh
    chmod +x ${appdir}/.wfb.sh
    debugfile ${appdir}/.wfb.sh
}

function wfbconfig() {
    envsetting ${wfbprops} "wfbport" "loglevel" "logtransport"
}

function mariadbconfig() {
    . ./role.properties
    for f in ${sqldir}/*
    do 
        envsetting ${f} "database" "dbuser" "dbpassword" "version" "ROLE_PET_FULL" "ROLE_PET_CHILD" "ROLE_PET_READONLY" "ROLE_ROOT" "ROLE_DEVELOPER" "ROLE_ADMIN" "ROLE_USER" "ROLE_ACCOUNT_OWNER" "ROLE_ACCOUNT_ADMIN" "ROLE_ACCOUNT_USER"
    done
    envsetting ${mariadbprops} "dbhost" "dbport" "dbuser" "dbpassword" "database" "sqlddl" "sqlinit" "mariadbhome" "mariadbsocketpath" 
}

function apnconfig() {
    #[ "$environment" != "production" ] && apnprod="false"
    envsetting ${apnprops} "apnprod" "apnaddress"
}

function testconfig() {
    envsetting ${testprops} "hostname" "wfbport"
}

function package() {
    info "Package" 
    #initconfig
    copyapplication
    wfbconfig
    mariadbconfig
    apnconfig
    testconfig
    info "Packaged in ${tmpbase}"
    debug "Packaged in ${tmpdir}" 
}
