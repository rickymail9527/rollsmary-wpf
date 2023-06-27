SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_IAmountByCurrCode] (
	/*
		exec [spq].[GetAgentSummary_AmountByCurrCode] '1000010180', '2014', '10', '','', 'Y', '',0			-- AA1
		exec [spq].[GetAgentSummary_AmountByCurrCode] '1000048718', '2014', '06', '', 'N', '',0,''
		exec [spq].[GetAgentSummary_IAmountByCurrCode] '1000010180', '2014', '10', '','Y', '',0,''	
	*/
	@pAgentCodeIn AS VARCHAR(14)
	,@pYear AS VARCHAR(4)
	,@pMonth AS VARCHAR(2)
	,@pCardCodeIn AS VARCHAR(14)
	,@pShowCommDrink AS VARCHAR(1) = 'N'
	,@pLocation AS VARCHAR(50) = 'MACAU'
	,@pCompNo AS INT
	,@pCageCodeIn AS VARCHAR(14)
	-- 'global' = SHOW 環球概況
	--@pCurrCode AS NVARCHAR(5) = 'HKD'
	)
AS
BEGIN
	SET NOCOUNT ON

	-- Jay: Clone for VS get DataStructure ------
	/*
    DECLARE @sRtnLst TABLE
    (
    	RowID				BIGINT,
		wCurrCode			VARCHAR(3),
		wCurrCName			NVARCHAR(10),
        wAgentCodeIn		VARCHAR(14),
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
		wPoints		NUMERIC (18,4) DEFAULT 0,
		wCommAmount			NUMERIC (18,4) DEFAULT 0,
		wHoldChipAmt			NUMERIC (18,4) DEFAULT 0,
		--wEntryStatus			NVARCHAR(30),
		--wIntroducer			NVARCHAR(100),
		--wLstEntryDate		DATETIME2,
		--wMthEntryCount			INT,
		--wLst30DayEntryCount INT
	);
	SELECT * FROM @sRtnLst
	*/
	-- End ---------------------------------------
	CREATE TABLE #RtnList (
		RowID BIGINT
		,wCompNo INT 
		,wCageCodeIn varchar(14)
		,wLocation VARCHAR(50)
		,wCurrCode NVARCHAR(MAX)
		,wCurrCName	NVARCHAR(20)
		,wAgentCodeIn VARCHAR(14)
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
		,wPoints NUMERIC(18, 4) DEFAULT 0
		,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		);


	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--SELECT * FROM @sRtnLst
	-- SHR_MODE ----------------------------------------------------------------	
	CREATE TABLE #sTmpLevelList (wAgentCodeIn varchar(14))

	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'
		,@sIntroducer NVARCHAR(100) = ''
		,@sHoldChipAmt NUMERIC(18, 4) = 0
		,@sBonusPoints NUMERIC(18, 4) = 0

	CREATE TABLE #sCurrRate(
	wCurrCode varchar(3),
	wFxRate numeric(12,6)
	) 

	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
	BEGIN
		SET @pShowCommDrink = 'N';
		SET @sSHRInterfaceOn = 'Y';

		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn
		FROM dbo.fnGetLevelListWithFilter(NULL, @pYear + @pMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT @pAgentCodeIn
	END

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
	FROM dbo.mAgentBal
	WHERE wAgentCodeIn = @pAgentCodeIn
	GROUP BY wAgentCodeIn
		,wCurrCode

	SELECT @sHoldChipAmt = Sum(wHoldChipAmt)
	FROM #tmpHoldChipAmt

	--SELECT * FROM dbo.#tmpHoldChipAmt thca
	----------------------------------------------------------------------------
	---------@sIntroducer
	SELECT @sIntroducer = isnull(ma2.wAgentCode, '') + isnull(ma2.wCName, '') + CASE WHEN ma3.wAgentCode IS NOT NULL THEN ',' END + isnull(ma3.wAgentCode, '') + isnull(ma3.wCName, '')
	FROM (
		SELECT wAgentCodeIn
			,wIntroducerCodeIn
			,wIntroducerCodeIn2
		FROM dbo.mAgent
		WHERE wAgentCodeIn = @pAgentCodeIn
		) AS ma1
	LEFT JOIN dbo.mAgent ma2
		ON ma1.wIntroducerCodeIn = ma2.wAgentCodeIn
	LEFT JOIN dbo.mAgent ma3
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

	--- In ('V','P','Q','F')		
	--Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
	--		From mAgent Where wAgentCodeIn = @pAgentCodeIn	
	SELECT @sLineGrp = g.wLineGrp
	FROM dbo.mAgent m
	INNER JOIN (
		SELECT wLineGrp
		FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
		) g
		ON g.wLineGrp = m.wLineGrp
	WHERE m.wAgentCodeIn = @pAgentCodeIn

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

	IF (@sYearMth <= '201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN
		SELECT @sPrvMthEndExist = (CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END)
		FROM dbo.eSettleTran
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
	PRINT @sShowRoll;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth,'01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@sYearMth,'01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

	SET @sTable = 'eRollTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	;With cteAllIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wAmount, wTotSetAmt, wCreditDay, wCurDateTime, wTranType, wCheckOutDateTime,
		wStatus, wAgentCodeIn, wCurrCode FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wAmount, wTotSetAmt, wCreditDay, wCurDateTime, wTranType, wCheckOutDateTime,
		wStatus, wAgentCodeIn, wCurrCode FROM arch.vwIOUTran AS vit
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wAmountHKD, wTotSetAmtHKD, wCreditDay, wCurDateTime, wTranType, wType,
		wStatus, wAgentCodeIn FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wAmountHKD, wTotSetAmtHKD, wCreditDay, wCurDateTime, wTranType, wType,
		wStatus, wAgentCodeIn FROM arch.vwSpecialIOUTran AS vsit
	), TmpAllIOUTranDtl
	AS (
		SELECT e.wCompNo, e.wCageCodeIn
			,e.wCurrCode AS wCurrCode
			,sum(isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0)) AS wAmount
			,sum((CASE WHEN DateAdd(d, e.wCreditDay - 1, Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) < @sCutOffDate THEN isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0) ELSE 0 END)) AS wIOUExpireAmount
		FROM cteAllIOUTran e
		WHERE e.wTranType IN ('SO', 'IO', 'CIO','PO')
			AND @sShowIOU = 'Y'
			AND e.wStatus = 'O'
			--AND e.wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			AND e.wAgentCodeIn = @pAgentCodeIn
		GROUP BY e.wCompNo, e.wCageCodeIn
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
			--AND e.wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			AND e.wAgentCodeIn = @pAgentCodeIn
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
			,cg.wCName
			,cg.wStatus
			,mc.wSortSeq
			,CAST(LEFT(mc.wCurrCodeAvailable, CHARINDEX(',', mc.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(mc.wCurrCodeAvailable, 1, CHARINDEX(',', mc.wCurrCodeAvailable + ','), '')
		FROM dbo.mCompany mc
		INNER JOIN dbo.mCage cg
		ON cg.wCompNo = cg.wCompNo
		WHERE (@pCompNo = 0 OR @pCompNo = mc.wCompNo)
		AND (@pLocation = '' OR @pLocation = mc.wLocation)

		UNION ALL

		SELECT comp.wCompNo
			,comp.wCageCodeIn
			,comp.wLocation
			,comp.wCName
			,comp.wCageCName
			,comp.wStatus
			,comp.wSortSeq
			,CAST(LEFT(comp.wCurrCodeAvailable, CHARINDEX(',', comp.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(comp.wCurrCodeAvailable, 1, CHARINDEX(',', comp.wCurrCodeAvailable + ','), '')
		FROM comp
		WHERE comp.wCurrCodeAvailable > ''
		), cteAllRollTran 
	AS (
		Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl 
	AS (
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRolling, wCurrCode, wPeriodCodeIn from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRolling, wCurrCode, wPeriodCodeIn from dbo.eRollTranDtl WITH (nolock)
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
			SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wCashChip, ect.wNNChip, ect.wTotSetAmt_Cash, ect.wTotSetAmt_NN, ect.wAgentCodeIn, ect.wTranType, ect.wStatus, ect.wType
			FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wCashChip, vct.wNNChip, vct.wTotSetAmt_Cash, vct.wTotSetAmt_NN, vct.wAgentCodeIn, vct.wTranType, vct.wStatus, vct.wType 
			FROM arch.vwChipTran AS vct WITH (nolock) 
		),
		cteAllExpTran AS (
		  SELECT eet.wCompNo, eet.wCageCodeIn, eet.wCurCode, eet.wExpGroup, eet.wAmount, eet.wPeriodCodeIn, eet.wAgentCodeIn FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wCompNo, vet.wCageCodeIn, vet.wCurCode, vet.wExpGroup, vet.wAmount, vet.wPeriodCodeIn, vet.wAgentCodeIn FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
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
		--,comp.wCageCName
		,@pAgentCodeIn AS wAgentCodeIn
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
		------,dks.wDrink_Share AS wDrink_Share
		------,dkns.wDrink_NonShare AS wDrink_NonShare
		--,crl.wDrinkRate AS wPoints
		, 0 AS wPoints
		,thca.wHoldChipAmt AS wHoldChipAmt
		--,0
		--,comm.wComm AS wComm
	FROM comp comp
	LEFT JOIN dbo.mCurrency mcc
		ON mcc.wCurrCode = comp.wCurrCode
	--LEFT JOIN 
	--	(
	--	Select wCompNo, wCurrCode, Sum(wDrinkRate) AS wDrinkRate FROM dbo.fnGetCommRateList(0, @sYearMth, @pAgentCodeIn, '', '', 'Y')
	--	WHERE wAgentCodeIn = @pAgentCodeIn
	--	GROUP BY wCompNo, wCurrCode
	--	) AS crl
	--	ON crl.wCurrCode = comp.wCurrCode 
	--	AND crl.wCompNo = comp.wCompNo
	LEFT JOIN 
		(
		SELECT wCompNo, wCageCodeIn, wCurrCode
			,Sum(wHoldChipAmt) AS wHoldChipAmt
		FROM dbo.mAgentBal
		WHERE wAgentCodeIn = @pAgentCodeIn
		GROUP BY wCompNo, wCageCodeIn, wCurrCode
		) AS thca
		ON thca.wCurrCode = comp.wCurrCode 
		AND thca.wCompNo = comp.wCompNo
		And thca.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
		(
		SELECT TmpAllIOUTran.wCompNo, TmpAllIOUTran.wCageCodeIn, TmpAllIOUTran.wCurrCode
			,SUM(TmpAllIOUTran.wAmount) AS wAmount
			,SUM(TmpAllIOUTran.wIOUExpireAmount) AS wIOUExpireAmount
		FROM TmpAllIOUTran
		GROUP BY TmpAllIOUTran.wCompNo, TmpAllIOUTran.wCageCodeIn, TmpAllIOUTran.wCurrCode
		) AS iou
		ON iou.wCurrCode = comp.wCurrCode
		AND iou.wCompNo = comp.wCompNo
		AND iou.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Deposit (I)
		(
		SELECT cteAllChipTran.wCompNo, cteAllChipTran.wCageCodeIn,  cteAllChipTran.wCurrCode AS wCurrCode
			,SUM(isnull(cteAllChipTran.wCashChip, 0) + isnull(cteAllChipTran.wNNChip, 0) - isnull(cteAllChipTran.wTotSetAmt_Cash, 0) - isnull(cteAllChipTran.wTotSetAmt_NN, 0)) AS wIAmount
		FROM cteAllChipTran
		WHERE 
			--wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			 cteAllChipTran.wAgentCodeIn = @pAgentCodeIn
			AND cteAllChipTran.wTranType = 'CS'
			AND cteAllChipTran.wStatus = 'O'
			AND (
				@sShowDeposit = 'Y'
				AND cteAllChipTran.wType = 'I'
				)
		GROUP BY cteAllChipTran.wCompNo, cteAllChipTran.wCageCodeIn, cteAllChipTran.wCurrCode
		) AS chip
		ON chip.wCurrCode = comp.wCurrCode
		AND chip.wCompNo = comp.wCompNo
		AND chip.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Deposit (B)
		(
		SELECT mab.wCompNo, mab.wCageCodeIn, mab.wCurrCode AS wCurrCode
			,SUM(mab.wStoreCashChip) AS wBAmount
		FROM dbo.mAgentBal mab
		WHERE 
		--wAgentCodeIn IN (
		--		SELECT wAgentCodeIn
		--		FROM #sTmpLevelList
		--		)
		--	AND (@sShowDepositCard = 'Y')
		mab.wAgentCodeIn = @pAgentCodeIn
		GROUP BY mab.wCompNo, mab.wCageCodeIn, mab.wCurrCode
		) AS chipb
		ON chipb.wCurrCode = comp.wCurrCode
		AND chipb.wCompNo = comp.wCompNo
		AND chipb.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Rolling
		(
		SELECT tmp.wCompNo, tmp.wCageCodeIn,  tmp.wCurrCode
			,wAmount = SUM(tmp.wAmount)
		FROM (
			SELECT rd.wCompNo, rd.wCageCodeIn
				, rd.wCurrCode AS wCurrCode
				,sum(rd.wRolling) AS wAmount
			FROM dbo.mSettlePeriod s
			INNER JOIN cteAllRollTranDtl rd WITH (NOLOCK)
				ON rd.wPeriodCodeIn = s.wPeriodCodeIn
			INNER JOIN cteAllRollTran t WITH (NOLOCK)
				ON t.wTranNo = rd.wTranNo
			WHERE 
				--t.wAgentCodeIn IN (
				--	SELECT wAgentCodeIn
				--	FROM #sTmpLevelList
				--	)
				t.wAgentCodeIn = @pAgentCodeIn
				AND s.wYear = @pYear
				AND s.wMonth = @pMonth
				AND @sShowRoll = 'Y'
				AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E')
			GROUP BY rd.wCompNo, rd.wCageCodeIn, rd.wCurrCode
			) tmp
		GROUP BY tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurrCode
		) AS rolling
		ON rolling.wCurrCode = comp.wCurrCode
		AND rolling.wCompNo = comp.wCompNo
		AND rolling.wCageCodeIn = comp.wCageCodeIn

	LEFT JOIN
		-- Get Expense ('' - 食飛)
		(
		SELECT tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurCode AS wCurrCode
			,SUM(CASE WHEN tmp.wExpGroup != 'UO' THEN tmp.wAmount ELSE 0 END) AS wAmount
			,SUM(CASE WHEN tmp.wExpGroup = 'UO' THEN tmp.wAmount ELSE 0 END) AS wUOAmount
		FROM dbo.mSettlePeriod s
		INNER JOIN cteAllExpTran tmp
			ON tmp.wPeriodCodeIn = s.wPeriodCodeIn
		WHERE 
			--wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			 tmp.wAgentCodeIn = @pAgentCodeIn
			AND s.wYear = @pYear
			AND s.wMonth = @pMonth
			--AND
			--	(wExpGroup = '' OR wExpGroup = 'UO')
			AND @sShowExp = 'Y'
		GROUP BY tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurCode
		) AS exp
		ON exp.wCurrCode = comp.wCurrCode
		AND exp.wCompNo = comp.wCompNo
		AND exp.wCageCodeIn = comp.wCageCodeIn
	-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
	LEFT JOIN (
		SELECT tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurrCode AS wCurrCode
			,SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
		FROM dbo.mSettlePeriod s
		INNER JOIN cteAllBFTran tmp
			ON tmp.wPeriodCodeIn_Process = s.wPeriodCodeIn
		WHERE 
			--wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			tmp.wAgentCodeIn = @pAgentCodeIn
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
		GROUP BY tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurrCode
		) AS bfExp
		ON bfExp.wCurrCode = comp.wCurrCode
		AND bfExp.wCompNo = comp.wCompNo
		AND bfExp.wCageCodeIn = comp.wCageCodeIn
	-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
	-- When @sPrvMthEndExist ='Y', 先顯示  -- So will not show when 未月結, 但又到左下一個月 (eg. 31號-5號)
	LEFT JOIN (
		SELECT e.wCompNo, e.wCageCodeIn, e.wCurrCode AS wCurrCode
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
				-- Add this to filter all deduct which is create at current month monthend and instant settle,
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
			--AND e.wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND s.wYear + s.wMonth <= @pYear + @pMonth
			AND (
				e.wExpirePeriod = ''
				OR e.wExpirePeriod >= @pYear + @pMonth
				)
			AND @sPrvMthEndExist = 'Y'
		GROUP BY e.wCompNo, e.wCageCodeIn, e.wCurrCode
		) AS bfDrink
		ON bfDrink.wCompNo = comp.wCompNo
			AND bfDrink.wCurrCode = comp.wCurrCode
			AND bfDrink.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN dbo.mLookUp ml
		ON comp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	WHERE comp.wStatus <> 'T'

	--ORDER BY comp.wSortSeq;

	--------------------------------------------------------------------------------------------------------------
	--BEGIN
		CREATE TABLE #tmpIOUPenalty (
			wLocation VARCHAR(50),
			wCurrCode VARCHAR(3)
			,wIOUPenalty NUMERIC(18, 4) DEFAULT 0,
			wCompNo int,
			wCageCodeIn varchar(14)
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
			SELECT mc.wLocation AS wLocation, ip.wCurrCode
				,wIOUPenalty = sum(isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0)), ip.wCompNo
				,ip.wCageCodeIn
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
			GROUP BY mc.wLocation, ip.wCurrCode, ip.wCompNo, ip.wCageCodeIn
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
			SELECT mc.wLocation AS wLocation, ip.wCurrCode
				,wIOUPenalty = sum(isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0)), ip.wCompNo
				,ip.wCageCodeIn
			FROM cteAllIOUPenalty ip
			INNER JOIN dbo.mCompany mc
				ON ip.wCompNo = mc.wCompNo
			INNER JOIN dbo.mCage cg
				ON cg.wCageCodeIn = ip.wCageCodeIn
			WHERE ip.wActionType = ''
				AND ip.wDisable_Current != 1
				AND ip.wDisable_Permanent != 1
				AND ip.wStatus = 'O'
				AND ip.wAgentCodeIn = @pAgentCodeIn
			GROUP BY mc.wLocation, ip.wCurrCode, ip.wCompNo, ip.wCageCodeIn
		END

		INSERT INTO #sCurrRate
		SELECT mc.wCurrCode, isnull(
		(SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE  mc.wCurrCode = mcp.wCurrCode AND mcp.wYearMth = @sYearMth AND mcp.wToCurrCode = 'HKD'),1) 
		FROM dbo.mCurrency mc

		UPDATE rl
		SET rl.wIOUPenalty = ip.wIOUPenalty
		FROM #RtnList rl
		INNER JOIN
		#tmpIOUPenalty ip ON rl.wCurrCode = ip.wCurrCode AND rl.wCompNo = ip.wCompNo
		AND rl.wCageCodeIn = ip.wCageCodeIn

		INSERT INTO #RtnList
		SELECT (select count(*) FROM #RtnList)
		,0 AS wCompNo
		,'' AS wCageCodeIn
		,NULL AS wLocation
		,'' AS wCurrCode
		,N'折算港幣總和' AS wCurrCName
		,@pAgentCodeIn AS wAgentCodeIn
		,SUM(rl.wIOUAmount * mcp.wFxRate) AS wIOUAmount
		,SUM(rl.wIOUExpireAmount* mcp.wFxRate) AS wIOUExpireAmount
		,SUM(rl.wIOUPenalty * mcp.wFxRate) AS wIOUPenalty
		,SUM(rl.wIAmount* mcp.wFxRate) AS wIAmount
		,SUM(rl.wBAmount* mcp.wFxRate) AS wBAmount
		,SUM(rl.wRollingAmount* mcp.wFxRate) AS wRollingAmount
		,SUM(rl.wExpAmount* mcp.wFxRate) AS wExpAmount
		,SUM(rl.wExpAmountUO* mcp.wFxRate) AS wExpAmountUO
		,SUM(rl.wBFExpAmount* mcp.wFxRate) AS wBFExpAmount
		,SUM(rl.wBFDrinkAmount* mcp.wFxRate) AS wBFDrinkAmount
		,SUM(rl.wPoints* mcp.wFxRate) AS wPoints
		,SUM(rl.wHoldChipAmt * mcp.wFxRate) AS wHoldChipAmt
		FROM #RtnList rl
		LEFT JOIN #sCurrRate mcp
			ON rl.wCurrCode = mcp.wCurrCode
		--LEFT JOIN #tmpIOUPenalty ip
		--	ON rl.wCurrCode = ip.wCurrCode

		--SELECT * FROM #RtnList
		--RETURN

		SELECT ROW_NUMBER() OVER (
				ORDER BY rt.wCurrCode
				) AS RowID
			,rt.wCurrCode
			,rt.wCurrCName AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,SUM(rt.wIOUAmount) AS wIOUAmount
			,SUM(rt.wIOUExpireAmount) AS wIOUExpireAmount
			,MAX(ISNULL(rt.wIOUPenalty, 0)) AS wIOUPenalty
			,SUM(rt.wIAmount) AS wIAmount
			,SUM(rt.wBAmount) AS wBAmount
			,SUM(rt.wRollingAmount) AS wRollingAmount
			,SUM(rt.wExpAmount) AS wExpAmount
			,SUM(rt.wExpAmountUO) AS wExpAmountUO
			,SUM(rt.wBFExpAmount) AS wBFExpAmount
			,SUM(rt.wBFDrinkAmount) AS wBFDrinkAmount
			,NULL AS Points
			,SUM(rt.wHoldChipAmt) AS wHoldChipAmt

			--,Convert(NVARCHAR(30), '') AS wEntryStatus
			--,Convert(NVARCHAR(100), '') AS wIntroducer
			--,wLstEntryDate = NULL
			--,wMthEntryCount = 0
			--,wLst30DayEntryCount = 0
		FROM #RtnList rt
		--LEFT JOIN #tmpIOUPenalty ip
		--	ON rt.wCurrCode = ip.wCurrCode
		GROUP BY
			rt.wCurrCode, wCurrCName
			--SELECT * FROM @sRtnLst
	--END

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
END

SET ANSI_NULLS ON







GO
