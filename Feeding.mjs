
import {Response} from './Response.mjs';
import {Labels} from './Labels.mjs';
import {Logger} from './Logger.mjs';
import {Defaults} from './Defaults.mjs';
import {Database} from './database.mjs';

import * as mariadb from 'mariadb';
import { NotifyAPN } from './NotifyAPN.mjs';

export class Feeding {

	static logger = new Logger('Feeding')

	/*static POOL = mariadb.createPool({
		host: process.env.MARIADB_HOST, 
		port: process.env.MARIADB_PORT,
		user: process.env.MARIADB_USER,
		password: process.env.MARIADB_PASSWORD,
		database: process.env.MARIADB_DATABASE,
		connectionLimit: 5
  	})*/

	fnctn = null
	version = Defaults.VERSION
	role = Labels.ROLE_NONE
	account = Defaults.ACCOUNT
	feeder = Defaults.ACCOUNT
	password = Defaults.PASSWORD
	pet = Defaults.PET
	devicetoken = ""
	recordnumber = parseFloat(Defaults.RECORDNUMBER)
	record = {"portion": parseFloat(Defaults.PORTION)}
	data = {}
	connection = null

	constructor(fnctn) {

		Feeding.logger.setMethod('constructor')

		this.fnctn = fnctn

		try {
			this.version = fnctn.getParameter(Labels.VERSION,Defaults.VERSION)
		} catch(error) {
			throw error
		}

		try {
			this.feeder = fnctn.getParameter(Labels.FEEDER,Defaults.FEEDER)
		} catch(error) {
			throw error
		}
		
		try {
			this.password = fnctn.getParameter(Labels.PASSWORD)
		} catch(error) {
			throw error
		}
		
		try {
			this.action = fnctn.getParameter(Labels.ACTION)
		} catch(error) {
			throw error
		}
				
		try {
			this.devicetoken = fnctn.getParameter(Labels.DEVICETOKEN)
		} catch(error) {
			throw error
		}
				
		this.recordnumber = fnctn.getParameter(Labels.RECORDNUMBER,Defaults.RECORDNUMBER)
	}

	async execute() {
		try {
			if (this.version==Defaults.VERSION) {
				switch(this.action) {
					case Labels.ACTION_V1GETFEEDERACCOUNTS:
						return this.v1GetFeederAccounts()
						break
					case Labels.ACTION_V1GETACCOUNTPETS:
						return this.v1GetAccountPets()
						break
					case Labels.ACTION_V1ADDFEED:
						return this.v1AddFeed()
						break
					case Labels.ACTION_V1DELFEED:
						return this.v1DelFeed()
						break
					case Labels.ACTION_V1GETFEEDS:
						return this.v1GetFeeds()
						break
					default:
						const response = Feeding.newError(this.action, this.devicetoken, this.feeder, "INVALID V1 ACTION")
						Feeding.logger.error(response.message)
						return response
				}
			} else {
				switch(this.action) {
					case Labels.ACTION_GETFEEDERPETS:
						return this.getFeederPets()
						break
					case Labels.ACTION_GETUPDATEDPET:
						return this.getUpdatedPet()
						break
					case Labels.ACTION_ADDFEEDINGRECORD:
						return this.addFeed()
						break
					case Labels.ACTION_DELFEEDINGRECORD:
						return this.deleteFeed()
						break
					case Labels.ACTION_GETFEEDINGRECORDS:
						return this.getFeeds()
						break
					default:
						const response = Feeding.newError(this.action, this.devicetoken, this.feeder, "INVALID ACTION")
						Feeding.logger.error(response.message)
						return response
				}
			}
		} catch(error) {
			throw error
		}
	}

