SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	戶口消費總結
*/
CREATE PROCEDURE [spq].[GetRptMthEndExpenseSum] (
	/*
		exec spq.GetRptMthEndExpenseSum '3000013387', '2016', '01'
		exec spq.GetRptMthEndExpenseSum '1000010180', '2016', '01'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYear VARCHAR(4),
	@pMonth VARCHAR(2)
	)
AS
BEGIN
	SET NOCOUNT ON
	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wFxRateDivide NUMERIC(12,6),
		wFxRateDaily NUMERIC(12,6),
		wFxRateDivideDaily NUMERIC(12,6)
	);

	WITH cteAllMthEndFxRate AS (
	   SELECT
		  emefr.wCurrCode,
		  emefr.wToCurrCode,
		  emefr.wFxRate,
		  emefr.wFxRateDivide,
		  emefr.wFxRateDaily,
		  emefr.wFxRateDivideDaily,
		  wYearMth,
		  wLineGrp
	   FROM dbo.eMthEndFxRate AS emefr
	   WHERE emefr.wType = 'MTH_END_SETTLE'
	   UNION ALL
	   SELECT
		  vmefr.wCurrCode,
		  vmefr.wToCurrCode,
		  vmefr.wFxRate,
		  vmefr.wFxRateDivide,
		  vmefr.wFxRateDaily,
		  vmefr.wFxRateDivideDaily,
		  wYearMth,
		  wLineGrp
	   FROM arch.vwMthEndFxRate AS vmefr
	   WHERE vmefr.wType = 'MTH_END_SETTLE'
     )
	INSERT INTO @sMthEndFxRate
	        ( wCurrCode ,
	          wToCurrCode ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRateDaily ,
	          wFxRateDivideDaily
	        )
	SELECT emefr.wCurrCode ,
	       emefr.wToCurrCode ,
	       emefr.wFxRate ,
	       emefr.wFxRateDivide ,
	       emefr.wFxRateDaily ,
	       emefr.wFxRateDivideDaily
	FROM cteAllMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYear+@pMonth
		AND emefr.wLineGrp = '';
		
     WITH cteAllMthEndFxRate AS (
	   SELECT wCurrCode, wYearMth, wLineGrp FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT wCurrCode, wYearMth, wLineGrp FROM arch.vwMthEndFxRate AS vmefr
     )
	INSERT INTO @sMthEndFxRate
	        ( wCurrCode ,
	          wToCurrCode ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRateDaily ,
	          wFxRateDivideDaily
	        )
	SELECT emefr.wCurrCode ,emefr.wCurrCode ,1,1,1,1
	FROM cteAllMthEndFxRate emefr
	WHERE emefr.wYearMth =  @pYear+@pMonth
		AND emefr.wLineGrp = ''
	GROUP BY emefr.wCurrCode;
	---------------

	WITH cteAllExpTran AS (
		  SELECT eet.wCurCode, eet.wExpGroup, eet.wExpType, eet.wExpTypeCode, eet.wAmount, eet.wCompNo, eet.wCageCodeIn, eet.wPeriodCodeIn, eet.wDeductType, eet.wAgentCodeIn 
		  FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wCurCode, vet.wExpGroup, vet.wExpType, vet.wExpTypeCode, vet.wAmount, vet.wCompNo, vet.wCageCodeIn, vet.wPeriodCodeIn, vet.wDeductType, vet.wAgentCodeIn 
		  FROM arch.vwExpTran AS vet
	)
	SELECT mc.wLocationGrp,	
		max(mc.wLocation) as wLocation,	
		mlu.wTitle AS wLocationCName,
		eet.wCurCode,
		mcp.wFxRateDivide,
		(CASE WHEN eet.wExpGroup = 'UO' AND eet.wExpType IN ('E') THEN 'UO' ELSE '' END) AS wExpGroup,
		(CASE WHEN eet.wExpGroup = 'UO' AND eet.wExpType IN ('E') AND eet.wExpTypeCode IS NULL THEN 'CARDEXP' 
			  WHEN eet.wExpTypeCode IS NULL THEN 'OTHEREXP' 
			  ELSE eet.wExpTypeCode END) AS wExpTypeCode,
		(CASE WHEN eet.wExpGroup = 'UO' AND eet.wExpType IN ('E') AND me.wCName IS NULL THEN N'卡消費' 
			  WHEN me.wCName IS NULL THEN N'其他消費' 
			  ELSE me.wCName END) AS wExpTypeCName,
		round(sum((CASE WHEN mc.wDrinkGrp = 0 THEN isnull(eet.wAmount, 0) ELSE 0 END)), 2) AS wExpShare_Org,
		round(sum((CASE WHEN mc.wDrinkGrp = 1 THEN isnull(eet.wAmount, 0) ELSE 0 END)), 2) AS wExpNonShare_Org,
		round(sum((CASE WHEN mc.wDrinkGrp = 0 THEN isnull(eet.wAmount, 0) / mcp.wFxRateDivideDaily ELSE 0 END)), 2) AS wExpShareHKD,
		round(sum((CASE WHEN mc.wDrinkGrp = 1 THEN isnull(eet.wAmount, 0) / mcp.wFxRateDivideDaily ELSE 0 END)), 2) AS wExpNonShareHKD
	FROM dbo.mSettlePeriod msp
	INNER JOIN cteAllExpTran eet
		ON eet.wCompNo = msp.wCompNo
			AND eet.wCageCodeIn = msp.wCageCodeIn
			AND eet.wPeriodCodeIn = msp.wPeriodCodeIn
	LEFT JOIN dbo.mExpense me
		ON eet.wCompNo = me.wCompNo
			AND eet.wCageCodeIn = me.wCageCodeIn
			AND me.wExpCode = eet.wExpTypeCode
			AND me.wType = 'TYPE'
			AND me.wLevel = 0
	LEFT JOIN dbo.mCompany mc
		ON mc.wCompNo = eet.wCompNo
	LEFT JOIN dbo.mCage cg
		ON cg.wCageCodeIn = eet.wCageCodeIn
	LEFT JOIN dbo.mLookUp mlu
		ON mlu.wType = 'COUNTRY'
			AND mc.wLocation = mlu.wCode
	LEFT JOIN @sMthEndFxRate mcp
		ON eet.wCurCode = mcp.wCurrCode
			AND mcp.wToCurrCode = 'HKD'
	WHERE msp.wYear = @pYear
		AND msp.wMonth = @pMonth
		AND ISNULL(eet.wDeductType, '') != 'X'
		AND eet.wAgentCodeIn = @pAgentCodeIn
	GROUP BY mc.wLocationGrp,
		mlu.wTitle,
		eet.wCurCode,
		mcp.wFxRateDivide,
		(CASE WHEN eet.wExpGroup = 'UO' AND eet.wExpType IN ('E') THEN 'UO' ELSE '' END),
		(CASE WHEN eet.wExpGroup = 'UO' AND eet.wExpType IN ('E') AND eet.wExpTypeCode IS NULL THEN 'CARDEXP' 
			  WHEN eet.wExpTypeCode IS NULL THEN 'OTHEREXP' 
			  ELSE eet.wExpTypeCode END),
		(CASE WHEN eet.wExpGroup = 'UO' AND eet.wExpType IN ('E') AND me.wCName IS NULL THEN N'卡消費' 
			  WHEN me.wCName IS NULL THEN N'其他消費' 
			  ELSE me.wCName END)
			  
END


GO
