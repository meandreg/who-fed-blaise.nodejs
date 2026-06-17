set -x
echo wfbuser=$wfbuser
./mariadb.sh start 
sleep 5
su ${wfbuser} -c "./wfb.sh start"