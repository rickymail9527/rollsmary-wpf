IF (SELECT COUNT(*) FROM mQueryNotification WHERE wQueryName = 'QuickTranRequest') = 0 BEGIN
	INSERT INTO dbo.mQueryNotification
			( wDBName ,
			  wTableName ,
			  wStatus ,
			  wType ,
			  wQueryName ,
			  wObserveCmd ,
			  wAnalyseCmd ,
			  wLastestUpdateTime ,
			  wLastRowID ,
			  wNoticeID ,
			  wExtraCondition
			)
	VALUES  ( 'RM' , -- wDBName - varchar(50)
			  'mQuickTranRequest' , -- wTableName - varchar(50)
			  'A' , -- wStatus - char(1)
			  'CHANGE' , -- wType - varchar(50)
			  'QuickTranRequest' , -- wQueryName - varchar(100)
			  'SELECT  rowID FROM dbo.mQuickTranRequest m' , -- wObserveCmd - varchar(1000)
			  'exec [spq].[GetChangeUpdatedQuickTranRequest]' , -- wAnalyseCmd - varchar(1000)
			  SYSDATETIME() , -- wLastestUpdateTime - datetime2
			  0 , -- wLastRowID - bigint
			  '' , -- wNoticeID - varchar(100)
			  ''  -- wExtraCondition - varchar(100)
			)
end
