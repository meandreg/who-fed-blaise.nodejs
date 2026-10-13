import { Labels } from "./Labels.mjs"

export class Response {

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

	static newSuccess(message, ...meta) {
		//const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_SUCCESS, message, meta)
		return _response
	}

	static newWarning(message, ...meta) {
		//const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_WARNING, message, meta)
		return _response
	}

	static newError(message, ...meta) {
		//const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_ERROR, message, meta)
		return _response
	}

	constructor(returncode, message, meta) {
		this[Labels.RETURNCODE] = returncode
		this[Labels.MESSAGE] = message
		if (meta.length!=undefined && meta.length>0) {
			this[Labels.MESSAGE] = message + Response.concatenate(meta)
		}
		this[Labels.DATA] = {}
	}

	toString() {
		message="{"
		if (this.feeder != null) {
			message=message+"feeder: "+this.feeder+", "
		} 
		if (this.action != null) {
			message=message+"action: "+this.action+", "
		} 
		message=message+"returncode: "+this.returncode+", message: "+this.message+"}"
		return
	}
}

