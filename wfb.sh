#!/bin/bash
set -x
pidfile="wfb.pid"
logfile="wfb.log"

function start() {
    echo "S T A R T   N O D E   S E R V E R"
    . <(sed '/^#/d' *.properties | sed 's/^/export /')
    echo $(env | egrep 'MARIADB|APN|WFB')
    node server.js 1>${logfile} 2>&1 &
    pid=$!
    echo $pid >${pidfile}
    sleep 5
    tail --pid=$pid -f ${logfile}
}

function stop() {
    echo "S T O P   N O D E   S E R V E R"
    pid=$(cat ${pidfile})
    kill -9 ${pid} & rm ${pidfile}
}

function restart() {
    echo "R E S T A R T   N O D E   S E R V E R"
    [ -f ${pidfile} ] && stop
    start
}

$*
