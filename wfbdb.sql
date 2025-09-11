
CREATE DATABASE IF NOT EXISTS wfb;

USE wfb;

CREATE TABLE IF NOT EXISTS feeders (
    email VARCHAR(64) NOT NULL PRIMARY KEY,
    feeder VARCHAR(64) NOT NULL,
    name VARCHAR(64) NOT NULL
);

INSERT INTO feeders (feeder,name,email)
VALUES('gude','Guillaume Devillers','guillaume@meandre.eu'),
('claire','Claire Dufour','clairedufour@free.fr'),
('lilas','Lilas Devillers','lilas.devillers@gmail.com'),
('madeleine','Madeleine Devillers','madeleinedevillers22@gmail.com'),
('celeste','Celeste Devillers','celeste.devillers@gmail.com'),
('eve','Eve Devillers','evegdevillers@gmail.com');

CREATE TABLE IF NOT EXISTS accounts (
    email VARCHAR(64) NOT NULL PRIMARY KEY,
    telephone VARCHAR(32) NOT NULL,
    CONSTRAINT fk_accounts_email FOREIGN KEY (email) REFERENCES feeders (email)
);

INSERT INTO accounts (email,telephone) 
VALUES('guillaume@meandre.eu','+491724568857'),('clairedufour@free.fr','+4915778187976');

CREATE TABLE IF NOT EXISTS accounts_feeders (
    account VARCHAR(64) NOT NULL,
    feeder VARCHAR(64) NOT NULL,
    CONSTRAINT pk_accounts_feeders PRIMARY KEY (account,feeder),
    CONSTRAINT fk_accounts_feeders_feeder FOREIGN KEY (feeder) REFERENCES feeders (email),
    CONSTRAINT fk_accounts_feeders_account FOREIGN KEY (account) REFERENCES accounts (email)
);

INSERT INTO accounts_feeders (account,feeder)
VALUES('guillaume@meandre.eu','guillaume@meandre.eu'),
('guillaume@meandre.eu','clairedufour@free.fr'),
('guillaume@meandre.eu','lilas.devillers@gmail.com'),
('guillaume@meandre.eu','madeleinedevillers22@gmail.com'),
('guillaume@meandre.eu','celeste.devillers@gmail.com'),
('guillaume@meandre.eu','evegdevillers@gmail.com'),
('clairedufour@free.fr','clairedufour@free.fr'),
('clairedufour@free.fr','lilas.devillers@gmail.com');

CREATE TABLE IF NOT EXISTS pets (
    pet VARCHAR(64) NOT NULL,
    account VARCHAR(64) NOT NULL,
    CONSTRAINT fk_pets_account FOREIGN KEY (account) REFERENCES accounts (email),
    CONSTRAINT uk_pets_account_pet UNIQUE KEY (account,pet),
    type VARCHAR(64) NOT NULL,
    race VARCHAR(64) NOT NULL
);

INSERT INTO pets (pet,account,type,race)
VALUES('Blaise','guillaume@meandre.eu','Chat','English Short Hair'),
('Saucisse','guillaume@meandre.eu','Chat','Stray Cat'),
('Achille','clairedufour@free.fr','Chien','Labrador');

CREATE TABLE IF NOT EXISTS feeds (
    pet VARCHAR(64) NOT NULL,
    account VARCHAR(64) NOT NULL,
    CONSTRAINT fk_feeds_account_pet FOREIGN KEY (account,pet) REFERENCES pets (account,pet),
    timestamp TIMESTAMP NOT NULL,
    CONSTRAINT uk_feeds_account_pet_timestamp UNIQUE KEY (account,pet,timestamp),
    feeder VARCHAR(64) NOT NULL,
    CONSTRAINT fk_feeds_account_feeder FOREIGN KEY (account,feeder) REFERENCES accounts_feeders (account,feeder),
    quantity FLOAT(3,2) DEFAULT 1.00
);

INSERT INTO feeds (pet,account,timestamp,feeder,quantity)
VALUES('Blaise','guillaume@meandre.eu','2024-11-17 07:00:00.000','clairedufour@free.fr',1.0),
('Saucisse','guillaume@meandre.eu','2024-11-17 07:00:00.000','guillaume@meandre.eu',0.25);

CREATE TABLE IF NOT EXISTS tokens (
    account VARCHAR(64) NOT NULL,
    feeder VARCHAR(64) NOT NULL,
    pet VARCHAR(64) NOT NULL,
    token VARCHAR(160) NOT NULL,
    CONSTRAINT pk_tokens PRIMARY KEY (account,feeder,pet,token),
    CONSTRAINT fk_tokens_account_pet FOREIGN KEY (account,pet) REFERENCES pets (account,pet),
    CONSTRAINT fk_tokens_account_feeder FOREIGN KEY (account,feeder) REFERENCES accounts_feeders (account,feeder)
);

# CREATE OR REPLACE USER wfb@localhost IDENTIFIED VIA unix_socket OR mysql_native_password USING 'invalid'; 
CREATE OR REPLACE USER wfb@localhost IDENTIFIED VIA unix_socket ; 
GRANT SELECT ON TABLE wfb.feeders TO wfb@localhost;
GRANT INSERT, DELETE, SELECT ON TABLE wfb.feeds TO wfb@localhost;
GRANT INSERT, DELETE, SELECT ON TABLE wfb.tokens TO wfb@localhost;
