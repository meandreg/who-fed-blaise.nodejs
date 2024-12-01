
set -x
name=wfb
image=wfb

function dockerprune {
    dockerrm
    docker images -a | grep none | awk '{ print $3; }' | xargs docker rmi --force
}

function dockerrm {
    dockerstop
    docker rm $name
}

function dockerbuild {
    dockerrm
    #docker rmi $image
    #docker network $name-network
    docker image build --progress=plain --no-cache -t $image .
    dockerrun
}

function dockerrun {
    docker run --detach --interactive --publish 8080:8080 --name ${name} ${image}
    docker container logs -f $name &
}

function dockerstop {
    docker stop ${name}
}

function dockerstart {
    docker start ${name}
    docker container logs -f $name &
}

function dockercp {
    dockerstop
    docker cp $1 wfb:/usr/app
    dockerstart
}

function dockerexec {
    docker exec -it $name $*
}

function mariadb {
    dockerexec mariadb --socket=/var/lib/mysql/mysql.sock --database $name
}

function test {
    guillaume=guillaume@meandre.eu
    claire=clairedufour@free.fr
    lilas=lilas.devillers@gmail.com
    feeder=clairedufour@free.fr
    petname=Blaise
    token=DEVICE_TOKEN_A
    loglevel=DEBUG
    url="http://localhost:8080/feeding/"
    echo ---------- G E T ----------
    curl "${url}get?account=${guillaume}&feeder=${claire}&petname=${petname}&loglevel=${loglevel}&devicetoken=${token}"
    exit
    #curl "${url}get?account=${claire}&feeder=${lilas}&petname=Achille&loglevel=${loglevel}&devicetoken=${token}"
    #curl "${url}get?account=${guillaume}&feeder=${claire}&petname=${petname}&loglevel=${loglevel}&devicetoken=${token}"
    timestamp=$(date "+%Y-%m-%dT%H:%M:%S")
    echo ---------- A D D ----------
    curl "${url}add?account=${guillaume}&feeder=${lilas}&petname=${petname}&loglevel=${loglevel}&timestamp=${timestamp}"
    echo ---------- D E L ----------
    curl "${url}del?account=${guillaume}&petname=${petname}&loglevel=${loglevel}&timestamp=${timestamp}"
    #curl "http://localhost:8080/feeding/get?account=guillaume@meandre.eu&petname=blaise&loglevel=DEBUG"
    echo ---------- E N D ----------
}

$1 $2 $3