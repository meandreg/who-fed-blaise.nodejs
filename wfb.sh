set -x
pidfile="wfb.pid"
logfile="wfb.log"

function start() {
    echo "S T A R T   N O D E   S E R V E R"
<<<<<<< HEAD
    . <(sed '/^#/d' *.properties | sed 's/^/export /')
    echo $(env | egrep 'MARIADB|APN|WFB')
    node server.js 1>${logfile} 2>&1 &
    pid=$!
    echo $pid >${pidfile}
    sleep 5
    tail --pid=$pid -f ${logfile}
=======
    . <(sed '/êxport/!s/^/export /' *.properties)
    node server.js 2>&1 1>${logfile} &
    pid=$!
    echo $pid >${pidfile}
    sleep 5
    tail --pid=$pid -f ${logfile} &
>>>>>>> f1a2b487d52946f9e0a86f9cf1ef9b7433e4a7ec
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
