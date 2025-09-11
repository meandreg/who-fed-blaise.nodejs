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

echo ${payload} | jq
curl -X POST "${url}" -d "${payload}" | jq
echo "\n---------- E N D ----------"
