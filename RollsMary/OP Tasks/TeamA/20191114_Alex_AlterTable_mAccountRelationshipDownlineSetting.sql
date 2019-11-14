ALTER TABLE dbo.mAccountRelationshipDownlineSetting
ADD wIsContactInBarrierLanRegion varchar(5) NOT NULL
CONSTRAINT D_mAccountRelationshipDownlineSetting_wIsContactInBarrierLanRegion DEFAULT ''
WITH VALUES

ALTER TABLE dbo.mAccountRelationshipDownlineSetting
ADD wIsNotContactInWorld varchar(5) NOT NULL
CONSTRAINT D_mAccountRelationshipDownlineSetting_wIsNotContactInWorld DEFAULT ''
WITH VALUES


ALTER TABLE mAccountRelationshipDownlineSetting 
ALTER COLUMN wBirthdayMealPresentArrangement VARCHAR(20);

ALTER TABLE mAccountRelationshipDownlineSetting 
ALTER COLUMN wTargetAchievedGift VARCHAR(20);

ALTER TABLE mAccountRelationshipDownlineSetting 
ALTER COLUMN wEventInvitation VARCHAR(20);
