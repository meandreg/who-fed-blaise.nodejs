
USE ${database};

CREATE TABLE wfb_roles (
    id INT,
    short VARCHAR(16), 
    description VARCHAR(64),
    CONSTRAINT v${version}_pk_feeder_roles PRIMARY KEY (id)
);

INSERT INTO wfb_roles VALUES 
(${ROLE_ROOT},'root','Root user'),
(${ROLE_DEVELOPER},'Developer','Developer'),
(${ROLE_ADMIN},'admin','Administrator'),
(${ROLE_USER},'user','User');

CREATE TABLE v${version}_feeders (
    id UUID DEFAULT UUID(),
    email VARCHAR(64) UNIQUE,
    alias VARCHAR(16) NOT NULL,
    name VARCHAR(64) NOT NULL, 
    password VARCHAR(64),
    telephone VARCHAR(32),
    role INT DEFAULT ${ROLE_USER},
    CONSTRAINT v${version}_feeders_pk PRIMARY KEY (id),
    CONSTRAINT v${version}_feeders_fk_wfb_role_v2 FOREIGN KEY (role) REFERENCES wfb_roles (id)
);

-- Migrate v1 feeders table records to v${version}_feeders
INSERT INTO v${version}_feeders (email, name, alias)
SELECT email, name, feeder FROM feeders;

-- Create v${version}_accounts table
CREATE TABLE v${version}_accounts (
    id UUID DEFAULT UUID(),
    alias VARCHAR(16) NOT NULL,
    name VARCHAR(64) NOT NULL,
    CONSTRAINT v${version}_accounts_pk PRIMARY KEY (id)
);

-- Create v${version}_accounts from v1 accounts email identifier
INSERT INTO v${version}_accounts (alias,name)
SELECT f.feeder,f.name FROM accounts a, feeders f
WHERE a.email=f.email;

-- Create account_roles table
CREATE TABLE account_roles (
    id INT,
    short VARCHAR(16),
    description VARCHAR(64),
    CONSTRAINT v${version}_feeder_pk_roles PRIMARY KEY (id)
);

-- Inititialize account_roles table
INSERT INTO account_roles VALUES 
(${ROLE_ACCOUNT_OWNER},'owner','Owner'),
(${ROLE_ACCOUNT_ADMIN},'admin','Administrator'),
(${ROLE_ACCOUNT_USER},'user','User');

-- Create feeders_accounts table setting feeder role on account
CREATE TABLE feeders_accounts (
    feeder UUID NOT NULL,
    account UUID NOT NULL,
    role INT DEFAULT ${ROLE_ACCOUNT_USER},
    CONSTRAINT v${version}_feeders_pk_accounts PRIMARY KEY (feeder,account),
    CONSTRAINT v${version}_feeders_fk_accounts_feeder FOREIGN KEY (feeder) REFERENCES v${version}_feeders (id),
    CONSTRAINT v${version}_feeders_fk_accounts_account FOREIGN KEY (account) REFERENCES v${version}_accounts (id),
    CONSTRAINT v${version}_feeders_fk_accounts_role FOREIGN KEY (role) REFERENCES account_roles (id)
);

-- Load v1 owner v${version} feeders_accounts
INSERT INTO feeders_accounts (feeder,account,role)
SELECT nf.id, na.id, ${ROLE_ACCOUNT_OWNER}
FROM v${version}_accounts na, feeders f, v${version}_feeders nf
WHERE na.alias=f.feeder AND f.email=nf.email;

-- Load v1 user v${version} feeders_accounts (not owner)
INSERT INTO feeders_accounts (feeder,account,role)
SELECT nf.id, na.id, ${ROLE_ACCOUNT_USER}
FROM v${version}_accounts na, feeders fa, accounts_feeders af, feeders f, v${version}_feeders nf
WHERE na.alias=fa.feeder AND fa.email=af.account AND af.feeder=f.email AND f.email=nf.email AND af.account<>f.email;

-- Create v${version}_pets table
CREATE TABLE v${version}_pets (
    id UUID DEFAULT UUID(),
    name VARCHAR(64) NOT NULL,
    account UUID NOT NULL,
    type VARCHAR(64) NOT NULL,
    race VARCHAR(64) NOT NULL,
    CONSTRAINT v${version}_pets_pk PRIMARY KEY (id),
    CONSTRAINT v${version}_pets_fk_account FOREIGN KEY (account) REFERENCES v${version}_accounts (id),
    CONSTRAINT v${version}_pets_uk_account_name UNIQUE KEY (account,name)
);

