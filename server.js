const ACTION_GET="get"
const ACTION_ADD="add"
const ACTION_DEL="del"
const ACTION_SUB="sub"
const ACTION_UNS="uns"

const STEP_GOT=1
const STEP_INIT=0

const DEFAULT_PETNAME = "blaise"
const DEFAULT_DATABASE = "who-fed-blaise"
const DEFAULT_RECORDNUMBER = 3
const DEFAULT_ACTION = ACTION_GET
const DEFAULT_PORTION = 1
const DEFAULT_STEP = STEP_INIT

const NUMBER_ALL = -1
const NUMBER_MAX = 100

const PARAMETER_DATABASE="database"
const PARAMETER_PETNAME="petname"
const PARAMETER_RECORDNUMBER="recordnumber"

const PARAMETER_FEEDER="feeder"
const PARAMETER_TIMESTAMP="timestamp"
const PARAMETER_PORTION="portion"
const PARAMETER_DEVICETOKEN="devicetoken"


const { CloudantV1 } = require('@ibm-cloud/cloudant');
const { equal } = require('node:assert')

console.log("INIT CLOUDANT SERVICE")
const service = CloudantV1.newInstance({});
console.log(service.baseOptions.serviceUrl);

console.log("GET SERVER INFO")
service.getServerInformation().then(response => {
    console.log(response.result);
}).catch(error => {
    console.log(error);
});

function getDocument(wfb) {
	console.log('GET DATA FROM '+wfb.database+'.'+wfb.petname+' ('+wfb.recordnumber+')');
	return new Promise((resolve, reject) => {
		service.getDocument({
			db: wfb.database,
			docId: wfb.petname
		}).then(document => {
			result = document.result
			if(wfb.action == ACTION_GET || wfb.step == STEP_GOT) {
				result.records.sort((r1,r2) => {
				return -r1.timestamp.localeCompare(r2.timestamp)})
				result.records.splice(wfb.recordnumber)
				delete result.devicetokens
			}
			console.log('RESULT: '+JSON.stringify(result))
			wfb.step = STEP_GOT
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

function postDocument(wfb) {
	console.log("START POSTDOCUMENT")
	console.log(wfb.action+' TO '+wfb.database+'.'+wfb.petname+' = '+wfb.record);
	return new Promise((resolve, reject) => {
		getDocument(wfb).then(document => {
			console.log(document)
			document = applyAction(wfb,document)
			console.log("POST DOCUMENT: "+JSON.stringify(document))
			service.postDocument({
  				db: wfb.database,
  				document: document
			}).then(response => {
  				console.log("POST RESULT: "+JSON.stringify(response.result));
  				getDocument(wfb).then(document => {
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

function applyAction(wfb,document) {
	console.log("APPLY ACTION: "+wfb.action)
	switch(wfb.action) {
		case ACTION_ADD:
			document.records.unshift(wfb.record)
			console.log("APPLY ACTION: RECORD "+JSON.stringify(wfb.record)+" ADDED")
			break;
		case ACTION_DEL:
			for( let i=0; i<document.records.length; i++) {
				if(wfb.record.timestamp.localeCompare(document.records[i].timestamp)==0) {
					document.records.splice(i--,1)
				}
			}
			console.log("APPLY ACTION: TIMESTAMP "+wfb.record.timestamp+" DELETED")
			break;
		case ACTION_SUB:
			if(typeof document.devicetokens == 'undefined') {
				document.devicetokens = []
				console.log("APPLY ACTION: DEVICETOKENS ARRAY CREATED")
			}
			if(!document.devicetokens.includes(wfb.devicetoken)) {
				document.devicetokens.push(wfb.devicetoken)
				console.log("APPLY ACTION: DEVICETOKEN "+wfb.devicetokens+" ADDED")
			}
			break;
		case ACTION_UNS:
			for( let i=0; i<document.devicetokens.length; i++) {
				if(wfb.devicetoken.localeCompare(document.devicetokens[i])==0) {
					document.devicetokens.splice(i--,1)
				}
			}
			console.log("APPLY ACTION: DEVICE TOKEN "+wfb.devicetoken+"  UNSUBSCRIBED")
			break;
		default:
			console.log("APPLY ACTION: UNIDENTIFIED ACTION")
	}
	return document;
}

function parseUrl(url) {
	var wfb = {
		database: DEFAULT_DATABASE, 
		petname: DEFAULT_PETNAME, 
		recordnumber: DEFAULT_RECORDNUMBER,
		
		action: DEFAULT_ACTION,
		execute: getDocument,
		step: DEFAULT_STEP,

		record: {
			portion: DEFAULT_PORTION
		}
	};

	console.log(url)

    var questionMarkIndex = url.indexOf('?')
    if(questionMarkIndex < 0) questionMarkIndex = url.length
    if(questionMarkIndex > 1) wfb.action = url.substring(1,questionMarkIndex)
    console.log("ACTION = "+wfb.action)
	
	if(wfb.action != ACTION_GET) {
		wfb.execute = postDocument
	}

    if(questionMarkIndex>0) {
        keypairs=url.substring(questionMarkIndex+1)
        console.log("keypairs = "+keypairs)
        startIndex=0
        endIndex=keypairs.length-1
        while(endIndex>0) {
            ampersandIndex=keypairs.indexOf('&',startIndex)
            if(ampersandIndex>0) {
                keypair=keypairs.substring(startIndex,ampersandIndex)
                startIndex=ampersandIndex+1
            } else {
                keypair=keypairs.substring(startIndex,endIndex+1)
                endIndex=-1
            }
            console.log("keypair = "+keypair)

			equalIndex=keypair.indexOf('=')
			if(equalIndex>0) {
                parameter=keypair.substring(0,equalIndex)
				value=keypair.substring(equalIndex+1)
            } 
            console.log(parameter+" = "+value)
            
			if(parameter==PARAMETER_DATABASE) {
				wfb.database=value
				console.log("DATABASE = "+wfb.database)
			} else if(parameter==PARAMETER_PETNAME) {
				wfb.petname=value
				console.log("PETNAME = "+wfb.petname)
			} else if(parameter==PARAMETER_RECORDNUMBER) {
				wfb.recordnumber=parseInt(value)
				console.log("RECORDNUMBER = "+wfb.recordnumber)
			} else if(parameter==PARAMETER_TIMESTAMP) {
				wfb.record.timestamp=value
				console.log("TIMESTAMP = "+wfb.record.timestanp)
			} else if(parameter==PARAMETER_FEEDER) {
				wfb.record.feeder=value
				console.log("FEEDER = "+wfb.record.feeder)
			} else if(parameter==PARAMETER_PORTION) {
				wfb.record.portion=parseFloat(value)
				console.log("PORTION = "+wfb.record.portion)
			} else if(parameter==PARAMETER_DEVICETOKEN) {
				wfb.devicetoken=value
				console.log("DEVICETOKEN = "+wfb.devicetoken)
			}
            console.log(parameter+" = "+value)        
        }
	}
	console.log("WFB = "+wfb)
	return wfb
}

const HTTP = require('node:http');
const URL = require('node:url');

HTTP.createServer(function (request, response) {
	
	console.log(request.url)
	
	wfb = parseUrl(request.url)

	//console.log(wfb)
   
	response.writeHead(200, {'Content-Type': 'application/json'});
	console.log("EXECUTE "+wfb.execute)
	wfb.execute(wfb).then(document => {
			response.write(JSON.stringify(document));
    	}).catch(error => {
			response.write(JSON.stringify(error));	
		}).finally(() => {
			response.end();
		}
	);
    
}).listen(8080);

console.log('Server running at http://0.0.0.0:8080/');

