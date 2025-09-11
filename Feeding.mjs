
import {Response} from './Response.mjs';
import {Labels} from './Labels.mjs';
import {Logger} from './Logger.mjs';
import {Defaults} from './Defaults.mjs';

import * as mariadb from 'mariadb';
//import * as log from 'simple-node-logger';
import { NotifyAPN } from './NotifyAPN.mjs';

//const { mariadb } = require('mariadb');
//const { NotifyAPN } = require('./NotifyAPN.js');

export class Feeding {

	static logger = new Logger('Feeding')

	static POOL = mariadb.createPool({
		host: 'localhost', 
		//port: 3306,
		user: process.env.USER,
		//password: password,
		database: Defaults.DATABASE,
		socketPath: process.env.MARIADB_SOCKETPATH,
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
		Feeding.logger.setMethod('constructor')

		try {
			this.action = fnctn.getParameter(Labels.ACTION)
		} catch(error) {
			throw error
		}
		
		//this.connection;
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
				Feeding.logger.error(response.message)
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
		Feeding.logger.setMethod('getFeeds')
		Feeding.logger.info(this.action,'feeds from',this.database,'/',this.account,'/',this.feeder,'/',this.petname,'(',this.recordnumber,')');

  		try {
			/*this.connection = Feeding.POOL.
			await mariadb.createConnection({
				host: 'localhost', 
				//port: 3306,
				user:'wfb',
				//password: 'who-fed-blaise',
				database: Defaults.DATABASE,
				socketPath: '/var/lib/mysql/mysql.sock',
			});*/
			//Feeding.logger.debug('connected to database : ',this.connection)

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
			const rows = await Feeding.POOL.query(
				"SELECT date_format(feeds.timestamp,'%Y-%m-%dT%H:%i:%sZ') AS 'timestamp',feeds.feeder as 'feeder',feeds.quantity AS 'portion',feeders.feeder as 'alias' FROM feeds, feeders WHERE feeds.account=? AND feeds.pet=? AND feeds.feeder=feeders.email ORDER BY feeds.timestamp DESC LIMIT ?",
				[this.account,this.petname,this.recordnumber]);
			Feeding.logger.debug('ROWS : ',rows);
			const data = {"records": rows};
			Feeding.logger.debug('DATA : ',data);
			return data;
		} catch (err) {
			//console.log(err)
			const response = Response.newError(err)
			Feeding.logger.error(response.message)
			return response
  		} finally {
			//this.connection.close()
			Feeding.logger.debug("finally")
  		}
	}

	async addFeed() {
		Feeding.logger.setMethod('addFeed')
		Feeding.logger.debug('ADD FEED OF ACCOUNT',this.account,'PET', this.petname,'TIMESTAMP', this.timestamp,'FEEDER',this.feeder)
		await Feeding.POOL.batch(
			"INSERT INTO feeds (pet,account,timestamp,feeder,quantity) value (?, ?, ?, ?, ?)",
			[this.petname, this.account,this.timestamp,this.feeder,this.portion])
		await NotifyAPN.send(this)
	}

	async deleteFeed() {
		Feeding.logger.setMethod('deleteFeed')

		if(Feeding.logger.level==Logger.LEVEL_DEBUG) {
			Feeding.logger.debug('GET FEEDS OF ACCOUNT',this.account,'PET', this.petname,'TIMESTAMP', this.timestamp)
			const r1 = await Feeding.POOL.query(
				"SELECT account,pet,date_format(timestamp,'%Y-%m-%dT%H:%i:%s.%f %Z') AS 'dateformat',feeder FROM feeds"
				+" WHERE account=? AND pet=? ORDER BY timestamp DESC LIMIT ?",
				[this.account,this.petname,this.recordnumber]);	
			Feeding.logger.debug('TOP',this.recordnumber,'ROWS : ',r1);
			Feeding.logger.debug('GET FEED TO DELETE : ACCOUNT',this.account,'PET', this.petname,'TIMESTAMP', this.timestamp)
			const r2 = await Feeding.POOL.query(
				"SELECT account,pet,date_format(timestamp,'%Y-%m-%dT%H:%i:%s.%f %Z') AS 'dateformat',feeder FROM feeds"
				+" WHERE account=? AND pet=? AND date_format(timestamp,'%Y-%m-%dT%H:%i:%s')=?",
				[this.account,this.petname,this.timestamp]);	
			Feeding.logger.debug('RETURNE ROW : ',r2);
		}

		Feeding.logger.debug('DEL FEED OF ACCOUNT',this.account,'PET', this.petname,'TIMESTAMP', this.timestamp)
		await Feeding.POOL.batch(
			"DELETE FROM feeds WHERE account=? AND pet=? AND date_format(timestamp,'%Y-%m-%dT%H:%i:%s')=?",
			[this.account, this.petname, this.timestamp]);
	}

	async insertToken() {
		Feeding.logger.setMethod('insertToken()')
		Feeding.logger.info('ADD TOKEN TO',this.database,'/',this.account,'/',this.feeder,'/',this.petname);
		Feeding.logger.debug('DEVICE TOKEN IS',this.devicetoken);

		const q1 = await Feeding.POOL.query(
			"SELECT COUNT(token) AS 'count' FROM tokens WHERE token=? AND account=? AND pet=? AND feeder=?",
			[this.devicetoken,this.account,this.petname,this.feeder])
		Feeding.logger.debug('TOKEN FOUND FOR',this.database,'/',this.account,'/',this.feeder,'/',this.petname,':',q1[0].count)
		if(q1[0].count==0) {
			Feeding.logger.debug('ADD TOKEN',this.database+'/',this.account,'/',this.feeder,'/'+this.petname)
			await Feeding.POOL.batch(
				"INSERT INTO tokens (account,feeder,pet,token) value (?, ?, ?, ?)",
				[this.account,this.feeder,this.petname,this.devicetoken])
		} 
		const q2 = await Feeding.POOL.query(
			"SELECT COUNT(token) AS 'count' FROM tokens WHERE token=? AND account<>?",
			[this.devicetoken,this.account])
		Feeding.logger.debug('TOKEN FOUND OUTSIDE',this.database,'/',this.account,':',q2[0].count)
		if(q2[0].count>0) {
			Feeding.logger.debug('DELETE TOKEN',this.database,'/ NOT',this.account)
			await Feeding.POOL.batch(
				"DELETE FROM tokens WHERE token=? AND account<>?",
				[this.token,this.account])
		}
	}

}
