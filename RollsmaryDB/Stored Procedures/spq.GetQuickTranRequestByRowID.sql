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
	FROM dbo.mQuickTranRequest q  WITH (nolock)
	LEFT JOIN dbo.eCustWinLossTran wl 
		ON q.wCustWinLossTranRID = wl.RowID
	LEFT JOIN dbo.eRollTran r  WITH (nolock)
		ON r.wTranNo = wl.wRollTranNo
	LEFT JOIN dbo.mAgent a 
		ON r.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mTable ft 
		ON ft.wTableCodeIn = q.wFromTableCodeIn
	LEFT JOIN dbo.mTable tt 
		ON tt.wTableCodeIn = q.wToTableCodeIn
	LEFT JOIN dbo.mUsr fm 
		ON fm.RowID = q.wFromFollowBy
	LEFT JOIN dbo.mUsr tm 
		ON tm.RowID = q.wToFollowBy
	WHERE q.RowID = @pRowID;
END
GO
