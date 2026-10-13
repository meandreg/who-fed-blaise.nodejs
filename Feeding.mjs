
import {Response} from './Response.mjs';
import {Labels} from './Labels.mjs';
import {Logger} from './Logger.mjs';
import {Defaults} from './Defaults.mjs';
import {Database} from './database.mjs';

import * as mariadb from 'mariadb';
import { NotifyAPN } from './NotifyAPN.mjs';

export class Feeding {

	logger = undefined
	fnctn = null
	request = {}
	data = {}
	connection = null

	constructor(fnctn) {

		this.fnctn = fnctn

		try {
			const loglevel = fnctn.getParameter(Labels.LOGLEVEL)
			this.request[Labels.LOGLEVEL] = loglevel
			this.logger = new Logger(Feeding.name,loglevel)
		} catch(error) {
			this.logger = new Logger(Feeding.name)
		}

		this.logger.setMethod('constructor')

		try {
			this.request[Labels.VERSION] = fnctn.getParameter(Labels.VERSION,Defaults.VERSION)
		} catch(error) {
			throw error
		}

		try {
			this.request[Labels.HOSTNAME] = fnctn.getParameter(Labels.HOSTNAME)
		} catch(error) {
			throw error
		}
		
		try {
			this.request[Labels.PORT] = fnctn.getParameter(Labels.PORT)
		} catch(error) {
			throw error
		}
		
		try {
			this.request[Labels.ISSIMULATOR] = fnctn.getParameter(Labels.ISSIMULATOR)
		} catch(error) {
			throw error
		}
		
		try {
			this.request[Labels.FEEDER] = fnctn.getParameter(Labels.FEEDER)
		} catch(error) {
			throw error
		}
		
		try {
			this.request[Labels.PASSWORD] = fnctn.getParameter(Labels.PASSWORD)
		} catch(error) {
			throw error
		}
		
		try {
			this.request[Labels.ACTION] = fnctn.getParameter(Labels.ACTION)
		} catch(error) {
			throw error
		}
				
		try {
			this.request[Labels.DEVICETOKEN] = fnctn.getParameter(Labels.DEVICETOKEN)
		} catch(error) {
			throw error
		}
		
		try {
			this.request[Labels.PET] = fnctn.getParameter(Labels.PET)
		} catch(error) {
			this.logger.warning("Parameter is not set",{'label': Labels.PET})
		}

		try {
			this.request[Labels.RECORDNUMBER] = fnctn.getParameter(Labels.RECORDNUMBER,Defaults.RECORDNUMBER)
		} catch(error) {
			throw error
		}

		this.logger.debug("Feeding request",this.request)
	}

	issimulator() {
		var issimulator = 0
		if (this.request[Labels.ISSIMULATOR]) {issimulator=1} 
		return issimulator
	}
			

	async execute() {
		try {
			if (this[Labels.REQUEST][Labels.VERSION]==Defaults.VERSION) {
				switch(this[Labels.REQUEST][Labels.ACTION]) {
					case Labels.ACTION_GETLASTUPDATED:
						return this.getLastUpdated()
						break
					case Labels.ACTION_GETFEEDERPETS:
						return this.getFeederPets()
						break
					case Labels.ACTION_GETFEEDINGRECORDS:
						return this.getFeeds()
						break
					case Labels.ACTION_ADDFEEDINGRECORD:
						return this.addFeed()
						break
					case Labels.ACTION_DELFEEDINGRECORD:
						return this.deleteFeed()
						break
					default:
						const response = Feeding.newError(this.request, "INVALID ACTION")
						this.logger.error(response[Labels.MESSAGE])
						return response
				}
			}
		} catch(error) {
			throw error
		}
	}

	static feeder(row) {
		var feeder = {}
		feeder[Labels.ID] = row[Labels.ID]
		feeder[Labels.EMAIL] = row[Labels.EMAIL]
		feeder[Labels.NAME] = row[Labels.NAME]
		feeder[Labels.ALIAS] = row[Labels.ALIAS]
		feeder[Labels.ROLE] = row[Labels.ROLE]
		return feeder
	}

	static pet(row) {
		var pet = {}
		pet[Labels.ID] = row[Labels.ID]
		pet[Labels.NAME] = row[Labels.NAME]
		pet[Labels.RACE] = row[Labels.RACE]
		pet[Labels.TYPE] = row[Labels.TYPE]
		pet[Labels.ROLE] = row[Labels.ROLE]
		return pet
	}

