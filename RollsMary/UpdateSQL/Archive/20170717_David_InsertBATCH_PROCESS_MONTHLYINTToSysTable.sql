IF NOT EXISTS (SELECT 1 FROM dbo.mSysTable AS mst WHERE mst.wItemCode = 'BATCH_PROCESS_MONTHLYINT')
BEGIN
    INSERT INTO dbo.mSysTable (   wItemCode,
						    wDesc,
						    wValue,
						    wType,
						    wCompNo,
						    wIsEditByUser,
						    wLocationGrp
						)
    VALUES (
			'BATCH_PROCESS_MONTHLYINT',							 -- wItemCode - varchar(50)
			N'Use batch mode to process monthly interest and set Queue', -- wDesc - nvarchar(100)
			N'Y',											 -- wValue - nvarchar(3000)
			'SYS',											 -- wType - varchar(10)
			0,												 -- wCompNo - int
			1,												 -- wIsEditByUser - smallint
			''												 -- wLocationGrp - varchar(15)
		 );
END;
