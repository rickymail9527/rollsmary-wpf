USE RollsMary;

INSERT	INTO dbo.mQueryNotification
		( wDBName,
		  wTableName,
		  wStatus,
		  wType,
		  wQueryName,
		  wObserveCmd,
		  wAnalyseCmd,
		  wLastestUpdateTime,
		  wLastRowID,
		  wNoticeID,
		  wExtraCondition )
VALUES
		( 'RM',
		  'eDeptNotification',
		  'A',
		  'COUNT',
		  'NewDeptNotification',
		  'SELECT 1 from [dbo].[eDeptNotification] m',
		  'exec [spq].[GetCountUpdatedDeptNotification]',
		  N'',
		  -1,
		  '',
		  '' );