CREATE PROCEDURE [spq].[GetUoAgentRollWinLossDetail]
(
	@pYearMth	varchar(6),
	@pTranNo	varchar(30)
)
AS
BEGIN
	SELECT	rtd.RowID,rtd.wCompNo,rtd.wRollDateTime,rtd.wRolling,rtd.wRemark,rtd.wTranNo,rtd.wYear, rtd.wMonth,
			rtd.wPeriodCodeIn
	FROM	dbo.eRollTranDtl AS rtd	
	WHERE wTranNo = @pTranNo AND 
	      SUBSTRING(wPeriodCodeIn, 4, 6) = @pYearMth
	ORDER BY wRollDateTime DESC
END
