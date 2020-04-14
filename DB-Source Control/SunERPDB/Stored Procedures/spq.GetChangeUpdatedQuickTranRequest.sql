SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetChangeUpdatedQuickTranRequest]
(
    /*
		版面: 
		Remark　： Task #35629 RollsMary auto refresh 20170728
		exec [spq].[GetChangeUpdatedQuickTranRequest] '2018-4-16'
*/
    @pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SELECT * INTO #temp 
    FROM 
    (SELECT q.RowID,
           wCustWinLossTranRID,
           '' AS wAgentCode,
           wl.wCustName,
           wFromFollowBy,
           wFromTableCodeIn,
           wFromSeatID,
           wToFollowBy,
           wToTableCodeIn,
           wToSeatID,
           wAction,
           ft.wTableCName AS wFromTableName,
           tt.wTableCName AS wToTableName,
           fm.wCName AS wFromStaffName,
           tm.wCName AS wToStaffName,
           q.wCompNo,
           q.wFromDeviceUID,
           q.wToDeviceUID,
           q.wSeatType,
           q.wUpdBy
    FROM RollsMary.dbo.mQuickTranRequest q WITH (NOLOCK)
        LEFT JOIN RollsMary.dbo.eCustWinLossTran wl WITH (NOLOCK)
            ON q.wCustWinLossTranRID = wl.RowID
        LEFT JOIN RollsMary.dbo.mTable ft WITH (NOLOCK)
            ON ft.wTableCodeIn = q.wFromTableCodeIn
        LEFT JOIN RollsMary.dbo.mTable tt WITH (NOLOCK)
            ON tt.wTableCodeIn = q.wToTableCodeIn
        LEFT JOIN RollsMary.dbo.mUsr fm WITH (NOLOCK)
            ON fm.RowID = q.wFromFollowBy
        LEFT JOIN RollsMary.dbo.mUsr tm WITH (NOLOCK)
            ON tm.RowID = q.wToFollowBy
    WHERE q.wUpdDt > @pLatestUpdateTime
      AND (q.wCustWinLossTranRID < 0 AND q.wAction = 'REQUEST')
    UNION ALL
    SELECT q.RowID,
           wCustWinLossTranRID,
           a.wAgentCode,
           wl.wCustName,
           wFromFollowBy,
           wFromTableCodeIn,
           wFromSeatID,
           wToFollowBy,
           wToTableCodeIn,
           wToSeatID,
           wAction,
           ft.wTableCName AS wFromTableName,
           tt.wTableCName AS wToTableName,
           fm.wCName AS wFromStaffName,
           tm.wCName AS wToStaffName,
           q.wCompNo,
           q.wFromDeviceUID,
           q.wToDeviceUID,
           q.wSeatType,
           q.wUpdBy
    FROM RollsMary.dbo.mQuickTranRequest q WITH (NOLOCK)
        LEFT JOIN RollsMary.dbo.eCustWinLossTran wl WITH (NOLOCK)
            ON q.wCustWinLossTranRID = wl.RowID
        LEFT JOIN RollsMary.dbo.eRollTran r WITH (NOLOCK)
            ON r.wTranNo = wl.wRollTranNo
        INNER JOIN RollsMary.dbo.mAgent a WITH (NOLOCK)
            ON r.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mTable ft WITH (NOLOCK)
            ON ft.wTableCodeIn = q.wFromTableCodeIn
        LEFT JOIN RollsMary.dbo.mTable tt WITH (NOLOCK)
            ON tt.wTableCodeIn = q.wToTableCodeIn
        LEFT JOIN RollsMary.dbo.mUsr fm WITH (NOLOCK)
            ON fm.RowID = q.wFromFollowBy
        LEFT JOIN RollsMary.dbo.mUsr tm WITH (NOLOCK)
            ON tm.RowID = q.wToFollowBy
    WHERE q.wUpdDt > @pLatestUpdateTime
      AND ((q.wCustWinLossTranRID >= 0 AND q.wAction = 'REQUEST') OR
          (q.wCustWinLossTranRID >= 0 AND q.wAction = 'CONFIRM') OR
          (q.wCustWinLossTranRID >= 0 AND q.wAction = 'CANCEL'))) AS temp

    SELECT wCompNo, RowID = MIN(RowID), 'UPDATE' AS wAction 
    INTO #update FROM #temp 
    WHERE (wAction = 'REQUEST' AND wCustWinLossTranRID < 0) 
       OR wAction = 'CONFIRM' 
    GROUP BY wCompNo

    SELECT * FROM #temp WHERE wCustWinLossTranRID >= 0
    UNION ALL
    (SELECT t.RowID,
            t.wCustWinLossTranRID,
            t.wAgentCode,
            t.wCustName,
            t.wFromFollowBy,
            t.wFromTableCodeIn,
            t.wFromSeatID,
            t.wToFollowBy,
            t.wToTableCodeIn,
            t.wToSeatID,
            t1.wAction,
            t.wFromTableName,
            t.wToTableName,
            t.wFromStaffName,
            t.wToStaffName,
            t.wCompNo,
            t.wFromDeviceUID,
            t.wToDeviceUID,
            t.wSeatType,
            t.wUpdBy 
     FROM #temp AS t
     INNER JOIN #update AS t1 
        ON t.RowID = t1.RowID)

    IF OBJECT_ID('tempdb..#temp') IS NOT NULL 
		DROP TABLE #temp
    IF OBJECT_ID('tempdb..#update') IS NOT NULL 
		DROP TABLE #update
END;

GO
