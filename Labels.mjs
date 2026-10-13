export class Labels {
	static DATABASE="database"
	static ACCOUNT="account"
	static PET="pet"
	static PETNAME="petname"
	static PREVIOUS="previous"
	
	static VERSION="version"
	static RECORDNUMBER="recordnumber"
	static ACTION="action"
	static HOSTNAME="hostname"
	static PORT="port"
	static ISSIMULATOR="issimulator"

	static FEEDER="feeder"
	static PASSWORD="password"
	static NAME="name"
	static ALIAS="alias"
	static EMAIL="email"
	static ROLE="role"

	static ID="id"
	static TIMESTAMP="timestamp"
	static PORTION="portion"
	static TYPE="type"
	static RACE="race"

	static DATA="data"
	static PETS="pets"
	static REQUEST="request"
	static FEEDINGRECORDS="feedingrecords"
	static RETURNCODE="returncode"
	static MESSAGE="message"
	static META="meta"

    static DEVICETOKEN="devicetoken"    
	static DEVICETOKENS="devicetokens"

	static ACTION_GETFEEDERPETS="getfeederpets"
	//static ACTION_GETUPDATEDPET="getupdatedpet"
	static ACTION_GETLASTUPDATED="getlastupdated"
	static ACTION_GETFEEDINGRECORDS="getfeedingrecords"
	static ACTION_ADDFEEDINGRECORD="addfeedingrecord"
	static ACTION_DELFEEDINGRECORD="delfeedingrecord"

    static LOGLEVEL='loglevel'
    static LOGLEVEL_FATAL='fatal'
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

	static ROLE_ROOT=process.env.ROLE_ROOT
	static ROLE_DEVELOPPER=process.env.ROLE_DEVELOPPER
	static ROLE_ADMIN=process.env.ROLE_ADMIN
	static ROLE_USER=process.env.ROLE_USER

	static ROLE_ACCOUNT_OWNER=process.env.ROLE_ACCOUNT_OWNER
	static ROLE_ACCOUNT_ADMIN=process.env.ROLE_ACCOUNT_ADMIN
	static ROLE_ACCOUNT_USER=process.env.ROLE_ACCOUNT_USER

	static ROLE_PET_FULL=process.env.ROLE_PET_FULL
	static ROLE_PET_CHILD=process.env.ROLE_PET_CHILD
	static ROLE_PET_READONLY=process.env.ROLE_PET_READONLY
}