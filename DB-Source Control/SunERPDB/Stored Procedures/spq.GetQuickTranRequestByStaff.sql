SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--平時定期get
CREATE PROCEDURE [spq].[GetQuickTranRequestByStaff]
(
    @pFollowBy BIGINT,
	@pCompNo INT,
	@pDeviceUID VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @cUpdDt DATETIME2 = SYSDATETIME();
	SELECT 
		q.RowID,wCustWinLossTranRID,a.wAgentCode,wl.wCustName,wFromFollowBy,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,
		ft.wTableCName AS wFromTableName,tt.wTableCName AS wToTableName,fm.wCName AS wFromStaffName,tm.wCName AS wToStaffName,q.wCompNo,q.wFromDeviceUID,q.wToDeviceUID,q.wSeatType,q.wUpdBy
	INTO #temp
	FROM RollsMary.dbo.mQuickTranRequest q 
	LEFT JOIN RollsMary.dbo.eCustWinLossTran wl WITH (NOLOCK)
		ON q.wCustWinLossTranRID = wl.RowID
	LEFT JOIN RollsMary.dbo.eRollTran r WITH (NOLOCK)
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
	WHERE 
		q.wAction = 'REQUEST' 
		AND q.wToFollowBy = @pFollowBy 
		AND q.wCompNo = @pCompNo 
		AND (ISNULL(@pDeviceUID,'') = '' OR q.wToDeviceUID = @pDeviceUID)

	IF (SELECT COUNT(*) FROM #temp WHERE wCustWinLossTranRID > 0) > 0
	BEGIN
		--往mQuickTranLog寫入一條wStatusCode = 0001(接收交數請求)的交數記錄 20171208
		INSERT INTO RollsMary.dbo.mQuickTranLog(wQuickTranID,wStatusCode,wDetail,wCompNo,wUsrID,wDeviceID,wUpdDt)
		SELECT TOP 1 q.RowID,'0001',ISNULL(q.wToStaffName,N'') + N'接收交數請求',q.wCompNo,q.wToFollowBy,@pDeviceUID,@cUpdDt
		FROM #temp q
	END

	SELECT * FROM #temp;
	IF OBJECT_ID('tempdb..#temp') IS NOT NULL
            DROP TABLE #temp
END
GO
