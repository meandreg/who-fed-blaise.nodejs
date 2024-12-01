const { CloudantV1 } = require('@ibm-cloud/cloudant');
const { equal } = require('node:assert')
const HTTP = require('node:http');
const URL = require('node:url');
const Logger = require('./Logger.js').Logger; 
const Response = require('./Response.js').Response; 
const Function = require('./Function.js').Function; 
const Labels = require('./Labels.js').Labels; 
const Defaults = require('./Defaults.js').Defaults; 


class RegisterNotifications {

	static logger = new Logger("REGISTERNOTIFICATIONS",Labels.LOGLEVEL_INFO)
	static service = CloudantV1.newInstance({});

	database = Defaults.DATABASE
	petname = Defaults.PETNAME
	docext = Defaults.DOCEXT
	  
	constructor(fnctn) {
		if(fnctn.parameters[Labels.LOGLEVEL]!=undefined) 
			Feeding.logger.setLevel(fnctn.parameters[Labels.LOGLEVEL])
		RegisterNotifications.logger.info("CONSTRUCTOR")

		this.action = fnctn.folders[fnctn.folders.length-1]
		RegisterNotifications.logger.info('ACTION = '+this.action)
		
		if (fnctn.parameters[Labels.DATABASE]!=undefined)
			this.database = fnctn.parameters[Labels.DATABASE]
		RegisterNotifications.logger.info('DATABASE = '+this.database)
		if (fnctn.parameters[Labels.PETNAME]!=undefined)
			this.petname = fnctn.parameters[Labels.PETNAME]
		RegisterNotifications.logger.info('PETNAME = '+this.petname)
		if (fnctn.parameters[Labels.DOCEXT]!=undefined)
			this.docext = fnctn.parameters[Labels.DOCEXT]
		RegisterNotifications.logger.info('DOCEXT = '+this.docext)
	
		this.devicetoken = fnctn.parameters[Labels.DEVICETOKEN]
		RegisterNotifications.logger.info('DEVICETOKEN = '+this.devicetoken)
	}

	static newInstance(fnctn) {
		let object = new RegisterNotifications(fnctn)
		const next = object.postDocument.bind(object)
		return object.getDocument(next)
	}

	getDocument(next) {
		const docid = this.petname+'.'+this.docext
		RegisterNotifications.logger.info('GETDOCUMENT: '+this.database+'.'+docid+' ('+this.devicetoken+')');
		
		return	RegisterNotifications.service.getDocument({
			db: this.database,
			docId: docid
		}).then(document => {
			const data = document.result
			RegisterNotifications.logger.info('GETDOCUMENT: DATA '+JSON.stringify(data))
			return next(data.devicetokens)
		}).catch(error => {		
			console.error('GETDOCUMENT: ERROR '+error)
			return error;
		})
	}

	postDocument(data) {
		RegisterNotifications.logger.info("POSTDOCUMENT TO "+this.database+' ('+JSON.stringify(data)+')')
		
		try {
			const result = this.alreadyDone(data)
			data = this.apply(data)
		} catch(error) {
			console.error('POSTDOCUMENT: ERROR '+JSON.stringify(error))
			throw error
		}

		return RegisterNotifications.service.postDocument({
			db: this.database,
			document: data
  		}).then(response => {
			RegisterNotifications.logger.info("POSTDOCUMENT RESULT: "+JSON.stringify(response.result));
			const next = this.completed.bind(this)
			return this.getDocument(next)
  		}).catch(error => {
			console.error('POSTDOCUMENT: ERROR '+JSON.stringify(error))
			reject(error);
  		})
		
		//return Response.newSuccess("S U C C E S S")
	}

	apply(data) {
	
		RegisterNotifications.logger.info('APPLY DATA BEFORE : '+JSON.stringify(data))

		const found = data.devicetokens.indexOf(this.devicetoken)
		switch(this.action) {
			case Labels.ACTION_SUB:
				if(found==-1) {
					//this.initDeviceTokens(data) 
					data.devicetokens.push(this.devicetoken)
					RegisterNotifications.logger.info('APPLY : DEVICETOKEN '+this.devicetoken+' ADDED')
				} 
				break;
			case Labels.ACTION_UNS:
				if(found!=-1) {
					data.devicetokens.splice(found)
					RegisterNotifications.logger.info('APPLY : DEVICE TOKEN '+this.devicetoken+' REMOVED')
				}
				break;
		}

		RegisterNotifications.logger.info('APPLY DATA AFTER : '+JSON.stringify(data))
		return data
	}

	static checkAction(action) {
		switch(action) {
			case Labels.ACTION_SUB:
			case Labels.ACTION_UNS:
				break;
			default:
				throw Response.newError( "UNSUPPORTED ACTION : "+action)
		}
	}

	initDeviceTokens(document) {
		if(typeof document.devicetokens == 'undefined') {
			document.devicetokens = []
			RegisterNotifications.logger.info("APPLY ACTION: DEVICETOKENS ARRAY CREATED")
		}
	}

	alreadyDone(data) {

		RegisterNotifications.logger.info('ALREDADYDONE: DATA '+JSON.stringify(data))
		const found = data.devicetokens.indexOf(this.devicetoken)

		switch(this.action) {
			case Labels.ACTION_SUB:
				if(found!=-1) {
					throw Response.newWarning("DEVICETOKEN "+this.devicetoken+" SUBSCRIBED ALREADY TO APN NOTIFICATIONS FOR "+this.petname)
				} else {
					return Response.newSuccess("DEVICETOKEN "+this.devicetoken+" READY TO BE SUBSCRIBED TO APN NOTIFICATIONS FOR "+this.petname)
				}
				break;
			case Labels.ACTION_UNS:
				if(found==-1) {
					throw Response.newWarning("DEVICETOKEN "+this.devicetoken+" UNSUBSCRIBED ALREADY TO APN NOTIFICATIONS FOR "+this.petname)
				} else {
					return Response.newSuccess("DEVICETOKEN "+this.devicetoken+" READY TO BE UNSUBSCRIBED TO APN NOTIFICATIONS FOR "+this.petname)
				}
				break;
		}
	}

	completed(data) {

		RegisterNotifications.logger.info('COMPLETED: DATA '+JSON.stringify(data))

		const found = data.devicetokens.indexOf(this.devicetoken)

		switch(this.action) {
			case Labels.ACTION_SUB:
				if(found==-1) {
					throw Response.newError("FAILED TO ADD DEVICETOKEN "+this.devicetoken)
				} else {
					return Response.newSuccess("DEVICETOKEN "+this.devicetoken+" SUCCESSFULLY SUBSCRIBED TO APN NOTIFICATIONS FOR "+this.petname)
				}
				break;
			case Labels.ACTION_UNS:
				if(found!=-1) {
					throw Response.newError("FAILED TO REMOVE DEVICETOKEN "+this.devicetoken)
				} else {
					return Response.newSuccess("DEVICETOKEN "+this.devicetoken+" SUCCESSFULLY UNSUBSCRIBED TO APN NOTIFICATIONS FOR "+this.petname)
				}
				break;
			default	:
				throw Response.newError("INVALID ACTION "+this.action)
		}
	}
}

module.exports = {RegisterNotifications};