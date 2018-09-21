IF (
	 SELECT
		COUNT(*)
	 FROM
		dbo.mSysTable AS mst
	 WHERE
		mst.wItemCode IN ( 'EMI_BTM_API_URL', 'EMI_BTM_API_LICENSE_KEY', 'EMI_BTM_API_SYSTEM_ID' )
   ) = 0
	BEGIN
        -- For UAT ONLY
		INSERT	INTO dbo.mSysTable
				( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
		VALUES
				( 'EMI_BTM_API_URL', N'URL to call BTM API For EMI', N'http://202.175.173.218:18888/~btmcard_suncity_interest', 'SYS', 0, 0, '' ),
				( 'EMI_BTM_API_LICENSE_KEY', N'URL to call BTM API LICENSE KEY For EMI', N'testing123456', 'SYS', 0, 0, '' ),
				( 'EMI_BTM_API_SYSTEM_ID', N'URL to call BTM API SYSTEM ID For EMI', N'Suncity', 'SYS', 0, 0, '' );
	END;
ELSE
	BEGIN
		PRINT 'wItemCode exist already';
	END;
