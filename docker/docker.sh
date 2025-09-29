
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

<<<<<<< HEAD
=======
function test {
    action="$1"
    timestamp="$2"
    portion="$3"
    guillaume=guillaume@meandre.eu
    claire=clairedufour@free.fr
    lilas=lilas.devillers@gmail.com
    feeder=${claire}
    petname=Blaise
    token=80ccea30fd3f4a79a6d5b2e6e939ca0a32cbe6ac54c926209ccf2e3aac902f387ea8ff8df83a49d638c2decb681c8785772c342db36ae8d0ef3af07a100a0ad2900269db6c4df13da77678da24d30258
    loglevel=debug
    #url="http://[2a02:8109:9e08:fe00:a919:ec60:1e2d:820a]:8080/feeding/"
    #url="http://95.91.241.19:8080/feeding/"
    url="http://localhost:8080/feeding/"
    #timestamp=$(date "+%Y-%m-%dT%H:%M:%S")
    case $action in
        get)
            echo "---------- G E T ----------"
            payload="{\"action\":\"${action}\",\"account\":\"${guillaume}\",\"feeder\":\"${guillaume}\",\"petname\":\"${petname}\",\"devicetoken\":\"${token}\"}"
            ;;
        add)
            echo "---------- A D D ----------"
            payload="{\"action\":\"${action}\",\"timestamp\":\"${timestamp}\",\"account\":\"${guillaume}\",\"feeder\":\"${claire}\",\"petname\":\"${petname}\",\"devicetoken\":\"${token}\"}"
            ;;
        del)
            echo "---------- D E L ----------"
            payload="{\"action\":\"${action}\",\"timestamp\":\"${timestamp}\",\"account\":\"${guillaume}\",\"feeder\":\"${claire}\",\"petname\":\"${petname}\",\"devicetoken\":\"${token}\"}"
            ;;
        *)
            echo "---------- I N V A L I D   A C T I O N ----------"
            ;;
    esac
    echo ${payload} | jq
    curl -X POST "${url}" -d "${payload}" | jq
    echo "\n---------- E N D ----------"
}

>>>>>>> f1a2b487d52946f9e0a86f9cf1ef9b7433e4a7ec
$*