//const APP_FEEDING='feeding'
//const APP_NOTIFICATION='notification'

//const { CloudantV1 } = require('@ibm-cloud/cloudant');
//const { equal } = require('node:assert')
const { clear } = require('node:console');
const HTTP = require('node:http');
const URL = require('node:url');
const Labels = require('./Labels.js').Labels; 
const Logger = require('./Logger.js').Logger; 
const Response = require('./Response.js').default.Response; 
const Function = require('./Function.js').Function; 
//const RegisterNotifications = require('./RegisterNotifications.js').RegisterNotifications; 
const Feeding = require('./Feeding.js').Feeding; 

class WhoFedBlaise {

	static logger = new Logger(Labels.LOGLEVEL_WARNING,"WHO-FED-BLAISE")

	static end(data, response) {
		WhoFedBlaise.logger.setMethod('end',data,response)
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
				//fnctn.setLogger()
				//fnctn.setLogLevel(WhoFedBlaise.logger)
				thread = Feeding.newInstance(fnctn)
				//WhoFedBlaise.end(fnctn,response)
			} catch(error) {
				WhoFedBlaise.logger.error(error)
				WhoFedBlaise.end(error,response)
			}
			
			if(thread != null) {
				thread.then(result => {
					WhoFedBlaise.end(result,response)
				}).catch(error => {
					WhoFedBlaise.end(error,response)
				})
			}
		}).listen(8080);
	}
}

WhoFedBlaise.createServer()

