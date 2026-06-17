#!/bin/bash
#set -x

[ $# -eq 0 ] && parameters=userconfig || parameters="$*"
script="INSTALL-ONWFBUSER"

appdir=.
. ${appdir}/install-utils.sh
. ${appdir}/.wfb.sh

info "Install environment ${environment} on ${wfbuser} user"

function clean() {
    info "Clean temporary installation directory ${basedir}"
    rm -v ${appdir}/install*
}

# ---------------------------------------------------------
# Execute as wfb

function iswfbuser() {
    if [ "${wfbuser}" == "${USER}" ] 
    then
        return 0
    else
        error "User ${USER} is not wfb user ${wfbuser}"
    fi
}

function userconfig() {
    iswfbuser
    debug "Start userconfig"
    npminstall
}

function npminstall() {
    iswfbuser
    info "Get npm list"
    npmlist=$(npm list)
    for package in mariadb apn winston winston-daily-rotate-file
    do
        info "Install npm package ${package}"
        if [ $(echo $npmlist | grep ${package} | wc -l) -eq 0 ]; then
            npm install ${package} --save
            [ $? -ne 0 ] && error "Failed to install ${pacakge}"
        else 
            info "npm package ${package} is already installed"
        fi
    done
}

# ---------------------------------------------------------

$parameters