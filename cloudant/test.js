
const Logger = require('./Logger.js').Logger; 
const Response = require('./Response.js').Response; 
const Function = require('./Function.js').Function; 
var apn = require('apn');
const { Labels } = require('./Labels.js');

const logger = new Logger('TEST',Labels.LOGLEVEL_ERROR);
logger.error('Error','message',0)
logger.warn('Warning message')
logger.info('INFO')
logger.debug('DEBUG')

logger.info(Response.newSuccess('Success').toString())
logger.warn(Response.newSuccess('Warning').toString())
logger.error(Response.newSuccess('Error').toString())

const fnctn = new Function("/who-fed-blaise/get?param1=toto&param2=tutu")
logger.info(JSON.stringify(fnctn))
for(var key in fnctn.parameters) {
    logger.info(JSON.stringify(key+' = '+fnctn.parameters[key]))
};
logger.info(JSON.stringify(fnctn.parameters))

let provider = new apn.Provider({
    token: {
      key: "WFB-APN_Y74W2Z3S2X.p8",
      keyId: "Y74W2Z3S2X",
      teamId: "76RX94Q677" //https://developer.apple.com/account
    },
    production: false
  });
/*
let deviceTokens = ["80f8d18d2fa19286191104dbc7e1a5cfa7d273840b67468e668a711171609d984ac646cea9c3eb3b8191cd09d06d2809720ccc40268ac1c470a094455a5dfc382249c46afba300d18085534128c92c8e"];

let notification = new apn.Notification();
notification.alert = "Hello, world!";
notification.badge = 1;
notification.topic = "eu.meandre.who-fed-blaise";

provider.send(notification, deviceTokens).then((response) => {
    logger.debug("NOTIFICATION SUCESSFULLY SENT TO "+JSON.stringify(response.sent))
    logger.warn("NOTIFICATION FAILED FOR "+JSON.stringify(response.failed))
    return
}).catch(error => {
    logger.warn("FAILED TO SEND NOTIFICATION "+JSON.stringify(error))
    return
}).finally( () => {
    logger.debug("NOTIFICATION SEND FINALLY ")
    provider.shutdown()
    return
})

*/