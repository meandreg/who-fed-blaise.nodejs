
USE ${database};

CREATE TABLE wfb_roles (
    id INT,
    short VARCHAR(16), 
    description VARCHAR(64),
    CONSTRAINT v${version}_pk_feeder_roles PRIMARY KEY (id)
);

INSERT INTO wfb_roles VALUES (1000,'root','Root user'),(100,'Developer','Developer'),(10,'admin','Administrator'),(0,'user','User');

CREATE TABLE v${version}_feeders (
    id UUID DEFAULT UUID(),
    email VARCHAR(64) UNIQUE,
    alias VARCHAR(16) NOT NULL,
    name VARCHAR(64) NOT NULL, 
    password VARCHAR(64),
    telephone VARCHAR(32),
    role INT DEFAULT 0,
    CONSTRAINT v${version}_feeders_pk PRIMARY KEY (id),
    CONSTRAINT v${version}_feeders_fk_wfb_role_v2 FOREIGN KEY (role) REFERENCES wfb_roles (id)
);

INSERT INTO v${version}_feeders (email, name, alias)
SELECT email, name, feeder FROM feeders;

CREATE TABLE v${version}_accounts (
    id UUID DEFAULT UUID(),
    alias VARCHAR(16) NOT NULL,
    name VARCHAR(64) NOT NULL,
    CONSTRAINT v${version}_accounts_pk PRIMARY KEY (id)
);

INSERT INTO v${version}_accounts (alias,name)
SELECT f.feeder,f.name FROM accounts a, feeders f
WHERE a.email=f.email;

CREATE TABLE account_roles (
    id INT,
    short VARCHAR(16),
    description VARCHAR(64),
    CONSTRAINT v${version}_feeder_pk_roles PRIMARY KEY (id)
);

INSERT INTO account_roles VALUES (100,'owner','Owner'),(10,'admin','Administrator'),(0,'user','User');

CREATE TABLE feeders_accounts (
    feeder UUID NOT NULL,
    account UUID NOT NULL,
    role INT DEFAULT 0,
    CONSTRAINT v${version}_feeders_pk_accounts PRIMARY KEY (feeder,account),
    CONSTRAINT v${version}_feeders_fk_accounts_feeder FOREIGN KEY (feeder) REFERENCES v${version}_feeders (id),
    CONSTRAINT v${version}_feeders_fk_accounts_account FOREIGN KEY (account) REFERENCES v${version}_accounts (id),
    CONSTRAINT v${version}_feeders_fk_accounts_role FOREIGN KEY (role) REFERENCES account_roles (id)
);

INSERT INTO feeders_accounts (feeder,account,role)
SELECT nf.id, na.id, 100
FROM v${version}_accounts na, feeders f, v${version}_feeders nf
WHERE na.alias=f.feeder AND f.email=nf.email;

INSERT INTO feeders_accounts (feeder,account,role)
SELECT nf.id, na.id, 0
FROM v${version}_accounts na, feeders fa, accounts_feeders af, feeders f, v${version}_feeders nf
WHERE na.alias=fa.feeder AND fa.email=af.account AND af.feeder=f.email AND f.email=nf.email AND af.account<>f.email;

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

INSERT INTO v${version}_pets(name,account,type,race)
SELECT p.pet, fa.account, p.type, p.race
FROM pets p, v${version}_feeders nf, feeders_accounts fa
WHERE p.account=nf.email AND nf.id=fa.feeder AND fa.role=100;

CREATE TABLE pet_roles (
    id INT,
    short VARCHAR(16),
    description VARCHAR(64),
    CONSTRAINT v${version}_pet_roles_pk PRIMARY KEY (id)
);

INSERT INTO pet_roles 
VALUES (100,'user','Fully fledge feeder')
,(10,'child','Limited configuration user')
,(0,'read','Read only user');

CREATE TABLE pets_feeders (
    feeder UUID NOT NULL,
    pet UUID NOT NULL,
    role INT DEFAULT 0,
    CONSTRAINT v${version}_pets_feeders_pk PRIMARY KEY (feeder,pet),
    CONSTRAINT v${version}_pets_feeders_fk_feeder FOREIGN KEY (feeder) REFERENCES v${version}_feeders (id),
    CONSTRAINT v${version}_pets_feeders_fk_pet FOREIGN KEY (pet) REFERENCES v${version}_pets (id),
    CONSTRAINT v${version}_pets_feeders_fk_role FOREIGN KEY (role) REFERENCES pet_roles (id)
);

INSERT INTO pets_feeders (pet,feeder,role)
SELECT np.id, nf.id, 100
FROM v${version}_pets np, pets p, accounts_feeders af, v${version}_feeders nf
WHERE np.name=p.pet AND p.account=af.account AND af.feeder=nf.email
ORDER BY np.name;


