const { CloudantV1 } = require('@ibm-cloud/cloudant');
//const { equal } = require('node:assert')
//const HTTP = require('node:http');
//const URL = require('node:url');
const Logger = require('./Logger.js').Logger; 
const Response = require('./Response.js').Response; 
//const Function = require('./Function.js').Function; 
const Labels = require('./Labels.js').Labels; 
const Defaults = require('./Defaults.js').Defaults; 
//const { RegisterNotifications } = require('./RegisterNotifications.js');
const { NotifyAPN } = require('./NotifyAPN.js');

class Feeding {
	static service = CloudantV1.newInstance({});

	static logger = new Logger(Labels.LOGLEVEL_WARNING,'Feeding')
	database = Defaults.DATABASE
	petname = Defaults.PETNAME
	previous = Defaults.PETNAME
	devicetoken = ""
	recordnumber = parseFloat(Defaults.RECORDNUMBER)
	record = {"portion": parseFloat(Defaults.PORTION)}
	data = {}
	//notification = RegisterNotifications({"action": Labels.ACTION_GET, "devicetoken": Labels.DEVICETOKEN})

	constructor(fnctn) {
		Feeding.logger.setMethod('constructor')
		try {
			const loglevel = fnctn.getParameter(Labels.LOGLEVEL)
			Feeding.logger.setLevel(loglevel)
		} catch(error) {
			Feeding.logger.warn('Default logger used')
		}
		//Feeding.logger.setLevelFromFunction(fnctn)

		try {
			this.action = fnctn.getFolder(fnctn.folders.length-1)
		} catch(error) {
			throw error
		}
		
		this.database = fnctn.getParameter(Labels.DATABASE,Defaults.DATABASE)
		this.petname = fnctn.getParameter(Labels.PETNAME,Defaults.PETNAME)
		this.recordnumber = parseFloat(fnctn.getParameter(Labels.RECORDNUMBER,Defaults.RECORDNUMBER))
		this.devicetoken = fnctn.getParameter(Labels.DEVICETOKEN)

		switch(this.action) {
			case Labels.ACTION_GET:
				break
			case Labels.ACTION_ADD:
				this.record.feeder=fnctn.getParameter(Labels.FEEDER,Defaults.FEEDER)
				this.record.timestamp=fnctn.getParameter(Labels.TIMESTAMP)
				this.record.portion=parseFloat(fnctn.getParameter(Labels.PORTION,Defaults.PORTION))
				break
			case Labels.ACTION_DEL:
				this.record.timestamp=fnctn.getParameter(Labels.TIMESTAMP)
				break
			default:
				const response = Response.newError("INVALID ACTION ",this.action)
				Feeding.logger.error(response.message)
				throw response
		}
	}

	static newInstance(fnctn) {
		try {
			const object = new Feeding(fnctn)
			var next = object.postDocument.bind(object)
			return object.getDocument(next)
		} catch(error) {
			throw error
		}
	}

	getDocument(next) {
		Feeding.logger.setMethod('getDocument')
		Feeding.logger.info('Get document',this.database,'.',this.petname,'(',this.recordnumber,')');
	
		return Feeding.service.getDocument({
			db: this.database,
			docId: this.petname
		}).then(document => {
			Feeding.logger.debug('Got document',document);
			this.data = document.result
			Feeding.logger.debug('Got data',this.data);
			
			var found = this.data[Labels.DEVICETOKENS].indexOf(this.devicetoken)
			Feeding.logger.debug('Device token index',found);
			if(found==-1) {
				this.data[Labels.DEVICETOKENS].push(this.devicetoken)
				Feeding.logger.debug('Add device token to document');
			} else if(this.action==Labels.ACTION_GET) {
				next = this.sort.bind(this)
				Feeding.logger.debug('No need to update device token list');
			}
			Feeding.logger.debug('Execute ',next);
			return next()
   		}).catch(error => {
			Feeding.logger.error(error)
    		return error
		})
	}

	sort() {
		Feeding.logger.setMethod('sort()')
		Feeding.logger.debug('sort data',this.data)
		
		/*try {
			let feeding = this
			Feeding.logger.debug('send to APN',feeding)
			//NotifyAPN.send(feeding)
			Feeding.logger.debug('sent to APN',feeding)
		} catch(error) {
			throw error
		}*/
		NotifyAPN.send(this)
		
		try { 
			this.data.records.sort((r1,r2) => {
				return -r1.timestamp.localeCompare(r2.timestamp)})
			this.data.records.splice(this.recordnumber)
			delete this.data[Labels.DEVICETOKENS]
			Feeding.logger.debug('Sorted data',this.data)  
			return this.data
		} catch(error) {
			const response = Response.newError('Failed to sort:',error)
			Feeding.logger.error(response.message)
			throw response
		}
	}

	postDocument() {
		Feeding.logger.setMethod('postDocument()')
		Feeding.logger.info("Post document: ",this.action,'TO',this.database+'.'+this.petname,'=',this.record);

		this.applyAction()
	
		return Feeding.service.postDocument({
  			db: this.database,
  			document: this.data
		}).then(response => {
  			Feeding.logger.info("Result: ",response.status);
  			return this.sort()
		}).catch(error => {
			reject(Response.newError(logger,error));
		})
	}

	applyAction() {
		Feeding.logger.setMethod('applyAction')
		Feeding.logger.info('Apply action',this.action)

		switch(this.action) {
			case Labels.ACTION_GET:
				Feeding.logger.debug('Do nothing')
				break;
			case Labels.ACTION_ADD:
				this.data.records.unshift(this.record)
				Feeding.logger.info("Added record:",this.record)
				break;
			case Labels.ACTION_DEL:
				for( let i=0; i<this.data.records.length; i++) {
					if(this.record.timestamp.localeCompare(this.data.records[i].timestamp)==0) {
						this.data.records.splice(i--,1)
					}
				}
				Feeding.logger.info('Deleted timestamp:',this.record.timestamp)
				break;
			default:
				Feeding.logger.warn('Unidentified action',this.action)
		}
		Feeding.logger.debug("Result:",this.data)
	}
}

module.exports = {Feeding};
