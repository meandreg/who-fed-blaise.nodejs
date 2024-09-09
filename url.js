

function getPath(url) {

    return path
}

function getHostname(url) {
    
    return path
}

function getProtocol(url:string) {
    return url.substring(0,url.indexOf("://"))
}

function getHost(url:string) {
    return url.substring(url.indexOf("://"),)
}

function getIndexes(stringUrl:string) {
    var parsedUrl = {}

    indexProtocol = stringUrl.indexOf("://")
    if(indexProtocol<0) {
        console
    }
    parsedUrl.protocol = stringUrl.substring(0,indexProtocol)

    IndexParameters = url.indexOf("?")
    if(IndexParameters==-1) {
        IndexParameters=url.length
    }

    indexHost = url.lastIndexOf("/",indexProtocol+3)
    if(indexHost>0) {
        indexPort=url.indexOf(":",indexProtocol+3)
    }

}