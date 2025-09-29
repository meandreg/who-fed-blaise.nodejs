
set -x
app=wfb
base="wfb-base"
server="wfb-server"

function buildbase {
    docker image build --progress=plain --tag=${base} --file=Dockerfile-base . && buildserver
}

function buildserver {
    stop
    prune
    cd ..
    docker image build --progress=plain --tag=${server} --file=docker/Dockerfile-server . && run
    cd -
}

function rm {
    docker ps | awk '{ print $1, $2; }' | grep '${server}' | awk '{ print $1; }' | xargs docker stop 
    docker rm ${app}
}

function prune {
    rm
    docker images -a | grep '<none>' | awk '{ print $3; }' | xargs docker rmi --force
}

function run {
    docker run --detach --interactive --publish=127.0.0.1:8080:8080/tcp --name=${app} ${server}
    docker container logs -f ${app} &
}

function stop {
    docker stop ${app}
}

function start {
    docker start ${app}
    docker container logs -f ${app} &
}

function cp {
    stop
    docker cp $1 wfb:/usr/app
    start
}

function exec {
    docker exec -it ${app} $*
}

function mariadb {
    exec mariadb --socket=/var/lib/mysql/mysql.sock --database $name
}

$*