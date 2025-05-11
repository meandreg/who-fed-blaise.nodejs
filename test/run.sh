
set -x
name=test
image=test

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
    cd ..
    docker image build --progress=plain --no-cache --tag $image --file test/Dockerfile .
    #dockerrun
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
    docker cp $1 ${name}:/usr/app
    dockerstart
}

function dockerexec {
    docker exec -it $name $*
}

function test {
    guillaume=guillaume@meandre.eu
    claire=clairedufour@free.fr
    lilas=lilas.devillers@gmail.com
    feeder=${claire}
    petname=Blaise
    token=80ccea30fd3f4a79a6d5b2e6e939ca0a32cbe6ac54c926209ccf2e3aac902f387ea8ff8df83a49d638c2decb681c8785772c342db36ae8d0ef3af07a100a0ad2900269db6c4df13da77678da24d30258
    loglevel=DEBUG
    url="http://localhost:8080/feeding/"
    base="account=${guillaume}&feeder=${claire}&petname=${petname}&loglevel=${loglevel}&devicetoken=${token}"
    echo ---------- G E T ----------
    curl "${url}get?${base}"
    #curl "${url}get?account=${claire}&feeder=${lilas}&petname=Achille&loglevel=${loglevel}&devicetoken=${token}"
    #curl "${url}get?account=${guillaume}&feeder=${claire}&petname=${petname}&loglevel=${loglevel}&devicetoken=${token}"
    timestamp=$(date "+%Y-%m-%dT%H:%M:%S")
    echo ---------- A D D ----------
    curl "${url}add?${base}&timestamp=${timestamp}"
    #echo ---------- D E L ----------
    #curl "${url}del?${base}&timestamp=${timestamp}"
    #curl "http://localhost:8080/feeding/get?account=guillaume@meandre.eu&petname=blaise&loglevel=DEBUG"
    echo ---------- E N D ----------
}

$*