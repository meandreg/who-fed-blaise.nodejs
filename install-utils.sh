#!/bin/bash

scriptlog=3

function envsetting() {
    splitline
    propsfile=$1; shift
    info "Replace environment variables in ${propsfile}"
    for variable in $*
    do
        debug "Replace \${${variable}} with ${!variable}"
        sed -i "" -e s:\${${variable}}:${!variable}:g ${propsfile}
    done
    debug "After :"
    debugfile "${propsfile}"
}

#function wfbconfig() {
#    envsetting ${wfbprops} "wfbport" "loglevel" "logtransport"
#}

#function mariadbconfig() {
#    envsetting ${sqlddl} "wfbuser" "database"
#    envsetting ${sqlinit} "wfbuser" "database"
#    envsetting ${mariadbprops} "mariadbuser" "mariadbhome" "database"
#}

#function apnconfig() {
#    [ "$environment" != "production" ] && apnproduction="false"
#    envsetting ${apnprops} "apnproduction"
#}

#function testconfig() {
#    envsetting ${testprops} "hostname" "wfbport"
#}

function log() {
    [ ${scriptlog} -ge 0 ] && echo -e "${script} : $*"
}

function error() {
    [ ${scriptlog} -ge 1 ] && log "ERROR ----> $*"
    exit -1
}

function warning() {
    [ ${scriptlog} -ge 2 ] && log "WARNING - $*"
}

function info() {
    [ ${scriptlog} -ge 3 ] && log "INFO - $*"
}

function debug() {
    [ ${scriptlog} -ge 4 ] && log "DEBUG - $*"
}

function splitline() {
    echo "---------------------------------------------------"
}

function debugfile() {
    [ ! ${scriptlog} -ge 4 ] && return 0
    cat $1 | while read line; do
        echo -e "\t$line"
    done
}

info "utils.sh executed"