IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mQueryNotification WHERE wQueryName = 'PokerTranCentre')
BEGIN
	INSERT INTO RollsMary.dbo.mQueryNotification(wDBName,wTableName,wStatus,wType,wQueryName,wObserveCmd,wAnalyseCmd,wLastestUpdateTime,wLastRowID,wNoticeID,wExtraCondition)
	SELECT 'SUNERP','PokerTranCentre','A','COUNT','PokerTranCentre','SELECT RowID from [dbo].[PokerTranCentre] m','EXEC [spq].[GetCountUpdatedPokerTranCentre]','2019-03-19',-1,'','AND RecStatus = ''A''' 
END