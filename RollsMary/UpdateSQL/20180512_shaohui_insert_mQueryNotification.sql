IF NOT EXISTS ( SELECT 1 FROM RollsMary.dbo.mQueryNotification WHERE wDBName = 'CRM' AND wTableName = 'eAllotmentHotelDaily' AND wType = 'CHANGE' AND wQueryName = 'AllotmentHotelDaily' AND wStatus = 'A')
BEGIN
    INSERT INTO RollsMary.dbo.mQueryNotification(
        [wDBName], [wTableName], [wStatus], [wType], [wQueryName], [wObserveCmd], [wAnalyseCmd], [wLastestUpdateTime], [wLastRowID], [wNoticeID], [wExtraCondition]
    ) 
    VALUES (
        'CRM', 'eAllotmentHotelDaily', 'A', 'CHANGE', 'AllotmentHotelDaily', 'SELECT 1 FROM dbo.eAllotmentHotelDaily m', 'SELECT DISTINCT wDate FROM dbo.eAllotmentHotelDaily m', NULL, -1, '', ''
    );
END

IF NOT EXISTS ( SELECT 1 FROM RollsMary.dbo.mQueryNotification WHERE wDBName = 'CRM' AND wTableName = 'eDeptRespRoom' AND wType = 'CHANGE' AND wQueryName = 'DeptRespRoom' AND wStatus = 'A')
BEGIN
    INSERT INTO RollsMary.dbo.mQueryNotification(
        [wDBName], [wTableName], [wStatus], [wType], [wQueryName], [wObserveCmd], [wAnalyseCmd], [wLastestUpdateTime], [wLastRowID], [wNoticeID], [wExtraCondition]
    ) 
    VALUES (
        'CRM', 'eDeptRespRoom', 'A', 'CHANGE', 'DeptRespRoom', 'SELECT 1 FROM dbo.eDeptRespRoom m', 'SELECT wDeptReqRoomRid, wStartDate, wEndDate FROM dbo.eDeptRespRoom m', NULL, -1, '', ''
    );
END

-- DELETE FROM RollsMary.dbo.mQueryNotification WHERE wDBName = 'CRM'