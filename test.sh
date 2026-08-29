#!/bin/bash
#set -x

action=getfeeds
feeder="user@wfb.com"
password="abcd"
hostname=${hostname}
wfbport=${sshport}
timestamp=$(date +%Y-%m-%dT%H:%M:%S)
portion=1
recordnumber=3
version=2
token=TEST_DEVICE_TOKEN

. ./test.properties

function readparameters() {
    while [ $# -ne 0 ] 
    do
        param=$1
        shift
        case $param in
            "-a"|"--action")
                action=$1; shift
                echo "Action = $action"
                ;;
            "--account")
                account=$1; shift
                echo "Account = $account"
                ;;
            "-f"|"--feeder")
                feeder=$1; shift
                echo "Feeder = $feeder"
                ;;
            "-h"|"--hostname")
                hostname=$1; shift
                echo "Hostname = $hostname"
                ;;
             "--port")
                wfbport=$1; shift
                echo "Port = $wfbport"
                ;; 
            "-p"|"--pet")
                pet=$1; shift
                echo "Pet = $pet"
                ;; 
            "--password")
                password=$1; shift
                echo "Password = $password"
                ;; 
            "--set")
                set=$1; shift
                echo $*
                set $set
                ;; 
            "-r"|"--recordnumber")
                recordnumber=$1; shift
                echo "Record number = $recordnumber"
                ;; 
            "--token")
                token=$1; shift
                echo "token = $token"
                ;; 
            "-t"|"--timestamp")
                timestamp=$1; shift
                echo "timestamp = $timestamp"
                ;;
            "-v"|"--version")
                version=$1; shift
                echo "version = $version"
                ;; 
            *)
                usage
                exit -1
                ;;
        esac
    done

    payload="\"action\":\"${action}\",\"devicetoken\":\"${token}\""
    url="http://${hostname}:${wfbport}/feeding"

    case $action in
        getfeederpets)
            echo "---------- G E T   F E E D E R   P E T S ----------"
            payload="\"version\":\"${version}\",${payload},\"feeder\":\"${feeder}\",\"password\":\"${password}\""
            ;;
        getupdatedpet)
            echo "---------- G E T   U P D A T E D   P E T ----------"
            payload="\"version\":\"${version}\",${payload}"
            ;;
        addfeedingrecord|delfeedingrecord|getfeedingrecords)
            payload="\"version\":\"${version}\",${payload},\"feeder\":\"${feeder}\",\"password\":\"${password}\",\"pet\":\"${pet}\",\"recordnumber\":\"${recordnumber}\""
            [ "${action}" != "getfeedingrecord" ] && payload="${payload},\"timestamp\":\"${timestamp}\""
            [ "${action}" == "addfeedingrecord" ] && payload="${payload},\"portion\":\"${portion}\""
            ;;
        add|del|get)
            payload="${payload},\"account\":\"${account}\",\"feeder\":\"${feeder}\",\"password\":\"${password}\",\"pet\":\"${pet}\",\"recordnumber\":\"${recordnumber}\",\"devicetoken\":\"${token}\""
            [ "${action}" != "get" ] && payload="${payload},\"timestamp\":\"${timestamp}\""
            [ "${action}" == "add" ] && payload="${payload},\"portion\":\"${portion}\""
            ;;
        getaccounts)
            echo "---------- G E T   F E E D E R   A C C O U N T S ----------"
            payload="${payload},\"feeder\":\"${feeder}\""
            ;;
        getpets)
            echo "---------- G E T   A C C O U N T   P E T S ----------"
            payload="${payload},\"account\":\"${account}\""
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
    echo "$0 [-f/--feeder FEEDER (${feeder})]
        [-a/--action ACTION (${action})]
        [--account ACCOUNT (${account})]
        [-h/--hostname HOSTNAME (${hostname})]
        [--port SSH_PORT (${wfbport})] 
        [-p/--pet UUID] 
        [--set SET]
        [--token TOKEN (${token})]
        [-t/--timestamp TIMESTAMP (YYYY-MM-DDTHH:mm:SS) (${timestamp})]
        [-r/--recordnumber (3)]
        [-v/--version (${version})]
        "
}

readparameters $*

echo "{${payload}}" | jq
curl -X POST "${url}" -d "{${payload}}" | jq
echo "\n---------- E N D ----------"


