import {Response} from './Response.mjs';
import {Labels} from './Labels.mjs';
import {Logger} from './Logger.mjs';
import {Function} from './Function.mjs';
import {Feeding} from './Feeding.mjs';

import * as HTTP from 'node:http';
import * as URL from 'node:url';


class WhoFedBlaise {

	static logger = new Logger(Labels.LOGLEVEL_WARNING,"WHO-FED-BLAISE")

	static end(data, response) {
		WhoFedBlaise.logger.setMethod('end',data)
		const message = JSON.stringify(data)
		WhoFedBlaise.logger.info("Write data to response:",message)
		response.write(message);	
		WhoFedBlaise.logger.debug("End")
		response.end();
	}

	static createServer() {
		WhoFedBlaise.logger.setMethod('createServer')
		
		HTTP.createServer(function (request, response) {

			var thread = null
			var fnctn = null

			try {
				response.writeHead(200, {'Content-Type': 'application/json'});
				if(request.url==='/favicon.ico') {
					const error = Response.newError('Invalid url:',request.url)
					WhoFedBlaise.logger.error(error.message)
					throw error
				}
				WhoFedBlaise.logger.info('URL ',request.url)
				fnctn = new Function(request.url)
				WhoFedBlaise.logger.debug(fnctn.parameters)
				const feeding = new Feeding(fnctn)
				feeding.getFeeds().then((result) => {
					WhoFedBlaise.end(result,response)
				})
			} catch(error) {
				WhoFedBlaise.logger.error(error)
				WhoFedBlaise.end(error,response)
			}
		}).listen(8080);
	}
}

WhoFedBlaise.createServer()

