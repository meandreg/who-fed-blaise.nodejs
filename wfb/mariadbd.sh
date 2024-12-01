set -x

cd /var/lib/mysql

/usr/sbin/mariadbd --user=mysql --socket=/var/lib/mysql/mysql.sock --pid-file=/var/lib/mysql/mysql.pid --init_file=/var/lib/mysql/wfbdb.sql &

sleep 2

cd -

su - wfb -c "node server.js"
