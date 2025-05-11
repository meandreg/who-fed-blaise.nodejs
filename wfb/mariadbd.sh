set -x
echo "S T A R T   M A R I A D B" 
cd /var/lib/mysql
/usr/sbin/mariadbd --user=mysql --socket=/var/lib/mysql/mysql.sock --pid-file=/var/lib/mysql/mysql.pid --init_file=/var/lib/mysql/wfbdb.sql &
cd -

sleep 2

echo "S T A R T   S E R V E R . J S"
su - wfb --command ". ./docker-wfb.env; node server.js"
