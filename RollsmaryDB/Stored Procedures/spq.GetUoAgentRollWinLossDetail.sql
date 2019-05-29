SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoAgentRollWinLossDetail]
(
	@pYearMth	varchar(6),
	@pTranNo	varchar(30)
)
AS
BEGIN
	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wRollDateTime, wRolling, wRemark, wTranNo, wYear, wMonth, wPeriodCodeIn
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wCompNo, wRollDateTime, wRolling, wRemark, wTranNo, wYear, wMonth, wPeriodCodeIn 
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT	rtd.RowID,rtd.wCompNo,rtd.wRollDateTime,rtd.wRolling,rtd.wRemark,rtd.wTranNo,rtd.wYear, rtd.wMonth,
			rtd.wPeriodCodeIn
	FROM	cteAllRollTranDtl AS rtd	
	WHERE wTranNo = @pTranNo AND 
	      SUBSTRING(wPeriodCodeIn, 4, 6) = @pYearMth
	ORDER BY wRollDateTime DESC
END
GO
