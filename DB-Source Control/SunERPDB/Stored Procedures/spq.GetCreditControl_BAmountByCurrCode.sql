SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControl_BAmountByCurrCode] (
	/*		
		exec [spq].[GetCreditControl_BAmountByCurrCode] '1000010180', 'HKD','macau' 		-- AA1

	*/
	@pAgentCodeIn AS VARCHAR(14),
	
	-- 'global' = SHOW 環球概況
	@pCurrCode AS NVARCHAR(5) = 'HKD',
	@pLocation VARCHAR(30) = ''
	)
AS
BEGIN
	SET NOCOUNT ON

--DECLARE
--	@pAgentCodeIn AS VARCHAR(14) = '1000010317',
--	@pCurrCode AS NVARCHAR(5) = '',
--	@pLocation VARCHAR(30) = ''


	DECLARE
	@sAgentCodeIn AS VARCHAR(14) = @pAgentCodeIn,
	@sCurrCode AS NVARCHAR(5) = @pCurrCode,
	@sLocation VARCHAR(30) = @pLocation
	-- Jay: Clone for VS get DataStructure ------
	
 --   DECLARE @sRtnLst TABLE
 --   (
	--	RowID BIGINT
	--	,CompNo INT
	--	,CompCName	NVARCHAR(30)
	--	,CageCodeIn VARCHAR(14)
	--  ,CageCName	NVARCHAR(30)
	--	,LocationName VARCHAR(50)
	--	,CurrCode CHAR(3)
	--	,CurrCName	NVARCHAR(20)
	--	,AgentCodeIn VARCHAR(14)
	--	,BAmount NUMERIC(18, 4) DEFAULT 0
	--	,BChip_Win NUMERIC(18, 4) DEFAULT 0
	--	,BChip_Store NUMERIC(18, 4) DEFAULT 0
	--	,BAmountHKD NUMERIC(18, 4) DEFAULT 0
	--)
	--SELECT * FROM @sRtnLst
	--RETURN;
	-- End ---------------------------------------
	CREATE TABLE #RtnList (
		RowID BIGINT
		,CompNo INT
		,CompCName	NVARCHAR(30)
		,CageCodeIn VARCHAR(14)
		,CageCName NVARCHAR(30)
		,LocationName VARCHAR(50)
		,CurrCode CHAR(3)
		,CurrCName	NVARCHAR(20)
		,AgentCodeIn VARCHAR(14)
		,BAmount NUMERIC(18, 4) DEFAULT 0
		,BChip_Win NUMERIC(18, 4) DEFAULT 0
		,BChip_Store NUMERIC(18, 4) DEFAULT 0
		,BAmountHKD NUMERIC(18, 4) DEFAULT 0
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
		,wBAmountHKD NUMERIC(18, 4) DEFAULT 0
		);
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sIntroducer NVARCHAR(100) = ''
	DECLARE	@sMainCompNo		INT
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
		FROM RollsMary.dbo.mAgent
		WHERE wAgentCodeIn = @sAgentCodeIn
		) AS ma1
	LEFT JOIN  RollsMary.dbo.mAgent ma2
		ON ma1.wIntroducerCodeIn = ma2.wAgentCodeIn
	LEFT JOIN  RollsMary.dbo.mAgent ma3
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
	
	SELECT @sMainCompNo = RollsMary.dbo.fnGetMainCompNo(-1, '')
	SELECT @sYearMth = RollsMary.dbo.fnGetNowPeriodYearMonth(10)

	SELECT @sLineGrp = g.wLineGrp
	FROM RollsMary.dbo.mAgent m
	INNER JOIN (
		SELECT wLineGrp
		FROM RollsMary.dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
		) g
		ON g.wLineGrp = m.wLineGrp
	WHERE wAgentCodeIn = @sAgentCodeIn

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
		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPrvYearMth, '01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@sPrvYearMth, '01') ;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSettleTran OUTPUT;
		
		;WITH cteAllSettleTran AS (
			 SELECT wCompNo, wYearMth, wSettleLineGrp FROM RollsMary.dbo.eSettleTran AS est
			 UNION ALL
			 SELECT wCompNo, wYearMth, wSettleLineGrp FROM RollsMary.arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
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
		(SELECT TOP 1 wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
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
			isnull( (SELECT TOP 1 wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
					WHERE mc.wCurrCode = mcp.wCurrCode 
					AND mcp.wType = 'DEFAULT'
					ORDER BY mcp.wYearMth DESC),1)
		)		 
		FROM RollsMary.dbo.mCurrency mc
	--------------------------------------------------------------------------------------------------------------------------------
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
			,cg.wCageCodeIn
			,cg.wCName
			,cg.wStatus
			,wSortSeq
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM RollsMary.dbo.mCompany mc
		INNER JOIN RollsMary.dbo.mCage cg
		ON cg.wCompNo = mc.wCompNo
		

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
	INSERT INTO #RtnList ( RowID ,
	                       CompNo ,
	                       CompCName ,
	                       CageCodeIn ,
	                       CageCName ,
	                       LocationName ,
	                       CurrCode ,
	                       CurrCName ,
	                       AgentCodeIn ,
	                       BAmount ,
	                       BChip_Win ,
	                       BChip_Store ,
	                       BAmountHKD )
	SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID
		,comp.wCompNo
		,comp.wCName 
		,comp.wCageCodeIn
		,comp.wCageCName
		,comp.wLocation
		,comp.wCurrCode
		,mcc.wCName
		,@pAgentCodeIn 
		,chipb.wBAmount 
		,chipb.wBChip_Win 
		,chipb.wBChip_Store 
		,chipb.wBAmount * mcp.wFxRate AS wBAmountHKD
	FROM comp comp
	INNER JOIN RollsMary.dbo.mCage cage
		ON comp.wCompNo = cage.wCompNo
		AND comp.wCageCodeIn = cage.wCageCodeIn
	LEFT JOIN RollsMary.dbo.mCurrency mcc
		ON mcc.wCurrCode = comp.wCurrCode
	LEFT JOIN
		-- Get Deposit (B)
		(
		SELECT mab.wCompNo, mab.wCageCodeIn, wCurrCode AS wCurrCode
			,SUM(mab.wStoreCashChip) AS wBAmount
			,SUM(mab.wChip_Win) AS wBChip_Win
			,SUM(mab.wChip_Store) AS wBChip_Store
		FROM RollsMary.dbo.mAgentBal mab
		WHERE 
		mab.wAgentCodeIn = @pAgentCodeIn
		
		GROUP BY wCompNo, mab.wCageCodeIn, wCurrCode
		) AS chipb
		ON chipb.wCurrCode = comp.wCurrCode
		AND chipb.wCompNo = comp.wCompNo
		AND chipb.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp ml
		ON comp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	LEFT JOIN #sCurrRate mcp
		ON comp.wCurrCode = mcp.wCurrCode
	WHERE comp.wStatus <> 'T'
	AND (ISNULL(@pCurrCode,'') = '' OR @pCurrCode = comp.wCurrCode)
	AND chipb.wBAmount IS NOT NULL
	AND (@pLocation = '' OR comp.wLocation = @pLocation)
	--ORDER BY comp.wSortSeq;

	--------------------------------------------------------------------------------------------------------------
	--BEGIN
		DECLARE @sCurrCount int = 0;
		
		SELECT @sCurrCount = COUNT(DISTINCT CurrCode) FROM #RtnList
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
			,0 AS wBAmount
			,0 AS wBChip_Win
			,SUM(rl.wBAmountHKD) AS wBAmountHKD
			FROM #RtnList rl
			GROUP BY wCompNo, wCompCName, wLocation
			*/
		INSERT INTO #CompTotalRtnList ( RowID ,
		                                wCompNo ,
		                                wCompCName ,
		                                wCageCodeIn ,
		                                wCageCName ,
		                                wLocation ,
		                                wCurrCode ,
		                                wCurrCName ,
		                                wAgentCodeIn ,
		                                wBAmount ,
		                                wBChip_Win ,
		                                wBChip_Store ,
		                                wBAmountHKD )
			SELECT (select count(*) FROM #RtnList) + ROW_NUMBER() OVER (
			ORDER BY CompNo, CompCName, rl.LocationName)
			,CompNo AS wCompNo
			,CompCName AS wCompCName
			,CageCodeIn
			,CageCName
			,LocationName AS wLocation
			,'' AS wCurrCode
			,N'總和' AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,SUM(rl.BAmount) AS wBAmount
			,SUM(rl.BChip_Win) AS wBChip_Win
			,SUM(rl.BChip_Store) AS wBChip_Store
			,SUM(rl.BAmountHKD) AS wBAmountHKD
			FROM #RtnList rl
			GROUP BY CompNo, CompCName, CageCodeIn, CageCName, LocationName

		
		--集團折港幣總和
			INSERT INTO #RtnList ( RowID ,
			                       CompNo ,
			                       CompCName ,
			                       CageCodeIn ,
			                       CageCName ,
			                       LocationName ,
			                       CurrCode ,
			                       CurrCName ,
			                       AgentCodeIn ,
			                       BAmount ,
			                       BChip_Win ,
			                       BChip_Store ,
			                       BAmountHKD )
			SELECT (select count(*) + 1 FROM #RtnList)
			,0 AS wCompNo
			,N'集團' AS wCompCName
			,'' AS wCageCodeIn
			,N'集團' AS wCageCName
			,NULL AS wLocation
			,'' AS wCurrCode
			,N'總和' AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,SUM(rl.wBAmount) AS wBAmount
			,SUM(rl.wBChip_Win) AS wBChip_Win
			,SUM(rl.wBChip_Store) AS wBChip_Store
			,SUM(rl.wBAmountHKD) AS wBAmountHKD
			FROM #CompTotalRtnList rl
			WHERE wCurrCName = N'總和'
		END
		ELSE BEGIN
		--集團總和
			INSERT INTO #RtnList ( RowID ,
			                       CompNo ,
			                       CompCName ,
			                       CageCodeIn ,
			                       CageCName ,
			                       LocationName ,
			                       CurrCode ,
			                       CurrCName ,
			                       AgentCodeIn ,
			                       BAmount ,
			                       BChip_Win ,
			                       BChip_Store ,
			                       BAmountHKD )
			SELECT (select count(*) + 1 FROM #RtnList)
			,0 
			,N'集團' 
			,'' 
			,N'集團' 
			,NULL 
			,rl.CurrCode 
			,rl.CurrCName 
			,@pAgentCodeIn 
			,SUM(BAmount) 
			,SUM(BChip_Win) 
			,SUM(BChip_Store)
			,SUM(BAmountHKD) 
			FROM #RtnList rl
			GROUP BY CurrCode,CurrCName
		END
	
		SELECT RowID ,
               CompNo ,
               CompCName ,
               CageCodeIn ,
               CageCName ,
               ISNULL(LocationName, '') AS LocationName ,
               CurrCode ,
               ISNULL(CurrCName, '') AS CurrCName ,
               AgentCodeIn ,
               ISNULL(BAmount, 0) AS BAmount ,
               ISNULL(BChip_Win, 0) AS BChip_Win ,
               ISNULL(BChip_Store, 0) AS BChip_Store ,
               ISNULL(BAmountHKD, 0) AS BAmountHKD FROM #RtnList
		WHERE BAmount <> 0 OR BChip_Win <> 0 OR BChip_Store <> 0 OR CompNo = 0 -- add compNo = 0 on 26/11/2019 by Joe to fix no 集團record show
		ORDER BY CompNo, CurrCode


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
