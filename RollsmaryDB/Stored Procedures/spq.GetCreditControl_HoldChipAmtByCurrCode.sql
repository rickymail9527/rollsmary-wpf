SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_HoldChipAmtByCurrCode] (
	/*		
		exec [spq].[GetAgentSummary_AmountByCurrCode] '1000010180', '2014', '10','', '', 'Y', '',0			-- AA1
		exec [spq].[GetAgentSummary_AmountByCurrCode] '1000048718', '2014', '06', '', 'N', '',0
		exec [spq].[GetCreditControl_HoldChipAmtByCurrCode] '1000048718'
		
	*/
	@pAgentCodeIn AS VARCHAR(14)
	
	-- 'global' = SHOW 環球概況
	--@pCurrCode AS NVARCHAR(5) = 'HKD'
	)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran VARCHAR(1);

	-- Jay: Clone for VS get DataStructure ------
	/*
    DECLARE @sRtnLst TABLE
    (
		RowID BIGINT
		,wCompNo INT 
		,wCompCName	NVARCHAR(30)
		,wCageCodeIn nvarchar(14)
		,wCageCName	NVARCHAR(30)
		,wLocation VARCHAR(50)
		,wCurrCode CHAR(3)
		,wCurrCName	NVARCHAR(20)
		,wAgentCodeIn VARCHAR(14)
		,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		,wHoldChipAmtHKD NUMERiC(18,4) DEFAULT 0
	);
	SELECT * FROM @sRtnLst
*/
	-- End ---------------------------------------
	CREATE TABLE #RtnList (
		RowID BIGINT
		,wCompNo INT 
		,wCompCName	NVARCHAR(30)
		,wCageCodeIn VARCHAR(14)
		,wCageCName NVARCHAR(30)
		,wLocation VARCHAR(50)
		,wCurrCode CHAR(3)
		,wCurrCName	NVARCHAR(20)
		,wAgentCodeIn VARCHAR(14)
		,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		,wHoldChipAmtHKD NUMERiC(18,4) DEFAULT 0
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
		,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		,wHoldChipAmtHKD NUMERiC(18,4) DEFAULT 0
		);


	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--SELECT * FROM @sRtnLst
	-- SHR_MODE ----------------------------------------------------------------	
	CREATE TABLE #sCurrRate(
		wCurrCode varchar(3),
		wFxRate numeric(12,6)
	) 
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
	DECLARE @sMainCompNo AS INT 
	SELECT @sMainCompNo = dbo.fnGetMainCompNo(-1, '')
	
	SET @sYearMth = dbo.fnGetNowPeriodYearMonth(10)

	--- In ('V','P','Q','F')		
	--Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
	--		From mAgent Where wAgentCodeIn = @pAgentCodeIn	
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

	

	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	SET @sPrvYearMth = Convert(VARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)

	IF (@sYearMth <= '201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPrvYearMth, '01'))
		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@sPrvYearMth, '01') ;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSettleTran OUTPUT;

		;WITH cteAllSettleTran AS (
			 SELECT wYearMth, wSettleLineGrp FROM dbo.eSettleTran AS est
			 UNION ALL
			 SELECT wYearMth, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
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

	--------------------------------------------------------------------------------------------------------------------------------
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
	PRINT @sShowRoll;

	WITH comp (
		wCompNo
		,wLocation
		,wCName
		,wCageCodeIn
		,wCageCName
		,wStatus
		,wSortSeq
		,wCurrCode
		,wCurrCodeAvailable
		)
	AS (
		SELECT mc.wCompNo
			,wLocation
			,mc.wCName
			,cg.wStatus
			,cg.wCageCodeIn
			,cg.wCName
			,wSortSeq
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM mCompany mc
		INNER JOIN mCage cg
		ON mc.wCompNo = cg.wCompNo

		UNION ALL

		SELECT wCompNo
			,wLocation
			,wCName
			,wCageCodeIn
			,wCageCName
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
		,comp.wCName AS wCompCName
		,comp.wCageCodeIn
		,comp.wCageCName
		,comp.wLocation
		,comp.wCurrCode
		,mcc.wCName AS wCurrCName 
		,@pAgentCodeIn AS wAgentCodeIn
		,thca.wHoldChipAmt AS wHoldChipAmt
		,thca.wHoldChipAmt * mcp.wFxRate AS wHoldChipAmtHKD
		--,0
		--,comm.wComm AS wComm
	FROM comp comp
	INNER JOIN mCage cage
		ON comp.wCompNo = cage.wCompNo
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
	LEFT JOIN mLookUp ml
		ON comp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	LEFT JOIN #sCurrRate mcp
		ON comp.wCurrCode = mcp.wCurrCode
	WHERE comp.wStatus <> 'T'
	--AND (ISNULL(@pCurrCode,'') = '' OR @pCurrCode = comp.wCurrCode)
	AND thca.wHoldChipAmt IS NOT NULL

	--ORDER BY comp.wSortSeq;

	--------------------------------------------------------------------------------------------------------------
		DECLARE @sCurrCount int = 0;
		
		SELECT @sCurrCount = COUNT(DISTINCT wCurrCode) FROM #RtnList
		IF @sCurrCount > 1 BEGIN
		/*--多貨幣 公司折港幣總和
			INSERT INTO #RtnList
			SELECT (select count(*) FROM #RtnList) + ROW_NUMBER() OVER (
			ORDER BY wCompNo, wCompCName, wLocation)
			,wCompNo AS wCompNo
			,wCompCName AS wCompCName
			,wLocation AS wLocation
			,'' AS wCurrCode
			,N'總和' AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,0 AS wHoldChipAmt
			,SUM(rl.wHoldChipAmtHKD) AS wHoldChipAmtHKD
			FROM #RtnList rl
			GROUP BY wCompNo, wCompCName, wLocation
			*/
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
			,0 AS wHoldChipAmt
			,SUM(rl.wHoldChipAmtHKD) AS wHoldChipAmtHKD
			FROM #RtnList rl
			GROUP BY wCompNo, wCompCName, wLocation
		--集團折港幣總和
			INSERT INTO #RtnList
			SELECT (select count(*) + 1 FROM #RtnList)
			,0 AS wCompNo
			,N'集團' AS wCompCName
			,'' AS wCageCodeIn
			,N'集團' AS wCageCName
			,NULL AS wLocation
			,'' AS wCurrCode
			,N'總和' AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,0 AS wHoldChipAmt
			,SUM(rl.wHoldChipAmtHKD) AS wHoldChipAmtHKD
			FROM #CompTotalRtnList rl
			WHERE wCurrCName = N'總和'
		END
		ELSE BEGIN
		--集團總和
			INSERT INTO #RtnList
			SELECT (select count(*) + 1 FROM #RtnList)
			,0 AS wCompNo
			,N'集團' AS wCompCName
			,'' AS wCageCodeIn
			,N'集團' AS wCageCName
			,NULL AS wLocation
			,rl.wCurrCode AS wCurrCode
			,rl.wCurrCName AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,SUM(wHoldChipAmt) AS wHoldChipAmt
			,SUM(wHoldChipAmtHKD) AS wHoldChipAmtHKD
			FROM #RtnList rl
			GROUP BY wCurrCode, wCurrCName
		END

		SELECT * FROM #RtnList
		ORDER BY wCompNo, wCurrCode

	IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
		DROP TABLE #tmpIOUPenalty

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList
END

SET ANSI_NULLS ON




GO
