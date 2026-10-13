import {Labels} from './Labels.mjs';
//import SimpleNodeLogger from 'simple-node-logger';
//const { createLogger, format, transports } = require('../');
import  *  as  winston  from  'winston';
import  'winston-daily-rotate-file';
const { combine, timestamp, json, prettyPrint } = winston.format;

export class Logger {

    static LEVEL_GLOBAL='global'
    static LEVEL_FATAL='fatal'
    static LEVEL_ERROR='error'
    static LEVEL_WARNING='warning'
    static LEVEL_INFO='info'
    static LEVEL_DEBUG='debug'
    static LEVEL_ALL='all'
    
    static #INDEX_GLOBAL=-1
    static #INDEX_FATAL
    static #INDEX_ERROR
    static #INDEX_WARNING
    static #INDEX_INFO
    static #INDEX_DEBUG
    static #INDEX_ALL
    
    static #LEVELS=Logger.#INITLEVELS([Logger.LEVEL_FATAL, Logger.LEVEL_ERROR, Logger.LEVEL_WARNING, 
        Logger.LEVEL_INFO, Logger.LEVEL_DEBUG, Logger.LEVEL_ALL])

    static #LEVEL = Logger.LEVEL_ERROR
    static #INDEX = Logger.#INDEX_ERROR
    static #TRANSPORTS = Logger.#INITTRANSPORTS()
    static #LOGGER = Logger.#CREATELOGGER()

    #module=undefined
    #method=undefined
    #index=undefined
    #level=undefined
    #logger=undefined

    static #INITLEVELS(_levels_) {
        //console.log('#INITLEVELS('+_levels_+')')
        Logger.#INDEX_FATAL=_levels_.indexOf(Logger.LEVEL_FATAL)
        Logger.#INDEX_ERROR=_levels_.indexOf(Logger.LEVEL_ERROR)
        Logger.#INDEX_WARNING=_levels_.indexOf(Logger.LEVEL_WARNING)
        Logger.#INDEX_INFO=_levels_.indexOf(Logger.LEVEL_INFO)
        Logger.#INDEX_DEBUG=_levels_.indexOf(Logger.LEVEL_DEBUG)
        Logger.#INDEX_ALL=_levels_.indexOf(Logger.LEVEL_ALL)
    
        var levels = {}
        levels[Logger.LEVEL_FATAL]=Logger.#INDEX_FATAL
        //console.log('#INITLEVELS levels[LEVEL_FATAL] = '+levels[Logger.LEVEL_FATAL])
        levels[Logger.LEVEL_ERROR]=Logger.#INDEX_ERROR
        levels[Logger.LEVEL_WARNING]=Logger.#INDEX_WARNING
        levels[Logger.LEVEL_INFO]=Logger.#INDEX_INFO
        levels[Logger.LEVEL_DEBUG]=Logger.#INDEX_DEBUG
        levels[Logger.LEVEL_ALL]=Logger.#INDEX_ALL
        //console.log('#INITLEVELS levels[LEVEL_ALL] = '+levels[Logger.LEVEL_ALL])
        
        //console.log('#INITLEVELS levels = '+levels)
        return levels
    }

    static #INITTRANSPORTS() {
        switch(process.env.WFB_LOGTRANSPORT) {
            case 'file':
                return [new winston.transports.DailyRotateFile({
                    levels: Logger.#LEVELS,
                    level: Logger.LEVEL_ALL,
                    filename: process.env.WFB_LOGFILE,
                    datePattern: 'YYYY-MM-DD',
                    zippedArchive: true,
                    maxSize: '20m',
                    maxFiles: '2d'
                })]
            default:
                return [new winston.transports.Console({
                    levels: Logger.#LEVELS,
                    level: Logger.LEVEL_ALL
                })]
        } 
    }

    constructor(_module_, _level_) {
        //console.log('module: '+_module_+', level: '+_level_)
        this.#module=_module_
        if (_level_==null || _level_==undefined || _level_==Logger.LEVEL_GLOBAL) {
            this.setDefaultLevel() 
        } else {
            this.#level=_level_
            this.#index=Logger.#LEVELS[this.#level]
            this.#logger=Logger.#createlogger(this.#level)
        }
    }

    static #CREATELOGGER() {
        var level=process.env.WFB_LOGLEVEL || Logger.LEVEL_ERROR
        Logger.#LEVEL=level
        Logger.#INDEX=Logger.#LEVELS[level]
        return Logger.#createlogger(level)
    }
    
    static #createlogger(level) {
    
        const logger = winston.createLogger({
            levels: Logger.#LEVELS,
            level: level,
            format: combine(timestamp(), json(), prettyPrint()),
            transports: Logger.#TRANSPORTS
          });

          return logger
    }

    static setGlobalLevel(level) {
        const index=Logger.#LEVELS[level]
        if (index==Logger.#INDEX_GLOBAL) {
            Logger.#LOGGER.error('Cannot set Global Logger level to '+level+' ('+Logger.#INDEX_GLOBAL+')')
        } else if (index>Logger.#INDEX_GLOBAL) {
            Logger.#INDEX=index
            Logger.#LEVEL=level
            Logger.#LOGGER.level=level
            Logger.#LOGGER.debug('Set Global Logger level to '+Logger.#LEVEL+' ('+Logger.#INDEX+')')
        }
    }

    getLevel() {
        if (this.#index>Logger.#INDEX_GLOBAL) {
            return 
        } else if(this.#index==Logger.#INDEX_GLOBAL) {
            return Logger.#LEVELS[Logger.#INDEX]
        } else {
            return 'Unknown'
        }
    }
    
    setLevel(level) {
        if(level==Logger.LEVEL_GLOBAL) {
            this.setDefaultLevel()
            return
        }
        const index=Logger.#LEVELS[level]
        if (index==undefined) {
            this.setDefaultLevel()
        }  else if (index>Logger.#INDEX_GLOBAL) {
            this.#index=index
            this.#level=level
            this.#logger=Logger.#CREATELOGGER(this.#level)
        } 
    }
    
    setDefaultLevel() {
        this.#index=Logger.#INDEX_GLOBAL
        this.#level=Logger.LEVEL_GLOBAL
    }

    setMethod(_method_) {
        this.#method=_method_
    }
    
    unsetMethod() {
        delete this.#logger.defaultMeta['method']
    }
    
    #log(index, level, message, meta) {
        //console.log(this.string())
        meta.module=this.#module
        meta.method=this.#method
        //console.log(meta)
        if(this.#index==Logger.#INDEX_GLOBAL) {
            if(index<=Logger.#INDEX) {
                Logger.#LOGGER.log(level,message,meta)
            }
        } else{
            if(index<=this.#index) {
                this.#logger.log(level,message,meta)
            }
        }
    }

    #concatenate(messages) {
        var message = ""
        messages.forEach(element => {
            if(typeof element === 'object') {
                delete element.logger
                message = message+JSON.stringify(element).replaceAll('"',"'")+' '
            } else message = message+element+' '
        });
        return message
    }

    info(message, ...meta) {
        this.#log(Logger.#INDEX_INFO, Logger.LEVEL_INFO, message, meta)
    }

    warn(message, ...meta) {
        this.#log(Logger.#INDEX_WARNING, Logger.LEVEL_WARNING, message, meta)
    }

    error(message, ...meta) {
        this.#log(Logger.#INDEX_ERROR, Logger.LEVEL_ERROR, message, meta)
    }

    debug(message, ...meta) {
        this.#log(Logger.#INDEX_DEBUG, Logger.LEVEL_DEBUG, message, meta)
    }

    fatal(message, ...meta) {
        this.#log(Logger.#INDEX_FATAL, Logger.LEVEL_FATAL, message, meta)
    }

    string() {
        const global={'level': Logger.#LEVEL, 'index': Logger.#INDEX}
        const local={'level': this.#level, 'index': this.#index, 'logger': this.#logger.level, 'module': this.#module}
        return {'global': global, 'local': local}
    }
}

const logger=new Logger('LoggerTester',Logger.LEVEL_INFO)
logger.setMethod('local')
var meta={'level':'info'}
logger.error('ERROR...',meta)
logger.warn('WARNING...',meta)
logger.info('INFO...',meta)
logger.debug('DEBUG...',meta)

logger.setLevel(Logger.LEVEL_GLOBAL)
logger.setMethod('global')
meta={'level':'global'}
logger.error('ERROR...',meta)
logger.warn('WARNING...',meta)
logger.info('INFO...',meta)

//log1.test('Test #1')
//log1.setLevel('info')
//log1.test('Test #2')