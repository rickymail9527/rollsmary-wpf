IF( SELECT COUNT(1) FROM dbo.MSysTable WHERE wItemCode='POKERADMINSITE_API_URL')=0 BEGIN

	INSERT INTO dbo.mSysTable
	(
	    wItemCode,
	    wDesc,
	    wValue,
	    wType,
	    wCompNo,
	    wIsEditByUser,
	    wLocationGrp
	)
	VALUES
	(   'POKERADMINSITE_API_URL',  -- wItemCode - varchar(50)
	    N'POKER ADMIN SITE API URL', -- wDesc - nvarchar(100)
	    N'http://pkserv.qwe123.ga', -- wValue - nvarchar(3000)
	    'SYS',  -- wType - varchar(10)
	    0,   -- wCompNo - int
	    0,   -- wIsEditByUser - smallint
	    ''   -- wLocationGrp - varchar(15)
	    )

END
