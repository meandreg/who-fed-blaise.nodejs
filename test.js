import * as mariadb from 'mariadb';

var conn = await mariadb.createConnection({
            host: 'wfbdevdb', port: 3306, user: 'wfbdev', password: 'Pa2sw0rd', database: 'wfbdev'
        });

var rows = await conn.query('call getfeederpets(?)',['clairedufour@free.fr']);

console.log(rows);
