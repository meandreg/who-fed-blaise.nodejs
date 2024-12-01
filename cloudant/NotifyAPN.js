const HTTP = require('node:http');
const URL = require('node:url');
const Labels = require('./Labels.js').Labels; 
const Defaults = require('./Defaults.js').Defaults; 
const Logger = require('./Logger.js').Logger; 
//const Response = require('./Response.js').Response; 
//const Function = require('./Function.js').Function; 
var apn = require('apn');
const Feeding = require('./Feeding.js');

class NotifyAPN {

	static logger = new Logger(Labels.LOGLEVEL_DEBUG,'NotifyAPN')
	
	static provider = new apn.Provider({
		token: {
		  key: Defaults.APN_KEY,
		  keyId: Defaults.APN_KEYID,
		  teamId: Defaults.APN_TEAMID
		},
		production: Defaults.APN_PRODUCTION
	  });
	
	constructor(feeding) {
		NotifyAPN.logger.setMethod('constructor')
		NotifyAPN.logger.debug('data:',feeding.data)
		this.feeding = feeding

		this.notification = new apn.Notification({alert:{}, badge: 1, sound: 1, topic: "eu.meandre.who-fed-blaise"});
		
		this.notification.title = this.feeding.petname+" has been fed"
		this.notification.body = `${this.feeding.petname} has been fed by ${this.feeding.feeder} at ${this.feeding.timestamp} with ${this.feeding.portion} portion.`;
		NotifyAPN.logger.debug('notification:',this.notification)
	}

	static send(feeding) {
		NotifyAPN.logger.setMethod('send',feeding)

		if(feeding[Labels.ACTION]===Labels.ACTION_ADD) {
			try {
				var notifyAPN = new NotifyAPN(feeding)
				notifyAPN.send()
			} catch(error) {
				NotifyAPN.logger.error("SEND ERROR : ",error)
			}
		} else {
			NotifyAPN.logger.debug('action is',feeding[Labels.ACTION])
		}
	}

	
	async send() {
		NotifyAPN.logger.setMethod("send")
		try {
			try {
				const response = await NotifyAPN.provider.send(this.notification, this.feeding.data.devicetokens);
				NotifyAPN.logger.debug("NOTIFICATION SUCESSFULLY SENT TO " + JSON.stringify(response.sent));
				NotifyAPN.logger.warn("NOTIFICATION FAILED FOR " + JSON.stringify(response.failed));
			} catch (error) {
				NotifyAPN.logger.warn("FAILED TO SEND NOTIFICATION " + JSON.stringify(error));
			}
		} finally {
			NotifyAPN.logger.debug("NOTIFICATION SEND FINALLY ");
			NotifyAPN.provider.shutdown();
		}
	}
}

module.exports = {NotifyAPN};

devicetokens = ["80d62edb1a77ed5c9036b2f22ec84543057c6dcc16601bcde89f1c0baf87a8aae0cb757c63c3286f055dbd03a5200d433ff32116f3d4d207de161812519d022f1b5cc17e804310fe2a515f44970c2667"]
NotifyAPN.send({folders:["feeding","add"], parameters:{}})


