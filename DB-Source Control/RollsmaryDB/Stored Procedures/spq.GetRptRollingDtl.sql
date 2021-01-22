SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	轉碼細數表
*/
CREATE PROCEDURE [spq].[GetRptRollingDtl]
(
@pCompNo			INT,
@pAgentCodeIn varchar(14),
@pDate				DATETIME,
@pHour				INT,
@pType				NVARCHAR(10),
@pLineGrp nvarchar(10)
)
AS
BEGIN
	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------

	IF @pType = 'SHIFT'
	BEGIN
		SELECT    RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, 
					  wUpdBy, wUpdDt, wPrtPage, wPrtRow, wCardCode, wPeriodCodeIn, (wYear + wMonth) AS wYearMth, wCurrCode, wCounter, wAgentCodeIn, wAgentCode, wCName, wCageCName, wCashAmt, 
					  wCapitalAmt, wIOUAmt, wCIOUAmt, wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio
		FROM         vwRollTranDtl WHERE wAgentCodeIn =@pAgentCodeIn 
		AND 
		((@pLineGrp = '' AND wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn))) 
		OR (wAgentCodeIn IN (SELECT b.wAgentCodeIn FROM mAgent b WHERE b.wLineGrp=@pLineGrp)))
		AND wDate BETWEEN DATEADD(day,-1,@pDate) AND DATEADD(day,-1,@pDate)
	END
	ELSE IF @pType = 'TOP10'
	BEGIN
		SELECT     RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, 
					  wUpdBy, wUpdDt, wPrtPage, wPrtRow, wCardCode, wPeriodCodeIn, (wYear + wMonth) AS wYearMth, wCurrCode, wCounter, wAgentCodeIn, wAgentCode, wCName, wCageCName, wCashAmt, 
					  wCapitalAmt, wIOUAmt, wCIOUAmt, wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio
		FROM         vwRollTranDtl WHERE wAgentCodeIn =@pAgentCodeIn 
		AND 
		((@pLineGrp = '' AND wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn))) 
		OR (wAgentCodeIn IN (SELECT b.wAgentCodeIn FROM mAgent b WHERE b.wLineGrp=@pLineGrp)))
		--ORDER BY wRollDateTime DESC
	END	
	ELSE
	BEGIN
		SELECT    RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, 
					  wUpdBy, wUpdDt, wPrtPage, wPrtRow, wCardCode, wPeriodCodeIn, (wYear + wMonth) AS wYearMth, wCurrCode, wCounter, wAgentCodeIn, wAgentCode, wCName, wCageCName, wCashAmt, 
					  wCapitalAmt, wIOUAmt, wCIOUAmt, wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio
		FROM         vwRollTranDtl WHERE wAgentCodeIn =@pAgentCodeIn 
		AND 
		((@pLineGrp = '' AND wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn))) 
		OR (wAgentCodeIn IN (SELECT b.wAgentCodeIn FROM mAgent b WHERE b.wLineGrp=@pLineGrp)))
		--ORDER BY wRollDateTime DESC	
	END
END


GO
