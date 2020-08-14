SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSunPosExpTranSummaryByAgentCage]
(
	/*
		版面：查數易-->SUNPOS消費-->消費額popup
		exec spq.GetSunPosExpTranSummaryByAgentCage '1000010180','', 'E', '202008', ''
		Remark: OP#39200,新會機SunPos消費, 參考sp:GetExpTranSummaryByAgentCage
	*/
	@pAgentCodeIn			AS VARCHAR(14) = '',
	@pAgentCodeInAuth		AS VARCHAR(14) = '',
	@pExpType				AS VARCHAR(2)='',
	@pYearMth				AS VARCHAR(6),
	@pLineGrp				AS NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	/*
		--dbml
		DECLARE @sRtn TABLE(
			wCompNo INT,
			wCompCName NVARCHAR(30),
			wCurCode VARCHAR(3),
			wAmount NUMERIC(18,6),
			wAmountHKD NUMERIC(18,6)
		)

		SELECT *
		FROM @sRtn

		RETURN;
	*/

	-----------------------------------------------------------------------------

	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1),
	)

	INSERT INTO #tmpCurrRate
	(
	    wCurrCode,
	    wCName,
	    wEName,
	    wFxRate,
	    wFxRateDivide,
	    wFxRate_Mth,
	    wFxRateDivide_Mth,
	    wToCurrCode,
	    wCurrCodeAvailable
	)
	SELECT wCurrCode,
		   wCName,
	       wEName,
	       wFxRate,
	       wFxRateDivide,
	       wFxRate_Mth,
	       wFxRateDivide_Mth,
	       wToCurrCode,
	       wCurrCodeAvailable
	FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

    ----------------------------------------------------------------------------

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

	;With cteAllExpTran AS(
		SELECT eet.RowID, eet.wAgentCodeIn, eet.wAgentCodeIn_Auth, eet.wPeriodCodeIn, eet.wCompNo, eet.wCurCode, eet.wAmount, eet.wExpType, eet.wExpGroup
		FROM dbo.eExpTran eet WITH (NOLOCK)

		UNION ALL

		SELECT vet.RowID, vet.wAgentCodeIn, vet.wAgentCodeIn_Auth, vet.wPeriodCodeIn, vet.wCompNo, vet.wCurCode, vet.wAmount, vet.wExpType, vet.wExpGroup
		FROM arch.vwExpTran AS vet WITH (NOLOCK)
		WHERE @sUseArcheExpTran = 'Y'
	),cteSettlePeriod AS(
		SELECT sp.wYear, sp.wMonth,sp.wPeriodCodeIn
		FROM dbo.mSettlePeriod sp WITH(NOLOCK)
		WHERE sp.wYear = LEFT(@pYearMth, 4) AND
			  sp.wMonth = RIGHT(@pYearMth, 2)
	),cteExpTran AS(
		SELECT e.wCompNo, e.wCurCode, e.wAmount
		FROM cteAllExpTran e
		INNER JOIN cteSettlePeriod csp ON csp.wPeriodCodeIn = e.wPeriodCodeIn
		LEFT JOIN dbo.mAgent ma WITH (NOLOCK) ON ma.wAgentCodeIn = e.wAgentCodeIn
		WHERE e.wAgentCodeIn = @pAgentCodeIn AND
			  e.wAgentCodeIn_Auth = @pAgentCodeInAuth AND
			  (@pExpType = ''  OR (@pExpType = 'E'  AND  (e.wExpType = ''  OR  e.wExpType = 'E')) OR  (e.wExpType = @pExpType)) AND
			  (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) AND
			  e.wExpGroup = 'SUNPOS'
	),cteExpTranSum AS (
		SELECT e.wCompNo, c.wCName AS wCompCName, e.wCurCode, SUM(ISNULL(e.wAmount,0)) AS wAmount, SUM(ISNULL(e.wAmount, 0) * ISNULL(curr.wFxRate, 0)) AS wAmountHKD 
		FROM cteExpTran e
		LEFT JOIN dbo.mCompany c ON c.wCompNo = e.wCompNo
		LEFT JOIN #tmpCurrRate curr ON curr.wCurrCode = e.wCurCode
		GROUP BY e.wCompNo, c.wCName, e.wCurCode
	),cteData AS(
		SELECT cets.wCompNo, cets.wCompCName, cets.wCurCode, cets.wAmount, cets.wAmountHKD
		FROM cteExpTranSum cets

		UNION ALL

		SELECT 0 AS wCompNo, N'集團' AS wCompCName, '' AS wCurCode, 0 AS wAmount, ISNULL(SUM(wAmountHKD),0) AS wAmountHKD
		FROM cteExpTranSum cets
	)
	SELECT cd.wCompNo,
		   cd.wCompCName,
		   cd.wCurCode,
		   cd.wAmount,
		   cd.wAmountHKD
	FROM cteData cd
	ORDER BY cd.wCompNo

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END
GO
