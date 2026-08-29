export class Labels {
	static DATABASE="database"
	static ACCOUNT="account"
	static PET="pet"
	static PETNAME="petname"
	static PREVIOUS="previous"
	
	static VERSION="version"
	static RECORDNUMBER="recordnumber"
	static ACTION="action"
	
	static FEEDERPETS="feederpets"
	static FEEDINGRECORDS="feedingrecords"
	static UPDATEDPET="updatedpet"
	static V1FEEDS="row"
	static V1FEEDERACCOUNTS="row"
	static V1ACCOUNTPETS="row"

    static DEVICETOKEN="devicetoken"    
	static DEVICETOKENS="devicetokens"

	static FEEDER="feeder"
	static PASSWORD="password"
	static TIMESTAMP="timestamp"
	static PORTION="portion"

	static ACTION_GETFEEDERPETS="getfeederpets"
	static ACTION_GETUPDATEDPET="getupdatedpet"
	static ACTION_GETFEEDINGRECORDS="getfeedingrecords"
	static ACTION_ADDFEEDINGRECORD="addfeedingrecord"
	static ACTION_DELFEEDINGRECORD="delfeedingrecord"

	static ACTION_V1GETFEEDERACCOUNTS="getaccounts"
	static ACTION_V1GETACCOUNTPETS="getpets"
	static ACTION_V1GETFEEDS="get"
	static ACTION_V1ADDFEED="add"
	static ACTION_V1DELFEED="del"

    static LOGLEVEL='loglevel'
    //static LOGLEVEL_NONE='none'
    static LOGLEVEL_ERROR='error'
    static LOGLEVEL_WARNING='warning'
    static LOGLEVEL_INFO='info'
    static LOGLEVEL_DEBUG='debug'
    static LOGLEVEL_ALL='silly'

	static ROLE='role'
	static ROLE_NONE=-1
	static ROLE_ROOT=0
	static ROLE_ADMIN=1
	static ROLE_OWNER=2
	static ROLE_USER=3
	static ROLE_CHILD=4
}