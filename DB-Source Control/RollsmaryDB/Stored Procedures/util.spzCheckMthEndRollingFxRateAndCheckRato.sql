SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCheckMthEndRollingFxRateAndCheckRato]
(
	/*		
		-- Preview
		exec util.spzCheckMthEndBPlay '201602','201603', 'N'
		
		-- Process
		exec util.spzCheckMthEndBPlay '201602','201603', 'Y'

	
	*/
	@pYearMth AS VARCHAR(6),
	@pUpdate AS VARCHAR(1) 
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	
	SELECT 'wFxRateProblem',wTranNo,rd.wFxRate,cur.wFxRate 
	FROM dbo.eRollTranDtl rd INNER JOIN 
		dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') cur ON rd.wCurrCode = cur.wCurr
	WHERE rd.wFxRate != cur.wFxRate AND rd.wYear + rd.wMonth = @pYearMth

IF (@pUpdate = 'Y') BEGIN
DECLARE @sContext_info varbinary(128)
set @sContext_info = cast(N'skipTableLog' as varbinary(128))
	set Context_info @sContext_info

	UPDATE rd SET wFxRate = cur.wFxRate,wRollingHKD = wRolling * cur.wFxRate * wFxRateChip 
	
	FROM dbo.eRollTranDtl rd INNER JOIN 
	dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') cur ON rd.wCurrCode = cur.wCurr
	WHERE rd.wFxRate != cur.wFxRate AND rd.wYear + rd.wMonth = @pYearMth

END

SELECT 'eRollTranDtlRato Not Match eRollTranDtl ',RowID,wTranNo,rd.wRolling,erdr.wRolling AS wRollingRato FROM dbo.eRollTranDtl rd INNER JOIN 
(SELECT wReferRID,SUM(wRollRatio) AS wRolling FROM dbo.eRollTranDtlRatio GROUP BY wReferRID) erdr
ON rd.RowID = erdr.wReferRID
WHERE  rd.wYear + rd.wMonth = @pYearMth AND erdr.wRolling != rd.wRolling





END




GO
