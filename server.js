const ACTION_GET = 0
const ACTION_PUT = 1
const ACTION_DEL = -1
const DEFAULT_PETNAME = 'blaise'
const DEFAULT_DATABASE = 'who-fed-blaise'
const NUMBER_ALL = -1
const NUMBER_MAX = 3

const { CloudantV1 } = require('@ibm-cloud/cloudant');

console.log("INIT CLOUDANT SERVICE")
const service = CloudantV1.newInstance({});
console.log(service.baseOptions.serviceUrl);

console.log("GET SERVER INFO")
service.getServerInformation().then(response => {
    console.log(response.result);
}).catch(error => {
    console.log(error);
});

function getDocument(database, petname, number) {
	console.log('GET DATA FROM '+database+'.'+petname+' ('+number+')');
	return new Promise((resolve, reject) => {
		service.getDocument({
			db: database,
			docId: petname
		}).then(document => {
			result = document.result
			records = document.result.records
			records.sort((r1,r2) => {
				return -r1.timestamp.localeCompare(r2.timestamp)})
			result.records = records
			if(number > NUMBER_ALL ) {
				records = []
				for (i = 0; i<Math.min(result.records.length,number); i++) {
					records[i] = result.records[i]
				}
				result.records = records
			}
			console.log("RESULT: "+JSON.stringify(result))
			resolve(result);		
   		}).catch(error => {
    		if (error.code !== undefined && error.code === "ERR_INVALID_ARG_VALUE") {
      			// The request was not sent, so there is no error status code, text and body
      			reject({error:message});
    		} else {
      			console.log(JSON.stringify(error));
      			reject(error);
    		}
		});
	})
}

function postDocument(database,petname,number,action,record) {
	console.log('POST DATA TO '+database+'.'+petname+' = '+JSON.stringify(record));
	return new Promise((resolve, reject) => {
		getDocument(database,petname,NUMBER_ALL).then(document => {
			if(action==ACTION_PUT) document.records.unshift(record)
			else {	
				for( let i=0; i<document.records.length; i++) {
					if(record.timestamp.localeCompare(document.records[i].timestamp)==0) {
						document.records.splice(i--,1)
					}
				}
			}
			console.log("POST DOCUMENT: "+JSON.stringify(document))
			service.postDocument({
  				db: database,
  				document: document
			}).then(response => {
  				console.log("POST RESULT: "+JSON.stringify(response.result));
  				getDocument(database,petname,number).then(document => {
					resolve(document);
				}).catch(error => {
					reject(error);
				})
			}).catch(error => {
				reject(error);
			});	
		}).catch(error => {
			reject(error);
		})
	}) 
}

const HTTP = require('node:http');
const URL = require('node:url');

HTTP.createServer(function (request, response) {
	
	var execute = getDocument;
	var database = DEFAULT_DATABASE;
	var petname = DEFAULT_PETNAME;
	var record = {};
	
	var url = URL.parse(JSON.stringify(request.url),true);
	
	var action = ACTION_GET;
	if(url.pathname.indexOf('add')>=0) {
		action = ACTION_PUT;
	}
	if(url.pathname.indexOf('del')>=0) {
		action = ACTION_DEL;
	}
	 
	console.log("action = "+ action);
   
	console.log("query = "+ JSON.stringify(url.query));
    
    if(url.query.database!=undefined) database = url.query.database;
    if(url.query.petname!=undefined) petname = url.query.petname;
    if(url.query.timestamp!=undefined) {
		record.timestamp = url.query.timestamp;
		record.feeder = url.query.feeder;
	}
   
	if(action!=ACTION_GET) {
		execute = postDocument;	
	}

    console.log("Execute "+execute.name);
   
	response.writeHead(200, {'Content-Type': 'application/json'});
	execute(database,petname,NUMBER_MAX,action,record).then(document => {
		response.write(JSON.stringify(document));
    }).catch(error => {
		response.write(JSON.stringify(error));	
	}).finally(() => {
		response.end();
	});
    
}).listen(8080);

console.log('Server running at http://0.0.0.0:8080/');

