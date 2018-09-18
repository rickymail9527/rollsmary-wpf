IF NOT EXISTS ( SELECT 1 FROM RollsMary.dbo.mQueryNotification WHERE wDBName = 'CRM' AND wTableName = 'eDeptReqRoom' AND wType = 'CHANGE' AND wQueryName = 'DeptReqRoom' AND wStatus = 'A')
BEGIN
    INSERT INTO RollsMary.dbo.mQueryNotification(
        [wDBName], [wTableName], [wStatus], [wType], [wQueryName], [wObserveCmd], [wAnalyseCmd], [wLastestUpdateTime], [wLastRowID], [wNoticeID], [wExtraCondition]
    ) 
    VALUES (
        'CRM', 'eDeptReqRoom', 'A', 'CHANGE', 'DeptReqRoom', 'SELECT 1 FROM dbo.eDeptReqRoom m', 'SELECT RowID FROM dbo.eDeptReqRoom m', '2018-07-26', -1, '', ''
    );
END