const LEVEL_DEBUG=20
const lEVEL_INFO=10
const LEVEL_WARN=5
const LEVEL_ERROR=0

var level=LEVEL_INFO

function log(level,message) {
    timestamp = new Date().toISOString()
    console.log(timestamp+" "+level+" "+message)
}

function info(message) {
    if(level>=LEVEL_INFO) log("INFO",message)
}

function warn(message) {
    if(level>=LEVEL_WARN) log("WARN",message)
}

function error(message) {
    if(level>=LEVEL_ERROR) log("ERROR",message)
}

function debug(message) {
    if(level>=LEVEL_DEBUG) log("DEBUG",message)
}

info("Test info mesage")
