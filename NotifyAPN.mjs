import * as HTTP from 'node:http';
import * as apn from 'apn';
import {Labels} from './Labels.mjs';
import {Logger} from './Logger.mjs';
import {Defaults} from './Defaults.mjs';
import {Response} from './Response.mjs';
import {Feeding} from './Feeding.mjs';


export class NotifyAPN {

	logger = new Logger('NotifyAPN')
	
	static sandbox = new apn.Provider({
		token: {
		  key: process.env.APN_KEY,
		  keyId: process.env.APN_KEYID,
		  teamId: process.env.APN_TEAMID
		},
		production: false,
		address: 'api.sandbox.push.apple.com'
	  });

	static production = new apn.Provider({
		token: {
		  key: process.env.APN_KEY,
		  keyId: process.env.APN_KEYID,
		  teamId: process.env.APN_TEAMID
		},
		production: true,
		address: 'api.push.apple.com'
	  });
	
	constructor(request) {
		this.logger.setMethod('constructor')
		this.logger.setLevel(request[Labels.LOGLEVEL])
		//NotifyAPN.logger.debug('data:',feeding.data)
	}
	
	async send(pet,tokens) {
		this.logger.setMethod("send");
		this.logger.debug('Send notifications',{'pet':pet, 'tokens':tokens});
		this.logger.debug('Send notifications',{'feedingrecords':pet[Labels.FEEDINGRECORDS]});
		const record = pet[Labels.FEEDINGRECORDS][0]
		var payload = {id: pet[Labels.ID]}
		this.logger.debug('payload: ',payload)
		var notification = new apn.Notification({
			alert:{}, 
			badge: 1, 
			sound: "chime.caf", 
			topic: "eu.meandre.who-fed-blaise"
		});
		notification.title = pet[Labels.NAME]+" has been fed"
		notification.body = `${pet[Labels.NAME]} has been fed by ${record[Labels.ALIAS]} at ${record[Labels.TIMESTAMP]} with ${record[Labels.PORTION]} portion.`;
		notification.payload = payload
		this.logger.debug('notification:',notification)
		this.sendToProvider(NotifyAPN.production, notification, tokens);
		this.sendToProvider(NotifyAPN.sandbox, notification, tokens);
	}

	async sendToProvider(provider, notification, tokens) {
		this.logger.setMethod("sendToProvider");
		this.logger.info('Send notifications to',{'provider':provider, 'notification':notification, 'tokens': tokens});
		try {
			var devices = []
			tokens.forEach((value, index, array) => {					
				this.logger.debug('ADD TO TOKENS',value);
				if (value.issimulator!=provider.production) {
					devices.push(value.token); 
				}
			});
			this.logger.debug('Send notifications to',devices);
			const response = await provider.send(notification, devices);
			this.logger.debug('Notification response',response);
		} catch (error) {
			//NotifyAPN.logger.warn("FAILED TO SEND NOTIFICATION " + JSON.stringify(error));
			const response = Response.newError(error)
			this.logger.warn(response.message)
		} finally {
			this.logger.debug('finally');
			provider.shutdown();
		}
	}
}