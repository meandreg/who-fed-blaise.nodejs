import * as HTTP from 'node:http';
import * as apn from 'apn';
import {Labels} from './Labels.mjs';
import {Logger} from './Logger.mjs';
import {Defaults} from './Defaults.mjs';
import {Response} from './Response.mjs';
import {Feeding} from './Feeding.mjs';


export class NotifyAPN {

	static logger = new Logger('NotifyAPN')
	
	static provider = new apn.Provider({
		token: {
		  key: process.env.APN_KEY,
		  keyId: process.env.APN_KEYID,
		  teamId: process.env.APN_TEAMID
		},
		production: process.env.APN_PRODUCTION,
		address: process.env.APN_ADDRESS
	  });
	
	constructor(feeding) {
		NotifyAPN.logger.setMethod('constructor')
		//NotifyAPN.logger.debug('data:',feeding.data)
		this.feeding = feeding

		this.notification = new apn.Notification({alert:{}, badge: 1, sound: "chime.caf", topic: "eu.meandre.who-fed-blaise"});
		
		this.notification.title = this.feeding.petname+" has been fed"
		this.notification.body = `${this.feeding.petname} has been fed by ${this.feeding.feeder} at ${this.feeding.timestamp} with ${this.feeding.portion} portion.`;
		NotifyAPN.logger.debug('notification:',this.notification)
	}

	/*static async send(feeding) {
		NotifyAPN.logger.setMethod('send',feeding)

		try {
			var notifyAPN = new NotifyAPN(feeding)
			notifyAPN.send()
			//await notifyAPN.send()
		} catch(error) {
			NotifyAPN.logger.error("SEND ERROR : ",error)			}
		}
	}*/

	
	static async send(pet,feeds,tokens) {
		NotifyAPN.logger.setMethod("send");
		NotifyAPN.logger.debug('Send notifications');
		try {
			var payload = {id: pet.id}
			NotifyAPN.logger.debug('payload: ',payload)
			var notification = new apn.Notification({
				alert:{}, 
				badge: 1, 
				sound: "chime.caf", 
				topic: "eu.meandre.who-fed-blaise"
			});
			notification.title = pet.name+" has been fed"
			notification.body = `${pet.name} has been fed by ${pet.alias} at ${feeds[0].timestamp} with ${feeds[0].portion} 
			portion.`;
			notification.payload = payload
			NotifyAPN.logger.info('notification:',notification)

			var devices = []
			tokens.forEach((value, index, array) => {					
				NotifyAPN.logger.debug('ADD TO TOKENS',value.token);
				devices.push(value.token); 
			});
			NotifyAPN.logger.debug('DEVICES',':',devices);
			NotifyAPN.logger.debug('PROVIDER',':',NotifyAPN.provider);
			const response = await NotifyAPN.provider.send(notification, devices);
			NotifyAPN.logger.debug('NOTIFICATION RESPONSE',response);
			NotifyAPN.logger.debug('NOTIFICATION SUCESSFULLY SENT TO',response.sent);
			NotifyAPN.logger.warn('NOTIFICATION FAILED FOR',response.failed);
		} catch (error) {
			//NotifyAPN.logger.warn("FAILED TO SEND NOTIFICATION " + JSON.stringify(error));
			const response = Response.newError(error)
			NotifyAPN.logger.warn(response.message)
		} finally {
			NotifyAPN.logger.debug('NOTIFICATION SEND FINALLY');
			NotifyAPN.provider.shutdown();
		}
	}
}