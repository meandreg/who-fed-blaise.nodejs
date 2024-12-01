
import {Response} from './Response.mjs';
import {Labels} from './Labels.mjs';
import {Logger} from './Logger.mjs';
import {Defaults} from './Defaults.mjs';

import * as mariadb from 'mariadb';
import { NotifyAPN } from './NotifyAPN.mjs';

//const { mariadb } = require('mariadb');
//const { NotifyAPN } = require('./NotifyAPN.js');

export class Feeding {

	logger = new Logger(Labels.LOGLEVEL_WARNING,'Feeding')

	static POOL = mariadb.createPool({
		host: 'localhost', 
		port: 3306,
		user:'wfb',
		password: 'who-fed-blaise',
		database: Defaults.DATABASE,
		socketPath: '/var/lib/mysql/mysql.sock',
		connectionLimit: 5
  	});

	database = Defaults.DATABASE
	account = Defaults.ACCOUNT
	feeder = Defaults.ACCOUNT
	petname = Defaults.PETNAME
	previous = Defaults.PETNAME
	devicetoken = ""
	recordnumber = parseFloat(Defaults.RECORDNUMBER)
	record = {"portion": parseFloat(Defaults.PORTION)}
	data = {}
	connection = null

	constructor(fnctn) {
		this.logger.setMethod('constructor')
		try {
			const loglevel = fnctn.getParameter(Labels.LOGLEVEL)
			this.logger.setLevel(loglevel)
		} catch(error) {
			this.logger.warn('Default logger used')
		}
		//this.logger.setLevelFromFunction(fnctn)

		try {
			this.action = fnctn.getFolder(fnctn.folders.length-1)
		} catch(error) {
			throw error
		}
		
		this.connection;
		this.database = fnctn.getParameter(Labels.DATABASE,Defaults.DATABASE)
		this.account = fnctn.getParameter(Labels.ACCOUNT,Defaults.ACCOUNT)
		this.feeder = fnctn.getParameter(Labels.FEEDER,Defaults.ACCOUNT)
		this.petname = fnctn.getParameter(Labels.PETNAME,Defaults.PETNAME)
		this.recordnumber = parseFloat(fnctn.getParameter(Labels.RECORDNUMBER,Defaults.RECORDNUMBER))
		this.devicetoken = fnctn.getParameter(Labels.DEVICETOKEN)

		switch(this.action) {
			case Labels.ACTION_GET:
				break
			case Labels.ACTION_ADD:
				this.timestamp=fnctn.getParameter(Labels.TIMESTAMP)
				this.portion=parseFloat(fnctn.getParameter(Labels.PORTION,Defaults.PORTION))
				break
			case Labels.ACTION_DEL:
				this.timestamp=fnctn.getParameter(Labels.TIMESTAMP)
				break
			default:
				const response = Response.newError("INVALID ACTION ",this.action)
				this.logger.error(response.message)
				throw response
		}
	}

	static newInstance(fnctn) {
		try {
			const object = new Feeding(fnctn)
			return object.getFeeds()
		} catch(error) {
			throw error
		}
	}

	async getFeeds() {
		this.logger.setMethod('getFeeds')
		this.logger.info(this.action,'feeds from',this.database,'/',this.account,'/',this.feeder,'/',this.petname,'(',this.recordnumber,')');

  		try {
			this.connection = await mariadb.createConnection({
				host: 'localhost', 
				port: 3306,
				user:'wfb',
				password: 'who-fed-blaise',
				database: Defaults.DATABASE,
				socketPath: '/var/lib/mysql/mysql.sock',
			});
		
			switch(this.action) {
				case Labels.ACTION_GET:
					if(this.devicetoken != "") {
						await this.insertToken()
					}
					break
				case Labels.ACTION_ADD:
					await this.addFeed()
					break
				case Labels.ACTION_DEL:
					await this.deleteFeed()
					break
			}
			const rows = await this.connection.query(
				"SELECT date_format(timestamp,'%Y-%m-%dT%H:%i:%sZ') AS 'timestamp',feeder,quantity AS 'portion' FROM feeds WHERE account=? AND pet=? ORDER BY timestamp DESC LIMIT ?",
				[this.account,this.petname,this.recordnumber]);
			this.logger.debug('ROWS : ',rows);
			const data = {"records": rows};
			this.logger.debug('DATA : ',data);
			return data;
		} catch (err) {
			//console.log(err)
			const response = Response.newError(err)
			this.logger.error(response.message)
			return response
  		} finally {
			this.connection.close()
			this.logger.debug("finally")
  		}
	}

