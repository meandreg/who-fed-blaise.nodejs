import {Labels} from './Labels.mjs';
//import SimpleNodeLogger from 'simple-node-logger';
//const { createLogger, format, transports } = require('../');
import  *  as  winston  from  'winston';
import  'winston-daily-rotate-file';


export class Logger {

    logger = undefined
    module = undefined
    method = undefined
    label = undefined
    
    //static level = process.env.WFB_LOGLEVEL || 'error'
    static transports = Logger.initTransports()

    static initTransports() {
        const level = process.env.WFB_LOGLEVEL || 'error'
        console.log('WFB_LOGLEVEL = '+level)
        console.log('WFB_LOGTRANSPORT = '+process.env.WFB_LOGTRANSPORT)
        
        switch(process.env.WFB_LOGTRANSPORT) {
            case 'file':
                return [new winston.transports.DailyRotateFile({
                    level: level,
                    filename: process.env.WFB_LOGFILE,
                    datePattern: 'YYYY-MM-DD',
                    zippedArchive: true,
                    maxSize: '20m',
                    maxFiles: '2d'
                })]
            default:
                return [new winston.transports.Console({level: level})]
        } 
    }

    constructor(_module_,_method_) {
        //console.log('Logger.constructor('+_module_+','+_method_+')')
        this.setLabel(_module_,_method_)
        this.logger = winston.createLogger({
            format: winston.format.combine(
                //winston.format.colorize({ all: true }),
                winston.format.timestamp({
                  format: 'YYYY-MM-DD hh:mm:ss.SSS',
                }),
                winston.format((info) => {
                    const {
                        timestamp, level, message, ...meta
                    } = info;
                    const label = meta.label
                    delete meta.label
                    return {
                        timestamp, label, level, message, ...meta
                    };
                })(),
                //winston.format.json()
                winston.format.prettyPrint()
            ),
            transports: Logger.transports
          });
    }
    
    static setLevel(level) {
        Logger.transports.forEach((transport, index) => transport.level = level) 
    }
    
    static setDefaultLevel() {
        Logger.setLevel(process.env.WFB_LOGLEVEL)
    }

    setLabel(module,method) {
        //console.log('Logger.setLabel('+module+','+method+')')
        if ( typeof module !== 'undefined' && module !== null ) {
            this.module = module
            this.label = this.module 
            if ( typeof method !== 'undefined' && method !== null ) {
                this.method = method
                this.label = this.module + '.' + this.method
            }
        }
        //console.log('label ='+this.label)
    }

    setModule(module) {
        this.setLabel(module)
    }
    
    setMethod(method) {
        this.setLabel(this.module,method)
    }
    
    log(level,messages) {
        if(this.logger.levels[Logger.transports[0].level]>=this.logger.levels[level]) {
            const message = this.concatenate(messages)
            this.logger.log(level,message,{label: this.label})
        }
    }

    concatenate(messages) {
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
        this.log('info',messages)
    }

    warn(...messages) {
        this.log('warning',messages)
    }

    error(...messages) {
        this.log('error',messages)
    }

    debug(...messages) {
        this.log('debug',messages)
    }
}
/*
Logger.setLevel('debug')
var log1 = new Logger('TESTER')
var log2 = new Logger('TESTER','METHOD2');
log1.info("INFO MESSAGE 1")
log1.error("ERROR MESSAGE 1")
log1.debug('DEBUG MESSAGE')
log2.info('INFO MESSAGE 2')
Logger.setLevel('error')
log1.info('INFO MESSAGE 3','tagadad',{toto: 'DDF'})
log2.error("ERROR MESSAGE 1")
*/