SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_ByAgentCode]
(
	/*
		版面: WebApiInfo	, ref 0, 無地方用now 

		exec spqGetAgentSummary_AmountByCage '1000010016', '2013', '02', '', 'Y'			-- A
		exec spqGetAgentSummary_AmountByCage '1000010180', '2013', '02', '', 'Y'			-- AA1
		exec spqGetAgentSummary_AmountByCage '1000010180', '2014', '04', '', 'Y','global'	-- AA1
		exec spqGetAgentSummary_AmountByCage '1000010180', '2015', '10', '', 'Y'			-- AA1
		exec spqGetAgentSummary_AmountByCage '1000010180', '2013', '02', '', 'Y'			-- AA1
		exec spqGetAgentSummary_AmountByCage '1000048718', '2014', '06', '', 'Y'			-- AA9811
		exec spqGetAgentSummary_AmountByCage '1000048718', '2014', '06', '', 'Y','global'	-- AA9811
		exec spqGetAgentSummary_AmountByCage '1000010180', '2014', '10', '', 'Y','global'			-- AA1A
		exec [spq].[GetAgentSummary_ByAgentCode] '1000010180', '2014', '10', '', 'Y'			-- AA1

	*/
	@pAgentCode			AS NVARCHAR(20)
	,@pYear				AS VARCHAR(4)
	,@pMonth			AS VARCHAR(2)
	,@pCardCodeIn		AS VARCHAR(14)
	,@pShowCommDrink	AS VARCHAR(1) = 'N'
	,@pLocation			AS VARCHAR(50) = 'MACAU'
	,-- 'global' = SHOW 環球概況
	@pCurrCode			AS VARCHAR(3) = 'HKD'
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))

	-- Jay: Clone for VS get DataStructure ------
	/*
    DECLARE @sRtnLst TABLE
    (
    	RowID				BIGINT,
		wCompNo				int,
		wLocation			VARCHAR(50),
		wLocationName		NVARCHAR(30),
		wCurrCode			VARCHAR(3),
        wCageCodeIn			VARCHAR(14),
        wAgentCodeIn		VARCHAR(14),
        wCompCName			NVARCHAR(30),
        wCageCName			NVARCHAR(30),
        wIOUAmount			NUMERIC (18,4) DEFAULT 0,
        wIOUExpireAmount	NUMERIC (18,4) DEFAULT 0,
		wIOUPenalty			NUMERIC (18,4) DEFAULT 0,
        wIAmount			NUMERIC (18,4) DEFAULT 0,
        wBAmount			NUMERIC (18,4) DEFAULT 0,
        wRollingAmount		NUMERIC (22,4) DEFAULT 0,
        wExpAmount			NUMERIC (18,4) DEFAULT 0,
        wExpAmountUO		NUMERIC (18,4) DEFAULT 0,
		wBFExpAmount		NUMERIC (18,4) DEFAULT 0,
		wBFDrinkAmount		NUMERIC (18,4) DEFAULT 0,
		wDrinkShareAmount	NUMERIC (18,4) DEFAULT 0,
		wDrinkNonShareAmount NUMERIC (18,4) DEFAULT 0,
		wBonusPoints		NUMERIC (18,4) DEFAULT 0,
		wCommAmount			NUMERIC (18,4) DEFAULT 0,
		wHoldChipAmt			NUMERIC (18,4) DEFAULT 0,
		wEntryStatus			NVARCHAR(30),
		wIntroducer			NVARCHAR(100),
		wLstEntryDate		DATETIME2,
		wMthEntryCount			INT,
		wLst30DayEntryCount INT
	);
	SELECT * FROM @sRtnLst
	*/
	-- End ---------------------------------------
	DECLARE @sLocaion VARCHAR(50), @sAgentCodeIn varchar(14);

	SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent WHERE (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode) AND wStatus = 'A' AND wType = 'AGENT';
	IF @sAgentCodeIn IS NOT NULL
	BEGIN
		CREATE TABLE #RtnList (
			RowID BIGINT
			,wCompNo INT
			,wLocation VARCHAR(50)
			,wLocationName NVARCHAR(30)
			,wCurrCode VARCHAR(3)
			,wCageCodeIn VARCHAR(14)
			,wAgentCodeIn VARCHAR(14)
			,wCompCName NVARCHAR(30)
			,wCageCName NVARCHAR(30)
			,wIOUAmount NUMERIC(18, 4) DEFAULT 0
			,wIOUExpireAmount NUMERIC(18, 4) DEFAULT 0
			,wIOUPenalty NUMERIC(18, 4) DEFAULT 0
			,wIAmount NUMERIC(18, 4) DEFAULT 0
			,wBAmount NUMERIC(18, 4) DEFAULT 0
			,wRollingAmount NUMERIC(22, 4) DEFAULT 0
			,wExpAmount NUMERIC(18, 4) DEFAULT 0
			,wExpAmountUO NUMERIC(18, 4) DEFAULT 0
			,wBFExpAmount NUMERIC(18, 4) DEFAULT 0
			,wBFDrinkAmount NUMERIC(18, 4) DEFAULT 0
			,wDrinkShareAmount NUMERIC(18, 4) DEFAULT 0
			,wDrinkNonShareAmount NUMERIC(18, 4) DEFAULT 0
			,wBonusPoints NUMERIC(18, 4) DEFAULT 0
			,wCommAmount NUMERIC(18, 4) DEFAULT 0
			);

		CREATE TABLE #CommList (
			wCompNo INT
			,wCageCodeIn varchar(14)
			,wAgentCode NVARCHAR(20)
			,wAgentCodeIn varchar(14)
			,wComm NUMERIC(18, 4) DEFAULT 0
			,wBFDrinkShare NUMERIC(18, 4) DEFAULT 0
			,wBFDrinkNonShare NUMERIC(18, 4) DEFAULT 0
			,wDrinkShare NUMERIC(18, 4) DEFAULT 0
			,wDrinkNonShare NUMERIC(18, 4) DEFAULT 0
			,wExpense NUMERIC(18, 4) DEFAULT 0
			,wExpenseC NUMERIC(18, 4) DEFAULT 0
			);

		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	

	
		IF (@pLocation = 'global')
		BEGIN
			SET @sLocaion = ''
		END
		ELSE
		BEGIN
			SET @sLocaion = @pLocation
		END

		IF (@pLocation = '')
		BEGIN
			SET @pLocation = 'MACAU'
			SET @sLocaion = @pLocation
		END

		IF (@pCurrCode = '')
		BEGIN
			SET @pCurrCode = 'HKD'
		END

		--SELECT * FROM @sRtnLst
		-- SHR_MODE ----------------------------------------------------------------	
		CREATE TABLE #sTmpLevelList (wAgentCodeIn varchar(14))

		DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'
			,@sIntroducer NVARCHAR(100) = ''
			,@sHoldChipAmt NUMERIC(18, 4) = 0
			,@sBonusPoints NUMERIC(18, 4) = 0

		IF dbo.fnSHRInterfaceOn(@sAgentCodeIn) = 'Y'
		BEGIN
			SET @pShowCommDrink = 'N';
			SET @sSHRInterfaceOn = 'Y';

			INSERT INTO #sTmpLevelList
			SELECT wAgentCodeIn
			FROM dbo.fnGetLevelListWithFilter(NULL, @pYear + @pMonth, 'N', 'N', '', @sAgentCodeIn, 0, 'Y')
		END
		ELSE
		BEGIN
			INSERT INTO #sTmpLevelList
			SELECT @sAgentCodeIn
		END

		----------------------------------------------------------------------------
		----------wBonusPoints
		SELECT @sBonusPoints = SUM(wPoints)
		FROM dbo.vwBonusPoints
		WHERE wAgentCodeIn = @sAgentCodeIn
			AND wYearMth = @pYear + @pMonth - 1

		----------------------------------------------------------------------------
		----------wHoldChipAmt
		CREATE TABLE #tmpHoldChipAmt (
			wAgentCodeIn VARCHAR(14)
			,wCompNo int
			,wCageCodeIn varchar(14)
			,wCurrCode VARCHAR(3)
			,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
			)

		INSERT INTO #tmpHoldChipAmt
		SELECT wAgentCodeIn
			,wCompNo
			,wCageCodeIn
			,wCurrCode
			,Sum(wHoldChipAmt) AS wHoldChipAmt
		FROM dbo.mAgentBal
		WHERE wAgentCodeIn = @sAgentCodeIn
			AND (
				@pLocation = 'global'
				OR wCurrCode = @pCurrCode
				)
		GROUP BY wAgentCodeIn
			,wCompNo
			,wCageCodeIn
			,wCurrCode

		SELECT @sHoldChipAmt = Sum(wHoldChipAmt)
		FROM #tmpHoldChipAmt

		----------------------------------------------------------------------------
		---------@sIntroducer
		SELECT @sIntroducer = isnull(ma2.wAgentCode, '') + isnull(ma2.wCName, '') + CASE WHEN ma3.wAgentCode IS NOT NULL THEN ',' END + isnull(ma3.wAgentCode, '') + isnull(ma3.wCName, '')
		FROM (
			SELECT wAgentCodeIn
				,wIntroducerCodeIn
				,wIntroducerCodeIn2
			FROM dbo.mAgent
			WHERE wAgentCodeIn = @sAgentCodeIn
			) AS ma1
		LEFT JOIN dbo.mAgent ma2
			ON ma1.wIntroducerCodeIn = ma2.wAgentCodeIn
		LEFT JOIN dbo.mAgent ma3
			ON ma1.wIntroducerCodeIn2 = ma3.wAgentCodeIn
		--------------------------------------------------------------------------------------
		-- All Roll Tran Data
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wInDateTime, wOutDateTime, wShowType, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wPeriodCodeIn, wUpdDt 
			from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wAgentCodeIn, wInDateTime, wOutDateTime, wShowType, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wPeriodCodeIn, wUpdDt  
			from dbo.eRollTran WITH (nolock)
		)
		Select rt.* Into #sAllRollTran
		From cteAllRollTran rt WITH (NOLOCK)
		INNER JOIN #sTmpLevelList a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn

		;With cteAllRollTranDtl AS
		(
			Select RowID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wFxRate, wPeriodCodeIn, wTranNo from arch.vwRollTranDtl WITH (nolock)
			UNION ALL
			Select RowID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wFxRate, wPeriodCodeIn, wTranNo from dbo.eRollTranDtl WITH (nolock)
		)
		Select rtd.* Into #sAllRollTranDtl
		From cteAllRollTranDtl rtd
		INNER JOIN #sAllRollTran art ON art.wTranNo = rtd.wTranNo
		INNER JOIN #sTmpLevelList a WITH (NOLOCK) ON art.wAgentCodeIn = a.wAgentCodeIn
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

		PRINT @pLocation + '+' + @sLocaion

		--
		SET @sYearMth = @pYear + @pMonth;

		--- In ('V','P','Q','F')		
		--Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
		--		From mAgent Where wAgentCodeIn = @sAgentCodeIn	
		SELECT @sLineGrp = g.wLineGrp
		FROM dbo.mAgent m
		INNER JOIN (
			SELECT wLineGrp
			FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
			) g
			ON g.wLineGrp = m.wLineGrp
		WHERE m.wAgentCodeIn = @sAgentCodeIn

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
			FROM dbo.mAgentCard
			WHERE wCardCodeIn = @pCardCodeIn
		END

		--- Check Month End Exist 
		-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
		SET @sPrvYearMth = Convert(VARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),				
				@sUseArcheSettleTran VARCHAR(1),
				@sUseArcheExpTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@sPrvYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSettleTran OUTPUT;

		SET @sTable = 'eExpTran';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheExpTran OUTPUT;
							
		IF (@sYearMth <= '201206')
			SET @sPrvMthEndExist = 'Y'
		ELSE
		BEGIN
			--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPrvYearMth, '01'))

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
		IF @pShowCommDrink = 'Y'
		BEGIN
			INSERT INTO #CommList
			EXEC dbo.spqGetAgentCommDrink 0
				,@sYearMth
				,@sAgentCodeIn
				,''
				,'Y'
				,'N'
				,'N'
				,''
				,'';
		END

		--select * from #CommList;return;
		--------------------------------------------------------------------------------------------------------------------------------
		PRINT @sShowRoll

		;WITH cteAllIOUTran AS (
			 SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmount, wTotSetAmt, wCreditDay, wCheckOutDateTime, wCurDateTime,
			 wTranType, wStatus, wAgentCodeIn 
			 FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmount, wTotSetAmt, wCreditDay, wCheckOutDateTime, wCurDateTime,
			 wTranType, wStatus, wAgentCodeIn  
			 FROM arch.vwIOUTran AS vit
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmountHKD, wTotSetAmtHKD, wCreditDay, wCheckOutDateTime, wCurDateTime,
			wTranType, wStatus, wAgentCodeIn, wType FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmountHKD, wTotSetAmtHKD, wCreditDay, wCheckOutDateTime, wCurDateTime,
			wTranType, wStatus, wAgentCodeIn, wType FROM arch.vwSpecialIOUTran AS vsit
		),
		TmpAllIOUTranDtl
		AS (
			SELECT e.wCompNo, e.wCageCodeIn
				,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE e.wCurrCode END AS wCurrCode
				,sum(isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0)) AS wAmount
				,sum((CASE WHEN DateAdd(d, e.wCreditDay - 1, Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) < @sCutOffDate THEN isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0) ELSE 0 END)) AS wIOUExpireAmount
			FROM cteAllIOUTran e
			WHERE e.wTranType IN ('SO', 'IO', 'CIO','PO')
				AND @sShowIOU = 'Y'
				AND e.wStatus = 'O'
				AND e.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
			GROUP BY e.wCompNo
				,e.wCageCodeIn
				,e.wCurrCode
		
			UNION ALL
		
			SELECT e.wCompNo, e.wCageCodeIn
				,'HKD' AS wCurrCode
				,sum(isnull(e.wAmountHKD, 0) - isnull(e.wTotSetAmtHKD, 0)) AS wAmount
				,sum((CASE WHEN DateAdd(d, e.wCreditDay - 1, Convert(DATE, e.wCurDateTime)) < @sCutOffDate THEN isnull(e.wAmountHKD, 0) - isnull(e.wTotSetAmtHKD, 0) ELSE 0 END)) AS wIOUExpireAmount
			FROM cteAllSpecialIOUTran e
			WHERE e.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO')
				AND e.wType IN ('F', 'Y')
				AND @sShowIOU = 'Y'
				AND e.wStatus = 'O'
				AND e.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND @sSHRInterfaceOn = 'Y'
			GROUP BY e.wCompNo, e.wCageCodeIn
			)
			,TmpAllIOUTran
		AS (
			SELECT e.wCompNo, e.wCageCodeIn
				,e.wCurrCode
				,sum(isnull(e.wAmount, 0)) AS wAmount
				,sum(isnull(e.wIOUExpireAmount, 0)) AS wIOUExpireAmount
			FROM TmpAllIOUTranDtl e
			GROUP BY e.wCompNo, e.wCageCodeIn
				,e.wCurrCode
			)
			,comp (
			wCompNo
			,wCageCodeIn
			,wLocation
			,wCName
			,wCageCName
			,wStatus
			,wSortSeq
			,wCurrCode
			,wCurrCodeAvailable
			)
		AS (
			SELECT mc.wCompNo
				,cg.wCageCodeIn
				,mc.wLocation
				,mc.wCName
				,cg.wCName AS wCageCName
				,cg.wStatus
				,mc.wSortSeq
				,CAST(LEFT(mc.wCurrCodeAvailable, CHARINDEX(',', mc.wCurrCodeAvailable + ',') - 1) AS VARCHAR(MAX))
				,STUFF(mc.wCurrCodeAvailable, 1, CHARINDEX(',', mc.wCurrCodeAvailable + ','), '')
			FROM dbo.mCompany mc
			INNER JOIN dbo.mCage cg
			ON cg.wCompNo = mc.wCompNo
		
			UNION ALL
		
			SELECT comp.wCompNo
				,comp.wCageCodeIn
				,comp.wLocation
				,comp.wCName
				,comp.wCageCName
				,comp.wStatus
				,comp.wSortSeq
				,CAST(LEFT(comp.wCurrCodeAvailable, CHARINDEX(',', comp.wCurrCodeAvailable + ',') - 1) AS VARCHAR(MAX))
				,STUFF(comp.wCurrCodeAvailable, 1, CHARINDEX(',', comp.wCurrCodeAvailable + ','), '')
			FROM comp
			WHERE comp.wCurrCodeAvailable > ''
			), 
			cteAllBFTran AS (
				    SELECT ebt.RowID, ebt.wCompNo, ebt.wCageCodeIn, ebt.wCurrCode, ebt.wInAmt, ebt.wOutAmt, ebt.wPeriodCodeIn_Process, 
					ebt.wAgentCodeIn, ebt.wItemGrp, ebt.wActionType, ebt.wSettleInstantTranNo, ebt.wSettleTranNo, ebt.wExpirePeriod 
					FROM dbo.eBFTran AS ebt
				    UNION ALL
				    SELECT vbt.RowID, vbt.wCompNo, vbt.wCageCodeIn, vbt.wCurrCode, vbt.wInAmt, vbt.wOutAmt, vbt.wPeriodCodeIn_Process, 
					vbt.wAgentCodeIn, vbt.wItemGrp, vbt.wActionType, vbt.wSettleInstantTranNo, vbt.wSettleTranNo, vbt.wExpirePeriod 
					FROM arch.vwBFTran AS vbt
				),
			cteAllBFTranSettle AS (
				    SELECT ebts.wBFRID, ebts.wAmount, ebts.wSettleRID FROM dbo.eBFTranSettle AS ebts
				    UNION ALL
				    SELECT vbts.wBFRID, vbts.wAmount, vbts.wSettleRID FROM arch.vwBFTranSettle AS vbts
				),
			cteAllChipTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wAgentCodeIn, wTranType, wStatus, wType
				FROM dbo.eChipTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wAgentCodeIn, wTranType, wStatus, wType 
				FROM arch.vwChipTran AS vct WITH (nolock) 
			),
			cteAllExpTran AS (
				SELECT wCompNo, wAmount, wCageCodeIn, wCurCode, wExpGroup, wPeriodCodeIn, wAgentCodeIn FROM dbo.eExpTran AS eet
				UNION ALL
				SELECT wCompNo, wAmount, wCageCodeIn,  wCurCode, wExpGroup, wPeriodCodeIn, wAgentCodeIn FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
			)
		INSERT INTO #RtnList
		SELECT ROW_NUMBER() OVER (
				ORDER BY comp.wSortSeq
				) AS RowID
			,comp.wCompNo
			,comp.wLocation
			,ml.wTitle AS wLocationName
			,comp.wCurrCode
			,comp.wCageCodeIn AS wCageCodeIn
			,@sAgentCodeIn AS wAgentCodeIn
			,comp.wCName AS wCompCName
			,comp.wCName AS wCageCName
			,iou.wAmount AS wIOUAmount
			,iou.wIOUExpireAmount AS wIOUExpireAmount
			,0 AS wIOUPenalty
			,chip.wIAmount AS wIAmount
			,chipb.wBAmount AS wBAmount
			,rolling.wAmount AS wRollingAmount
			,exp.wAmount AS wExpAmount
			,exp.wUOAmount AS wExpAmountUO
			,bfExp.wBFExpAmount AS wBFExpAmount
			,bfDrink.wBFDrinkAmount AS wBFDrinkAmount
			,dks.wDrink_Share AS wDrink_Share
			,dkns.wDrink_NonShare AS wDrink_NonShare
			,NULL AS wBonusPoints
			,comm.wComm AS wComm
		FROM comp comp
		--INNER JOIN mCage cage
			--ON comp.wCompNo = cage.wCompNo
		LEFT JOIN
			-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
			(
			SELECT TmpAllIOUTran.wCompNo
				,TmpAllIOUTran.wCageCodeIn
				,TmpAllIOUTran.wCurrCode
				,SUM(TmpAllIOUTran.wAmount) AS wAmount
				,SUM(TmpAllIOUTran.wIOUExpireAmount) AS wIOUExpireAmount
			FROM TmpAllIOUTran
			GROUP BY TmpAllIOUTran.wCompNo
				,TmpAllIOUTran.wCageCodeIn
				,TmpAllIOUTran.wCurrCode
			) AS iou
			ON iou.wCompNo = comp.wCompNo 
				AND iou.wCageCodeIn = comp.wCageCodeIn
				AND iou.wCurrCode = comp.wCurrCode
		LEFT JOIN
			-- Get Deposit (I)
			(
			SELECT wCompNo, wCageCodeIn
				,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE wCurrCode END AS wCurrCode
				,SUM(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0)) AS wIAmount
			FROM cteAllChipTran
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND wTranType = 'CS'
				AND wStatus = 'O'
				AND (
					@sShowDeposit = 'Y'
					AND wType = 'I'
					)
			GROUP BY wCompNo
				,wCageCodeIn
				,wCurrCode
			) AS chip
			ON chip.wCompNo = comp.wCompNo
				AND chip.wCageCodeIn = comp.wCageCodeIn
				AND chip.wCurrCode = comp.wCurrCode
		LEFT JOIN
			-- Get Deposit (B)
			(
			--Request By Jay Change to use mAgentBal
			--SELECT wCompNo,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE wCurrCode END AS wCurrCode,
			--	SUM((CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END) * (isnull(wCashChip, 0) + isnull(wNNChip, 0))) AS wBAmount
			--FROM eChipTran
			--WHERE wAgentCodeIn IN (
			--		SELECT wAgentCodeIn
			--		FROM #sTmpLevelList
			--		)
			--	AND (
			--		@sShowDepositCard = 'Y'
			--		AND wType = 'B'
			--		)
			--GROUP BY wCompNo,wCurrCode
			SELECT mab.wCompNo, mab.wCageCodeIn
				,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE mab.wCurrCode END AS wCurrCode
				,SUM(mab.wStoreCashChip) AS wBAmount
			FROM dbo.mAgentBal mab
			WHERE mab.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND (@sShowDepositCard = 'Y')
			GROUP BY mab.wCompNo
				,mab.wCageCodeIn
				,wCurrCode
			) AS chipb
			ON chipb.wCompNo = comp.wCompNo
				AND chipb.wCageCodeIn = comp.wCageCodeIn
				AND chipb.wCurrCode = comp.wCurrCode
		LEFT JOIN
			-- Get Rolling
			(
			SELECT tmp.wCompNo
				,tmp.wCageCodeIn
				,tmp.wCurrCode
				,wAmount = SUM(tmp.wAmount)
			FROM (
				SELECT rd.wCompNo, rd.wCageCodeIn
					,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE rd.wCurrCode END AS wCurrCode
					,sum(CASE WHEN @pLocation = 'MACAU' THEN rd.wRolling * rd.wFxRate ELSE rd.wRolling END) AS wAmount
				FROM dbo.mSettlePeriod s
				INNER JOIN #sAllRollTranDtl rd
					ON rd.wPeriodCodeIn = s.wPeriodCodeIn
				INNER JOIN #sAllRollTran t
					ON t.wTranNo = rd.wTranNo
				WHERE t.wAgentCodeIn IN (
						SELECT wAgentCodeIn
						FROM #sTmpLevelList
						)
					AND s.wYear = @pYear
					AND s.wMonth = @pMonth
					AND @sShowRoll = 'Y'
					AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E')
				GROUP BY rd.wCompNo, rd.wCageCodeIn
					,rd.wCurrCode
				) tmp
			GROUP BY tmp.wCompNo
				,tmp.wCageCodeIn
				,tmp.wCurrCode
			) AS rolling
			ON rolling.wCompNo = comp.wCompNo
				AND rolling.wCageCodeIn = comp.wCageCodeIn
				AND rolling.wCurrCode = comp.wCurrCode
		LEFT JOIN
			-- Get Expense ('' - 食飛)
			(
			SELECT tmp.wCompNo, tmp.wCageCodeIn
				,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE tmp.wCurCode END AS wCurrCode
				,SUM(CASE WHEN tmp.wExpGroup != 'UO' THEN tmp.wAmount ELSE 0 END) AS wAmount
				,SUM(CASE WHEN tmp.wExpGroup = 'UO' THEN tmp.wAmount ELSE 0 END) AS wUOAmount
			FROM dbo.mSettlePeriod s
			INNER JOIN cteAllExpTran tmp
				ON tmp.wPeriodCodeIn = s.wPeriodCodeIn
			WHERE tmp.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND s.wYear = @pYear
				AND s.wMonth = @pMonth
				--AND
				--	(wExpGroup = '' OR wExpGroup = 'UO')
				AND @sShowExp = 'Y'
			GROUP BY tmp.wCompNo, tmp.wCageCodeIn
				,tmp.wCurCode
			) AS exp
			ON exp.wCompNo = comp.wCompNo AND exp.wCageCodeIn = comp.wCageCodeIn
				AND exp.wCurrCode = comp.wCurrCode
		-- Get B/F Expense (BFExp - 其他欠費)
		-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
		LEFT JOIN (
			SELECT tmp.wCompNo, tmp.wCageCodeIn 
				,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE tmp.wCurrCode END AS wCurrCode
				,SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
			FROM dbo.mSettlePeriod s
			INNER JOIN cteAllBFTran tmp
				ON tmp.wPeriodCodeIn_Process = s.wPeriodCodeIn
			WHERE tmp.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND tmp.wItemGrp = 'BFEXP'
				AND s.wYear + s.wMonth <= @pYear + @pMonth
				AND NOT (
					tmp.wActionType = 'ADJ'
					AND s.wYear + s.wMonth = @pYear + @pMonth
					AND (isnull(tmp.wSettleTranNo, '') <> '')
					)
				--AND
				--	wExpGroup = 'BFEXP'
				AND @sShowExp = 'Y'
			GROUP BY tmp.wCompNo, tmp.wCageCodeIn
				,tmp.wCurrCode
			) AS bfExp
			ON bfExp.wCompNo = comp.wCompNo AND bfExp.wCageCodeIn = comp.wCageCodeIn
				AND bfExp.wCurrCode = comp.wCurrCode
		-- Get B/F Drink (BF Drink)
		-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
		-- When @sPrvMthEndExist ='Y', 先顯示  -- So will not show when 未月結, 但又到左下一個月 (eg. 31號-5號)
		LEFT JOIN (
			SELECT e.wCompNo, e.wCageCodeIn
				,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE e.wCurrCode END AS wCurrCode
				,SUM(e.wInAmt - isnull(bfs.wSettleAmt, 0)) AS wBFDrinkAmount
			FROM dbo.mSettlePeriod s
			INNER JOIN cteAllBFTran e
				ON e.wPeriodCodeIn_Process = s.wPeriodCodeIn
			LEFT JOIN (
				SELECT b.wBFRID
					,e.wAgentCodeIn AS wAgentCodeIn
					,SUM(b.wAmount) AS wSettleAmt
				FROM cteAllBFTranSettle b
				INNER JOIN cteAllBFTran e
					ON e.RowID = b.wSettleRID
				INNER JOIN dbo.mSettlePeriod s
					ON s.wPeriodCodeIn = e.wPeriodCodeIn_Process
				WHERE e.wItemGrp = 'DRINK'
					AND e.wActionType != ''
					AND e.wAgentCodeIn IN (
						SELECT wAgentCodeIn
						FROM #sTmpLevelList
						)
					AND s.wYear + s.wMonth <= @pYear + @pMonth
					-- Add this to filter all deduct which is CREATE at current month monthend and instant settle,
					-- it is different from 食津累數表, it include the deduct of current month monthend and instant settle
					AND NOT (
						e.wActionType = 'ADJ'
						AND s.wYear + s.wMonth = @pYear + @pMonth
						AND (isnull(e.wSettleTranNo, '') <> '')
						)
				GROUP BY b.wBFRID
					,e.wAgentCodeIn
				) AS bfs
				ON bfs.wBFRID = e.RowID
					AND bfs.wAgentCodeIn = e.wAgentCodeIn
			WHERE e.wItemGrp = 'DRINK'
				AND e.wActionType = ''
				AND e.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND s.wYear + s.wMonth <= @pYear + @pMonth
				AND (
					e.wExpirePeriod = ''
					OR e.wExpirePeriod >= @pYear + @pMonth
					)
				AND @sPrvMthEndExist = 'Y'
			GROUP BY e.wCompNo, e.wCageCodeIn
				,e.wCurrCode
			) AS bfDrink
			ON bfDrink.wCompNo = comp.wCompNo AND bfDrink.wCageCodeIn = comp.wCageCodeIn
				AND bfDrink.wCurrCode = comp.wCurrCode
		-- Get Drink (Share)
		LEFT JOIN (
			SELECT wCompNo, wCageCodeIn
				,sum(wDrinkShare) AS wDrink_Share
			FROM #CommList
			GROUP BY wCompNo, wCageCodeIn
			) AS dks
			ON dks.wCompNo = comp.wCompNo AND dks.wCageCodeIn = comp.wCageCodeIn
		-- Get Drink (Not Share)
		LEFT JOIN (
			SELECT wCompNo, wCageCodeIn
				,sum(wDrinkNonShare) AS wDrink_NonShare
			FROM #CommList
			GROUP BY wCompNo, wCageCodeIn
			) AS dkns
			ON dkns.wCompNo = comp.wCompNo AND dkns.wCageCodeIn = comp.wCageCodeIn
		-- Get Comm
		LEFT JOIN (
			SELECT wCompNo, wCageCodeIn
				,sum(wComm) AS wComm
			FROM #CommList
			GROUP BY wCompNo, wCageCodeIn
			) AS comm
			ON comm.wCompNo = comp.wCompNo AND comm.wCageCodeIn = comp.wCageCodeIn
		LEFT JOIN dbo.mLookUp ml
			ON comp.wLocation = ml.wCode
				AND ml.wType = 'COUNTRY'
		WHERE comp.wStatus <> 'T'
			AND (
				@sLocaion = ''
				OR (
					comp.wLocation = @sLocaion
					AND comp.wCurrCode = @pCurrCode
					)
				)
		ORDER BY comp.wSortSeq;

		PRINT @pLocation

		--------------------------------------------------------------------------------------------------------------
		IF @pLocation != 'global'
		BEGIN
			INSERT INTO #RtnList
			SELECT 0
				,0 AS wCompNo
				,@pLocation AS wLocation
				,'' AS wLocationName
				,wCurrCode AS wCurrCode
				,'' AS wCageCodeIn
				,@sAgentCodeIn AS wAgentCodeIn
				,N'總計' AS wCompCName
				,N'總計' AS wCageCName
				,SUM(wIOUAmount) AS wIOUAmount
				,SUM(wIOUExpireAmount) AS wIOUExpireAmount
				,0 AS wIOUPenalty
				,SUM(wIAmount)
				,SUM(wBAmount)
				,SUM(wRollingAmount) AS wRollingAmount
				,SUM(wExpAmount) AS wExpAmount
				,SUM(wExpAmountUO) AS wExpAmountUO
				,SUM(wBFExpAmount) AS wBFExpAmount
				,SUM(wBFDrinkAmount) AS wBFDrinkAmount
				,SUM(wDrinkShareAmount) AS wDrinkShareAmount
				,SUM(wDrinkNonShareAmount) AS wDrinkNonShareAmount
				,@sBonusPoints AS wBonusPoints
				,SUM(wCommAmount) AS wCommAmount
			FROM #RtnList
			GROUP BY wCurrCode
				--------------------------------------------------------------------------------------------------------------
				----------(入場狀態：首次集團／本月第4場／35天前到訪)
				--CREATE TABLE #tmpCheckIn 
				--(
				--	wAgentCodeIn		NVARCHAR(20),
				--	wCompNo				NVARCHAR(6),
				--	wEntryStatus		NVARCHAR(20)
				--)
				--INSERT INTO #tmpCheckIn
				;

			WITH CTEtmpCheckIn
			AS (
				SELECT er1.wAgentCodeIn
					,er1.wCompNo
					,er1.wCageCodeIn
					,CASE WHEN er1.wTtlEntryStatus = 1 THEN N'首次集團' ELSE CASE WHEN er1.wYearMth = (@pYear + @pMonth) THEN N'本月第' + Convert(NVARCHAR(10), er1.wEntryStatus) + N'場' ELSE Convert(NVARCHAR(10), er1.wOutDateTime) + N'天前到訪' END END AS wEntryStatus
				FROM (
					SELECT er1.wAgentCodeIn
						,er1.wCompNo
						,er1.wCageCodeIn
						,er1.wTtlEntryStatus
						,er2.wTtlEntryStatus AS wEntryStatus
						,CASE WHEN er2.wYearMth IS NOT NULL THEN er2.wYearMth ELSE er1.wYearMth END AS wYearMth
						,er1.wOutDateTime
					FROM (
						SELECT wAgentCodeIn
							,wCompNo
							,wCageCodeIn
							,Count(*) AS wTtlEntryStatus
							,Max(Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112)) AS wYearMth
							,DateDiff(Day, Max(isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE()))), DATEADD(HOUR, 8, GETUTCDATE())) AS wOutDateTime
						FROM #sAllRollTran
						WHERE wAgentCodeIn = @sAgentCodeIn
							AND ISNULL(wShowType, '') IN ('', 'BX', 'E')
						GROUP BY wAgentCodeIn
							,wCompNo, wCageCodeIn
						) AS er1
					LEFT JOIN (
						SELECT wAgentCodeIn
							,wCompNo
							,wCageCodeIn
							,Count(*) AS wTtlEntryStatus
							,Max(Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112)) AS wYearMth
						FROM #sAllRollTran
						WHERE wAgentCodeIn = @sAgentCodeIn
							AND Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112) = (@pYear + @pMonth)
							AND ISNULL(wShowType, '') IN ('', 'BX', 'E')
						GROUP BY wAgentCodeIn
							,wCompNo, wCageCodeIn
						) AS er2
						ON er1.wAgentCodeIn = er2.wAgentCodeIn
							AND er1.wCompNo = er2.wCompNo
							AND er1.wCageCodeIn = er2.wCageCodeIn
					) AS er1
				INNER JOIN (
					SELECT wAgentCodeIn
						,wCompNo, wCageCodeIn
						,Count(*) AS wTtlEntryStatus
						,Convert(NVARCHAR(20), Count(*)) AS wEntryStatus
						,Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112) AS wYearMth
					FROM #sAllRollTran
					WHERE wAgentCodeIn = @sAgentCodeIn
						AND ISNULL(wShowType, '') IN ('', 'BX', 'E')
					GROUP BY wAgentCodeIn
						,wCompNo, wCageCodeIn
						,Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112)
					) AS er2
					ON er1.wAgentCodeIn = er2.wAgentCodeIn
						AND er1.wCompNo = er2.wCompNo
						AND er1.wCageCodeIn = er2.wCageCodeIn
						AND er1.wYearMth = er2.wYearMth
				)
				,cteLstRollEntryDate
			AS (
				SELECT ert.wCompNo, ert.wCageCodeIn
					,wLstEntryDate = Max(ert.wInDateTime)
				FROM #sAllRollTran ert
				WHERE ert.wAgentCodeIn = @sAgentCodeIn
					AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E')
				GROUP BY ert.wCompNo, ert.wCageCodeIn
				)
				,cteRollMthCount
			AS (
				SELECT ert.wCompNo, ert.wCageCodeIn
					,wMthCount = COUNT(*)
				FROM #sAllRollTran ert
				WHERE ert.wAgentCodeIn = @sAgentCodeIn
					AND ert.wPeriodCodeIn LIKE '%' + @pYear + @pMonth + '%'
					AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E')
				GROUP BY ert.wCompNo, ert.wCageCodeIn
				)
				,cteRollLst30DayCount
			AS (
				SELECT ert.wCompNo, ert.wCageCodeIn
					,wLst30DayCount = COUNT(*)
				FROM #sAllRollTran ert
				WHERE ert.wAgentCodeIn = @sAgentCodeIn
					AND CONVERT(DATE, ert.wUpdDt) <= CONVERT(DATE, DATEADD(HOUR, 8, GETUTCDATE()))
					AND CONVERT(DATE, ert.wUpdDt) >= (DATEADD(DAY, - 30, (DATEADD(HOUR, 8, GETUTCDATE()))))
					AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E')
				GROUP BY ert.wCompNo, ert.wCageCodeIn
				)
			SELECT rl.*
				,CASE WHEN rl.wCompNo = 0 AND rl.wCageCodeIn ='' THEN @sHoldChipAmt ELSE isnull(hca.wHoldChipAmt, 0) END AS wHoldChipAmt
				,CASE WHEN rl.wCompNo = 0 AND rl.wCageCodeIn ='' THEN '' ELSE isnull(ci.wEntryStatus, '') END AS wEntryStatus
				,isnull(@sIntroducer, '') AS wIntroducer
				,clred.wLstEntryDate
				,wMthEntryCount = isnull(crmc.wMthCount, 0)
				,wLst30DayEntryCount = isnull(crldc.wLst30DayCount, 0)
			FROM #RtnList rl
			LEFT JOIN CTEtmpCheckIn ci
				ON rl.wAgentCodeIn = ci.wAgentCodeIn
					AND rl.wCompNo = ci.wCompNo
					AND rl.wCageCodeIn = ci.wCageCodeIn
			LEFT JOIN #tmpHoldChipAmt hca
				ON rl.wAgentCodeIn = hca.wAgentCodeIn
					AND rl.wCompNo = hca.wCompNo
					AND rl.wCageCodeIn = hca.wCageCodeIn
			LEFT JOIN cteLstRollEntryDate clred
				ON clred.wCompNo = rl.wCompNo
				AND rl.wCageCodeIn = clred.wCageCodeIn
			LEFT JOIN cteRollMthCount crmc
				ON crmc.wCompNo = rl.wCompNo
				AND rl.wCageCodeIn = crmc.wCageCodeIn
			LEFT JOIN cteRollLst30DayCount crldc
				ON crldc.wCompNo = rl.wCompNo
				AND rl.wCageCodeIn = crldc.wCageCodeIn
			ORDER BY rl.RowID
				--SELECT * FROM @sRtnLst
		END
		ELSE
		BEGIN
			CREATE TABLE #tmpIOUPenalty (
				wLocation VARCHAR(50)
				,wCurrCode VARCHAR(3)
				,wIOUPenalty NUMERIC(18, 4) DEFAULT 0
				)

			IF @sSHRInterfaceOn = 'Y'
			BEGIN
				WITH cteAllIOUPenalty AS (
				    SELECT eip.RowID, eip.wCurrCode, eip.wCurPenalty, eip.wTotSettleAmt, eip.wCompNo, eip.wCageCodeIn, eip.wAgentCodeIn,
					eip.wActionType, eip.wDisable_Current, eip.wDisable_Permanent, eip.wStatus FROM dbo.eIOUPenalty AS eip
				    -- UNION ALL
				    -- SELECT vip.RowID, vip.wCurrCode, vip.wCurPenalty, vip.wTotSettleAmt, vip.wCompNo, vip.wCageCodeIn, vip.wAgentCodeIn,
					-- vip.wActionType, vip.wDisable_Current, vip.wDisable_Permanent, vip.wStatus FROM arch.vwIOUPenalty AS vip
			     )
				INSERT INTO #tmpIOUPenalty
				SELECT mc.wLocation AS wLocation
					,ip.wCurrCode
					,wIOUPenalty = sum(isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0))
				FROM cteAllIOUPenalty ip
				INNER JOIN #sTmpLevelList v
					ON v.wAgentCodeIn = ip.wAgentCodeIn
				INNER JOIN dbo.mCompany mc
					ON ip.wCompNo = mc.wCompNo
				INNER JOIN dbo.mCage cg
					ON cg.wCageCodeIn = ip.wCageCodeIn
				WHERE ip.wActionType = ''
					AND ip.wDisable_Current != 1
					AND ip.wDisable_Permanent != 1
					AND ip.wStatus = 'O'
				GROUP BY mc.wLocation
					,ip.wCurrCode
			END
			ELSE
			BEGIN
				WITH cteAllIOUPenalty AS (
				    SELECT eip.RowID, eip.wCurrCode, eip.wCurPenalty, eip.wTotSettleAmt, eip.wCompNo, eip.wCageCodeIn, eip.wAgentCodeIn,
					eip.wActionType, eip.wDisable_Current, eip.wDisable_Permanent, eip.wStatus FROM dbo.eIOUPenalty AS eip
				    -- UNION ALL
				    -- SELECT vip.RowID, vip.wCurrCode, vip.wCurPenalty, vip.wTotSettleAmt, vip.wCompNo, vip.wCageCodeIn, vip.wAgentCodeIn,
					-- vip.wActionType, vip.wDisable_Current, vip.wDisable_Permanent, vip.wStatus FROM arch.vwIOUPenalty AS vip
			     )
				INSERT INTO #tmpIOUPenalty
				SELECT mc.wLocation AS wLocation
					,ip.wCurrCode
					,wIOUPenalty = sum(isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0))
				FROM cteAllIOUPenalty ip
				INNER JOIN dbo.mCompany mc
					ON ip.wCompNo = mc.wCompNo
				INNER JOIN dbo.mCage cg
					ON ip.wCageCodeIn = cg.wCageCodeIn
				WHERE ip.wActionType = ''
					AND ip.wDisable_Current != 1
					AND ip.wDisable_Permanent != 1
					AND ip.wStatus = 'O'
					AND ip.wAgentCodeIn = @sAgentCodeIn
				GROUP BY mc.wLocation
					,ip.wCurrCode
			END

			SELECT ROW_NUMBER() OVER (
					ORDER BY rt.wLocation
					) AS RowID
				,0 AS wCompNo
				,rt.wLocation AS wLocation
				,rt.wLocationName
				,rt.wCurrCode
				,'' AS wCageCodeIn
				,@sAgentCodeIn AS wAgentCodeIn
				,'' AS wCompCName
				,'' AS wCageCName
				,SUM(rt.wIOUAmount) AS wIOUAmount
				,SUM(rt.wIOUExpireAmount) AS wIOUExpireAmount
				,MAX(ISNULL(ip.wIOUPenalty, 0)) AS wIOUPenalty
				,SUM(rt.wIAmount) AS wIAmount
				,SUM(rt.wBAmount) AS wBAmount
				,SUM(rt.wRollingAmount) AS wRollingAmount
				,SUM(rt.wExpAmount) AS wExpAmount
				,SUM(rt.wExpAmountUO) AS wExpAmountUO
				,SUM(rt.wBFExpAmount) AS wBFExpAmount
				,SUM(rt.wBFDrinkAmount) AS wBFDrinkAmount
				,SUM(rt.wDrinkShareAmount) AS wDrinkShareAmount
				,SUM(rt.wDrinkNonShareAmount) AS wDrinkNonShareAmount
				,SUM(rt.wCommAmount) AS wCommAmount
				,NULL AS wBonusPoints
				,Convert(NUMERIC(18, 4), 0) AS wHoldChipAmt
				,Convert(NVARCHAR(30), '') AS wEntryStatus
				,Convert(NVARCHAR(100), '') AS wIntroducer
				,wLstEntryDate = NULL
				,wMthEntryCount = 0
				,wLst30DayEntryCount = 0
			FROM #RtnList rt
			LEFT JOIN #tmpIOUPenalty ip
				ON rt.wLocation = ip.wLocation
					AND rt.wCurrCode = ip.wCurrCode
			GROUP BY rt.wLocation
				,rt.wLocationName
				,rt.wCurrCode
				--SELECT * FROM @sRtnLst
		END

		IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
			DROP TABLE #tmpIOUPenalty

		IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
			DROP TABLE #RtnList

		IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
			DROP TABLE #CommList

		IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
			DROP TABLE #sTmpLevelList

		IF OBJECT_ID('tempdb..#tmpHoldChipAmt') IS NOT NULL
			DROP TABLE #tmpHoldChipAmt
	END
END






GO
