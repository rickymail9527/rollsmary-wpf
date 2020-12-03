SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAsset_ByAgentCodeIn]
/*
	Description:
	************
	This SP gets records from dbo.CreditControlAsset
	信貸V4 - 聯絡紀錄更新 -> 資產內容

	Remarks: 
	********
	
	Example Execution:
	******************

	exec [spq].[GetCreditControlAsset_ByAgentCodeIn] '1000010180' , 1, 10

	*/
	@pAgentCodeIn VARCHAR(14),
	@pPageNum				INT,
	@pPageSize				INT
    
AS
BEGIN
    SET NOCOUNT ON;
	
	--DECLARE @sResult TABLE
	--(
	--	RowID				BIGINT,
	--	CompNo				INT,
	--	CageCodeIn			VARCHAR(14),
	--	CrtTimestamp		DATETIME2(7),
	--	AgentCodeIn			VARCHAR(14),
	--	AssetType			VARCHAR(20),
	--	Content				NVARCHAR(500),
	--	ContentRemark		NVARCHAR(2000),
	--	CurrCode			VARCHAR(3),
	--	EstimateAmt			NUMERIC(18, 4),
	--	DocumentRID			BIGINT,
	--	RecStatus			CHAR(1),
	--	UpdBy				BIGINT,
	--	UpdByCName			NVARCHAR(30),
	--    UpdDT				DATETIME2(7),
	--	SumEstimateAmtHKD	NUMERIC(18, 4),
	--	RecordCount			INT
	--)
	--SELECT * FROM @sResult; RETURN
	DECLARE
	@sAgentCodeIn  VARCHAR(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;


	CREATE TABLE #sCurrRate (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6)
	);


	-- 用日RATE 計資產總估值
	INSERT INTO #sCurrRate
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate
	)
	SELECT  
		wCurr AS wCurrCode,
        wToCurr AS wToCurrCode,
        wFxRate
    FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', RollsMary.dbo.fnUTC8Now())


	;WITH cteAllCreditControlAsset AS (
		SELECT 
		cca.RowID,
		cca.CompNo,
		cca.CageCodeIn,
		cca.CrtTimestamp,
		cca.AgentCodeIn,
		cca.AssetType,
		cca.Content,
		cca.ContentRemark,
		cca.CurrCode,
		cca.EstimateAmt,
		cca.DocumentRID,
		cca.RecStatus,
		cca.UpdBy,
		mu.wCName AS UpdByCName,
		cca.UpdDT
		FROM dbo.CreditControlAsset cca
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = cca.UpdBy
		WHERE 
		cca.AgentCodeIn = @sAgentCodeIn 
		AND
		cca.RecStatus = 'A'

	),
	cteEstimateSum AS (
		SELECT 
		cacca.AgentCodeIn,
		SUM(cacca.EstimateAmt * scr.FxRate) AS SumEstimateAmtHKD
		FROM cteAllCreditControlAsset cacca
		INNER JOIN #sCurrRate scr
			ON cacca.CurrCode = scr.CurrCode
		GROUP BY cacca.AgentCodeIn
	),
	cteCreditControlAsset AS (
		SELECT
		cacca.RowID,
		cacca.CompNo,
		cacca.CageCodeIn,
		cacca.AgentCodeIn,
		cacca.CrtTimestamp,
		cacca.AssetType,
		cacca.Content,
		cacca.ContentRemark,
		cacca.CurrCode,
		cacca.EstimateAmt,
		cacca.DocumentRID,
		cacca.RecStatus,
		cacca.UpdBy,
		cacca.UpdByCName,
		cacca.UpdDT,
		ces.SumEstimateAmtHKD
		FROM cteAllCreditControlAsset cacca, cteEstimateSum ces
	
	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCreditControlAsset
	)
	SELECT 
    ccca.RowID,
    ccca.CompNo,
    ccca.CageCodeIn,
    ccca.AgentCodeIn,
    ccca.CrtTimestamp,
    ccca.AssetType,
    ccca.Content,
    ccca.ContentRemark,
    ccca.CurrCode,
    ccca.EstimateAmt,
    ccca.DocumentRID,
    ccca.RecStatus,
    ccca.UpdBy,
    ccca.UpdByCName,
    ccca.UpdDT,
    ccca.SumEstimateAmtHKD,
    cnt.RecordCount
	FROM cteCreditControlAsset ccca, tCount cnt
	ORDER BY CrtTimestamp desc
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;

	



	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

END
GO