	static account(row) {
		var account = {}
		account[Labels.ID] = row[Labels.ACCOUNT+Labels.ID]
		account[Labels.NAME] = row[Labels.ACCOUNT+Labels.NAME]
		account[Labels.ALIAS] = row[Labels.ACCOUNT+Labels.ALIAS]
		account[Labels.ROLE] = row[Labels.ACCOUNT+Labels.ROLE]
		return account
	}

	returnFeeds(logger, request, rows) {
		logger.setMethod('returnFeeds')
		var response = Feeding.newSuccess(request, 'Success')
  		try {
			if (rows.length>0 && rows[0].length>0) {
				let row = rows[0][0]
				response[Labels.DATA][Labels.FEEDER] = Feeding.feeder(row)
			} else {
				logger.error('Returned rows :',rows)
				return Feeding.newError(request, 'No feeder data returned')
			} 
			
			if (rows.length>1 && rows[1].length>0) {
				let row = rows[1][0]
				response[Labels.DATA][Labels.PETS] = [Feeding.pet(row)]
				response[Labels.DATA][Labels.PETS][0][Labels.ACCOUNT] = Feeding.account(row)
				logger.debug('RESPONSE WITH PETS: ',response);
			} else {
				logger.error('Returned rows :',rows)
				return Feeding.newError(request, 'No pet data returned')
			} 

			if (rows.length>2) {
				response[Labels.DATA][Labels.PETS][0][Labels.FEEDINGRECORDS] = rows[2]
				logger.debug('RESPONSE WITH FEEDING RECORDS: ',response);
			} else {
				logger.error('Returned rows :',rows)
				return Feeding.newError(request, 'No pet feeding data returned')
			}
			
			if (rows.length>3 && rows[3].length>0 && rows[2].length>0 ) {
				const tokens = rows[3]
				const pet = response[Labels.DATA][Labels.PETS][0]
				const apn = new NotifyAPN(request)
				apn.send(pet,tokens);
			} else {
				logger.warn('No token to notify : ',rows)
			}

			logger.debug('Response is : ', response)
			return response;
		} catch (err) {
			const response = Response.newError(request,err)
			logger.error(response.message)
			return response
  		} finally {
			logger.debug("finally")
  		}
	}

