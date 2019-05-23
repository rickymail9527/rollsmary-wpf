
CREATE PROCEDURE [spq].[GetMthEndFxRateByYearMth_Report] 
	(@pYearMth varchar(6))
AS
BEGIN
	SET NOCOUNT ON;


	SELECT 
		RowID, 
		wYearMth, 
		wLocationGrp,
		wCurrCode, 
		wToCurrCode, 
		wFxRate, 
		wFxRateDivide, 
		wFxRateDaily, 
		wFxRateDivideDaily, 
		wUpdBy, 
		wUpdDt		
	FROM dbo.eMthEndFxRate AS mef
	WHERE mef.wYearMth = @pYearMth
	AND mef.wType = 'MTH_END_SETTLE' --asked nick

END