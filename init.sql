
INSERT INTO feeders (feeder,name,email)
VALUES('owner','Account Owner','owner@wfb.org'),
('feeder','Feeder','feeder@wfb.org'),

INSERT INTO accounts (email,telephone) 
VALUES('owner@wfb.org','+0123456789');

INSERT INTO accounts_feeders (account,feeder)
VALUES('owner@wfb.org','feeder@wfb.org'),
('owner@wfb.org','feeder@wfb.org');

INSERT INTO pets (pet,account,type,race)
VALUES('pet','owner@wfb.org','Mamal','Black');

INSERT INTO feeds (pet,account,timestamp,feeder,quantity)
VALUES('pet','owner@wfb.org','2024-11-17 07:00:00.000','feeder@wfb.org',1.0);
