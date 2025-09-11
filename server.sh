set -x
./mariadb.sh start 
sleep 5
su wfb -c "./wfb.sh start"