set -x

function start() {
    echo "S T A R T   M A R I A D B"
    . <(sed '/êxport/!s/^/export /' mariadb*.properties)
    cd ${MARIADB_HOME}
    /usr/sbin/mariadbd --user=${MARIADB_USER} --socket=${MARIADB_SOCKETPATH} --pid-file=${MARIADB_PIDFILE} --init_file=${MARIADB_INITFILE} &
    cd -
    sleep 2
}

function stop() {
    echo "S T O P    M A R I A D B"
    cat ${MARIADB_PIDFILE}
    pid=$(cat ${MARIADB_PIDFILE})
    kill -9 ${pid} & rm ${MARIADB_PIDFILE}
}

function restart() {
    echo "R E S T A R T   M A R I A D B"
    ls -l ${MARIADB_PIDFILE}
    [ -f ${MARIADB_PIDFILE} ] && stop
    start
}

$*