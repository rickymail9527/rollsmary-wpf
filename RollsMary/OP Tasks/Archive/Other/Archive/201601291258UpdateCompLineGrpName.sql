BEGIN TRAN
UPDATE dbo.mCompanyLineGrp
SET
dbo.mCompanyLineGrp.wLineGrpCompCName = N'銀河卡利會',
dbo.mCompanyLineGrp.wLineGrpCompEName = N'銀河卡利會'
WHERE wExpireYearMth = '' AND wHaveCounter > 0 AND wLineGrp = 'Q' AND dbo.mCompanyLineGrp.wCompNo = 24

UPDATE dbo.mCompanyLineGrp
SET
dbo.mCompanyLineGrp.wLineGrpCompCName = N'凱旋門勵揚會',
dbo.mCompanyLineGrp.wLineGrpCompEName = N'凱旋門勵揚會'
WHERE wExpireYearMth = '' AND wHaveCounter > 0 AND wLineGrp = 'F'

UPDATE dbo.mCompanyLineGrp
SET
dbo.mCompanyLineGrp.wLineGrpCompCName = N'銀河無名會',
dbo.mCompanyLineGrp.wLineGrpCompEName = N'銀河無名會'
WHERE wExpireYearMth = '' AND wHaveCounter > 0 AND wLineGrp = 'R'
COMMIT TRAN

---------------------------
select * from mCompanyLineGrp
WHERE wExpireYearMth = '' AND wHaveCounter > 0 AND wLineGrp = 'Q' AND dbo.mCompanyLineGrp.wCompNo = 24
select * from mCompanyLineGrp
WHERE wExpireYearMth = '' AND wHaveCounter > 0 AND wLineGrp = 'F'
select * from mCompanyLineGrp
WHERE wExpireYearMth = '' AND wHaveCounter > 0 AND wLineGrp = 'R'