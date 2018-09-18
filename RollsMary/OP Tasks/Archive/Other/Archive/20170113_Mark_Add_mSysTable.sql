IF (SELECT COUNT(1) FROM dbo.mSysTable ms WHERE ms.wItemCode = 'CUSTCHIP_EXCHANGE_CARD_AGENT') = 0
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
	VALUES  ( 'CUSTCHIP_EXCHANGE_CARD_AGENT' , -- wItemCode - varchar(50)
			  N'客人存卡交收卡(代理)' , -- wDesc - nvarchar(100)
			  N'' , -- wValue - nvarchar(3000)
			  'SYS' , -- wType - varchar(10)
			  0 , -- wCompNo - int
			  0 , -- wIsEditByUser - smallint
			  ''  -- wLocationGrp - varchar(15)
			)
END

IF (SELECT COUNT(1) FROM dbo.mSysTable ms WHERE ms.wItemCode = 'CUSTCHIP_EXCHANGE_CARD_CUSTRID') = 0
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
	VALUES  ( 'CUSTCHIP_EXCHANGE_CARD_CUSTRID' , -- wItemCode - varchar(50)
			  N'客人存卡交收卡(客人)' , -- wDesc - nvarchar(100)
			  N'' , -- wValue - nvarchar(3000)
			  'SYS' , -- wType - varchar(10)
			  0 , -- wCompNo - int
			  0 , -- wIsEditByUser - smallint
			  ''  -- wLocationGrp - varchar(15)
			)
END

IF (SELECT COUNT(1) FROM dbo.mSysTable ms WHERE ms.wItemCode = 'RATE_CARD_AGENT') = 0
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
	VALUES  ( 'RATE_CARD_AGENT' , -- wItemCode - varchar(50)
			  N'RATE卡(代理)' , -- wDesc - nvarchar(100)
			  N'' , -- wValue - nvarchar(3000)
			  'SYS' , -- wType - varchar(10)
			  0 , -- wCompNo - int
			  0 , -- wIsEditByUser - smallint
			  ''  -- wLocationGrp - varchar(15)
			)
END

IF (SELECT COUNT(1) FROM dbo.mSysTable ms WHERE ms.wItemCode = 'RATE_CARD_CUSTRID') = 0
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
	VALUES  ( 'RATE_CARD_CUSTRID' , -- wItemCode - varchar(50)
			  N'RATE卡(客人)' , -- wDesc - nvarchar(100)
			  N'' , -- wValue - nvarchar(3000)
			  'SYS' , -- wType - varchar(10)
			  0 , -- wCompNo - int
			  0 , -- wIsEditByUser - smallint
			  ''  -- wLocationGrp - varchar(15)
			)
END