	async addFeed() {
		this.logger.debug('ADD FEED OF ACCOUNT',this.account,'PET', this.petname,'TIMESTAMP', this.timestamp,'FEEDER',this.feeder)
		await this.connection.batch(
			"INSERT INTO feeds (pet,account,timestamp,feeder,quantity) value (?, ?, ?, ?, ?)",
			[this.petname, this.account,this.timestamp,this.feeder,this.portion])
		await NotifyAPN.send(this)
	}

	async deleteFeed() {
		this.logger.setMethod('deleteFeed')

		if(this.logger.level==Logger.LEVEL_DEBUG) {
			this.logger.debug('GET FEEDS OF ACCOUNT',this.account,'PET', this.petname,'TIMESTAMP', this.timestamp)
			const r1 = await this.connection.query(
				"SELECT account,pet,date_format(timestamp,'%Y-%m-%dT%H:%i:%s.%f %Z') AS 'dateformat',feeder FROM feeds"
				+" WHERE account=? AND pet=? ORDER BY timestamp DESC LIMIT ?",
				[this.account,this.petname,this.recordnumber]);	
			this.logger.debug('TOP',this.recordnumber,'ROWS : ',r1);
			this.logger.debug('GET FEED TO DELETE : ACCOUNT',this.account,'PET', this.petname,'TIMESTAMP', this.timestamp)
			const r2 = await this.connection.query(
				"SELECT account,pet,date_format(timestamp,'%Y-%m-%dT%H:%i:%s.%f %Z') AS 'dateformat',feeder FROM feeds"
				+" WHERE account=? AND pet=? AND date_format(timestamp,'%Y-%m-%dT%H:%i:%s')=?",
				[this.account,this.petname,this.timestamp]);	
			this.logger.debug('RETURNE ROW : ',r2);
		}

		this.logger.debug('DEL FEED OF ACCOUNT',this.account,'PET', this.petname,'TIMESTAMP', this.timestamp)
		await this.connection.batch(
			"DELETE FROM feeds WHERE account=? AND pet=? AND date_format(timestamp,'%Y-%m-%dT%H:%i:%s')=?",
			[this.account, this.petname, this.timestamp]);
	}

	async insertToken() {
		this.logger.setMethod('insertToken()')
		this.logger.info('ADD TOKEN TO',this.database,'/',this.account,'/',this.feeder,'/',this.petname);
		this.logger.debug('DEVICE TOKEN IS',this.devicetoken);

		const q1 = await this.connection.query(
			"SELECT COUNT(token) AS 'count' FROM tokens WHERE token=? AND account=? AND pet=? AND feeder=?",
			[this.devicetoken,this.account,this.petname,this.feeder])
		this.logger.debug('TOKEN FOUND FOR',this.database,'/',this.account,'/',this.feeder,'/',this.petname,':',q1[0].count)
		if(q1[0].count==0) {
			this.logger.debug('ADD TOKEN',this.database+'/',this.account,'/',this.feeder,'/'+this.petname)
			await this.connection.batch(
				"INSERT INTO tokens (account,feeder,pet,token) value (?, ?, ?, ?)",
				[this.account,this.feeder,this.petname,this.devicetoken])
		} 
		const q2 = await this.connection.query(
			"SELECT COUNT(token) AS 'count' FROM tokens WHERE token=? AND account<>?",
			[this.devicetoken,this.account])
		this.logger.debug('TOKEN FOUND OUTSIDE',this.database,'/',this.account,':',q2[0].count)
		if(q2[0].count>0) {
			this.logger.debug('DELETE TOKEN',this.database,'/ NOT',this.account)
			await this.connection.batch(
				"DELETE FROM tokens WHERE token=? AND account<>?",
				[this.token,this.account])
		}
	}

}
