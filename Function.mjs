
import {Response} from './Response.mjs';
import {Logger} from './Logger.mjs';
import {Labels} from './Labels.mjs';
import { getPriority } from 'node:os';

export class Function {

    static logger = new Logger('Function')
    body = {}

    constructor(url,body) {
        Function.logger.setMethod('constructor')

        this.body = body
    }

    getParameter(label,dflt) {
        Function.logger.setMethod('getParameter',label,dflt)

        return this.getProperty(label,dflt)
    }

    getProperty(label,dflt) {
        Function.logger.setMethod('getProperty',label,dflt)
        try {
            if(this.body.hasOwnProperty(label)) {
                const value = this.body[label]
                Function.logger.debug('body[',label,'] = ',value)
                return value
            } else if (dflt === undefined) {
                const response = Response.newWarning('body[',label,'] not set.')
                Function.logger.error(response.message, this.body)
                throw response
            } else {
                Function.logger.info('body[',label,'] not set. Return default:',dflt)
                return dflt
            }
        } catch(error) {
            Function.logger.error(error)
        }
    }

    toJson() {
        return {'body':body}
    }
}