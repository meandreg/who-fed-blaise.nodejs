import {Response} from './Response.mjs';
import {Labels} from './Labels.mjs';
import {Logger} from './Logger.mjs';
import {Function} from './Function.mjs';
import {Feeding} from './Feeding.mjs';
import {Database} from './database.mjs';

import * as HTTP from 'node:http';
import * as HTTPS from 'node:https';
import * as fs from 'fs';
import * as URL from 'node:url';
import * as mariadb from 'mariadb';

class WhoFedBlaise {

	static logger = new Logger("WHO-FED-BLAISE")
	/*
	static options = {
		key: fs.readFileSync('wfb-key.pem'), 
		cert: fs.readFileSync('wfb-cert.pem')
	}
	*/
	static end(data, response) {
		WhoFedBlaise.logger.setMethod('end')
		const message = JSON.stringify(data)
		WhoFedBlaise.logger.debug("Write data to response: ",{'message':message})
		response.write(message);	
		WhoFedBlaise.logger.debug("End")
		response.end();
	}

	static createServer() {
		WhoFedBlaise.logger.setMethod('createServer')
	
		var database = new Database()
		database.test()

		HTTP.createServer(function (request, response) {

			//var thread = null
			var fnctn = null

			try {
				let body = [];
				request
  					.on('data', chunk => {
    					body.push(chunk);
  					})
  					.on('end', () => {
    					body = Buffer.concat(body).toString();
						WhoFedBlaise.logger.debug('New request body as string',body)
						WhoFedBlaise.logger.debug('BODY length ='+body.length)
						try {
							let jsonObject = JSON.parse(body)
							WhoFedBlaise.logger.info('New request body',jsonObject)
							response.writeHead(200, {'Content-Type': 'application/json'});
							if(request.url==='/favicon.ico') {
								const error = Response.newError('Invalid url',request.url)
								WhoFedBlaise.logger.error(error.message)
								throw error
							}
							WhoFedBlaise.logger.info('URL',request.url)
							fnctn = new Function(request.url, jsonObject)
							const feeding = new Feeding(fnctn)
							feeding.execute().then((result) => {
								WhoFedBlaise.end(result,response)
							})
						} catch(error) {
							WhoFedBlaise.logger.error('Failed to execute request',error)
							WhoFedBlaise.end(error,response)
						}
					});
			} catch(error) {
				WhoFedBlaise.logger.error('Failed to execute request',error)
				WhoFedBlaise.end(error,response)
			} finally {
				//Logger.setDefaultLevel()
			}
		}).listen(process.env.WFB_PORT);
	}
}

console.log('WFB_PORT = '+process.env.WFB_PORT)
console.log('WFB_LOGLEVEL = '+process.env.WFB_LOGLEVEL)
console.log('WFB_LOGTRANSPORT = '+process.env.WFB_LOGTRANSPORT)
console.log('MARIADB_HOME = '+process.env.MARIADB_HOME)
console.log('MARIADB_HOST = '+process.env.MARIADB_HOST)
console.log('MARIADB_PORT = '+process.env.MARIADB_PORT)
console.log('MARIADB_USER = '+process.env.MARIADB_USER)
console.log('MARIADB_PASSWORD = '+process.env.MARIADB_PASSWORD)
console.log('MARIADB_DATABASE = '+process.env.MARIADB_DATABASE)
console.log('MARIADB_SOCKETPATH = '+process.env.MARIADB_SOCKETPATH)
console.log('MARIADB_PIDFILE = '+process.env.MARIADB_PIDFILE)
var mariadb_url = 'mariadb://'+process.env.MARIADB_USER+':'+process.env.MARIADB_PASSWORD+'@'+process.env.MARIADB_HOST+':'+process.env.MARIADB_PORT+'/'+process.env.MARIADB_DATABASE
console.log('MARIADB_URL = '+mariadb_url)

WhoFedBlaise.createServer()
