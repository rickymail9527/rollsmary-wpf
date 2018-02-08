--平時定期get
CREATE PROCEDURE [spq].[GetQuickTranRequestByStaff]
(
    @pFollowBy BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;
	SELECT q.RowID,wCustWinLossTranRID,a.wAgentCode,wl.wCustName,wFromFollowBy,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,
	ft.wTableCName AS wFromTableName,tt.wTableCName AS wToTableName,fm.wCName AS wFromStaffName,tm.wCName AS wToStaffName
	FROM dbo.mQuickTranRequest q LEFT JOIN dbo.eCustWinLossTran wl ON q.wCustWinLossTranRID = wl.RowID
		LEFT JOIN dbo.eRollTran r ON r.wTranNo = wl.wRollTranNo
		LEFT JOIN dbo.mAgent a ON r.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN dbo.mTable ft ON ft.wTableCodeIn = q.wFromTableCodeIn
		LEFT JOIN dbo.mTable tt ON tt.wTableCodeIn = q.wToTableCodeIn
		LEFT JOIN dbo.mUsr fm ON fm.RowID = q.wFromFollowBy
		LEFT JOIN dbo.mUsr tm ON fm.RowID = q.wToFollowBy
	WHERE wAction = 'REQUEST' AND wToFollowBy = @pFollowBy;
END