CREATE TABLE v${version}_feeds (
    pet UUID NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    feeder UUID NOT NULL,
    quantity FLOAT(3,2) DEFAULT 1.00,
    CONSTRAINT v${version}_feeds_fk_pet FOREIGN KEY (pet) REFERENCES v${version}_pets (id),
    CONSTRAINT v${version}_feeds_fk_feeder FOREIGN KEY (feeder) REFERENCES v${version}_feeders (id),
    CONSTRAINT v${version}_feeds_uk_pet_timestamp UNIQUE KEY (pet,timestamp)
);

INSERT INTO v${version}_feeds (pet,timestamp,feeder,quantity)
SELECT p.id, timestamp, f.id, quantity
FROM feeds, v${version}_pets p, v${version}_feeders f
WHERE feeds.pet=p.name AND feeds.feeder=f.email
ORDER BY timestamp DESC LIMIT 100;

CREATE TABLE v${version}_tokens (
    feeder UUID NOT NULL,
    pet UUID NOT NULL,
    token VARCHAR(160) NOT NULL,
    CONSTRAINT v${version}_tokens_pk PRIMARY KEY (feeder,pet,token),
    CONSTRAINT v${version}_tokens_fk_pet FOREIGN KEY (pet) REFERENCES v${version}_pets (id),
    CONSTRAINT v${version}_tokens_fk_feeder FOREIGN KEY (feeder) REFERENCES v${version}_feeders (id)
);

INSERT INTO v${version}_tokens (feeder,pet,token)
SELECT f.id, p.id, token
FROM tokens, v${version}_pets p, v${version}_feeders f
WHERE tokens.pet=p.name AND tokens.feeder=f.email;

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
CREATE PROCEDURE getpet(feeder VARCHAR(64),password VARCHAR(64), checked INT, pet UUID) 
BEGIN
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,checked);
    SELECT f.email as 'feeder', f.alias, pf.role, p.id, p.name, a.alias as 'account', p.type, p.race
	FROM feeders f, pets_feeders pf, pets p, accounts a 
    WHERE feeder=f.email AND f.id=pf.feeder AND pf.pet=pet AND pf.role>=0 AND pf.pet=p.id AND p.account=a.id
        AND _checked_=1
    ;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE getfeedingrecords(token VARCHAR(160), feeder VARCHAR(64), password VARCHAR(64), checked INT, pet UUID, recordnumber INT) 
BEGIN  
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,checked);
    CALL getpet(feeder,password,_checked_,pet);
    SELECT date_format(r.timestamp,'%Y-%m-%dT%H:%i:%sZ') AS 'timestamp',            
        r.feeder, r.quantity AS 'portion', rf.alias, rf.name
	FROM feeders f, pets_feeders pf, feeds r, feeders rf
    WHERE feeder=f.email AND f.id=pf.feeder AND pf.pet=pet AND pf.role>=0 AND pf.pet=r.pet AND r.feeder=rf.id AND _checked_=1
	ORDER BY r.timestamp DESC LIMIT recordnumber
    ;
    CALL inserttoken(token, feeder, pet);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE getfeeds(token VARCHAR(160), feeder VARCHAR(64), password VARCHAR(64), pet UUID, recordnumber INT) 
BEGIN  
    CALL getfeedingrecords(token, feeder, password, 0, pet, recordnumber);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE inserttoken(token VARCHAR(160), feeder VARCHAR(64), pet UUID) 
BEGIN  
    SELECT COUNT(token) INTO @count 
    FROM feeders f, pets_feeders pf, tokens t
    WHERE feeder=f.email AND f.id=pf.feeder AND pf.pet=pet AND pf.role>=0
            AND pf.feeder=t.feeder AND pf.pet=t.pet AND t.token=token;
    IF @count=0 THEN   
        INSERT INTO tokens (feeder, pet, token)
        SELECT f.id, pet, token 
        FROM feeders f, pets_feeders pf
        WHERE feeder=f.email AND f.id=pf.feeder AND pf.pet=pet AND pf.role>=0;
	END IF;
END $$
DELIMITER ;

DELIMITER $
CREATE PROCEDURE gettokens(token VARCHAR(160), pet UUID) 
BEGIN  
    SELECT t.token FROM tokens t WHERE t.token<>token AND t.pet=pet ;
END $$
DELIMITER ;

