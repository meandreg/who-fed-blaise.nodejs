<<<<<<< HEAD
#!/bin/zsh
set -x

command=get
hostname=wfb
port=80
timestamp=$(date +%Y-%m-%dT%H:%M:%S)
portion=1

. ./test.properties

function readparameters() {
    while [ $# -ne 0 ] 
    do
        param=$1
        shift
        case $param in
            "-a"|"--account")
                account=$1; shift
                echo "Account = $account"
                ;;
            "-c"|"--command")
                command=$1; shift
                echo "Command = $command"
                ;;
            "-f"|"--feeder")
                feeder=$1; shift
                echo "Feeder = $feeder"
                ;;
            "-h"|"--hostname")
                hostname=$1; shift
                echo "Hostname = $hostname"
                ;;
             "-p"|"--port")
                port=$1; shift
                echo "Port = $port"
                ;; 
             "-n"|"--name")
                name=$1; shift
                echo "Name = $name"
                ;; 
            "--set")
                set=$1; shift
                echo $*
                set $set
                ;; 
            "--token")
                token=$1; shift
                echo "token = $token"
                ;; 
            "-t/--timestamp")
                timestamp=$1; shift
                echo "timestamp = $timestamp"
                ;; 
            *)
                usage
                exit -1
                ;;
        esac
    done

    payload="\"account\":\"${account}\",\"feeder\":\"${feeder}\",\"petname\":\"${name}\",\"devicetoken\":\"${token}\""
    url="http://${hostname}:${port}/feeding"

    case $command in
        get)
            echo "---------- G E T ----------"
            payload="{\"action\":\"${command}\",${payload}}"
            ;;
        add)
            echo "---------- A D D ----------"
            payload="{\"action\":\"${command}\",\"timestamp\":\"${timestamp}\",${payload}}"
            ;;
        del)
            echo "---------- D E L ----------"
            payload="{\"action\":\"${command}\",\"timestamp\":\"${timestamp}\",${payload}}"
            ;;
        usage)
            usage
            exit 0
            ;;
        *)
            echo "---------- I N V A L I D   A C T I O N ----------"
            ;;
    esac
}

function usage() {
    echo "$0 [-a/--account ACCOUNT (${account})]
        [-f/--feeder FEEDER (${feeder})]
        [-h/--hostname HOSTNAME (${hostname})]
        [-p/--port SSH_PORT (${port})] 
        [-n/--name NAME (${name})] 
        [--set SET]
        [--token TOKEN (${token})]
        [-t/--timestamp TIMESTAMP (YYYY-MM-DDTHH:mm:SS) (${timestamp})]
        "
}

readparameters $*
=======
#!/bin/bash
set -x

sed '/êxport/!s/^/export /' test.properties >${TMPDIR}/env.sh
. ${TMPDIR}/env.sh
payload="\"account\":\"${TEST_ACCOUNT}\",\"feeder\":\"${TEST_FEEDER}\",\"petname\":\"${TEST_PETNAME}\",\"devicetoken\":\"${TEST_TOKEN}\""
url="http://${TEST_HOSTNAME}:${TEST_PORT}/feeding"
action=$1
timestamp=$2

case $action in
    get)
        echo "---------- G E T ----------"
        payload="{\"action\":\"${action}\",${payload}}"
        ;;
    add)
        echo "---------- A D D ----------"
        payload="{\"action\":\"${action}\",\"timestamp\":\"${timestamp}\",${payload}}"
        ;;
    del)
        echo "---------- D E L ----------"
        payload="{\"action\":\"${action}\",\"timestamp\":\"${timestamp}\",${payload}}"
        ;;
    *)
        echo "---------- I N V A L I D   A C T I O N ----------"
        ;;
esac
>>>>>>> f1a2b487d52946f9e0a86f9cf1ef9b7433e4a7ec

echo ${payload} | jq
curl -X POST "${url}" -d "${payload}" | jq
echo "\n---------- E N D ----------"
<<<<<<< HEAD


=======
>>>>>>> f1a2b487d52946f9e0a86f9cf1ef9b7433e4a7ec
