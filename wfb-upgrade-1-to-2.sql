
CREATE DATABASE IF NOT EXISTS ${database};

USE ${database};

CREATE TABLE wfb_roles (
    id INT,
    short VARCHAR(16), 
    description VARCHAR(64),
    CONSTRAINT pk_feeder_roles PRIMARY KEY (id)
);

INSERT INTO wfb_roles VALUES (1000,'root','Root user'),(100,'Developer','Developer'),(10,'admin','Administrator'),(0,'user','User');

ALTER TABLE accounts DROP CONSTRAINT fk_accounts_email;
ALTER TABLE accounts_feeders DROP CONSTRAINT fk_accounts_feeders_feeder;
ALTER TABLE accounts_feeders DROP CONSTRAINT fk_accounts_feeders_account;
ALTER TABLE pets DROP CONSTRAINT fk_pets_account;
ALTER TABLE pets DROP CONSTRAINT uk_pets_account_pet;
ALTER TABLE feeds DROP CONSTRAINT fk_feeds_account_pet ;
ALTER TABLE feeds DROP CONSTRAINT uk_feeds_account_pet_timestamp ;
ALTER TABLE feeds DROP CONSTRAINT fk_feeds_account_feeder;
ALTER TABLE tokens DROP CONSTRAINT pk_tokens;
ALTER TABLE tokens DROP CONSTRAINT fk_tokens_account_pet ;
ALTER TABLE tokens DROP CONSTRAINT fk_tokens_account_feeder ;
ALTER TABLE accounts_feeders DROP PRIMARY KEY;
ALTER TABLE feeders DROP PRIMARY KEY;
ALTER TABLE accounts DROP PRIMARY KEY;

ALTER TABLE feeders 
    ADD COLUMN id UUID DEFAULT UUID(),
    RENAME COLUMN feeder TO alias,
    ADD COLUMN telephone VARCHAR(32),
    ADD COLUMN role INT DEFAULT 0,
    ADD CONSTRAINT pk_feeders PRIMARY KEY (id),
    ADD CONSTRAINT fk_feeders_wfb_role FOREIGN KEY (role) REFERENCES wfb_roles (id)
;

ALTER TABLE accounts 
    ADD id UUID DEFAULT UUID(),
    ADD alias VARCHAR(16) NOT NULL,
    ADD name VARCHAR(64) NOT NULL,
    ADD owner UUID,
    DROP COLUMN telephone,
    ADD CONSTRAINT pk_accounts PRIMARY KEY (id),
    ADD CONSTRAINT fk_accounts_admin FOREIGN KEY (owner) REFERENCES feeders (id)
;

UPDATE accounts
    SET owner = (SELECT if FROM feeders a WHERE )

CREATE TABLE account_roles (
    id INT,
    short VARCHAR(16),
    description VARCHAR(64),
    CONSTRAINT pk_feeder_roles PRIMARY KEY (id)
);

INSERT INTO account_roles VALUES (100,'owner','Owner'),(10,'admin','Administrator'),(0,'user','User');

DROP TABLE account_feeders CASCADE;

CREATE TABLE feeders_accounts (
    feeder UUID NOT NULL,
    account UUID NOT NULL,
    role INT DEFAULT 0,
    CONSTRAINT pk_feeders_accounts PRIMARY KEY (feeder,account),
    CONSTRAINT fk_feeders_accounts_feeder FOREIGN KEY (feeder) REFERENCES feeders (id),
    CONSTRAINT fk_feeders_accounts_account FOREIGN KEY (account) REFERENCES accounts (id),
    CONSTRAINT fk_feeders_accounts_role FOREIGN KEY (role) REFERENCES account_roles (id)
);

ALTER TABLE pets (
    ADD COLUMN id UUID DEFAULT UUID(),
    RENAME COLUMN pet TO name,
    DROP COLUMN account CASCADE,
    ADD account UUID NOT NULL,
    DROP CONSTRAINT fk_pets_account,
    DROP CONSTRAINT uk_pets_account_pet,
    ADD CONSTRAINT pk_pets PRIMARY KEY (id),
    ADD CONSTRAINT fk_pets_account FOREIGN KEY (account) REFERENCES accounts (id),
    ADD CONSTRAINT uk_pets_account_name UNIQUE KEY (account,name),
);

CREATE TABLE pet_roles (
    id INT,
    short VARCHAR(16),
    description VARCHAR(64),
    CONSTRAINT pk_pet_roles PRIMARY KEY (id)
);

INSERT INTO pet_roles 
VALUES (100,'user','Fully fledge feeder')
,(10,'child','Limited configuration user')
,(0,'read','Read only user');

CREATE TABLE pets_feeders (
    feeder UUID NOT NULL,
    pet UUID NOT NULL,
    role INT DEFAULT 0,
    CONSTRAINT pk_pets_feeders PRIMARY KEY (feeder,pet),
    CONSTRAINT fk_pets_feeders_feeder FOREIGN KEY (feeder) REFERENCES feeders (id),
    CONSTRAINT fk_pets_feeders_pet FOREIGN KEY (pet) REFERENCES pets (id),
    CONSTRAINT fk_pets_feeders_role FOREIGN KEY (role) REFERENCES pet_roles (id)
);