-- Load v${version}_pets from (v1) pets table and owners in feeders_accounts
INSERT INTO v${version}_pets(name,account,type,race)
SELECT p.pet, fa.account, p.type, p.race
FROM pets p, v${version}_feeders nf, feeders_accounts fa
WHERE p.account=nf.email AND nf.id=fa.feeder AND fa.role=${ROLE_ACCOUNT_OWNER};

-- Create pet_roles table
CREATE TABLE pet_roles (
    id INT,
    short VARCHAR(16),
    description VARCHAR(64),
    CONSTRAINT v${version}_pet_roles_pk PRIMARY KEY (id)
);

-- Initialize pet_roles table
INSERT INTO pet_roles 
VALUES (${ROLE_PET_FULL},'user','Fully fledge feeder')
,(${ROLE_PET_CHILD},'child','Limited configuration user')
,(${ROLE_PET_READONLY},'read','Read only user');

-- Create feeders_pets table
CREATE TABLE feeders_pets (
    feeder UUID NOT NULL,
    pet UUID NOT NULL,
    role INT DEFAULT ${ROLE_PET_FULL},
    CONSTRAINT v${version}_pets_feeders_pk PRIMARY KEY (feeder,pet),
    CONSTRAINT v${version}_pets_feeders_fk_feeder FOREIGN KEY (feeder) REFERENCES v${version}_feeders (id),
    CONSTRAINT v${version}_pets_feeders_fk_pet FOREIGN KEY (pet) REFERENCES v${version}_pets (id),
    CONSTRAINT v${version}_pets_feeders_fk_role FOREIGN KEY (role) REFERENCES pet_roles (id)
);

-- Load feeders_pets from (v1) pets and accounts table
INSERT INTO feeders_pets (pet,feeder,role)
SELECT np.id, nf.id, ${ROLE_PET_FULL}
FROM v${version}_pets np, pets p, accounts_feeders af, v${version}_feeders nf
WHERE np.name=p.pet AND p.account=af.account AND af.feeder=nf.email
ORDER BY np.name;

-- Create v${version}_feeds table
CREATE TABLE v${version}_feeds (
    pet UUID NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    feeder UUID NOT NULL,
    quantity FLOAT(3,2) DEFAULT 1.00,
    CONSTRAINT v${version}_feeds_fk_pet FOREIGN KEY (pet) REFERENCES v${version}_pets (id),
    CONSTRAINT v${version}_feeds_fk_feeder FOREIGN KEY (feeder) REFERENCES v${version}_feeders (id),
    CONSTRAINT v${version}_feeds_uk_pet_timestamp UNIQUE KEY (pet,timestamp)
);

-- Load v${version}_feeds from (v1) feeds and v${version}_pets and v${version}_feeders table
INSERT INTO v${version}_feeds (pet,timestamp,feeder,quantity)
SELECT p.id, timestamp, f.id, quantity
FROM feeds, v${version}_pets p, v${version}_feeders f
WHERE feeds.pet=p.name AND feeds.feeder=f.email
ORDER BY timestamp DESC LIMIT 100;

CREATE TABLE v${version}_tokens (
    feeder UUID NOT NULL,
    pet UUID NOT NULL,
    token VARCHAR(160) NOT NULL,
    issimulator BOOLEAN NOT NULL,
    timestamp TIMESTAMP,
    CONSTRAINT v${version}_tokens_pk PRIMARY KEY (feeder,pet,token),
    CONSTRAINT v${version}_tokens_fk_pet FOREIGN KEY (pet) REFERENCES v${version}_pets (id),
    CONSTRAINT v${version}_tokens_fk_feeder FOREIGN KEY (feeder) REFERENCES v${version}_feeders (id)
);

--INSERT INTO v${version}_tokens (feeder,pet,token)
--SELECT f.id, p.id, token
--FROM tokens, v${version}_pets p, v${version}_feeders f
--WHERE tokens.pet=p.name AND tokens.feeder=f.email;

RENAME TABLE tokens TO v1_tokens;
RENAME TABLE feeds TO v1_feeds;
RENAME TABLE pets TO v1_pets;
RENAME TABLE accounts_feeders TO v1_accounts_feeders;
RENAME TABLE accounts TO v1_accounts;
RENAME TABLE feeders TO v1_feeders;

