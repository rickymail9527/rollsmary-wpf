IF (
	 SELECT
		COUNT(*)
	 FROM
		dbo.mSysTable AS mst
	 WHERE
		mst.wItemCode = 'GROUPM_SETTLE_CARD01'
   ) <= 0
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
				( 'GROUPM_SETTLE_CARD01',
				  N'外團橙1卡',
				  '2500028341',
				  'SYS',
				  0,
				  0,
				  '' );
	END;
ELSE
	PRINT 'Record Exist;';