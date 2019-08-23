SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthEndFxRateByYearMth] 
(
	@pYearMth varchar(6)
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheMthEndFxRate VARCHAR(1);

	SET @sTable = 'eMthEndFxRate';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheMthEndFxRate OUTPUT;

	;WITH cteAllMthEndFxRate AS (
	   SELECT 
		  emefr.RowID, 
		  emefr.wYearMth, 
		  emefr.wLocationGrp,
		  emefr.wCurrCode, 
		  emefr.wToCurrCode, 
		  emefr.wFxRate, 
		  emefr.wFxRateDivide, 
		  emefr.wFxRateDaily, 
		  emefr.wFxRateDivideDaily, 
		  emefr.wUpdBy, 
		  emefr.wUpdDt,
		  emefr.wType
	   FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT  
		  vmefr.RowID, 
		  vmefr.wYearMth, 
		  vmefr.wLocationGrp,
		  vmefr.wCurrCode, 
		  vmefr.wToCurrCode, 
		  vmefr.wFxRate, 
		  vmefr.wFxRateDivide, 
		  vmefr.wFxRateDaily, 
		  vmefr.wFxRateDivideDaily, 
		  vmefr.wUpdBy, 
		  vmefr.wUpdDt,
		  vmefr.wType
	   FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArcheMthEndFxRate = 'Y'
     )
	SELECT 
		mef.RowID, 
		mef.wYearMth, 
		mef.wLocationGrp,
		mef.wCurrCode, 
		mef.wToCurrCode, 
		mef.wFxRate, 
		mef.wFxRateDivide, 
		mef.wFxRateDaily, 
		mef.wFxRateDivideDaily, 
		mef.wUpdBy, 
		mef.wUpdDt		
	FROM cteAllMthEndFxRate AS mef
	WHERE mef.wYearMth = @pYearMth
	AND mef.wType = 'MTH_END_SETTLE'  --asked nick

END

GO
