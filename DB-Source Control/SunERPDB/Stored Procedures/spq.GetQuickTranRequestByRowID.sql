SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--交互時定期get
CREATE PROCEDURE [spq].[GetQuickTranRequestByRowID]
(
    @pRowID BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

	SELECT 
		q.RowID,wCustWinLossTranRID,a.wAgentCode,wl.wCustName,wFromFollowBy,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,
		ft.wTableCName AS wFromTableName,tt.wTableCName AS wToTableName,fm.wCName AS wFromStaffName,tm.wCName AS wToStaffName
	FROM RollsMary.dbo.mQuickTranRequest q  WITH (NOLOCK)
	LEFT JOIN RollsMary.dbo.eCustWinLossTran wl 
		ON q.wCustWinLossTranRID = wl.RowID
	LEFT JOIN RollsMary.dbo.eRollTran r  WITH (NOLOCK)
		ON r.wTranNo = wl.wRollTranNo
	LEFT JOIN RollsMary.dbo.mAgent a 
		ON r.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mTable ft 
		ON ft.wTableCodeIn = q.wFromTableCodeIn
	LEFT JOIN RollsMary.dbo.mTable tt 
		ON tt.wTableCodeIn = q.wToTableCodeIn
	LEFT JOIN RollsMary.dbo.mUsr fm 
		ON fm.RowID = q.wFromFollowBy
	LEFT JOIN RollsMary.dbo.mUsr tm 
		ON tm.RowID = q.wToFollowBy
	WHERE q.RowID = @pRowID;
END
GO
