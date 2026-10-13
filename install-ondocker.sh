#!/bin/bash
#set -x

parameters="$*"
. ./install-utils.sh
. ./install-package.sh

function parsedocker() {

    echo "Parameters : $*"
    parsecommon $*

    dockerfile=Dockerfile
    image="wfb:${environment}"
    container="wfb${environment}"
    network="${container}"
    if [ "${dbhost}" == "localhost" ] 
    then 
        dbhost="${container}db"
        dbcontainer="${dbhost}"
    fi
    dbrootpassword="dummyPa2sw0rd"
    dbreset=false

    usage="
        [--dockerfile DOCKERFILE (${dockerfile})]
        [--image IMAGE_NAME (${image})]
        [--container CONTAINER_NAME (${container})]
        [--network NETWORK (${network})]
        [--dbcontainer DATABASE_CONTAINER_NAME (${dbcontainer})] 
        [--dbrootpassword DATABASE_ROOT_PASSWORD (${dbrootpassword})]
        [--dbreset RESET_DATABASE (${dbreset})]
        ${usage}"

    while [ $# -ne 0 ] 
    do
        param=$1
        shift
        case $param in
            "--dockerfile")
                dockerfile=$1; shift
                debug "Dockerfile = ${dockerfile}"
                ;; 
            "--image")
                image=$1; shift
                debug "Image name = ${image}"
                ;; 
             "--container")
                container=$1; shift
                dbhost=${container}
                debug "Container = ${container}"
                ;; 
            "--network")
                network=$1; shift
                debug "Network = ${network}"
                ;; 
            "--dbcontainer")
                dbcontainer=$1; shift
                debug "Database container = $dbcontainer"
                ;; 
            "--dbpassword")
                dbpassword=$1; shift
                debug "Database user password = ${dbpassword}"
                ;; 
            "--dbrootpassword")
                dbrootpassword=$1; shift
                debug "Database root password = ${dbrootpassword}"
                ;;
            "--dbreset")
                dbreset=$1; shift
                debug "Database reset = ${dbreset}"
                ;;
            -*)
                debug "Unused parameter $param $1 in install-ondocker.sh"; shift
                ;;
            *)
                command="${command} ${param}";
                info "Command = ${command}"
                ;;
        esac
    done

    [ "${reset}" == "true" ] && reset || retry
}

function copydockerfiles() {
    package || error "Failed to package"
    
    splitline
    info "Copy ${sourcedir}/${dockerfile} to ${appdir}"
    cp ${sourcedir}/${dockerfile} ${appdir} || error "Failed to copy to ${appdir}"
    debug ${appdir}
    info "Copied Dockerfile to ${appdir}"
    #base=${base}:${environment}
    image="wfb:${environment}"
    info "Image is ${image}"
    container=${wfbuser}
    info "Container is ${container}"
}

#function buildbase {
#    copydockerfiles
#    cd ${appdir}
#    splitline
#    info "Build image ${base} from $(pwd)"
#    docker image build --progress=auto --tag=${base} --file=Dockerfile --build-arg wfbuser=${wfbuser} . 
#    rc=$?
#    debug "docker image build return code = $rc"
#    [ ${rc} ] && info "Successfully built image ${base}" || error "Failed to build image ${base}"
#}

function build { 
    cd ${appdir}
    copydockerfiles
    splitline
    stop
    prune
    splitline
    info "Build image ${image} from $(pwd)"
    docker image build --progress=auto --tag=${image} --file=Dockerfile --build-arg wfbuser=${wfbuser} --build-arg environment=${environment} --build-arg wfbport=${wfbport} . 
    rc=$?
    debug "docker image build return code = $rc"
    [ ${rc} ] && info "Successfully built image ${image}" || error "Failed to build image ${image}"
    run
}

function remove {
    info "Stop containers from image ${image}"
    docker ps | awk '{ print $1, $2; }' | grep '${container}' | awk '{ print $1; }' | xargs docker stop 
    info "Remove containers named ${container} & ${dbcontainer} "
    docker rm ${container} ${dbcontainer}
    info "Remove network named ${network}"
    docker network rm ${network}
}

function prune {
    remove
    splitline
    info "Prune images"
    docker images -a | egrep '<none>|<untagged>' | awk '{ print $2; }' | xargs docker rmi --force
}

function run {
    splitline
    info "Create network ${network}"
    docker network create ${network}
    
    splitline
    info "Create mariadb container ${dbcontainer}"
    #docker run --detach --interactive  --network ${network} --publish=${dbport}:${dbport}/tcp --mount type=bind,src=${appdir}/../sql,dst=/docker-entrypoint-initdb.d --name ${dbcontainer} --env MARIADB_USER_HOST=${container} --env MARIADB_USER=${dbuser} --env MARIADB_PASSWORD=${dbpassword} --env MARIADB_DATABASE=${database} --env MARIADB_ROOT_PASSWORD=${dbrootpassword} mariadb:latest
    docker run --detach --interactive  --network ${network} --publish=${dbport}:${dbport}/tcp --mount type=bind,src=${appdir}/../sql,dst=/docker-entrypoint-initdb.d --name ${dbcontainer} --env MARIADB_PASSWORD=${dbpassword} --env MARIADB_ROOT_PASSWORD=${dbrootpassword} mariadb:latest
    
    #splitline
    #info "Connect as root to ${dbcontainer}"
    #docker run -it --network ${network} --rm mariadb:latest mariadb --host=${dbcontainer} --user=root -p
    #splitline
    #info "Connect as ${dbuser} to ${dbcontainer}"
    #docker run -it --network ${network} --rm mariadb:latest mariadb --host=${dbcontainer} --user=${dbuser} --database=${database} -p

    splitline
    info "Create wfb container ${container}"
    docker run --detach --interactive --network ${network} --publish=${wfbport}:${wfbport}/tcp --name=${container} ${image}
    docker container logs -f ${container} &
}

function stop {
    info "Stop containers named ${container} & ${dbcontainer}"
    docker stop ${container} ${dbcontainer}
}

function start {
    info "Start container named ${dbcontainer} & ${container}"
    docker start ${dbcontainer} ${container}
    docker container logs -f ${container} &
}

function copy {
    stop
    info "Copy $1 container named ${container}"
    docker cp $1 ${container}:/usr/app
    start
}

function execute {
    docker exec -it ${container} $*
}

echo "Parameter : ${parameters} "

parsedocker ${parameters} --sqlbefore "${sourcedir}/wfb0.docker.sql" --sqlafter "${sourcedir}/wfb3-TestAccount.sql" --sqlafter "${sourcedir}/wfb9.sql" --mariadbsocketpath ""

${command}