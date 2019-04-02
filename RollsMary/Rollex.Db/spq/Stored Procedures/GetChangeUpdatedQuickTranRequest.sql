CREATE PROCEDURE [spq].[GetChangeUpdatedQuickTranRequest] (
/*
		∞Ê√Ê: 
		Remark°°£∫ Task #35629 RollsMary auto refresh 20170728
		exec [spq].[GetCountUpdatedQuickTranRequest]  SYSDATETIME()
*/	

	@pLatestUpdateTime DATETIME2 
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

		SELECT  mu.wCompNo, mu.RowID,qt.wUpdDt
			FROM dbo.mQuickTranRequest AS qt 
			LEFT JOIN dbo.mUsr AS mu ON qt.wToFollowBy = mu.RowID
		WHERE wAction = 'REQUEST' AND  qt.wCustWinLossTranRID < 0 
			  AND  qt.wUpdDt > @pLatestUpdateTime


END



GO