	async getFeeds() {
		this.logger.setMethod('getFeeds')
  		try {
			const sql = "CALL getfeeds(?,?,?,?,?,?)"
			const parameters = [this.request[Labels.DEVICETOKEN], this.issimulator(), 
				this.request[Labels.FEEDER], this.request[Labels.PASSWORD], 
				this.request[Labels.PET], this.request[Labels.RECORDNUMBER]]
			return await this.executeSql(sql, parameters, this.returnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			this.logger.error(response[Labels.MESSAGE])
			return response
  		} finally {
			this.logger.debug("finally")
  		}
	}
	
	async addFeed() {
		this.logger.setMethod('addFeed')
  		try {
			this.request[Labels.PORTION] = parseFloat(this.fnctn.getParameter(Labels.PORTION,Defaults.PORTION))
			this.request[Labels.TIMESTAMP] = this.fnctn.getParameter(Labels.TIMESTAMP)
			this.logger.debug('Timestamp =',this.request[Labels.TIMESTAMP])
			const sql = "CALL addfeed(?,?,?,?,?,?,?,?)"
			const parameters = [this.request[Labels.DEVICETOKEN], this.issimulator(),
				this.request[Labels.FEEDER], this.request[Labels.PASSWORD],
				this.request[Labels.PET], this.request[Labels.RECORDNUMBER],
				this.request[Labels.TIMESTAMP].substring(0,19) ,this.request[Labels.PORTION]]
			return await this.executeSql(sql, parameters, this.returnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			this.logger.error(response[Labels.MESSAGE])
			return response
  		} finally {
			this.logger.debug("finally")
  		}
	}
	
	async deleteFeed() {
		this.logger.setMethod('addFeed')
  		try {
			this.request[Labels.TIMESTAMP] = this.fnctn.getParameter(Labels.TIMESTAMP)
			const sql = "CALL delfeed(?,?,?,?,?,?,?)"
			const parameters = [this.request[Labels.DEVICETOKEN], this.issimulator(),
				this.request[Labels.FEEDER], this.request[Labels.PASSWORD], 
				this.request[Labels.PET],this.request[Labels.RECORDNUMBER], 
				this.request[Labels.TIMESTAMP].substring(0,19)]
			return await this.executeSql(sql, parameters, this.returnFeeds)
		} catch (err) {
			const response = Response.newError(err)
			this.logger.error(response[Labels.MESSAGE])
			return response
  		} finally {
			this.logger.debug("finally")
  		}
	}

	async getFeederPets() {
		this.logger.setMethod('getFeederPets')
  		try {
			const sql = 'call getfeederpets(?,?)'
			const parameters = [this.request[Labels.FEEDER], this.request[Labels.PASSWORD]]
			return await this.executeSql(sql, parameters, this.returnFeederPets)
		} catch (err) {
			const response = Feeding.newError(err)
			this.logger.error(response[Labels.MESSAGE])
			return response
  		} finally {
			//this.connection.close()
			this.logger.debug("finally")
  		}
	}
	
	returnFeederPets(logger, request, rows) {
		logger.setMethod('returnFeederPets')
  		try {
			var response = Feeding.newSuccess(request, 'Success')
			if (rows.length>0 && rows[0].length>0) {
				//this.logger.debug('Set feeder...')
				const row = rows[0][0]
				response[Labels.DATA][Labels.FEEDER] = Feeding.feeder(row)
				//this.logger.debug("data: ",data)
			} else {
				logger.error('Returned rows :',rows)
				return Feeding.newError(request, 'No pet feeding data returned')
			}

			if (rows.length>1 && rows[1].length>0) {
				//this.logger.debug('Set pets and accounts...')
				const pets = rows[1]
				//this.logger.debug('Pet rows are...', pets)
				response[Labels.DATA][Labels.PETS] = []
				for (let i = 0; i < pets.length; i++) {
					//this.logger.debug('Set pet[',i,']')
					const pet = pets[i]
					//this.logger.debug('Pet[',i,'] is ',pet)
					response[Labels.DATA][Labels.PETS][i] = Feeding.pet(pet)
					response[Labels.DATA][Labels.PETS][i][Labels.ACCOUNT] = Feeding.account(pet)
				}
			} else {
				logger.error('Returned rows :',rows)
				return Feeding.newError(request, 'No pet data returned')
			}
			
			logger.debug('Resonse is : ', response)
			return response;
		} catch (err) {
			const response = Feeding.newError(request, 'Failed', err)
			logger.error('Failed to get feeder pets', err)
			return response
  		} finally {
			logger.debug("finally")
  		}
	}

	async getLastUpdated() {
		this.logger.setMethod('getLastUpdated')
		try {
			this.request[Labels.RECORDNUMBER] = 1
			const sql = "CALL getfeeds(?,?,?,?,?,?)"
			const parameters = [this.request[Labels.DEVICETOKEN], this.issimulator(), 
				this.request[Labels.FEEDER], this.request[Labels.PASSWORD], 
				this.request[Labels.PET], 1]
			return await this.executeSql(sql, parameters, this.returnFeeds)
		} catch (err) {
			const response = Feeding.newError(err)
			this.logger.error(response[Labels.MESSAGE])
			return response
  		} finally {
			this.logger.debug("finally")
  		}
	}

	async executeSql(sql, parameters, callback) {
		this.logger.setMethod('executeSql')
		this.logger.debug(sql,{'paarameters':parameters});
  		try {
			const rows = await Database.pool.query(sql,parameters);
			//console.log(rows)
			//this.logger.debug('ROWS = ',rows);
			return callback(this.logger, this.request, rows);
		} catch (err) {
			this.logger.error(sql,{'paarameters': parameters, 'error': err});
			return Feeding.newError(this.request,'Failed to execute SQL returned', err)
  		} finally {
			this.logger.debug("finally")
  		}
	}

	static newSuccess(request, message, ...meta) {
		var response = Response.newSuccess(message, meta)
		response[Labels.DATA][Labels.REQUEST] = request
		return response
	}

	static newWarning(request, message, ...meta) {
		var response = Response.newWarning(message, meta)
		response[Labels.DATA][Labels.REQUEST] = request
		return response
	}

	static newError(request, message, ...meta) {
		var response = Response.newError(message, meta)
		response[Labels.DATA][Labels.REQUEST] = request
		return response
	}

}