RENAME TABLE v${version}_feeders TO feeders;
RENAME TABLE v${version}_accounts TO accounts;
RENAME TABLE v${version}_pets TO pets;
RENAME TABLE v${version}_feeds TO feeds;
RENAME TABLE v${version}_tokens TO tokens;

DELIMITER $$
CREATE FUNCTION checkpassword(feeder VARCHAR(64), password VARCHAR(64), checked INT) RETURNS INT
BEGIN
    DECLARE n1, n2 INT;
    IF checked=1 THEN
        RETURN checked;
    END IF;
    SELECT COUNT(f.email) INTO n1 
    FROM feeders f
    WHERE feeder=f.email AND password=f.password;
    IF n1=0 THEN
        SELECT COUNT(f.email) INTO n2
        FROM feeders f
        WHERE feeder=f.email AND f.password IS NULL;
        IF n2=1 THEN
            UPDATE feeders f SET f.password=password
            WHERE feeder=f.email;
            RETURN n2;
        END IF;
    END IF;
    RETURN n1;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE getfeeder(feeder VARCHAR(64),password VARCHAR(64), checked INT) 
BEGIN
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,checked);
    SELECT f.id, f.email, f.alias, f.name, f.role
	FROM feeders f 
    WHERE feeder=f.email AND _checked_=1
    ;
END $$
DELIMITER ;

DELIMITER $$
CREATE OR REPLACE PROCEDURE getaccount(feeder VARCHAR(64),password VARCHAR(64), checked INT, pet UUID) 
BEGIN
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,checked);
    SELECT a.id, a.name, a.alias, fa.role
	FROM feeders f, feeders_pets fp, accounts a, pets p   
    WHERE _checked_=1 
        AND f.email=feeder AND f.id=fa.feeder 
        AND fa.account=a.id AND a.id=p.account 
        AND p.id=pet 
    ;
END $$
DELIMITER ;

DELIMITER $$
CREATE OR REPLACE PROCEDURE getpet(feeder VARCHAR(64),password VARCHAR(64), checked INT, pet UUID) 
BEGIN
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,checked);
    SELECT p.id, p.name, p.type, p.race, fp.role, 
        a.id as 'accountid' , a.name as 'accountname', a.alias as 'accountalias', fa.role as 'accountrole'
    FROM feeders f, feeders_pets fp, pets p, accounts a, feeders_accounts fa, feeders f2
    WHERE _checked_=1 
        AND feeder=f.email AND f.id=fp.feeder 
        AND fp.pet=pet AND fp.role IN (${ROLE_PET_FULL},${ROLE_PET_CHILD},${ROLE_PET_READONLY}) AND fp.pet=p.id 
        AND p.account=a.id AND a.id=fa.account 
        AND fa.feeder=f2.id AND f2.email=feeder 
    ;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE getfeedingrecords(token VARCHAR(160), issimulator BOOLEAN, 
    feeder VARCHAR(64), password VARCHAR(64), checked INT, 
    pet UUID, recordnumber INT) 
BEGIN  
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,checked);
    CALL getfeeder(feeder,password,_checked_);
    CALL getpet(feeder,password,_checked_,pet);
    SELECT date_format(r.timestamp,'%Y-%m-%dT%H:%i:%sZ') AS 'timestamp',            
        r.feeder, r.quantity AS 'portion', rf.alias, rf.name
	FROM feeders f, feeders_pets fp, feeds r, feeders rf
    WHERE feeder=f.email AND f.id=fp.feeder AND fp.pet=pet AND fp.role IN (${ROLE_PET_FULL},${ROLE_PET_CHILD},${ROLE_PET_READONLY})
        AND fp.pet=r.pet AND r.feeder=rf.id AND _checked_=1
	ORDER BY r.timestamp DESC LIMIT recordnumber
    ;
    CALL inserttoken(token, issimulator, feeder, pet);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE getfeeds(token VARCHAR(160), issimulator BOOLEAN, 
    feeder VARCHAR(64), password VARCHAR(64), 
    pet UUID, recordnumber INT) 
BEGIN  
    CALL getfeedingrecords(token, issimulator, feeder, password, 0, pet, recordnumber);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE getlastupdated(token VARCHAR(160), issimulator BOOLEAN, 
    feeder VARCHAR(64), password VARCHAR(64), 
    pet UUID) 
