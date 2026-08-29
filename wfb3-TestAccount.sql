
USE ${database};

INSERT INTO `accounts` VALUES
('4ed8dbe4-a189-11f1-934f-b827ebb5aedc','TestAccount','Test Account');

INSERT INTO `feeders` VALUES
('4ed26d35-a189-11f1-934f-b827ebb5aedc','owner@wfb.com','OwnerAlias','Test Owner',NULL,NULL,1000),
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','user@wfb.com','UserAlias','Test User',NULL,NULL,0);

INSERT INTO `feeders_accounts` VALUES
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','4ed8dbe4-a189-11f1-934f-b827ebb5aedc',10),
('4ed26d35-a189-11f1-934f-b827ebb5aedc','4ed8dbe4-a189-11f1-934f-b827ebb5aedc',100);

INSERT INTO `pets` VALUES
('4ee1b551-a189-11f1-934f-b827ebb5aedc','CatName','4ed8dbe4-a189-11f1-934f-b827ebb5aedc','Cat','Stray Cat'),
('4ee2c2b0-a189-11f1-934f-b827ebb5aedc','DogName','4ed8dbe4-a189-11f1-934f-b827ebb5aedc','Dog','Labrador');

INSERT INTO `pets_feeders` VALUES
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','4ee1b551-a189-11f1-934f-b827ebb5aedc',10),
('4ed26d35-a189-11f1-934f-b827ebb5aedc','4ee1b551-a189-11f1-934f-b827ebb5aedc',100),
('4ed26d35-a189-11f1-934f-b827ebb5aedc','4ee2c2b0-a189-11f1-934f-b827ebb5aedc',100),
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','4ee2c2b0-a189-11f1-934f-b827ebb5aedc',100);

INSERT INTO feeds (pet,timestamp,feeder,quantity) VALUES
('4ee1b551-a189-11f1-934f-b827ebb5aedc',now(),'4ed26d35-a189-11f1-934f-b827ebb5aedc',1.0),
('4ee2c2b0-a189-11f1-934f-b827ebb5aedc',now(),'4ed53a7f-a189-11f1-934f-b827ebb5aedc',0.5);
