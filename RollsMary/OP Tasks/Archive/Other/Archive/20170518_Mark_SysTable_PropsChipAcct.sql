DECLARE @sCnt INT

SELECT @sCnt = COUNT(1)
FROM dbo.mSysTable mst
WHERE mst.wItemCode = 'PROPS_CHIP_ACCT'

IF (@sCnt = 0)
BEGIN
	INSERT INTO dbo.mSysTable
			( wItemCode ,
			  wDesc ,
			  wValue ,
			  wType ,
			  wCompNo ,
			  wIsEditByUser ,
			  wLocationGrp
			)
	VALUES  ( 'PROPS_CHIP_ACCT' , -- wItemCode - varchar(50)
			  N'®ã¤á¤f' , -- wDesc - nvarchar(100)
			  N'1000012909' , -- wValue - nvarchar(3000)
			  'SYS' , -- wType - varchar(10)
			  0 , -- wCompNo - int
			  0 , -- wIsEditByUser - smallint
			  ''  -- wLocationGrp - varchar(15)
			)
END 