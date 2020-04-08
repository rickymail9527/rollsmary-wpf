SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentSummary_BAmountByCurrCode] (
	/*	
	  版面: 查數易存卡pop
	 --2020-03-30_18:30:02 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran	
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
	-- 'global' = SHOW 環球概況
	--@pCurrCode AS NVARCHAR(5) = 'HKD'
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
	--	,wCageCodeIn VARCHAR(14)
	--  ,wCageCName	NVARCHAR(30)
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
		);
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sIntroducer NVARCHAR(100) = ''

	CREATE TABLE #sCurrRate(
	wCurrCode varchar(3),
	wFxRate numeric(12,6)
	) 
	----------------------------------------------------------------------------
	---------@sIntroducer
	SELECT @sIntroducer = isnull(ma2.wAgentCode, '') + isnull(ma2.wCName, '') + CASE WHEN ma3.wAgentCode IS NOT NULL THEN ',' END + isnull(ma3.wAgentCode, '') + isnull(ma3.wCName, '')
	FROM (
		SELECT wAgentCodeIn
			,wIntroducerCodeIn
			,wIntroducerCodeIn2
		FROM mAgent
		WHERE wAgentCodeIn = @pAgentCodeIn
		) AS ma1
	LEFT JOIN mAgent ma2
		ON ma1.wIntroducerCodeIn = ma2.wAgentCodeIn
	LEFT JOIN mAgent ma3
		ON ma1.wIntroducerCodeIn2 = ma3.wAgentCodeIn

	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sShowIOU VARCHAR(1)
		,@sShowIOU_DnLv VARCHAR(1)
		,@sShowDeposit VARCHAR(1)
		,@sShowDepositCard VARCHAR(1)
		,@sShowRoll VARCHAR(1)
		,@sShowRoll_DnLv VARCHAR(1)
	DECLARE @sShowExp VARCHAR(1)
		,@sShowComm VARCHAR(1)
		,@sShowDrink VARCHAR(1)
		,@sYearMth VARCHAR(6)
	DECLARE @sPrvYearMth VARCHAR(6)
		,@sPrvMthEndExist VARCHAR(1)
		,@sLineGrp NVARCHAR(10)
	DECLARE @sCutOffDate DATETIME

	--
	SET @sYearMth = @pYear + @pMonth;

	SELECT @sLineGrp = g.wLineGrp
	FROM mAgent m
	INNER JOIN (
		SELECT wLineGrp
		FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
		) g
		ON g.wLineGrp = m.wLineGrp
	WHERE wAgentCodeIn = @pAgentCodeIn

	IF (@sLineGrp IS NULL)
	BEGIN
		SET @sLineGrp = '';
	END

	-- If CardCodeIn is not empty, check which info can show
	SELECT @sShowIOU = 'Y'
		,@sShowIOU_DnLv = 'Y'
		,@sShowDeposit = 'Y'
		,@sShowDepositCard = 'Y'
		,@sShowRoll = 'Y'
		,@sShowRoll_DnLv = 'Y'
		,@sShowExp = 'Y'
		,@sShowComm = 'Y'
		,@sShowDrink = 'Y';

	IF (@pCardCodeIn != '')
	BEGIN
		SELECT @sShowIOU = wShowIOU
			,@sShowIOU_DnLv = wShowIOU_DnLv
			,@sShowDeposit = wShowDeposit
			,@sShowDepositCard = wShowDepositCard
			,@sShowRoll = wShowRoll
			,@sShowRoll_DnLv = wShowRoll_DnLv
			,@sShowExp = wShowExp
			,@sShowComm = wShowComm
			,@sShowDrink = wShowDrink
		FROM mAgentCard
		WHERE wCardCodeIn = @pCardCodeIn
	END

	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	SET @sPrvYearMth = Convert(VARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)

	IF (@sYearMth <= '201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN
		DECLARE @sUseArch VARCHAR(1)
		SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPrvYearMth, '01'))
		
		;WITH cteAllSettleTran AS (
			 SELECT wYearMth, wSettleLineGrp FROM dbo.eSettleTran AS est
			 UNION ALL
			 SELECT wYearMth, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
	     )
		SELECT @sPrvMthEndExist = (CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END)
		FROM cteAllSettleTran
		WHERE wYearMth = @sPrvYearMth
			AND wSettleLineGrp = @sLineGrp

		-- For V Line, because no settlement Tran until now
		IF @sLineGrp = 'V'
			SET @sPrvMthEndExist = 'Y'
	END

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
		--isnull(
		--(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
		--WHERE mc.wCurrCode = mcp.wCurrCode 
		--AND mcp.wYearMth <= @sYearMth 
		--AND mcp.wToCurrCode = 'HKD'
		--AND mcp.wType = 'MONTH'
		--ORDER BY mcp.wYearMth DESC), 
		isnull( (SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wType = 'DEFAULT'
			ORDER BY mcp.wYearMth DESC),1)
		 
		) 
		FROM dbo.mCurrency mc
	--------------------------------------------------------------------------------------------------------------------------------
	PRINT @sShowRoll;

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
			FROM #RtnList rl
			GROUP BY wCompNo, wCompCName, wCageCodeIn, wCageCName, wLocation

		--集團折港幣總和
			INSERT INTO #RtnList
			SELECT (select count(*) + 1 FROM #RtnList)
			,0 AS wCompNo
			,N'集團' AS wCompCName
			,''
			,N'集團'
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
			FROM #CompTotalRtnList rl
			WHERE wCurrCName = N'總和'
		END
		ELSE BEGIN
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
			FROM #RtnList rl
			GROUP BY wCurrCode, wCurrCName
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
		FROM #RtnList
		WHERE --2020-03-30_18:30:02 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
			RowID NOT IN(2900097939,2900097940,2900097942,2900097945,2900097946,2900097923,2900097924,2900097925,2900097926,2900097927,2900097928,2900097929,2900097930,2900097931,2900097932,2900097933,2900097934,2900097935,2900097936,2900097937,2900097938,2900097941,2900097943,2900097944,2900097947,2900097948,2900097949,86000001428898,86000001428899,86000001428900,86000001428901,86000001428902,86000001428903,86000001428904,86000001428905,86000001428906,86000001428907,86000001428908,86000001428909,86000001428910,86000001428911,86000001428912,86000001428913,86000001428914,86000001428915,86000001428916,86000001428917,86000001428918,86000001428919,86000001428920,86000001428921,86000001428922,86000001428923,86000001428924,86000001428925,86000001428926,86000001428927,86000001428928,86000001428929,86000001428930,86000001428931,86000001428932,86000001428933,86000001428934,86000001428935,86000001428936)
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
