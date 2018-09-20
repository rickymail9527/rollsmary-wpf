IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_MARKERV2_AUTO') = 0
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
	VALUES  ( 'IS_ENABLE_MARKERV2_AUTO' , -- wItemCode - varchar(50)
			  N'Marker V2 Auto On/Off' , -- wDesc - nvarchar(100)
			  N'Y' , -- wValue - nvarchar(3000)
			  'SYS' , -- wType - varchar(10)
			  0 , -- wCompNo - int
			  0 , -- wIsEditByUser - smallint
			  ''  -- wLocationGrp - varchar(15)
			)
END
