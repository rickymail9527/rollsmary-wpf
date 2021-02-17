USE RollsMary;


IF (
	 SELECT
		COUNT(*)
	 FROM
		dbo.mSysTable AS mst
	 WHERE
		mst.wItemCode = 'RATE_CARD'
   ) = 0
	BEGIN
		INSERT	INTO dbo.mSysTable
				( wItemCode,
				  wDesc,
				  wValue,
				  wType,
				  wCompNo,
				  wIsEditByUser,
				  wLocationGrp )
		VALUES
				( 'RATE_CARD', -- wItemCode - varchar(50)
				  N'Rate Card 貨幣轉換', -- wDesc - nvarchar(100)
				  (SELECT ma.wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = 'RATE' AND ma.wType = 'STORE'), -- wValue - nvarchar(3000)
				  'SYS', -- wType - varchar(10)
				  0, -- wCompNo - int
				  0, -- wIsEditByUser - smallint
				  ''  -- wLocationGrp - varchar(15)
				  );
	END;
ELSE
	BEGIN
		PRINT 'Record exist';
	END;

	SELECT * FROM dbo.mAgent ma WHERE ma.wAgentCode = 'RATE' AND ma.wType = 'STORE'
	SELECT * FROM dbo.mSysTable mst WHERE mst.wItemCode = 'RATE_CARD'




	