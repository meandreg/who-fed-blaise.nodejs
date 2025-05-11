const Logger = require('./Logger.js').Logger; 
const Response = require('./Response.js').default.Response; 
const Labels = require('./Labels.js').Labels; 

class Function {

    static logger = new Logger(Labels.LOGLEVEL_WARNING,'Function')
    folders = []
    parameters = {}

    constructor(url) {
        Function.logger.setMethod('constructor')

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
        Function.logger.info('parameters =',this.parameters)

        const _folders = foldersAndParameters[0].split('/')
        if(_folders[0]=='') _folders.shift()
        this.folders = _folders
        Function.logger.info('folders =',this.folders)
    }

    setLogLevel(logger) {
        Function.logger.setMethod('setLogLevel')

        try {
			const loglevel = this.getParameter(Labels.LOGLEVEL)
			logger.setLevel(loglevel)
		} catch(error) {
			Function.logger.debug('Default logger used')
		}
    }

    getLogLevel() {
        Function.logger.setMethod('getLogLevel')
        
        try {
			var loglevel = this.getParameter(Labels.LOGLEVEL)
            Function.logger.debug(Labels.LOGLEVEL,'=',loglevel)
			return loglevel
		} catch(error) {
			Function.logger.debug('Default logger used')
		}
    }

    getFolder(index,dflt) {
        Function.logger.setMethod('getFolder',index,dflt)
        
        try {
            if(0<=index && index<this.folders.length) {
                const value = this.folders[index]
                Function.logger.info('folders[',index,'] =',value)
                return value
            } else if (dflt === undefined) {
                const response = Response.newError('folders[',index,'] out of bounds')
                Function.logger.error(response.message)
                throw response
            } else {
                Function.logger.warn('folders[',index,'] out of bounds. Return default:',dflt)
                return dflt
            }
        } catch {
            Function.logger.error(error)
        }
    }

    getParameter(label,dflt) {
        Function.logger.setMethod('getParameter',label,dflt)
        try {
            if(this.parameters.hasOwnProperty(label)) {
                const value = this.parameters[label]
                Function.logger.info('parameters[',label,'] =',value)
                return value
            } else if (dflt === undefined) {
                const response = Response.newWarning('parameters[',label,'] not set.')
                Function.logger.error(response.message)
                throw response
            } else {
                Function.logger.warn('parameters[',label,'] not set. Return default:',dflt)
                return dflt
            }
        } catch(error) {
            Function.logger.error(error)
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