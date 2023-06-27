SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentSummary_BAmountByCurrCode] (
	/*	
	  版面: 查數易存卡pop	
		exec [spq].[GetAgentSummary_AmountByCurrCode] '1000010180', '2014', '10', '', 'Y', '',0			-- AA1
		exec [spq].[GetAgentSummary_AmountByCurrCode] '1000048718', '2014', '06', '', 'N', '',0

		exec [spq].[GetAgentSummary_BAmountByCurrCode] '1000010180', '2014','10',null, null, '',10,'',''

		exec spq.GetAgentSummary_BAmountByCurrCode '1000010180','2014','10',null,null,'',0,'',''

	*/
	@pAgentCodeIn AS VARCHAR(14)
	,@pYear AS VARCHAR(4)
	,@pMonth AS VARCHAR(2)
	,@pCardCodeIn AS VARCHAR(14)
	,@pShowCommDrink AS VARCHAR(1) = 'N'
	,@pLocation AS VARCHAR(50) = 'MACAU'
	,@pCompNo AS INT
	,@pCageCodeIn AS VARCHAR(14)
	,@pCurrCode AS CHAR(3)
	)
AS
BEGIN
	SET NOCOUNT ON

	-- Jay: Clone for VS get DataStructure ------
	
 --   DECLARE @sRtnLst TABLE
 --   (
	--	RowID BIGINT
	--	,wCompNo INT
	--	,wCompCName	NVARCHAR(30)
	--	,wCageCodeIn NVARCHAR(14)
	--	,wCageCName NVARCHAR(30)
	--	,wLocation NVARCHAR(50)
	--	,wCurrCode CHAR(3)
	--	,wCurrCName	NVARCHAR(20)
	--	,wAgentCodeIn VARCHAR(14)
	--	,wBAmount NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_Win NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_Store NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_Cash NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_CashChip NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_Cheque NUMERIC(18, 4) DEFAULT 0 
	--	,wBChip_W_Remittance NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_W_Comm NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_W_Win NUMERIC(18, 4) DEFAULT 0
	--	,wBAmountHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_WinHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_StoreHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_CashHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_CashChipHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_ChequeHKD NUMERIC(18, 4) DEFAULT 0 
	--	,wBChip_W_RemittanceHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_W_CommHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_W_WinHKD NUMERIC(18, 4) DEFAULT 0
	--	,wIsHideCurrCode CHAR(1) DEFAULT 'N'
	--	,wSCC_Bal_after	NUMERIC(18, 4) DEFAULT 0
	--	,wSCC_Bal_after_Cash NUMERIC(18, 4) DEFAULT 0

	--	-- new 
	--	,wBChip_S_Cash_New NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_CashChip_New NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_Cheque_New NUMERIC(18, 4) DEFAULT 0 
	--	,wBChip_W_Remittance_New NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_W_Comm_New NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_W_Win_New NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_Cash_NewHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_CashChip_NewHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_S_Cheque_NewHKD NUMERIC(18, 4) DEFAULT 0 
	--	,wBChip_W_Remittance_NewHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_W_Comm_NewHKD NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_W_Win_NewHKD NUMERIC(18, 4) DEFAULT 0

	--	--Discount
	--	,wBChip_Discount NUMERIC(18, 4) DEFAULT 0
	--	,wBChip_DiscountHKD NUMERIC(18, 4) DEFAULT 0
	--)
	--SELECT * FROM @sRtnLst
	--RETURN;

	-- End ---------------------------------------
	CREATE TABLE #RtnList (
		RowID BIGINT
		,wCompNo INT
		,wCompCName	NVARCHAR(30)
		,wCageCodeIn NVARCHAR(14)
		,wCageCName NVARCHAR(30)
		,wLocation NVARCHAR(50)
		,wCurrCode CHAR(3)
		,wCurrCName	NVARCHAR(20)
		,wAgentCodeIn VARCHAR(14)
		,wBAmount NUMERIC(18, 4) DEFAULT 0
		,wBChip_Win NUMERIC(18, 4) DEFAULT 0
		,wBChip_Store NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cash NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashChip NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cheque NUMERIC(18, 4) DEFAULT 0 
		,wBChip_W_Remittance NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Comm NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Win NUMERIC(18, 4) DEFAULT 0
		,wBAmountHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_WinHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_StoreHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashChipHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_ChequeHKD NUMERIC(18, 4) DEFAULT 0 
		,wBChip_W_RemittanceHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_CommHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_WinHKD NUMERIC(18, 4) DEFAULT 0
		,wIsHideCurrCode CHAR(1) DEFAULT 'N'
		,wSCC_Bal_after	NUMERIC(18, 4) DEFAULT 0
		,wSCC_Bal_after_Cash NUMERIC(18, 4) DEFAULT 0

		-- new
		,wBChip_S_Cash_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashChip_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cheque_New NUMERIC(18, 4) DEFAULT 0 
		,wBChip_W_Remittance_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Comm_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Win_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cash_NewHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashChip_NewHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cheque_NewHKD NUMERIC(18, 4) DEFAULT 0 
		,wBChip_W_Remittance_NewHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Comm_NewHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Win_NewHKD NUMERIC(18, 4) DEFAULT 0

		--Discount
		,wBChip_Discount NUMERIC(18, 4) DEFAULT 0
		,wBChip_DiscountHKD NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #CompTotalRtnList (
		RowID BIGINT
		,wCompNo INT
		,wCompCName	NVARCHAR(30)
		,wCageCodeIn VARCHAR(14)
		,wCageCName NVARCHAR(30)
		,wLocation VARCHAR(50)
		,wCurrCode CHAR(3)
		,wCurrCName	NVARCHAR(20)
		,wAgentCodeIn VARCHAR(14)
		,wBAmount NUMERIC(18, 4) DEFAULT 0
		,wBChip_Win NUMERIC(18, 4) DEFAULT 0
		,wBChip_Store NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cash NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashChip NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cheque NUMERIC(18, 4) DEFAULT 0 
		,wBChip_W_Remittance NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Comm NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Win NUMERIC(18, 4) DEFAULT 0
		,wBAmountHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_WinHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_StoreHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashChipHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_ChequeHKD NUMERIC(18, 4) DEFAULT 0 
		,wBChip_W_RemittanceHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_CommHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_WinHKD NUMERIC(18, 4) DEFAULT 0
		,wIsHideCurrCode CHAR(1) DEFAULT 'N'

		-- new
		,wBChip_S_Cash_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashChip_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cheque_New NUMERIC(18, 4) DEFAULT 0 
		,wBChip_W_Remittance_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Comm_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Win_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashHKD_New NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_CashChip_NewHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_S_Cheque_NewHKD NUMERIC(18, 4) DEFAULT 0 
		,wBChip_W_Remittance_NewHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Comm_NewHKD NUMERIC(18, 4) DEFAULT 0
		,wBChip_W_Win_NewHKD NUMERIC(18, 4) DEFAULT 0

		--Discount
		,wBChip_Discount NUMERIC(18, 4) DEFAULT 0
		,wBChip_DiscountHKD NUMERIC(18, 4) DEFAULT 0

		);
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED


	CREATE TABLE #sCurrRate(
	wCurrCode varchar(3),
	wFxRate numeric(12,6)
	) 
	
	--------------------------------------------------------------------------------------------------------------------------------

	DECLARE @sCutOffDate DATETIME
	-- Get Current Date of Shift
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	SET @sCutOffDate = CONVERT(DATE, Getdate())

	INSERT INTO #sCurrRate
	SELECT mc.wCurrCode, isnull(
		(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wDate <= @sCutOffDate 
			AND mcp.wToCurrCode = 'HKD'
			AND mcp.wType = 'DATE'
			ORDER BY mcp.wDate DESC), 
		isnull( (SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wType = 'DEFAULT'
			ORDER BY mcp.wYearMth DESC),1)
		 
		) 
		FROM dbo.mCurrency mc
	--------------------------------------------------------------------------------------------------------------------------------

	;WITH comp AS (
		SELECT 
		 mc.wCompNo
		,mc.wLocation
		,mc.wCName
		,mca.wCageCodeIn --mod by Ivan Tsang 2017/02/22
		,mca.wCName AS wCageCName
		,mc.wStatus
		,mc.wSortSeq
		,mcurr.wCurrCode
		,mc.wCurrCodeAvailable
		FROM dbo.mCompany AS mc
		INNER JOIN dbo.mCage AS mca
		ON mc.wCompNo = mca.wCompNo
		INNER JOIN dbo.mCurrency AS mcurr
		ON 1=1
	)

	
	INSERT INTO #RtnList
	SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID
		,comp.wCompNo
		,comp.wCName AS wCompCName
		,comp.wCageCodeIn --mod by Ivan Tsang 2017/02/22
		,comp.wCageCName
		,comp.wLocation
		,comp.wCurrCode
		,mcc.wCName AS wCurrCName 
		,@pAgentCodeIn AS wAgentCodeIn
		,chipb.wBAmount AS wBAmount
		,chipb.wBChip_Win AS wBChip_Win
		,chipb.wBChip_Store AS wBChip_Store
		,chipb.wBChip_S_Cash AS wBChip_S_Cash
		,chipb.wBChip_S_CashChip AS wBChip_S_CashChip
		,chipb.wBChip_S_Cheque AS wBChip_S_Cheque
		,chipb.wBChip_W_Remittance AS wBChip_W_Remittance
		,chipb.wBChip_W_Comm AS wBChip_W_Comm
		,chipb.wBChip_W_Win	AS wBChip_W_Win
		,chipb.wBAmount * mcp.wFxRate AS wBAmountHKD
		,chipb.wBChip_Win * mcp.wFxRate AS wBChip_WinHKD
		,chipb.wBChip_Store * mcp.wFxRate AS wBChip_StoreHKD
		,chipb.wBChip_S_Cash * mcp.wFxRate AS wBChip_S_CashHKD
		,chipb.wBChip_S_CashChip * mcp.wFxRate AS wBChip_S_CashChipHKD
		,chipb.wBChip_S_Cheque * mcp.wFxRate AS wBChip_S_ChequeHKD
		,chipb.wBChip_W_Remittance * mcp.wFxRate AS wBChip_W_RemittanceHKD
		,chipb.wBChip_W_Comm * mcp.wFxRate AS wBChip_W_CommHKD
		,chipb.wBChip_W_Win * mcp.wFxRate AS wBChip_W_WinHKD
		,'N' AS wIsHideCurrCode
		,0 AS wSCC_Bal_after	
		,0 AS wSCC_Bal_after_Cash

		-- new
		,chipb.wBChip_S_Cash_New AS wBChip_S_Cash_New
		,chipb.wBChip_S_CashChip_New AS wBChip_S_CashChip_New
		,chipb.wBChip_S_Cheque_New AS wBChip_S_Cheque_New
		,chipb.wBChip_W_Remittance_New AS wBChip_W_Remittance_New
		,chipb.wBChip_W_Comm_New AS wBChip_W_Comm_New
		,chipb.wBChip_W_Win_New	AS wBChip_W_Win_New
		,chipb.wBChip_S_Cash_New * mcp.wFxRate AS wBChip_S_Cash_NewHKD
		,chipb.wBChip_S_CashChip_New * mcp.wFxRate AS wBChip_S_CashChip_NewHKD
		,chipb.wBChip_S_Cheque_New * mcp.wFxRate AS wBChip_S_Cheque_NewHKD
		,chipb.wBChip_W_Remittance_New * mcp.wFxRate AS wBChip_W_Remittance_NewHKD
		,chipb.wBChip_W_Comm_New * mcp.wFxRate AS wBChip_W_Comm_NewHKD
		,chipb.wBChip_W_Win_New * mcp.wFxRate AS wBChip_W_Win_NewHKD

		,chipb.wBChip_Discount AS wBChip_Discount
		,chipb.wBChip_Discount * mcp.wFxRate AS wBChip_DiscountHKD
	FROM comp comp
	--INNER JOIN mCage cage
	--	ON comp.wCompNo = cage.wCompNo
	LEFT JOIN dbo.mCurrency mcc
		ON mcc.wCurrCode = comp.wCurrCode
	LEFT JOIN
		-- Get Deposit (B)
		(
		SELECT mab.wCompNo, mab.wCageCodeIn, mab.wCurrCode AS wCurrCode
			,SUM(mab.wStoreCashChip) AS wBAmount
			,SUM(mab.wChip_Win) AS wBChip_Win
			,SUM(mab.wChip_Store) AS wBChip_Store
			,SUM(mab.wChip_S_Cash) AS wBChip_S_Cash
			,SUM(mab.wChip_S_CashChip) AS wBChip_S_CashChip
			,SUM(mab.wChip_S_Cheque) AS wBChip_S_Cheque
			,SUM(mab.wChip_W_Remittance) AS wBChip_W_Remittance
			,SUM(mab.wChip_W_Comm) AS wBChip_W_Comm
			,SUM(mab.wChip_W_Win) AS wBChip_W_Win

			-- new
			,SUM(mab.wChip_S_Cash_New) AS wBChip_S_Cash_New
			,SUM(mab.wChip_S_CashChip_New) AS wBChip_S_CashChip_New
			,SUM(mab.wChip_S_Cheque_New) AS wBChip_S_Cheque_New
			,SUM(mab.wChip_W_Remittance_New) AS wBChip_W_Remittance_New
			,SUM(mab.wChip_W_Comm_New) AS wBChip_W_Comm_New
			,SUM(mab.wChip_W_Win_New) AS wBChip_W_Win_New

			,SUM(mab.wChip_Discount) AS wBChip_Discount

		FROM dbo.mAgentBal mab
		INNER JOIN dbo.mCompany mc
		ON mab.wCompNo = mc.wCompNo
		WHERE 
		mab.wAgentCodeIn = @pAgentCodeIn
		AND (ISNULL(@pCurrCode,'') = '' OR @pCurrCode = mab.wCurrCode)
		AND (@pCompNo = 0 OR @pCompNo = mab.wCompNo)
		AND (@pCageCodeIn = '' OR @pCageCodeIn = mab.wCageCodeIn)
		AND (@pLocation = '' OR @pLocation = mc.wLocation)
		AND mab.wLineGrp = ''
		GROUP BY mab.wCompNo,mab.wCageCodeIn, mab.wCurrCode
		) AS chipb
		ON chipb.wCurrCode = comp.wCurrCode
		AND chipb.wCompNo = comp.wCompNo
		AND chipb.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN mLookUp ml
		ON comp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	LEFT JOIN #sCurrRate mcp
		ON comp.wCurrCode = mcp.wCurrCode
	WHERE comp.wStatus <> 'T'
	AND (ISNULL(@pCurrCode,'') = '' OR @pCurrCode = comp.wCurrCode)
	AND chipb.wBAmount IS NOT NULL
	--ORDER BY comp.wSortSeq;

	
	;WITH compCurrCode (
		wCompNo
		,wLocation
		,wCName
		,wCageCodeIn --mod by Ivan Tsang 2017/02/22
		,wCageCName
		,wCurrCode
		,wCurrCodeAvailable
		)
	AS (
		SELECT mc.wCompNo
			,wLocation
			,mc.wCName
			,cg.wCageCodeIn--mod by Ivan Tsang 2017/02/22
			,cg.wCName
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM mCompany mc
		INNER JOIN mCage cg
		ON cg.wCompNo = mc.wCompNo
		WHERE (@pCompNo = 0 OR @pCompNo = mc.wCompNo)
		AND (@pLocation = '' OR @pLocation = mc.wLocation)
		AND (@pCageCodeIn = '' OR @pCageCodeIn = cg.wCageCodeIn)
		AND (@pCurrCode) = mc.wCurrCode
		
		UNION ALL

		SELECT wCompNo
			,wLocation
			,wCName
			,wCageCodeIn--mod by Ivan Tsang 2017/02/22
			,wCageCName
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM compCurrCode		
		WHERE wCurrCodeAvailable > ''
		)
		,curr(
		wCompNo
		,wLocation
		,wCName
		,wCageCodeIn --mod by Ivan Tsang 2017/02/22
		,wCageCName
		,wCurrCode
		,wCurrCodeAvailable
		)
		AS (SELECT * FROM compCurrCode WHERE wCurrCode = @pCurrCode)
	

	--update 底貨幣
	UPDATE rl
	SET rl.wIsHideCurrCode = 'Y'
    FROM #RtnList AS rl
	WHERE NOT EXISTS (SELECT * FROM curr c WHERE rl.wCompNo = c.wCompNo )

	--------------------------------------------------------------------------------------------------------------
	--BEGIN
		DECLARE @sCurrCount int = 0;
		
		SELECT @sCurrCount = COUNT(DISTINCT wCurrCode) FROM #RtnList
		IF @sCurrCount > 1 BEGIN
				

			INSERT INTO #CompTotalRtnList
			SELECT (select count(*) FROM #RtnList) + ROW_NUMBER() OVER (
			ORDER BY wCompNo, wCompCName, wLocation)
			,wCompNo AS wCompNo
			,wCompCName AS wCompCName
			,wCageCodeIn
			,wCageCName
			,wLocation AS wLocation
			,'' AS wCurrCode
			,N'總和' AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,0 AS wBAmount
			,SUM(rl.wBChip_WinHKD) AS wBChip_Win
			,SUM(rl.wBChip_StoreHKD) AS wBChip_Store
			,SUM(rl.wBChip_S_CashHKD) AS wBChip_S_Cash
			,SUM(rl.wBChip_S_CashChipHKD) AS wBChip_S_CashChip
			,SUM(rl.wBChip_S_ChequeHKD) AS wBChip_S_Cheque
			,SUM(rl.wBChip_W_RemittanceHKD) AS wBChip_W_Remittance
			,SUM(rl.wBChip_W_CommHKD) AS wBChip_W_Comm
			,SUM(rl.wBChip_W_WinHKD) AS wBChip_W_Win
			,SUM(rl.wBAmountHKD) AS wBAmountHKD
			,0 AS wBChip_WinHKD 
			,0 AS wBChip_StoreHKD 
			,0 AS wBChip_S_CashHKD 
			,0 AS wBChip_S_CashChipHKD 
			,0 AS wBChip_S_ChequeHKD 
			,0 AS wBChip_W_RemittanceHKD 
			,0 AS wBChip_W_CommHKD 
			,0 AS wBChip_W_WinHKD 
			,'N' AS wIsHideCurrCode

			-- new
			,SUM(rl.wBChip_S_Cash_NewHKD) AS wBChip_S_Cash_New
			,SUM(rl.wBChip_S_CashChip_NewHKD) AS wBChip_S_CashChip_New
			,SUM(rl.wBChip_S_Cheque_NewHKD) AS wBChip_S_Cheque_New
			,SUM(rl.wBChip_W_Remittance_NewHKD) AS wBChip_W_Remittance_New
			,SUM(rl.wBChip_W_Comm_NewHKD) AS wBChip_W_Comm_New
			,SUM(rl.wBChip_W_Win_NewHKD) AS wBChip_W_Win_New
			,0 AS wBChip_S_Cash_NewHKD 
			,0 AS wBChip_S_CashChip_NewHKD 
			,0 AS wBChip_S_Cheque_NewHKD 
			,0 AS wBChip_W_Remittance_NewHKD 
			,0 AS wBChip_W_Comm_NewHKD 
			,0 AS wBChip_W_Win_NewHKD 

			,0 AS wBChip_Discount
			,SUM(rl.wBChip_DiscountHKD) AS wBChip_DiscountHKD 
			FROM #RtnList rl
			GROUP BY wCompNo, wCompCName, wCageCodeIn, wCageCName, wLocation

		--前後數
			;WITH curlsit AS (
				SELECT DISTINCT wCurrCode FROM #RtnList
			),cteAgentBalDtl AS (
				SELECT mabd.wAgentCodeIn
				,CASE WHEN mabd.wSCC_Bal_before < 0 THEN mabd.wSCC_Bal_after + mabd.wSCC_Bal_before ELSE mabd.wSCC_Bal_after END * scr.wFxRate AS wSCC_Bal_after_HKD
				FROM dbo.mAgentBalDtl mabd 
				INNER JOIN curlsit cl
				ON mabd.wCurrCode = cl.wCurrCode
				INNER JOIN #sCurrRate scr
				ON mabd.wCurrCode = scr.wCurrCode
				WHERE mabd.wAgentCodeIn = @pAgentCodeIn
			), cteResult AS (
				SELECT (select count(*) + 1 FROM #RtnList) AS RowID
				,0 AS wCompNo
				,N'集團' AS wCompCName
				,'' AS wCageCodeIn
				,N'集團' AS wCageCName
				,NULL AS wLocation
				,'' AS wCurrCode
				,N'總和' AS wCurrCName
				,@pAgentCodeIn AS wAgentCodeIn
				,0 AS wBAmount
				,SUM(rl.wBChip_Win) AS wBChip_Win
				,SUM(rl.wBChip_Store) AS wBChip_Store
				,SUM(rl.wBChip_S_Cash) AS wBChip_S_Cash
				,SUM(rl.wBChip_S_CashChip) AS wBChip_S_CashChip
				,SUM(rl.wBChip_S_Cheque) AS wBChip_S_Cheque
				,SUM(rl.wBChip_W_Remittance) AS wBChip_W_Remittance
				,SUM(rl.wBChip_W_Comm) AS wBChip_W_Comm
				,SUM(rl.wBChip_W_Win) AS wBChip_W_Win
				,SUM(rl.wBAmountHKD) AS wBAmountHKD
				,0 AS wBChip_WinHKD 
				,0 AS wBChip_StoreHKD 
				,0 AS wBChip_S_CashHKD 
				,0 AS wBChip_S_CashChipHKD 
				,0 AS wBChip_S_ChequeHKD 
				,0 AS wBChip_W_RemittanceHKD 
				,0 AS wBChip_W_CommHKD 
				,0 AS wBChip_W_WinHKD 
				,'N' AS wIsHideCurrCode

				-- new
				,SUM(rl.wBChip_S_Cash_New) AS wBChip_S_Cash_New
				,SUM(rl.wBChip_S_CashChip_New) AS wBChip_S_CashChip_New
				,SUM(rl.wBChip_S_Cheque_New) AS wBChip_S_Cheque_New
				,SUM(rl.wBChip_W_Remittance_New) AS wBChip_W_Remittance_New
				,SUM(rl.wBChip_W_Comm_New) AS wBChip_W_Comm_New
				,SUM(rl.wBChip_W_Win_New) AS wBChip_W_Win_New
				,0 AS wBChip_S_Cash_NewHKD 
				,0 AS wBChip_S_CashChip_NewHKD 
				,0 AS wBChip_S_Cheque_NewHKD 
				,0 AS wBChip_W_Remittance_NewHKD 
				,0 AS wBChip_W_Comm_NewHKD 
				,0 AS wBChip_W_Win_NewHKD
				
				,0 AS wBChip_Discount
				,SUM(rl.wBChip_DiscountHKD) AS wBChip_DiscountHKD 

				FROM #CompTotalRtnList rl
				
				WHERE wCurrCName = N'總和'
			)

		--集團折港幣總和
			INSERT INTO #RtnList
			SELECT cr.RowID,
				   cr.wCompNo,
                   cr.wCompCName,
                   cr.wCageCodeIn,
                   cr.wCageCName,
                   cr.wLocation,
                   cr.wCurrCode,
                   cr.wCurrCName,
                   cr.wAgentCodeIn,
                   cr.wBAmount,
                   cr.wBChip_Win,
                   cr.wBChip_Store,
                   cr.wBChip_S_Cash,
                   cr.wBChip_S_CashChip,
                   cr.wBChip_S_Cheque,
                   cr.wBChip_W_Remittance,
                   cr.wBChip_W_Comm,
                   cr.wBChip_W_Win,
                   cr.wBAmountHKD,
                   cr.wBChip_WinHKD,
                   cr.wBChip_StoreHKD,
                   cr.wBChip_S_CashHKD,
                   cr.wBChip_S_CashChipHKD,
                   cr.wBChip_S_ChequeHKD,
                   cr.wBChip_W_RemittanceHKD,
                   cr.wBChip_W_CommHKD,
                   cr.wBChip_W_WinHKD,
                   cr.wIsHideCurrCode,
				   ISNULL(SUM(bd.wSCC_Bal_after_HKD),0) AS wSCC_Bal_after,
				   ISNULL(CASE WHEN SUM(bd.wSCC_Bal_after_HKD) > cr.wBChip_S_Cash THEN cr.wBChip_S_Cash ELSE SUM(bd.wSCC_Bal_after_HKD) END,0) AS wSCC_Bal_after_Cash,

				   -- new
				   cr.wBChip_S_Cash_New,
                   cr.wBChip_S_CashChip_New,
                   cr.wBChip_S_Cheque_New,
                   cr.wBChip_W_Remittance_New,
                   cr.wBChip_W_Comm_New,
                   cr.wBChip_W_Win_New,
				   cr.wBChip_S_Cash_NewHKD,
                   cr.wBChip_S_CashChip_NewHKD,
                   cr.wBChip_S_Cheque_NewHKD,
                   cr.wBChip_W_Remittance_NewHKD,
                   cr.wBChip_W_Comm_NewHKD,
                   cr.wBChip_W_Win_NewHKD,

				   cr.wBChip_Discount,
                   cr.wBChip_DiscountHKD
				   
			FROM cteResult cr
			LEFT JOIN cteAgentBalDtl bd
				ON cr.wAgentCodeIn = bd.wAgentCodeIn
			GROUP BY cr.RowID,
				   cr.wCompNo,
                   cr.wCompCName,
                   cr.wCageCodeIn,
                   cr.wCageCName,
                   cr.wLocation,
                   cr.wCurrCode,
                   cr.wCurrCName,
                   cr.wAgentCodeIn,
                   cr.wBAmount,
                   cr.wBChip_Win,
                   cr.wBChip_Store,
                   cr.wBChip_S_Cash,
                   cr.wBChip_S_CashChip,
                   cr.wBChip_S_Cheque,
                   cr.wBChip_W_Remittance,
                   cr.wBChip_W_Comm,
                   cr.wBChip_W_Win,
                   cr.wBAmountHKD,
                   cr.wBChip_WinHKD,
                   cr.wBChip_StoreHKD,
                   cr.wBChip_S_CashHKD,
                   cr.wBChip_S_CashChipHKD,
                   cr.wBChip_S_ChequeHKD,
                   cr.wBChip_W_RemittanceHKD,
                   cr.wBChip_W_CommHKD,
                   cr.wBChip_W_WinHKD,
                   cr.wIsHideCurrCode,

				   cr.wBChip_S_Cash_New,
                   cr.wBChip_S_CashChip_New,
                   cr.wBChip_S_Cheque_New,
                   cr.wBChip_W_Remittance_New,
                   cr.wBChip_W_Comm_New,
                   cr.wBChip_W_Win_New,
				   cr.wBChip_S_Cash_NewHKD,
                   cr.wBChip_S_CashChip_NewHKD,
                   cr.wBChip_S_Cheque_NewHKD,
                   cr.wBChip_W_Remittance_NewHKD,
                   cr.wBChip_W_Comm_NewHKD,
                   cr.wBChip_W_Win_NewHKD,

				   cr.wBChip_Discount,
                   cr.wBChip_DiscountHKD
		END
		ELSE BEGIN

		--前後數
			;WITH cteAgentBalDtl AS (
				SELECT mabd.wAgentCodeIn
				,CASE WHEN mabd.wSCC_Bal_before < 0 THEN mabd.wSCC_Bal_after + mabd.wSCC_Bal_before ELSE mabd.wSCC_Bal_after END  AS wSCC_Bal_after
				FROM dbo.mAgentBalDtl mabd 
				WHERE mabd.wAgentCodeIn = @pAgentCodeIn
				AND mabd.wCurrCode = CASE WHEN ISNULL(@pCurrCode,'HKD') = '' THEN 'HKD' ELSE @pCurrCode END 
			)

		--集團總和
			INSERT INTO #RtnList
			SELECT (select count(*) + 1 FROM #RtnList)
			,0 AS wCompNo
			,N'集團' AS wCompCName
			,''
			,N'集團'
			,NULL AS wLocation
			,rl.wCurrCode AS wCurrCode
			,rl.wCurrCName AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,SUM(wBAmount) AS wBAmount
			,SUM(wBChip_Win) AS wBChip_Win
			,SUM(wBChip_Store) AS wBChip_Store
			,SUM(wBChip_S_Cash) AS wBChip_S_Cash
			,SUM(wBChip_S_CashChip) AS wBChip_S_CashChip
			,SUM(wBChip_S_Cheque) AS wBChip_S_Cheque
			,SUM(wBChip_W_Remittance) AS wBChip_W_Remittance
			,SUM(wBChip_W_Comm) AS wBChip_W_Comm
			,SUM(wBChip_W_Win) AS wBChip_W_Win
			,SUM(wBAmountHKD) AS wBAmountHKD
			,0 AS wBChip_WinHKD 
			,0 AS wBChip_StoreHKD 
			,0 AS wBChip_S_CashHKD 
			,0 AS wBChip_S_CashChipHKD 
			,0 AS wBChip_S_ChequeHKD 
			,0 AS wBChip_W_RemittanceHKD 
			,0 AS wBChip_W_CommHKD 
			,0 AS wBChip_W_WinHKD 
			,'N' AS wIsHideCurrCode
			,ISNULL(bd.wSCC_Bal_after,0) AS wSCC_Bal_after
			,ISNULL(CASE WHEN bd.wSCC_Bal_after > SUM(rl.wBChip_S_Cash) THEN SUM(rl.wBChip_S_Cash) ELSE bd.wSCC_Bal_after END,0) AS wSCC_Bal_after_Cash

			-- new 
			,SUM(wBChip_S_Cash_New) AS wBChip_S_Cash_New
			,SUM(wBChip_S_CashChip_New) AS wBChip_S_CashChip_New
			,SUM(wBChip_S_Cheque_New) AS wBChip_S_Cheque_New
			,SUM(wBChip_W_Remittance_New) AS wBChip_W_Remittance_New
			,SUM(wBChip_W_Comm_New) AS wBChip_W_Comm_New
			,SUM(wBChip_W_Win_New) AS wBChip_W_Win_New
			,0 AS wBChip_S_Cash_NewHKD 
			,0 AS wBChip_S_CashChip_NewHKD 
			,0 AS wBChip_S_Cheque_NewHKD 
			,0 AS wBChip_W_Remittance_NewHKD 
			,0 AS wBChip_W_Comm_NewHKD 
			,0 AS wBChip_W_Win_NewHKD 

			,SUM(wBChip_Discount) AS wBChip_Discount
			,0 AS wBChip_DiscountHKD 
			FROM #RtnList rl
			LEFT JOIN cteAgentBalDtl bd
			ON rl.wAgentCodeIn = bd.wAgentCodeIn
			GROUP BY wCurrCode, wCurrCName, bd.wSCC_Bal_after
		END
		--INSERT INTO #RtnList
		--SELECT (select count(*) FROM #RtnList)
		--,0 AS wCompNo
		--,N'集團' AS wCompCName
		--,NULL AS wLocation
		--,'' AS wCurrCode
		--,N'折算港幣總和' AS wCurrCName
		--,@pAgentCodeIn AS wAgentCodeIn
		--,SUM(wIOUAmount * mcp.wFxRate) AS wIOUAmount
		--,SUM(wIOUExpireAmount* mcp.wFxRate) AS wIOUExpireAmount
		--,SUM(wIOUPenalty * mcp.wFxRate) AS wIOUPenalty
		--,SUM(wIAmount* mcp.wFxRate) AS wIAmount
		--,SUM(wBAmount* mcp.wFxRate) AS wBAmount
		--,SUM(wRollingAmount* mcp.wFxRate) AS wRollingAmount
		--,SUM(wExpAmount* mcp.wFxRate) AS wExpAmount
		--,SUM(wExpAmountUO* mcp.wFxRate) AS wExpAmountUO
		--,SUM(wBFExpAmount* mcp.wFxRate) AS wBFExpAmount
		--,SUM(wBFDrinkAmount* mcp.wFxRate) AS wBFDrinkAmount
		--,SUM(wPoints* mcp.wFxRate) AS wPoints
		--,SUM(wHoldChipAmt * mcp.wFxRate) AS wHoldChipAmt
		--FROM #RtnList rl
		--LEFT JOIN #sCurrRate mcp
		--	ON rl.wCurrCode = mcp.wCurrCode
		--LEFT JOIN #tmpIOUPenalty ip
		--	ON rl.wCurrCode = ip.wCurrCode

		SELECT 
			RowID 
			,wCompNo 
			,wCompCName	
			,wCageCodeIn 
			,wCageCName 
			,wLocation 
			,wCurrCode 
			,wCurrCName	
			,wAgentCodeIn 
			,wBAmount 
			,wBChip_Win 
			,wBChip_Store 
			,wBChip_S_Cash 
			,wBChip_S_CashChip 
			,wBChip_S_Cheque 
			,wBChip_W_Remittance 
			,wBChip_W_Comm 
			,wBChip_W_Win 
			,wBAmountHKD 
			,wIsHideCurrCode 
			,wSCC_Bal_after
			,wSCC_Bal_after_Cash

			-- new
			,wBChip_S_Cash_New
			,wBChip_S_CashChip_New
			,wBChip_S_Cheque_New 
			,wBChip_W_Remittance_New
			,wBChip_W_Comm_New
			,wBChip_W_Win_New
			,wBChip_Discount
			,wBChip_DiscountHKD
		FROM #RtnList
		ORDER BY wCompNo, wCurrCode
		--RETURN


	IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
		DROP TABLE #tmpIOUPenalty

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#tmpHoldChipAmt') IS NOT NULL
		DROP TABLE #tmpHoldChipAmt
	IF OBJECT_ID('tempdb..#CompTotalRtnList') IS NOT NULL
		DROP TABLE #CompTotalRtnList

END

SET ANSI_NULLS ON










GO
