
CREATE DATABASE IF NOT EXISTS wfbtst;

USE wfbtst;

CREATE TABLE IF NOT EXISTS feeders (
    email VARCHAR(64) NOT NULL PRIMARY KEY,
    feeder VARCHAR(64) NOT NULL,
    name VARCHAR(64) NOT NULL
);

CREATE TABLE IF NOT EXISTS accounts (
    email VARCHAR(64) NOT NULL PRIMARY KEY,
    telephone VARCHAR(32) NOT NULL,
    CONSTRAINT fk_accounts_email FOREIGN KEY (email) REFERENCES feeders (email)
);

CREATE TABLE IF NOT EXISTS accounts_feeders (
    account VARCHAR(64) NOT NULL,
    feeder VARCHAR(64) NOT NULL,
    CONSTRAINT pk_accounts_feeders PRIMARY KEY (account,feeder),
    CONSTRAINT fk_accounts_feeders_feeder FOREIGN KEY (feeder) REFERENCES feeders (email),
    CONSTRAINT fk_accounts_feeders_account FOREIGN KEY (account) REFERENCES accounts (email)
);

CREATE TABLE IF NOT EXISTS pets (
    pet VARCHAR(64) NOT NULL,
    account VARCHAR(64) NOT NULL,
    CONSTRAINT fk_pets_account FOREIGN KEY (account) REFERENCES accounts (email),
    CONSTRAINT uk_pets_account_pet UNIQUE KEY (account,pet),
    type VARCHAR(64) NOT NULL,
    race VARCHAR(64) NOT NULL
);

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
CREATE OR REPLACE USER tst@localhost IDENTIFIED VIA unix_socket ; 
GRANT SELECT ON TABLE wfbtst.feeders TO tst@localhost;
GRANT INSERT, DELETE, SELECT ON TABLE wfbtst.feeds TO tst@localhost;
GRANT INSERT, DELETE, SELECT ON TABLE wfbtst.tokens TO tst@localhost;
