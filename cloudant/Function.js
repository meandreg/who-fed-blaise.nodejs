const Logger = require('./Logger.js').Logger; 
const Response = require('./Response.js').default.Response; 
const Labels = require('./Labels.js').Labels; 

class Function {

    logger = new Logger(Labels.LOGLEVEL_WARNING,'Function')
    folders = []
    parameters = {}

    constructor(url) {
        this.logger.setMethod('constructor')

        const foldersAndParameters = url.split('?')
        const _parameters={}
        if(foldersAndParameters.length>1) {
            const setters = foldersAndParameters[1].split('&')
            setters.forEach(setter => {
                const keyValuePair = setter.split('=')
                _parameters[keyValuePair[0]]=keyValuePair[1]
            })
        }
        this.parameters = _parameters
        this.logger.info('parameters =',this.parameters)

        const _folders = foldersAndParameters[0].split('/')
        if(_folders[0]=='') _folders.shift()
        this.folders = _folders
        this.logger.info('folders =',this.folders)
    }

    setLogger() {
        this.logger.setMethod('setLogger')

        try {
			const loglevel = this.getParameter(Labels.LOGLEVEL,undefined,_logger)
			this.logger = new Logger(loglevel,'function')
		} catch(error) {
			this.logger.debug('Default logger used')
		}
    }

    setLogLevel(logger) {
        this.logger.setMethod('setLogLevel')

        try {
			const loglevel = this.getParameter(Labels.LOGLEVEL)
			logger.setLevel(loglevel)
		} catch(error) {
			this.logger.debug('Default logger used')
		}
    }

    getLogLevel() {
        this.logger.setMethod('getLogLevel')
        
        try {
			var loglevel = this.getParameter(Labels.LOGLEVEL)
            this.logger.debug(Labels.LOGLEVEL,'=',loglevel)
			return loglevel
		} catch(error) {
			this.logger.debug('Default logger used')
		}
    }

    getFolder(index,dflt) {
        this.logger.setMethod('getFolder',index,dflt)
        
        try {
            if(0<=index && index<this.folders.length) {
                const value = this.folders[index]
                this.logger.info('folders[',index,'] =',value)
                return value
            } else if (dflt === undefined) {
                const response = Response.newError('folders[',index,'] out of bounds')
                this.logger.error(response.message)
                throw response
            } else {
                this.logger.warn('folders[',index,'] out of bounds. Return default:',dflt)
                return dflt
            }
        } catch {
            this.logger.error(error)
        }
    }

    getParameter(label,dflt) {
        this.logger.setMethod('getParameter',label,dflt)
        try {
            if(this.parameters.hasOwnProperty(label)) {
                const value = this.parameters[label]
                this.logger.info('parameters[',label,'] =',value)
                return value
            } else if (dflt === undefined) {
                const response = Response.newWarning('parameters[',label,'] not set.')
                this.logger.error(response.message)
                throw response
            } else {
                this.logger.warn('parameters[',label,'] not set. Return default:',dflt)
                return dflt
            }
        } catch(error) {
            this.logger.error(error)
        }
        /*
        if (this.parameters[label]==undefined) {
            if (dflt!=undefined) {
                value = dflt 
                _logger.warn(this,'parameters[',label,'] not set. Return default:',value)
            } else {
                throw Response.newWarning(_logger,this,'parameters[',label,'] not set.')
            } 
        } else {
            value = this.parameters[label]
        }   
        _logger.info(label,'=',value)
        return value
        */
    }

    toJson() {
        return {'folders':this.folders, 'parameters':this.parameters}
    }
}

/*
//const o = new Function("http://meandre.eu/who-fed-blaise/get?param1=toto&param2=tutu")
const o = new Function("/notification/get?param1=toto&param2=tutu")
//const o = new URL("http://meandre.eu")
//const o = new URL("http://meandre.eu")
console.log(o.folders)
console.log(o.parameters)

o.getParameter('param1')
const l = new Logger('TEST',Labels.LOGLEVEL_WARNING)
o.getParameter('param2','')
o.getParameter('param3','titi',l)
try {
    o.getParameter('param4')
} catch(error) {
    l.error(JSON.stringify(error))
}

o.getFolder(0,'DEFAULT',l)
o.getFolder(1,'DEFAULT',l)
o.getFolder(2,'DEFAULT',l)
*/

module.exports = {Function};