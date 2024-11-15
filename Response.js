//import { Logger } from './Logger.js';  

class Response {

	static RETURNCODE_UNSET=-1
	static RETURNCODE_SUCCESS=0
	static RETURNCODE_WARNING=4
	static RETURNCODE_ERROR=8

	static concatenate(messages) {
        var message = ""
        messages.forEach(element => {
            if(typeof element === 'object') {
                delete element.logger
                message = message+JSON.stringify(element).replaceAll('"',"'")+' '
            } else message = message+element+' '
        });
        return message
    }

	static newSuccess(...message) {
		const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_SUCCESS,_message)
		return _response
	}

	static newWarning(...messages) {
		const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_WARNING,_message)
		return _response
	}

	static newError(...messages) {
		const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_ERROR,_message)
		return _response
	}

	constructor(returncode,message) {
		this.returncode = returncode
		this.message = message
	}

	toString() {
		return "{returncode: "+this.returncode+", message: "+this.message+"}"
	}
}
/*
const Labels = require('./Labels.js').Labels; 
const l = new Logger(Labels.LOGLEVEL_INFO,'logger')
l.info('Information')
Response.newSuccess(l,'Success')
Response.newWarning(l,'Avertissement','notification')
Response.newError(l,'error')
*/
export default {Response};