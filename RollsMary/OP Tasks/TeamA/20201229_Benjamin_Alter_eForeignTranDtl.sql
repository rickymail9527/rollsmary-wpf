/*--------------------------------------------------------------------------------------------
	Alter Column of dbo.eForeignTranDtl.wFollowStaffTel 
	from VARCHAR(26) to NVARCHAR(100)
-----------------------------------------------------------------------------------------------*/
ALTER TABLE dbo.eForeignTranDtl DROP CONSTRAINT [DF__eForeignT__wFoll__1E87C053]

ALTER	TABLE dbo.eForeignTranDtl ALTER COLUMN wFollowStaffTel NVARCHAR(100) NOT NULL

ALTER TABLE dbo.eForeignTranDtl ADD CONSTRAINT [DF__eForeignT__wFoll__1E87C053] DEFAULT ('') FOR wFollowStaffTel