ALTER TABLE feeds (
    RENAME COLUMN pet TO petmail,
    ADD COLUMN pet UUID NOT NULL,
    ADD CONSTRAINT uk_feeds_pet_timestamp UNIQUE KEY (pet,timestamp),
    RENAME COLUMN feeder to feedermail,
    ADD COLUMN feeder UUID NOT NULL
);

CREATE TABLE tokens (
    RENAME COLUMN feeder TO feedermail,
    ADD COLUMN feeder UUID NOT NULL,
    RENAME COLUMN pet TO petname,
    ADD COLUMN pet UUID NOT NULL,
    ADD CONSTRAINT pk_tokens PRIMARY KEY (feeder,pet,token),
    ADD CONSTRAINT fk_tokens_pet FOREIGN KEY (pet) REFERENCES pets (id),
    ADD CONSTRAINT fk_tokens_feeder FOREIGN KEY (feeder) REFERENCES feeders (id)
);

DELIMITER $$
CREATE PROCEDURE getpet(feeder VARCHAR(64), pet UUID) 
BEGIN
    SELECT f.email as 'feeder', f.alias, pf.role, p.id, p.name, a.alias as 'account', p.type, p.race
	FROM feeders f, pets_feeders pf, pets p, accounts a 
    WHERE feeder=f.email AND f.id=pf.feeder AND pf.pet=pet AND pf.role>=0 AND pf.pet=p.id AND p.account=a.id
    ;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE getfeeds(feeder VARCHAR(64), pet UUID, recordnumber INT, token VARCHAR(160)) 
BEGIN  
    CALL getpet(feeder,pet);
    SELECT date_format(r.timestamp,'%Y-%m-%dT%H:%i:%sZ') AS 'timestamp',            
        r.feeder, r.quantity AS 'portion', rf.alias, rf.name
	FROM feeders f, pets_feeders pf, feeds r, feeders rf
    WHERE feeder=f.email AND f.id=pf.feeder AND pf.pet=pet AND pf.role>=0 AND pf.pet=r.pet AND r.feeder=rf.id
	ORDER BY r.timestamp DESC LIMIT recordnumber
    ;
    CALL inserttoken(feeder, pet, token);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE inserttoken(feeder VARCHAR(64), pet UUID, token VARCHAR(160) ) 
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
$
CREATE PROCEDURE gettokens(feeder VARCHAR(64), pet UUID, token VARCHAR(160)) 
BEGIN  
    SELECT t.token FROM tokens t WHERE t.token<>token AND t.pet=pet ;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE addfeed(feeder VARCHAR(64), pet UUID, timestamp TIMESTAMP, quantity FLOAT(3.2), recordnumber INT, token VARCHAR(160)) 
BEGIN  
    INSERT INTO feeds (pet,timestamp,feeder,quantity)        
    SELECT pf.pet, timestamp, f.id, quantity FROM feeders f, pets_feeders pf
    WHERE f.email=feeder AND f.id=pf.feeder AND pf.pet=pet AND pf.role>0;
    CALL getfeeds(feeder,pet,recordnumber,token);
    CALL gettokens(feeder,pet,token);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE delfeed(feeder VARCHAR(64), pet UUID, timestamp TIMESTAMP, recordnumber INT, token VARCHAR(160)) 
BEGIN  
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
    CALL getfeeds(feeder,pet,recordnumber,token);
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE getfeederpets(email VARCHAR(64)) 
BEGIN
    SELECT f.email as feeder, f.alias as alias, pf.role, p.id, p.name, p.type, p.race, a.alias as account
        FROM feeders f, pets_feeders pf, pets p, accounts a
		WHERE f.email=email AND f.id=pf.feeder AND pf.pet=p.id AND p.account=a.id
    ;
END $$
DELIMITER ;



CREATE OR REPLACE USER '${dbuser}'@'%' IDENTIFIED by '${dbpassword}' ; 
GRANT EXECUTE ON PROCEDURE ${database}.getfeederpets TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.getfeeds TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.addfeed TO '${dbuser}'@'%';
GRANT EXECUTE ON PROCEDURE ${database}.delfeed TO '${dbuser}'@'%';
#GRANT SELECT ON TABLE ${database}.feeders TO '${dbuser}'@'%';
#GRANT SELECT ON TABLE ${database}.pets TO '${dbuser}'@'%';
#GRANT SELECT ON TABLE ${database}.feeders_accounts TO '${dbuser}'@'%';
#GRANT INSERT, DELETE, SELECT ON TABLE ${database}.feeds TO '${dbuser}'@'%';
#GRANT INSERT, DELETE, SELECT ON TABLE ${database}.tokens TO '${dbuser}'@'%';