BEGIN  
    CALL getfeedingrecords(token, issimulator, feeder, password, 0, pet, 1);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE inserttoken(token VARCHAR(160), issimulator BOOLEAN, 
    feeder VARCHAR(64), pet UUID) 
BEGIN  
    SELECT COUNT(token) INTO @count 
    FROM feeders f, feeders_pets fp, tokens t
    WHERE feeder=f.email AND f.id=fp.feeder AND fp.pet=pet AND fp.role IN (${ROLE_PET_FULL},${ROLE_PET_CHILD},${ROLE_PET_READONLY})
        AND fp.feeder=t.feeder AND fp.pet=t.pet AND t.token=token AND t.issimulator=issimulator;
    IF @count=0 THEN   
        INSERT INTO tokens (feeder, pet, token, issimulator)
        SELECT f.id, pet, token, issimulator 
        FROM feeders f, feeders_pets fp
        WHERE feeder=f.email AND f.id=fp.feeder AND fp.pet=pet AND fp.role IN (${ROLE_PET_FULL},${ROLE_PET_CHILD},${ROLE_PET_READONLY});
	END IF;
END $$
DELIMITER ;

DELIMITER $
CREATE PROCEDURE gettokens(token VARCHAR(160), issimulator BOOLEAN, pet UUID) 
BEGIN  
    SELECT t.token, t.issimulator FROM tokens t WHERE (t.token<>token OR t.issimulator<>issimulator) AND t.pet=pet ;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE addfeed(token VARCHAR(160), issimulator BOOLEAN, 
    feeder VARCHAR(64),password VARCHAR(64), 
    pet UUID, recordnumber INT, 
    timestamp TIMESTAMP, quantity FLOAT(3.2)) 
BEGIN  
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,0);
    INSERT INTO feeds (pet,timestamp,feeder,quantity)        
    SELECT fp.pet, timestamp, f.id, quantity FROM feeders f, feeders_pets fp
    WHERE f.email=feeder AND f.id=fp.feeder AND fp.pet=pet AND fp.role IN (${ROLE_PET_FULL},${ROLE_PET_CHILD},${ROLE_PET_READONLY}) AND _checked_=1;
    CALL getfeedingrecords(token, issimulator, feeder, password, _checked_, pet, recordnumber);
    CALL gettokens(token, issimulator, pet);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE delfeed(token VARCHAR(160), issimulator BOOLEAN, 
    feeder VARCHAR(64),password VARCHAR(64), 
    pet UUID, recordnumber INT, 
    timestamp TIMESTAMP) 
BEGIN  
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,0);
    DELETE FROM feeds
    WHERE pet=feeds.pet
    AND timestamp=feeds.timestamp 
    AND feeds.feeder IN (
            SELECT f.id 
            FROM feeders f, feeders_pets fp 
            WHERE feeder=f.email 
            AND f.id=fp.feeder 
            AND fp.role IN (${ROLE_PET_FULL},${ROLE_PET_CHILD}))
    ;
    CALL getfeedingrecords(token, issimulator, feeder, password, _checked_, pet, recordnumber);
END $$
DELIMITER ;

DELIMITER $$
CREATE OR REPLACE PROCEDURE getfeederpets(pFeeder VARCHAR(64), pPassword VARCHAR(64))
BEGIN
    DECLARE vChecked INT DEFAULT checkpassword(pFeeder, pPassword, 0);
    CALL getfeeder(pFeeder, pPassword, vChecked);
    SELECT p.id, p.name, p.type, p.race, fp.role,
        a.id as 'accountid' , a.name as 'accountname', a.alias as 'accountalias', fa.role as 'accountrole'
        FROM feeders f, feeders_pets fp, pets p, accounts a, feeders_accounts fa, feeders f2
		WHERE f.email=pFeeder AND f.id=fp.feeder AND fp.pet=p.id AND fp.role IN (${ROLE_PET_FULL},${ROLE_PET_CHILD},${ROLE_PET_READONLY})
        AND p.account=a.id 
        AND a.id=fa.account AND fa.feeder=f2.id AND f2.email=pFeeder
        AND vChecked=1 ;
END $$
DELIMITER ;

GRANT EXECUTE ON PROCEDURE ${database}.getfeederpets TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.getlastupdated TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.getfeeds TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.addfeed TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.delfeed TO '${dbuser}'@'%';

