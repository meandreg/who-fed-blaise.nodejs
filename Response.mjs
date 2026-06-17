
export class Response {

	static RETURNCODE_UNSET=-1
	static RETURNCODE_SUCCESS=0
	static RETURNCODE_WARNING=4
	static RETURNCODE_ERROR=8

	static concatenate(messages) {
        var message = ""
        messages.forEach(element => {
            if(typeof element === 'string') {
				message = message+element+' '
			} else {
                delete element.logger
                message = message+JSON.stringify(element).replaceAll('"',"'")+' '
            }
        });
        return message
    }

	static newSuccess(...messages) {
		const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_SUCCESS, _message)
		return _response
	}

	static newWarning(...messages) {
		const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_WARNING, _message)
		return _response
	}

	static newError(...messages) {
		const _message = Response.concatenate(messages)
		const _response = new Response(Response.RETURNCODE_ERROR, _message)
		return _response
	}

	constructor(returncode, message) {
		this.returncode = returncode
		this.message = message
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

