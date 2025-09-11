const mariadb = require('mariadb');

const connection = mariadb.createConnection({
  host: 'localhost', 
  port: 3306,
  user:'wfb', 
  password: '`who-fed-blaise`',
  socketPath: '/var/lib/mysql/mysql.sock'
})
  .then(conn => {
          console.log("NODE CONNECTED" + conn.threadId);
  })
  .catch(err => {
          console.log("NODE CONNECTION ERROR " + err);
  });

