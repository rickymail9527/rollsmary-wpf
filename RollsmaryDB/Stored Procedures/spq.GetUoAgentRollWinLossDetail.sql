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
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wRollDateTime, wRolling, wRemark, wTranNo, wYear, wMonth, wPeriodCodeIn
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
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
