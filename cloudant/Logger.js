const Labels = require('./Labels.js').Labels; 

class Logger {
    
    static LEVELS = [Labels.LOGLEVEL_NONE
        ,Labels.LOGLEVEL_ERROR,Labels.LOGLEVEL_WARNING,Labels.LOGLEVEL_INFO,Labels.LOGLEVEL_DEBUG,Labels.LOGLEVEL_ALL]

    static LEVEL_NONE=Logger.LEVELS.indexOf(Labels.LOGLEVEL_NONE)
    static LEVEL_ERROR=Logger.LEVELS.indexOf(Labels.LOGLEVEL_ERROR)
    static LEVEL_WARNING=Logger.LEVELS.indexOf(Labels.LOGLEVEL_WARNING)
    static LEVEL_INFO=Logger.LEVELS.indexOf(Labels.LOGLEVEL_INFO)
    static LEVEL_DEBUG=Logger.LEVELS.indexOf(Labels.LOGLEVEL_DEBUG)
    static LEVEL_ALL=Logger.LEVELS.indexOf(Labels.LOGLEVEL_ALL)
    
    module = undefined
    method = undefined
    level = Logger.LEVEL_ERROR

    constructor(level,module,method) {
        //console.log("LOGGER "+name+".level = "+level)
        this.setModule(module)
        this.setMethod(method)
        this.setLevel(level)
        //console.log("LOGGER "+name+".level = "+this.level)
    }
    
    setLevel(level) {
        this.debug('set level to',level)
        const index = Logger.LEVELS.indexOf(level)
        if(index!=-1) this.level=index
    }
    
    setLevelFromFunction(fnct) {
        try {
			const loglevel = fnct.getParameter(Labels.LOGLEVEL)
			this.logger.setLevel(loglevel)
		} catch(error) {
			this.logger.debug('Default logger used')
		}
    }
    

    setModule(module) {
        if(module!=undefined) this.module = module
        this.debug('set module to',module)
    }
    
    setMethod(...parameters) {
        //console.log(parameters)
        this.method = parameters.shift()
        //console.log(parameters)
        if(this.level>=Logger.LEVEL_DEBUG) {
            //console.log(parameters)
            var comma = '('
            var message = ''
            if(parameters.length>0) {
                parameters.forEach(element => {
                    message = message + comma
                    if(element===undefined) {
                        message = message + 'undefined'
                    } else if(typeof element === 'object') {
                        message = message+JSON.stringify(element).replaceAll('"',"'")
                    } else message = message+element
                    comma = ','
                })
                message = message + ')'
            }
            this.debug(this.method,message)
        }
    }
    
    log(level,messages) {
        try {
            const timestamp = new Date().toISOString()
            const message = Logger.concatenate(messages)
            //console.log(timestamp+' '+Logger.LEVELS[level]+' '+message)
            var name = '[]'
            if(this.module!=undefined) {
                if(this.method!=undefined) {
                    name = '['+this.module+'.'+this.method+']'
                } else {
                    name = '['+this.module+']'
                }
            }
            console.log(timestamp+' '+Logger.LEVELS[level]+' '+name+' '+message)
        } catch(error) {
            console.log(timestamp+' '+Logger.LEVELS[level]+' '+name+' '+error.message)
        }
    }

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

    info(...messages) {
        if(this.level>=Logger.LEVEL_INFO) this.log(Logger.LEVEL_INFO,messages)
    }

    warn(...messages) {
        if(this.level>=Logger.LEVEL_WARNING) this.log(Logger.LEVEL_WARNING,messages)
    }

    error(...messages) {
        if(this.level>=Logger.LEVEL_ERROR) this.log(Logger.LEVEL_ERROR,messages)
    }

    debug(...messages) {
        if(this.level>=Logger.LEVEL_DEBUG) this.log(Logger.LEVEL_DEBUG,messages)
    }
}

/*
l = new Logger(Labels.LOGLEVEL_INFO)
l.info('information')
l = new Logger(Labels.LOGLEVEL_WARNING,'MODULE','METHOD')
l.warn('parameter','=','value')
*/
module.exports = {Logger};