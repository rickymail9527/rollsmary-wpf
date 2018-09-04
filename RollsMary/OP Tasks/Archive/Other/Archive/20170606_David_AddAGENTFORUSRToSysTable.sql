IF (SELECT COUNT(*) FROM dbo.mSysTable AS mst WHERE mst.wItemCode = 'AGENTFORUSR') < 1
BEGIN
    INSERT INTO dbo.mSysTable
		( wItemCode,
		  wDesc,
		  wValue,
		  wType,
		  wCompNo,
		  wIsEditByUser,
		  wLocationGrp )
VALUES
		( 'AGENTFORUSR', -- wItemCode - varchar(50)
		  N'ZZS1', -- wDesc - nvarchar(100)
		  N'2800020162', -- wValue - nvarchar(3000)
		  'SYS', -- wType - varchar(10)
		  0, -- wCompNo - int
		  0, -- wIsEditByUser - smallint
		  ''  -- wLocationGrp - varchar(15)
		  )
END
ELSE
BEGIN
    PRINT 'Record exist';
END
