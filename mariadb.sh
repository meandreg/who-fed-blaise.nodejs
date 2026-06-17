set -x

function start() {
    echo "S T A R T   M A R I A D B"
    . <(sed '/^#/d' mariadb.properties | sed 's/^/export /')
    cd ${MARIADB_HOME}
    /usr/sbin/mariadbd --user=${MARIADB_USER} --socket=${MARIADB_SOCKETPATH} --pid-file=${MARIADB_PIDFILE} &
    cd -
    sleep 10
    mariadb --socket=${MARIADB_SOCKETPATH} <${MARIADB_DDL}
    mariadb --socket=${MARIADB_SOCKETPATH} --database ${MARIADB_DATABASE} <${MARIADB_INIT}
    sleep 2
}

function stop() {
    echo "S T O P    M A R I A D B"
    cat ${MARIADB_PIDFILE}
    pid=$(cat ${MARIADB_PIDFILE})
    kill -9 ${pid} & rm ${MARIADB_PIDFILE}
}
. <(sed '/^#/d' mariadb.properties | sed 's/^/export /')
function restart() {
    echo "R E S T A R T   M A R I A D B"
    ls -l ${MARIADB_PIDFILE}
    [ -f ${MARIADB_PIDFILE} ] && stop
    start
}

$*