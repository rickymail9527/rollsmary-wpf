SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentChipSummary_AmountByCurrCode]
(
--用于 貨款 > 貸款管理 > 新增貨款 加 存款概況
-- Copy from GetAgentSummary_AmountByCurrCode去掉了不必要的Field(即，只保留wCurrCName, wIAmount, wBAmount, wHoldChipAmt)
/*		
		exec [spq].[GetAgentChipSummary_AmountByCurrCode] '1000010180', 'MACAU', '10','1000000002'			-- AA1
		
	*/
	@pAgentCodeIn AS VARCHAR(14)
	,@pLocation AS VARCHAR(50) = 'MACAU'
	,@pCompNo AS INT
	,@pCageCodeIn AS VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON

	--  Clone for VS get DataStructure ------
	/*
    DECLARE @sRtnLst TABLE
    (
    	RowID				BIGINT,
		wCurrCode			VARCHAR(3),
		wCurrCName			NVARCHAR(10),
        wAgentCodeIn		VARCHAR(14),
        wIAmount			NUMERIC (18,4) DEFAULT 0,
        wBAmount			NUMERIC (18,4) DEFAULT 0,
		wHoldChipAmt			NUMERIC (18,4) DEFAULT 0

	);
	SELECT * FROM @sRtnLst
	*/
	-- End ---------------------------------------
	CREATE TABLE #RtnList (
		RowID BIGINT
		,wCompNo INT 
		,wCageCodeIn VARCHAR(14)
		,wLocation VARCHAR(50)
		,wCurrCode NVARCHAR(MAX)
		,wCurrCName	NVARCHAR(20)
		,wAgentCodeIn VARCHAR(14)
		,wIAmount NUMERIC(18, 4) DEFAULT 0
		,wBAmount NUMERIC(18, 4) DEFAULT 0
		,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		);


	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--SELECT * FROM @sRtnLst

	DECLARE @sHoldChipAmt NUMERIC(18, 4) = 0
	
	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')
		
	----------------------------------------------------------------------------
	----------wHoldChipAmt
	CREATE TABLE #tmpHoldChipAmt (
		wAgentCodeIn VARCHAR(14)
		,wCurrCode VARCHAR(3)
		,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		)

	INSERT INTO #tmpHoldChipAmt
	SELECT wAgentCodeIn
		,wCurrCode
		,Sum(wHoldChipAmt) AS wHoldChipAmt
	FROM mAgentBal
	WHERE wAgentCodeIn = @pAgentCodeIn
	GROUP BY wAgentCodeIn
		,wCurrCode

	SELECT @sHoldChipAmt = Sum(wHoldChipAmt)
	FROM #tmpHoldChipAmt

	--SELECT * FROM dbo.#tmpHoldChipAmt thca

	--------------------------------------------------------------------------------------------------------------------------------


	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wTranType, 
		wStatus, wType
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wTranType, 
		wStatus, wType 
		FROM arch.vwChipTran AS vct WITH (nolock) 
	), comp (
		wCompNo
		,wCageCodeIn
		,wLocation
		,wCName
		,wStatus
		,wSortSeq
		,wCurrCode
		,wCurrCodeAvailable
		)
	AS (
		SELECT mc.wCompNo	
			,mca.wCageCodeIn		
			,mc.wLocation
			,mc.wCName
			,mc.wStatus
			,mc.wSortSeq
			,CAST(LEFT(mc.wCurrCodeAvailable, CHARINDEX(',', mc.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(mc.wCurrCodeAvailable, 1, CHARINDEX(',', mc.wCurrCodeAvailable + ','), '')
		FROM mCompany mc
		INNER JOIN dbo.mCage mca
		ON mc.wCompNo = mca.wCompNo
		WHERE (@pCompNo = 0 OR @pCompNo = mc.wCompNo)
		AND (@pCageCodeIn = '' OR @pCageCodeIn = mca.wCageCodeIn)
		AND (@pLocation = '' OR @pLocation = mc.wLocation)

		UNION ALL

		SELECT wCompNo
			,wCageCodeIn
			,wLocation
			,wCName
			,wStatus
			,wSortSeq
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM comp
		WHERE wCurrCodeAvailable > ''
		)

	--SELECT * FROM comp
	
	INSERT INTO #RtnList
	SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID
		,comp.wCompNo
		,comp.wCageCodeIn
		,comp.wLocation
		,comp.wCurrCode
		,mcc.wCName AS wCurrCName 
		,@pAgentCodeIn AS wAgentCodeIn
		,chip.wIAmount AS wIAmount
		,chipb.wBAmount AS wBAmount
		,thca.wHoldChipAmt AS wHoldChipAmt
	FROM comp comp
	INNER JOIN mCage cage
		ON comp.wCompNo = cage.wCompNo
		AND comp.wCageCodeIn = cage.wCageCodeIn
	LEFT JOIN dbo.mCurrency mcc
		ON mcc.wCurrCode = comp.wCurrCode
	LEFT JOIN 
		(
		SELECT wCompNo, wCageCodeIn, wCurrCode
			,Sum(wHoldChipAmt) AS wHoldChipAmt
		FROM mAgentBal
		WHERE wAgentCodeIn = @pAgentCodeIn
		GROUP BY wCompNo, wCageCodeIn, wCurrCode
		) AS thca
		ON thca.wCurrCode = comp.wCurrCode 
		AND thca.wCompNo = comp.wCompNo
		AND thca.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Deposit (I)
		(
		SELECT wCompNo, wCageCodeIn, wCurrCode AS wCurrCode
			,SUM(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0)) AS wIAmount
		FROM cteAllChipTran
		WHERE 
			 wAgentCodeIn = @pAgentCodeIn
			AND wTranType = 'CS'
			AND wStatus = 'O'
			AND wType = 'I'
		GROUP BY wCompNo, wCageCodeIn, wCurrCode
		) AS chip
		ON chip.wCurrCode = comp.wCurrCode
		AND chip.wCompNo = comp.wCompNo
		AND chip.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Deposit (B)
		(
		SELECT mab.wCompNo, mab.wCageCodeIn, wCurrCode AS wCurrCode
			,SUM(mab.wStoreCashChip) AS wBAmount
		FROM dbo.mAgentBal mab
		WHERE mab.wAgentCodeIn = @pAgentCodeIn
		GROUP BY mab.wCompNo, mab.wCageCodeIn, mab.wCurrCode
		) AS chipb
		ON chipb.wCurrCode = comp.wCurrCode
		AND chipb.wCompNo = comp.wCompNo
		AND chipb.wCageCodeIn = comp.wCageCodeIn
	
	LEFT JOIN mLookUp ml
		ON comp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	WHERE comp.wStatus <> 'T'

	--SELECT * FROM #RtnList
	--------------------------------------------------------------------------------------------------------------

	INSERT INTO #RtnList
	SELECT (select count(*) FROM #RtnList)
	,0 AS wCompNo
	,'' AS wCageCodeIn
	,NULL AS wLocation
	,'' AS wCurrCode
	,N'折算港幣總和' AS wCurrCName
	,@pAgentCodeIn AS wAgentCodeIn		
	,SUM(wIAmount* mcp.wFxRate) AS wIAmount
	,SUM(wBAmount* mcp.wFxRate) AS wBAmount
	,SUM(wHoldChipAmt * mcp.wFxRate) AS wHoldChipAmt
	FROM #RtnList rl
	LEFT JOIN #tmpCurrRate mcp
		ON rl.wCurrCode = mcp.wCurrCode

	--SELECT * FROM #RtnList
	--RETURN

	SELECT ROW_NUMBER() OVER (
			ORDER BY rt.wCurrCode
			) AS RowID
		,rt.wCurrCode
		,rt.wCurrCName AS wCurrCName
		,@pAgentCodeIn AS wAgentCodeIn			
		,SUM(wIAmount) AS wIAmount
		,SUM(wBAmount) AS wBAmount
		,SUM(wHoldChipAmt) AS wHoldChipAmt			
	FROM #RtnList rt
	WHERE rt.wIAmount IS NOT NULL OR rt.wBAmount IS NOT NULL OR rt.wHoldChipAmt IS NOT NULL
	GROUP BY
		rt.wCurrCode, wCurrCName



	--SELECT * FROM @sRtnLst


	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF OBJECT_ID('tempdb..#tmpHoldChipAmt') IS NOT NULL
		DROP TABLE #tmpHoldChipAmt
END

SET ANSI_NULLS ON

GO
