import {Logger} from './Logger.mjs';
import * as mariadb from 'mariadb';

export class Database {

    static logger = new Logger('Database')

    static  properties = {
        host: process.env.MARIADB_HOST, 
	    port: process.env.MARIADB_PORT,
	    user: process.env.MARIADB_USER,
	    password: process.env.MARIADB_PASSWORD,
	    database: process.env.MARIADB_DATABASE,
        socketPath: process.env.MARIADB_SOCKETPATH,
	    connectionLimit: 5
    };

    static pool = mariadb.createPool(Database.properties)

    constructor() {
        Database.logger.debug("init()")
    }

    async test() {
        Database.logger.setMethod('test')
		Database.logger.debug('start')
        try {
            const rows = await Database.pool.query('SELECT 1 AS VAL');
	        Database.logger.info(rows); //[ {val: 1}, meta: ... ]
        } catch (err) {
	        Database.logger.error(err);
            process.exit(-1)
        } finally {
	        Database.logger.debug("finally") ;
        }
    }

}