--DELIMITER $
--CREATE FUNCTION getupdatedpet(token VARCHAR(160)) RETURNS UUID
--BEGIN  
--    DECLARE petid UUID;
--    SELECT t.pet INTO petid
--    FROM tokens t, feeds r 
--    WHERE t.token=token AND t.pet=r.pet 
--    ORDER BY r.timestamp DESC LIMIT 1 ;
--    RETURN petid;
--END $$
--DELIMITER ;

DELIMITER $$
CREATE PROCEDURE addfeed(token VARCHAR(160), feeder VARCHAR(64),password VARCHAR(64), pet UUID, timestamp TIMESTAMP, quantity FLOAT(3.2), recordnumber INT) 
BEGIN  
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,0);
    INSERT INTO feeds (pet,timestamp,feeder,quantity)        
    SELECT pf.pet, timestamp, f.id, quantity FROM feeders f, pets_feeders pf
    WHERE f.email=feeder AND f.id=pf.feeder AND pf.pet=pet AND pf.role>0 AND _checked_=1;
    CALL getfeedingrecords(token, feeder, password, _checked_, pet, recordnumber);
    CALL gettokens(token, pet);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE delfeed(token VARCHAR(160), feeder VARCHAR(64),password VARCHAR(64), pet UUID, timestamp TIMESTAMP, recordnumber INT) 
BEGIN  
    DECLARE _checked_ INT DEFAULT checkpassword(feeder,password,0);
    DELETE FROM feeds
    WHERE pet=feeds.pet
    AND timestamp=feeds.timestamp 
    AND feeds.feeder IN (
            SELECT f.id 
            FROM feeders f, pets_feeders pf 
            WHERE feeder=f.email 
            AND f.id=pf.feeder 
            AND pf.role>0)
    ;
    CALL getfeedingrecords(token, feeder, password, _checked_, pet, recordnumber);
END $$
DELIMITER ;

DELIMITER $$
CREATE OR REPLACE PROCEDURE getfeederpets(pFeeder VARCHAR(64), pPassword VARCHAR(64))
BEGIN
    DECLARE vChecked INT DEFAULT checkpassword(pFeeder, pPassword, 0);
    SELECT f.email as 'feeder', f.alias as 'alias', pf.role, p.id, p.name, p.type, p.race, a.alias as 'account'
        FROM feeders f, pets_feeders pf, pets p, accounts a
		WHERE f.email='user@wfb.com' AND f.id=pf.feeder AND pf.pet=p.id AND p.account=a.id 
        AND vChecked=1 ;
END $$
DELIMITER ;

--CREATE OR REPLACE USER '${dbuser}'@'%' IDENTIFIED by '${dbpassword}' ; 
GRANT EXECUTE ON PROCEDURE ${database}.getfeederpets TO '${dbuser}'@'%';
--GRANT EXECUTE ON FUNCTION ${database}.getupdatedpet TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.getfeeds TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.addfeed TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.delfeed TO '${dbuser}'@'%';
--GRANT SELECT ON TABLE ${database}.feeders TO '${dbuser}'@'%';
--GRANT SELECT ON TABLE ${database}.pets TO '${dbuser}'@'%';
--GRANT SELECT ON TABLE ${database}.feeders_accounts TO '${dbuser}'@'%';
--GRANT INSERT, DELETE, SELECT ON TABLE ${database}.feeds TO '${dbuser}'@'%';
--GRANT INSERT, DELETE, SELECT ON TABLE ${database}.tokens TO '${dbuser}'@'%';

DELIMITER $$
CREATE FUNCTION v1getpetid(account VARCHAR(64), pet VARCHAR(64)) RETURNS UUID
BEGIN  
    DECLARE petid UUID;
    SELECT p.id INTO petid
	FROM pets p, feeders_accounts fa, feeders a
    WHERE p.name=pet AND p.account=fa.account AND fa.role=100 AND fa.feeder=a.id AND a.email=account
    ;
    RETURN petid;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE v1getfeederaccounts(feeder VARCHAR(64)) 
BEGIN  
    SELECT o.email as 'account'
	FROM feeders f, feeders_accounts fa, feeders_accounts af, feeders o
    WHERE feeder=f.email AND f.id=fa.feeder AND fa.account=af.account AND af.role=100 AND af.feeder=o.id ;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE v1getaccountpets(account VARCHAR(64)) 
BEGIN  
    SELECT p.name as 'petname'
	FROM feeders o, feeders_accounts af, pets p
    WHERE account=o.email AND o.id=af.feeder AND af.role=100 AND af.account=p.account ;
END $$
DELIMITER ;


