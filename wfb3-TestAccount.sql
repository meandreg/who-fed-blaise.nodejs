
USE ${database};

INSERT INTO `accounts` VALUES
('4ed8dbe4-a189-11f1-934f-b827ebb5aedc','TestAccount','Test Account');

INSERT INTO `feeders` VALUES
('4ed26d35-a189-11f1-934f-b827ebb5aedc','owner@wfb.com','OwnerAlias','Test Owner',NULL,NULL,${ROLE_ROOT}),
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','user@wfb.com','UserAlias','Test User',NULL,NULL,${ROLE_USER});

INSERT INTO `feeders_accounts` VALUES
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','4ed8dbe4-a189-11f1-934f-b827ebb5aedc',${ROLE_ACCOUNT_USER}),
('4ed26d35-a189-11f1-934f-b827ebb5aedc','4ed8dbe4-a189-11f1-934f-b827ebb5aedc',${ROLE_ACCOUNT_OWNER});

INSERT INTO `pets` VALUES
('4ee1b551-a189-11f1-934f-b827ebb5aedc','CatName','4ed8dbe4-a189-11f1-934f-b827ebb5aedc','Cat','Stray Cat'),
('4ee2c2b0-a189-11f1-934f-b827ebb5aedc','DogName','4ed8dbe4-a189-11f1-934f-b827ebb5aedc','Dog','Labrador'),
('4ee3d8d6-a189-11f1-934f-b827ebb5aedc','PetName','4ed8dbe4-a189-11f1-934f-b827ebb5aedc','Pet','Pet Race');

INSERT INTO `feeders_pets` VALUES
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','4ee1b551-a189-11f1-934f-b827ebb5aedc',${ROLE_PET_READONLY}),
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','4ee2c2b0-a189-11f1-934f-b827ebb5aedc',${ROLE_PET_CHILD}),
('4ed53a7f-a189-11f1-934f-b827ebb5aedc','4ee3d8d6-a189-11f1-934f-b827ebb5aedc',${ROLE_PET_FULL}),
('4ed26d35-a189-11f1-934f-b827ebb5aedc','4ee1b551-a189-11f1-934f-b827ebb5aedc',${ROLE_PET_FULL}),
('4ed26d35-a189-11f1-934f-b827ebb5aedc','4ee2c2b0-a189-11f1-934f-b827ebb5aedc',${ROLE_PET_FULL});

INSERT INTO feeds (pet,timestamp,feeder,quantity) VALUES
('4ee1b551-a189-11f1-934f-b827ebb5aedc',now(),'4ed26d35-a189-11f1-934f-b827ebb5aedc',1.0),
('4ee2c2b0-a189-11f1-934f-b827ebb5aedc',now(),'4ed53a7f-a189-11f1-934f-b827ebb5aedc',0.5);