	returnFeeds(action, devicetoken, feeder, label, rows) {
		Feeding.logger.setMethod('returnFeeds')
  		try {
			var response = Feeding.newSuccess(action ,devicetoken, feeder, 'Success')
			const pets=rows[0]
			console.log(pets)
			Feeding.logger.debug('PETS : ',pets);
			const pet=pets[0]
			Feeding.logger.debug('PET : ',pet);
			Feeding.logger.debug('FEEDS : ',rows[1]);
			response.data[Labels.PET] = {"feeder": pet.feeder, "alias": pet.alias, "role": pet.role, "id": pet.id, "name": pet.name, "account": pet.account, "race": pet.race, "type": pet.type}
			//response.data.pet[Labels.FEEDINGRECORDS] = rows[1]
			response.data.pet[label] = rows[1]
			if (rows.length>2) {
				if (rows[2].length>0) {
					const tokens=rows[2]
					NotifyAPN.send(pet,rows[1],tokens);
				}
			} 
			return response;
		} catch (err) {
			//console.log(err)
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}

	v1ReturnFeeds(action, devicetoken, feeder, label, rows) {
		Feeding.logger.setMethod('v1ReturnFeeds')
  		try {
			const response = {"records": rows[1]}
			Feeding.logger.debug('response : ',response);
			if (rows.length>2) {
				const pets=rows[0]
				Feeding.logger.debug('PETS : ',pets);
				const pet=pets[0]
				Feeding.logger.debug('PET : ',pet);
				if (rows[2].length>0) {
					const tokens=rows[2]
					NotifyAPN.send(pet, rows[1], tokens);
				}
			} 
			return response;
		} catch (err) {
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}

	async getFeeds() {
		Feeding.logger.setMethod('getFeeds')
  		try {
			const pet=this.fnctn.getParameter(Labels.PET)
			const sql = "CALL getfeeds(?,?,?,?,?)"
			const parameters = [this.devicetoken, this.feeder, this.password, pet, this.recordnumber]
			return await this.executeSql(this.action, this.devicetoken, this.feeder, sql, parameters, Labels.FEEDINGRECORDS, this.returnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}

	async v1GetFeeds() {
		Feeding.logger.setMethod('v1GetFeeds')
  		try {
			const account=this.fnctn.getParameter(Labels.ACCOUNT)
			const pet=this.fnctn.getParameter(Labels.PET)
			const sql = "CALL v1getfeeds(?,?,?,?,?)"
			const parameters = [this.devicetoken, account, this.feeder, pet, this.recordnumber]
			return await this.executeSql(this.action, this.devicetoken, this.feeder, sql ,parameters, Labels.V1FEEDS, this.v1ReturnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}
	
	async addFeed() {
		Feeding.logger.setMethod('addFeed')
  		try {
			const pet = this.fnctn.getParameter(Labels.PET)
			const portion=parseFloat(this.fnctn.getParameter(Labels.PORTION,Defaults.PORTION))
			const timestamp=this.fnctn.getParameter(Labels.TIMESTAMP).substring(0,19)
			const sql = "CALL addfeed(?,?,?,?,?,?,?)"
			const parameters = [this.devicetoken, this.feeder, this.password ,pet ,timestamp ,portion ,this.recordnumber]
			return await this.executeSql(this.action, this.devicetoken, this.feeder, sql, parameters, Labels.FEEDINGRECORDS, this.returnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}
	
	async v1AddFeed() {
		Feeding.logger.setMethod('v1AddFeed')
  		try {
			const account = this.fnctn.getParameter(Labels.ACCOUNT)
			const pet = this.fnctn.getParameter(Labels.PET)
			const portion=parseFloat(this.fnctn.getParameter(Labels.PORTION,Defaults.PORTION))
			const timestamp=this.fnctn.getParameter(Labels.TIMESTAMP).substring(0,19)
			const sql = "CALL v1addfeed(?,?,?,?,?,?,?)"
			const parameters = [this.devicetoken, account, this.feeder, pet, timestamp, portion, this.recordnumber]
			return await this.executeSql(this.action, this.devicetoken, this.feeder, sql, parameters, Labels.V1FEEDS, this.v1ReturnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}

	async deleteFeed() {
		Feeding.logger.setMethod('addFeed')
  		try {
			const pet = this.fnctn.getParameter(Labels.PET)
			const timestamp=this.fnctn.getParameter(Labels.TIMESTAMP).substring(0,19)
			const sql = "CALL delfeed(?,?,?,?,?,?)"
			const parameters = [this.devicetoken, this.feeder, this.password, pet, timestamp, this.recordnumber]
			return await this.executeSql(this.action, this.devicetoken, this.feeder, sql, parameters, Labels.FEEDINGRECORDS, this.returnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}

	async v1DelFeed() {
		Feeding.logger.setMethod('addFeed')
  		try {
			const account = this.fnctn.getParameter(Labels.ACCOUNT)
			const pet = this.fnctn.getParameter(Labels.PET)
			const timestamp=this.fnctn.getParameter(Labels.TIMESTAMP).substring(0,19)
			const sql = "CALL v1delfeed(?,?,?,?,?,?)"
			const parameters = [this.devicetoken, account, this.feeder, pet, timestamp, this.recordnumber]
			return await this.executeSql(this.action, this.devicetoken, this.feeder, sql, parameters, Labels.V1FEEDS, this.v1ReturnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}

	async getFeederPets() {
		Feeding.logger.setMethod('getFeederPets')
  		try {
			return await this.executeSql(this.action, this.devicetoken, this.feeder,'call getfeederpets(?,?)',[this.feeder, this.password],Labels.FEEDERPETS, this.returnResponse)
		} catch (err) {
			const response = Feeding.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			//this.connection.close()
			Feeding.logger.debug("finally")
  		}
	}

	/*returnFeederPets(action,devicetoken,feeder,rows) {
		Feeding.logger.setMethod('returnFeederPets')
		var response=Feeding.newSuccess(action,devicetoken,feeder,"Success")
		Feeding.logger.debug(response)
		response.data[Labels.FEEDERPETS] = rows[0];
		Feeding.logger.debug('RESPONSE : ',response);
		return response;
	}*/
	
	// V1 GET FEEDER ACCOUNTS

	async v1GetFeederAccounts() {
		Feeding.logger.setMethod('v1GetFeederAccounts')
  		try {
			const sql = "CALL v1getfeederaccounts(?)"
			const parameters = [this.feeder]
			return await this.executeSql(this.action, this.devicetoken, this.feeder, sql, parameters, Labels.V1FEEDERACCOUNTS, this.returnResponse)
		} catch (err) {
			const response = Feeding.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			//this.connection.close()
			Feeding.logger.debug("finally")
  		}
	}

	// V1 GET ACCOUNT PETS

	async v1GetAccountPets() {
		Feeding.logger.setMethod('v1GetAccountPets')
  		try {
			const account = this.fnctn.getParameter(Labels.ACCOUNT)
			const sql = "CALL v1getaccountpets(?)"
			const parameters = [account]
			return await this.executeSql(this.action, this.devicetoken, this.feeder, sql, parameters, Labels.V1ACCOUNTPETS, this.returnResponse)
		} catch (err) {
			const response = Feeding.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			//this.connection.close()
			Feeding.logger.debug("finally")
  		}
	}

	/*returnV1GetAccounts(action,devicetoken,feeder,rows) {
		Feeding.logger.setMethod('v1ReturnFeederPets')
		var response=Feeding.newSuccess(action,devicetoken,feeder,"Success")
		Feeding.logger.debug(response)
		response.data[Labels.FEEDERACCOUNTS] = rows[0];
		Feeding.logger.debug('RESPONSE : ',response);
		return response;
	}*/

	// GET UPDATED PET

	async getUpdatedPet() {
		Feeding.logger.setMethod('getUpdatedPet')
		try {
			const rows = await Database.pool.query('select getupdatedpet(?) as pet',[this.devicetoken])
			console.log(rows)
			var response=Feeding.newSuccess(this.action, this.devicetoken, this.feeder, "Success")
			Feeding.logger.debug(response)
			response.data[Labels.UPDATEDPET] = rows[0]
			Feeding.logger.debug('RESPONSE : ',response)
			return response;
		} catch (err) {
			throw err
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}

	async executeSql(action, devicetoken, feeder, sql, parameters, label, callback) {
		Feeding.logger.setMethod('executeSql')
		Feeding.logger.debug(parameters,'->',sql);
  		try {
			const rows = await Database.pool.query(sql,parameters);
			console.log(rows)
			return callback(action, devicetoken, feeder, label, rows);
		} catch (err) {
			throw err
  		} finally {
			Feeding.logger.debug("finally")
  		}
	}

	returnResponse(action, devicetoken, feeder, label, rows) {
		Feeding.logger.setMethod('v1ReturnFeederPets')
		var response=Feeding.newSuccess(action,devicetoken,feeder,"Success")
		Feeding.logger.debug(response)
		response.data[label] = rows[0];
		Feeding.logger.debug('RESPONSE : ',response);
		return response;
	}

	static getResponseHeader(action, devicetoken, feeder) {
		var header = {action: action, devicetoken: devicetoken}
		if(feeder!=Defaults.FEEDER) {
			header[Labels.FEEDER] = feeder
		} 
		Feeding.logger.debug(header)
		return header
	}

	static newSuccess(action, devicetoken, feeder, ...messages) {
		var response = Response.newSuccess(messages)
		response.data = Feeding.getResponseHeader(action, devicetoken, feeder)
		return response
	}

	static newWarning(action, devicetoken, feeder, ...messages) {
		var response = Response.newWarning(messages)
		response.data = Feeding.getResponseHeader(action, devicetoken, feeder)
		return response
	}

	static newError(action, devicetoken, feeder, ...messages) {
		var response = Response.newError(messages)
		response.data = Feeding.getResponseHeader(action, devicetoken, feeder)
		return response
	}

}