DELIMITER $$
CREATE PROCEDURE v1getfeeds(token VARCHAR(160), account VARCHAR(64), feeder VARCHAR(64), pet VARCHAR(64), recordnumber INT) 
BEGIN  
    SET @petid = v1getpetid(account,pet);  
    CALL getpet(feeder,@petid);
    SELECT date_format(r.timestamp,'%Y-%m-%dT%H:%i:%sZ') AS 'timestamp',            
        f.email, r.quantity AS 'portion', f.alias
	FROM pets_feeders pf, feeders f, feeds r
    WHERE r.pet=@petid AND r.pet=pf.pet AND pf.feeder=f.id 
    ORDER BY r.timestamp DESC LIMIT recordnumber
    ;
    CALL inserttoken(token, feeder, @petid);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE v1addfeed(token VARCHAR(160), account VARCHAR(64), feeder VARCHAR(64), pet VARCHAR(64), timestamp TIMESTAMP, quantity FLOAT(3.2), recordnumber INT) 
BEGIN  
    SET @petid = v1getpetid(account,pet);   
    INSERT INTO feeds (pet,timestamp,feeder,quantity)        
    SELECT pf.pet, timestamp, f.id, quantity FROM feeders f, pets_feeders pf
    WHERE f.email=feeder AND f.id=pf.feeder AND pf.pet=@petid AND pf.role>0;
    CALL v1getfeeds(token, account, feeder, pet, recordnumber);
    CALL gettokens(token, @petid);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE v1delfeed(token VARCHAR(160), account VARCHAR(64), feeder VARCHAR(64), pet VARCHAR(64), timestamp TIMESTAMP, recordnumber INT) 
BEGIN  
    SET @petid = v1getpetid(account,pet);   
    DELETE FROM feeds
    WHERE @petid=feeds.pet
    AND timestamp=feeds.timestamp 
    AND feeds.feeder IN (
            SELECT f.id 
            FROM feeders f, pets_feeders pf 
            WHERE feeder=f.email 
            AND f.id=pf.feeder 
            AND pf.role>0)
    ;
    CALL v1getfeeds(token, account, feeder, pet, recordnumber);
END $$
DELIMITER ;

GRANT EXECUTE ON PROCEDURE ${database}.v1getfeederaccounts TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.v1getaccountpets TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.v1getfeeds TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.v1addfeed TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.v1delfeed TO '${dbuser}'@'%';

# Test Feeders

--INSERT INTO feeders (alias,role,name,email)
--VALUES('OwnerAlias',1000,'Test Owner','owner@wfb.com');

--INSERT INTO feeders (alias,name,email)
--VALUES ('UserAlias','Test User','user@wfb.com');

# Test Accounts

--INSERT INTO accounts (alias,name)
--VALUES ('TestAccount','Test Account');

# Accounts feeders

--INSERT INTO feeders_accounts (account,feeder,role)
--SELECT a.id,f.id,100 FROM accounts a, feeders f WHERE a.alias='TestAccount' AND f.alias='OwnerAlias';

--INSERT INTO feeders_accounts (account,feeder,role)
--SELECT a.id,f.id,10 FROM accounts a, feeders f WHERE a.alias='TestAccount' AND f.alias='UserAlias';

# Pets

--INSERT INTO pets (account,name,type,race)
--SELECT a.id,'CatName','Cat','Stray Cat' FROM accounts a WHERE a.alias='TestAccount';
 
--INSERT INTO pets (account,name,type,race)
--SELECT a.id,'DogName','Dog','Labrador' FROM accounts a WHERE a.alias='TestAccount';
 
# Pet feeders roles

--INSERT INTO pets_feeders (pet,feeder,role)
--SELECT p.id, f.id, 100 FROM pets p, feeders f WHERE p.name='CatName' AND f.alias='OwnerAlias';

--INSERT INTO pets_feeders (pet,feeder,role)
--SELECT p.id, f.id, 10 FROM pets p, feeders f WHERE p.name='CatName' AND f.alias='UserAlias';

--INSERT INTO pets_feeders (pet,feeder,role)
--SELECT p.id, f.id, 100 FROM pets p, feeders f WHERE p.name='DogName' AND f.alias='OwnerAlias';

--INSERT INTO pets_feeders (pet,feeder,role)
--SELECT p.id, f.id, 100 FROM pets p, feeders f WHERE p.name='DogName' AND f.alias='UserAlias';

# Feed records

--INSERT INTO feeds (pet,timestamp,feeder,quantity)
--SELECT p.id,now(),f.id,1.0 FROM pets p, feeders f WHERE p.name='CatName' AND f.alias='OwnerAlias';

--INSERT INTO feeds (pet,timestamp,feeder,quantity)
--SELECT p.id,now(),f.id,1.0 FROM pets p, feeders f WHERE p.name='DogName' AND f.alias='UserAlias';

--SELECT * FROM pets;

--SELECT * FROM feeders;
