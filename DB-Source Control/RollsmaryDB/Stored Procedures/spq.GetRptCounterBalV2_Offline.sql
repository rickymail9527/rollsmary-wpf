SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRptCounterBalV2_Offline]
(
	/*
		exec [spq].[GetRptCounterBalV2] 
			@pCompanies = '26', -- varchar(200)
			@pCageCodeIn = '2600000001',
			@pDate = '10/28/2014', -- datetime
			@pLineGrp = N'', -- nvarchar(10)
			@pIsAllLine = 'T', -- varchar(1)
			@pIsViewAll = 'T', -- varchar(1)
			@pCounterChipCode = 'HKDB', -- varchar(10)
			@pShowType = 'B' -- varchar(3)

2018-08-13 OP#20985 好E投櫃數表  1. A,B櫃 的籌碼 不用FILTER 走E, BE 的SHOWTYPE  2.好E投 EB 籌碼 一定要包 E+BE 的SHOWTYPE(Save到eCounterBal.wShowType='BE')
	*/
	@pCompanies				VARCHAR(200),
	@pCageCodeIn			VARCHAR(2000),
	@pDate					DATETIME,
	@pLineGrp				NVARCHAR(10),
	@pIsAllLine				VARCHAR(1) = 'N',	-- 是否睇曬所有線
	@pIsViewAll				VARCHAR(1) = 'N',	--T/N 隱藏的..因為CHECK 到是會計才會可以看到所有 包括線/場
	@pCounterChipCode		VARCHAR(10),		--CurrCode Filter			-- 注意, Rolling Amount is base on wCounterChipCode in mRollCombo
	@pShowType				VARCHAR(3)=''		-- ''=正常, 'B'=B數 , EAB/TAB=好E投(顯示'E','BE'的數據) 
)
AS
BEGIN	
	DECLARE @TmpRollTranDtl TABLE(
		rRolling		NUMERIC(22,4),
		rDate			DATETIME,
		rShift			VARCHAR(1),
		rCageCodeIn		VARCHAR(14),
		rCompNo			INT,
		rAgentCodeIn	VARCHAR(14)
	)

	DECLARE @TmpAgentLineGrp TABLE (
		rAgentCodeIn	VARCHAR(14)
	)
	
	DECLARE @TmpSettlePeriod TABLE
	(
		rYearMth VARCHAR(6),
		rPeriodCodeIn	VARCHAR(14)
	)
	
	DECLARE @TmpLineGrpAgent TABLE 
	(
		rCompNo		INT,
		rAgentCodeIn VARCHAR(14),
		rLineGrp	NVARCHAR(10)
	)

	DECLARE @TempLineGrp TABLE 
	(
		rCompNo		INT,
		rLineGrp	NVARCHAR(10)
	)

	DECLARE @TmpCoutnerBal TABLE 
	(
		RowID			BIGINT,
		rType			VARCHAR(1),
		rCompNo			INT NULL,
		rShift			VARCHAR(1) NULL,
		rDate			DATETIME,
		rCompCapital	NUMERIC(18,4),
		rCompCapital_Lend NUMERIC(18,4),
		rNNChip_Cur		NUMERIC(18,4),
		rNNChip_Safes	NUMERIC(18,4),
		rNNChip_BF		NUMERIC(18,4),
		rNNChip_Buy		NUMERIC(18,4),
		rCChip_Cur		NUMERIC(18,4),
		rCChip_Safes	NUMERIC(18,4),
		rCash			NUMERIC(18,4),
		rCheque			NUMERIC(18,4),
		rRolling_Cur	NUMERIC(22,4),
		rIOU			NUMERIC(18,4),
		rStoreChip_CC	NUMERIC(18,4),
		rStoreChip_NN	NUMERIC(18,4),
		rStoreChip_Lend	NUMERIC(18,4),
		rRollingBalAmt	NUMERIC(22,4),
		rCounterBalAmt	NUMERIC(18,4),
		rCounterBalNoIOU	NUMERIC(18,4),
		rCanUsedCompCapital	NUMERIC(18,4),
		rMthBuyChipTot	NUMERIC(18,4),
		rMthRollingTot	NUMERIC(22,4),
		rRollingShift	NUMERIC(18,4),
		rLineGrp		NVARCHAR(10),
		rTranNo			VARCHAR(14),
		rRollingDaily	NUMERIC(22,4),
		rNNChipMth_BF	NUMERIC(18,4),
		rBefMthChipStore NUMERIC(18,4)
	)

	 --SELECT * FROM @TmpCoutnerBal return

	DECLARE @TmpMthCounterBalTranNo TABLE
	(
		rTranNo		VARCHAR(14)
	)
	
	DECLARE @TmpExcludeLineGrp TABLE (
		rCompNo		INT,
		rLineGrp	NVARCHAR(10)
	)

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

	CREATE TABLE #TmpGroupCompSet (
		wCompNo				INT,
		wCounterChipCode	VARCHAR(10)
	)
	
	Insert into @sCompList Select distinct item from RollsMary.dbo.fnSplit(@pCompanies, ',');
    Delete from @sCompList Where wCompNo is NULL
    -------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from RollsMary.dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------

	DECLARE @sCounterExcludeLineGrp NVARCHAR(20)
	DECLARE @sCompNo					INT
	DECLARE @sRowID						BIGINT
	DECLARE @sYearMth					VARCHAR(6)
	DECLARE @sIsGroupCompSet			VARCHAR(1) = ''
	DECLARE @sGroupCount				INT;
	

	WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wperiodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	)
	SELECT * INTO #sSettlePeriod FROM cteAllSettlePeriod;

	WITH cteAllWriteCounterBal AS (
		SELECT ecb.RowID, ecb.wCompNo, ecb.wCageCodeIn, ecb.wTranNo, ecb.wDate, ecb.wCurDateTime, ecb.wShift, ecb.wCounter, ecb.wCompCapital, ecb.wCompCapital_Lend, ecb.wNNChip_Cur,
               ecb.wNNChip_Safes, ecb.wNNChip_BF, ecb.wNNChip_Buy, ecb.wCChip_Cur, ecb.wCChip_Safes, ecb.wCChip_BF, ecb.wCash, ecb.wCheque, ecb.wRolling_Cur, ecb.wIOU, ecb.wStoreChip_CC,
               ecb.wStoreChip_NN, ecb.wStoreChip_Lend, ecb.wRollingBalAmt, ecb.wCounterBalAmt, ecb.wLineGrp, ecb.wLastUpdateTime, ecb.wUpdBy, ecb.wUpdDt, ecb.wPeriodCodeIn, ecb.wCurrCode,
               ecb.wFxRate, ecb.wShowType, ecb.wChipCode, ecb.wCounterChipCode 
		FROM RollsMary_Offline.dbo.eCounterBal ecb
	), cteAllReadCounterBal AS (
		SELECT ecb.RowID, ecb.wCompNo, ecb.wCageCodeIn, ecb.wTranNo, ecb.wDate, ecb.wCurDateTime, ecb.wShift, ecb.wCounter, ecb.wCompCapital, ecb.wCompCapital_Lend, ecb.wNNChip_Cur,
               ecb.wNNChip_Safes, ecb.wNNChip_BF, ecb.wNNChip_Buy, ecb.wCChip_Cur, ecb.wCChip_Safes, ecb.wCChip_BF, ecb.wCash, ecb.wCheque, ecb.wRolling_Cur, ecb.wIOU, ecb.wStoreChip_CC,
               ecb.wStoreChip_NN, ecb.wStoreChip_Lend, ecb.wRollingBalAmt, ecb.wCounterBalAmt, ecb.wLineGrp, ecb.wLastUpdateTime, ecb.wUpdBy, ecb.wUpdDt, ecb.wPeriodCodeIn, ecb.wCurrCode,
               ecb.wFxRate, ecb.wShowType, ecb.wChipCode, ecb.wCounterChipCode 
		FROM RollsMary.dbo.eCounterBal ecb
		LEFT JOIN cteAllWriteCounterBal wcb ON wcb.RowID = ecb.RowID
		WHERE wcb.RowID IS NULL
	), cteAllCounterBal AS (
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wCounter, wCompCapital, wCompCapital_Lend, wNNChip_Cur,
               wNNChip_Safes, wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCChip_BF, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC,
               wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wLineGrp, wLastUpdateTime, wUpdBy, wUpdDt, wPeriodCodeIn, wCurrCode,
               wFxRate, wShowType, wChipCode, wCounterChipCode 
		FROM cteAllWriteCounterBal
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wCounter, wCompCapital, wCompCapital_Lend, wNNChip_Cur,
               wNNChip_Safes, wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCChip_BF, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC,
               wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wLineGrp, wLastUpdateTime, wUpdBy, wUpdDt, wPeriodCodeIn, wCurrCode,
               wFxRate, wShowType, wChipCode, wCounterChipCode 
		FROM cteAllReadCounterBal        
	)
	SELECT * INTO #sAllCounterBal FROM cteAllCounterBal;

	WITH cteAllCounterBalDtl AS (
		SELECT ecbd.RowID, ecbd.wCompNo, ecbd.wCageCodeIn, ecbd.wTranNo, ecbd.wCurDateTime, ecbd.wItemCode, ecbd.wChipCode, ecbd.wAmount, ecbd.wUpdBy, ecbd.wUpdDt, ecbd.wPeriodCodeIn,
               ecbd.wRemark, ecbd.wCurrCode, ecbd.wFxRate 
		FROM RollsMary.dbo.eCounterBalDtl ecbd
		UNION ALL
		SELECT ecbd.RowID, ecbd.wCompNo, ecbd.wCageCodeIn, ecbd.wTranNo, ecbd.wCurDateTime, ecbd.wItemCode, ecbd.wChipCode, ecbd.wAmount, ecbd.wUpdBy, ecbd.wUpdDt, ecbd.wPeriodCodeIn,
               ecbd.wRemark, ecbd.wCurrCode, ecbd.wFxRate 
		FROM RollsMary.dbo.eCounterBalDtl ecbd
	)
	SELECT * INTO #sCounterBalDtl FROM cteAllCounterBalDtl;

	INSERT INTO @TmpSettlePeriod(rYearMth, rPeriodCodeIn)
		SELECT wYear+wMonth, wPeriodCodeIn 
		FROM #sSettlePeriod WITH (NOLOCK) 
		WHERE @pDate BETWEEN wStartDate AND wEndDate 
			AND wCompNo IN (SELECT wCompNo FROM @sCompList)
			--AND wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
			--因為即出所以ROLLTRANDTL 錯左 PeriodCodeIn

	SET @sYearMth = isnull((Select top 1 rYearMth from @TmpSettlePeriod order by rPeriodCodeIn),'')

	SELECT 
		wLocationGrp
		,wChipCode
		,wCurrCode
		,wShowType
		,wCounterChipCode
	INTO #sRollCombo
	FROM RollsMary.dbo.mRollCombo
	GROUP BY wLocationGrp
		,wChipCode
		,wCurrCode
		,wShowType
		,wCounterChipCode

	-- OP#17948 華克/仁川/悉尼/墨爾本AB數入同一個櫃數表
	-- 用Setting Table去Check, 之後加係table就可以, Set CompNo, 如果有指定ChipCode就入埋, 空白就全個Comp都去晒A櫃	

	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  31, ''				-- 墨爾本皇冠
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  35, ''				-- 韓國華克
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  42, ''				-- 韓國仁川
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  52, 'HKDCNYT'		-- 柬埔寨櫃數表電AB數合併，B數櫃不會出電B
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  53, ''				-- 悉尼星城

	SELECT @sGroupCount = COUNT(*) FROM #TmpGroupCompSet tgcs
	INNER JOIN @sCompList scl
		ON scl.wCompNo = tgcs.wCompNo
	WHERE 
		(tgcs.wCounterChipCode = @pCounterChipCode 
			OR tgcs.wCounterChipCode = '')

	-- @sIsGroupCompSet 空白就係分開AB數, 'Y' 就只入A數櫃
	IF (@sGroupCount > 0)
		SET @sIsGroupCompSet = 'Y'

	----	
	INSERT INTO @TmpExcludeLineGrp(rCompNo,rLineGrp)
		SELECT rCompNo,rLineGrp FROM RollsMary.dbo.fnExcludeLineCompGrpByStr(@pCompanies, @sYearMth)
	----	
	INSERT INTO @TmpMthCounterBalTranNo(rTranNo)
		SELECT a.wTranNo 
		FROM #sAllCounterBal a WITH (NOLOCK) 
		LEFT JOIN #sSettlePeriod b WITH (NOLOCK) 
		ON a.wCompNo = b.wCompNo AND a.wCageCodeIn = b.wCageCodeIn AND a.wDate BETWEEN b.wStartDate AND wEndDate 
		WHERE
		@pDate BETWEEN b.wStartDate AND wEndDate 
		AND a.wCompNo IN (SELECT wCompNo FROM @sCompList)
		AND a.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
		AND (
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(			
									(@pLineGrp = '' 
										AND wLineGrp NOT IN (SELECT rLineGrp FROM RollsMary.dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth))
									) 
									OR 
									(wLineGrp =@pLineGrp)
								)
							)
						)
					) 
						OR
					(@pIsViewAll = 'F' AND 
						(
							(
								(@pLineGrp = '' OR @pLineGrp IS NULL) 
								AND wLineGrp NOT IN (SELECT rLineGrp FROM RollsMary.dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth)) 
							)
							OR 
							(wLineGrp = @pLineGrp)
						)
					)
				) 
		AND (a.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
		

	INSERT INTO @TmpCoutnerBal(rType,rDate,rCompNo,rCompCapital,rCompCapital_Lend,rNNChip_Cur,rNNChip_Safes,rNNChip_BF,
			rNNChip_Buy,rCChip_Cur,rCChip_Safes,rCash,rCheque,rRolling_Cur,rIOU,rStoreChip_CC,rStoreChip_NN,rStoreChip_Lend,
			rRollingBalAmt,rCounterBalAmt,rCounterBalNoIOU,rCanUsedCompCapital,rMthBuyChipTot,rMthRollingTot,rRollingShift,rShift,rLineGrp,rTranNo,rRollingDaily,rNNChipMth_BF)
		SELECT 'D',wDate,wCompNo,ISNULL(wCompCapital,0),ISNULL(wCompCapital_Lend,0),ISNULL(wNNChip_Cur,0),ISNULL(wNNChip_Safes,0),
					(SELECT SUM(c.wNNChip_Cur) FROM #sAllCounterBal c WHERE c.wCompNo=a.wCompNo AND c.wCageCodeIn = a.wCageCodeIn AND c.wShift='3' AND c.wLineGrp = a.wLineGrp  
						AND c.wDate = DATEADD(DAY,-1,a.wDate)
						AND (a.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
						AND (c.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
						AND	isnull(c.wShowType,'') =isnull(a.wShowType,''))
				,
				(SELECT SUM(wAmount) FROM #sCounterBalDtl b WHERE b.wTranNo=a.wTranNo)
				,ISNULL(wCChip_Cur,0),ISNULL(wCChip_Safes,0),ISNULL(wCash,0),ISNULL(wCheque,0),ISNULL(wRolling_Cur,0),ISNULL(wIOU,0),ISNULL(wStoreChip_CC,0),ISNULL(wStoreChip_NN,0),
				ISNULL(wStoreChip_Lend,0),
				ISNULL(wRollingBalAmt,0),ISNULL(wCounterBalAmt,0),0,0,
				0
				,0,0,wShift,wLineGrp,wTranNo,0,0
				FROM #sAllCounterBal a WITH (NOLOCK) WHERE wDate = @pDate AND
				(
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(			
									(@pLineGrp = '' AND wLineGrp NOT IN 
										(SELECT rLineGrp FROM RollsMary.dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth))) OR 
									(wLineGrp =@pLineGrp))
								)
							)
						) 
						OR
					(@pIsViewAll = 'F' AND 
						(
							((@pLineGrp = '' OR @pLineGrp IS NULL) AND wLineGrp NOT IN 
								(SELECT rLineGrp FROM RollsMary.dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth)) 
							OR 
							(wLineGrp = @pLineGrp)
							)
						)
					)
				) 
				AND wCompNo IN (SELECT wCompNo FROM @sCompList)
				AND wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
				AND (a.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')				
	
	;WITH cteRollingDtl AS (
		SELECT dtl.RowID, dtl.wCompNo, dtl.wCageCodeIn, dtl.wTranNo, dtl.wSeqNo, dtl.wDate, dtl.wShift, dtl.wPeriodCodeIn, dtl.wRollDateTime, dtl.wCashType, dtl.wRolling, dtl.wDailyBal,
               dtl.wMthBal, dtl.wRemark, dtl.wSetType, dtl.wUpdBy, dtl.wUpdDt, dtl.wPrtPage, dtl.wPrtRow, dtl.wRollTranBal, dtl.wIOURefNo, dtl.wSettleInstantTranNo, dtl.wYear, dtl.wMonth,
               dtl.wAgentCodeIn, dtl.wCageDailyBal, dtl.wCageMthBal, dtl.wCurrCode, dtl.wFxRate, dtl.wIsMthInterestRoll, dtl.wIsLocalCapital, dtl.wAuthBy, dtl.wFxRateChip, dtl.wRollingHKD,
               dtl.wTelbSessionID, dtl.wRollSource, dtl.wGuid, dtl.wArchive 
		FROM RollsMary.dbo.eRollTranDtl dtl WITH (NOLOCK) 
		INNER JOIN @TmpSettlePeriod sp
		ON dtl.wPeriodCodeIn = sp.rPeriodCodeIn
		INNER JOIN @sCageList scl 
		ON dtl.wCageCodeIn = scl.wCageCodeIn
		UNION ALL
		SELECT dtl.RowID, dtl.wCompNo, dtl.wCageCodeIn, dtl.wTranNo, dtl.wSeqNo, dtl.wDate, dtl.wShift, dtl.wPeriodCodeIn, dtl.wRollDateTime, dtl.wCashType, dtl.wRolling, dtl.wDailyBal,
               dtl.wMthBal, dtl.wRemark, dtl.wSetType, dtl.wUpdBy, dtl.wUpdDt, dtl.wPrtPage, dtl.wPrtRow, dtl.wRollTranBal, dtl.wIOURefNo, dtl.wSettleInstantTranNo, dtl.wYear, dtl.wMonth,
               dtl.wAgentCodeIn, dtl.wCageDailyBal, dtl.wCageMthBal, dtl.wCurrCode, dtl.wFxRate, dtl.wIsMthInterestRoll, dtl.wIsLocalCapital, dtl.wAuthBy, dtl.wFxRateChip, dtl.wRollingHKD,
               dtl.wTelbSessionID, dtl.wRollSource, dtl.wGuid, dtl.wArchive 
		FROM RollsMary_Offline.dbo.eRollTranDtl dtl WITH (NOLOCK) 
		INNER JOIN @TmpSettlePeriod sp
		ON dtl.wPeriodCodeIn = sp.rPeriodCodeIn
		INNER JOIN @sCageList scl 
		ON dtl.wCageCodeIn = scl.wCageCodeIn
	), cteRollingTran AS (
		SELECT DISTINCT wTranNo FROM cteRollingDtl
	), cteWriteRolling AS (
		SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, rt.wCurrCode,
               rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, rt.wAgentStaffName, rt.wSettleInstantTranNo,
               rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt, rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign,
               rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType, rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
		FROM RollsMary_Offline.dbo.eRollTran rt WITH (NOLOCK)
		INNER JOIN cteRollingTran rtd ON rtd.wTranNo = rt.wTranNo 
		WHERE ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') and @pShowType ='') 
			OR (@pShowType<>'' and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E')))	
	), cteReadRolling AS (
		SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, rt.wCurrCode,
               rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, rt.wAgentStaffName, rt.wSettleInstantTranNo,
               rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt, rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign,
               rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType, rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode 
		FROM RollsMary.dbo.eRollTran rt WITH (NOLOCK)
		LEFT JOIN cteWriteRolling cwr ON cwr.wTranNo = rt.wTranNo
		INNER JOIN cteRollingTran rtd ON rtd.wTranNo = rt.wTranNo 
		WHERE (cwr.wTranNo IS NULL AND (ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') and @pShowType ='') 
			OR (@pShowType<>'' and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E')))	
	), cteRolling AS (
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode,
               wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo,
               wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign,
               wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode 
		FROM cteWriteRolling
		UNION ALL
        SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode,
               wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo,
               wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign,
               wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode 
		FROM cteReadRolling
	), cteRollTranDtlRatio AS (
		SELECT RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, wArchive FROM RollsMary.dbo.eRollTranDtlRatio
		UNION ALL
        SELECT RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, wArchive FROM RollsMary_Offline.dbo.eRollTranDtlRatio
	), cteRollTranDtl2 as (
		SELECT        rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, 
                         rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wSettleInstantTranNo, rt.wCardCode, rtd.wPeriodCodeIn, 
                         s.wYear + s.wMonth AS wYearMth, rtd.wCurrCode, rt.wCounter, rt.wRolling AS wRollTranRolling, a.wAgentCodeIn, a.wAgentCode, a.wCName, 
                         c.wCName AS wCageCName, rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, rtdrMIO.wRollInput AS wMIOAmt, 
                         rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt, rtdrMIO.wRollRatio AS wMIORatioAmt, 
                         rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, rtdrMIO.wRatio AS wMIORatio, u.wCName AS wUpdCName, 
                         a.wLineGrp, a.wViewGrp
		FROM            cteRolling AS rt WITH (NOLOCK) 					 
                        INNER JOIN cteRollingDtl AS rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo 
						INNER JOIN RollsMary.dbo.mCompany mcamp WITH (NOLOCK) ON rt.wCompNo = mcamp.wCompNo
						INNER JOIN #sRollCombo rc WITH (NOLOCK) ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
						LEFT OUTER JOIN	RollsMary.dbo.mCage AS c WITH (NOLOCK) ON rtd.wCageCodeIn = c.wCageCodeIn 
                        LEFT OUTER JOIN #sSettlePeriod AS s WITH (NOLOCK) ON rtd.wCompNo = s.wCompNo AND rtd.wPeriodCodeIn = s.wPeriodCodeIn 
                        LEFT OUTER JOIN cteRollTranDtlRatio AS rtdrCAS WITH (NOLOCK) ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' 
                        LEFT OUTER JOIN cteRollTranDtlRatio AS rtdrCAP WITH (NOLOCK) ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' 
                        LEFT OUTER JOIN cteRollTranDtlRatio AS rtdrIOU WITH (NOLOCK) ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' 
                        LEFT OUTER JOIN cteRollTranDtlRatio AS rtdrCIO WITH (NOLOCK) ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI'
                        LEFT OUTER JOIN cteRollTranDtlRatio AS rtdrMIO WITH (NOLOCK) ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI'
                        LEFT OUTER JOIN RollsMary.dbo.mAgent AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' 
                        LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy

		WHERE 
			(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
			--@pShowType ''=正常, 'B'=B數 , EAB/TAB=好E投(顯示'E','BE'的數據) 	
			AND (
					((
						ISNULL(rt.wShowType, '') IN ('', 'E')
						AND @pShowType = ''
						AND @sIsGroupCompSet = ''
						) OR 
						(@sIsGroupCompSet = 'Y'
							AND @pShowType = ''))
				OR (
						(@pShowType = 'EAB' OR @pShowType = 'TAB')  --好E投
						AND ISNULL(rt.wShowType, '') in ('BE','E')
						AND @sIsGroupCompSet = ''
						)	
					OR (
						@pShowType <> ''
						AND (ISNULL(rt.wShowType, '') = @pShowType OR ISNULL(rt.wShowType, '') in ('BX','BG','BE'))
						AND @sIsGroupCompSet = ''
						)					
					)
	)

	INSERT INTO @TmpRollTranDtl(rRolling,rDate,rShift,rCageCodeIn,rCompNo,rAgentCodeIn)
		SELECT wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn FROM cteRollTranDtl2
		WHERE wCompNo IN (SELECT wCompNo FROM @sCompList) 
			AND wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
			AND	
				(
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(
									(@pLineGrp = ''
										AND CONVERT(NVARCHAR,wCompNo)+isnull(wLineGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp)
										AND CONVERT(NVARCHAR,wCompNo)+isnull(wViewGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp)
									) 
									OR 
									(wLineGrp =@pLineGrp Or wViewGrp=@pLineGrp)
								)
							)
						)
					) 
						OR
					(@pIsViewAll = 'F' AND 
						(
							(isnull(@pLineGrp,'') = '' 
								AND CONVERT(NVARCHAR,wCompNo)+isnull(wLineGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp) 
								AND CONVERT(NVARCHAR,wCompNo)+isnull(wViewGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp) 
							)
							OR 
							(wLineGrp =@pLineGrp Or wViewGrp=@pLineGrp)
						)
					)
				) 
				AND wPeriodCodeIn IN (SELECT rPeriodCodeIn FROM @TmpSettlePeriod)
				AND wDate <= @pDate
				--AND (wCurrCode = @pCurrCode OR @pCurrCode = '')
		
	INSERT INTO @TmpCoutnerBal(RowID,rType,rDate,rNNChip_BF,rNNChip_Buy,rCompCapital_Lend,rStoreChip_Lend,
			rNNChip_Cur,rCChip_Cur,rCash,rCompCapital,rMthBuyChipTot,rIOU,rCheque,rMthRollingTot,rRollingDaily,
			rCounterBalAmt,rRollingBalAmt ,rCanUsedCompCapital ,rCounterBalNoIOU,rBefMthChipStore,rRollingShift,
			rNNChip_Safes,rCChip_Safes,rRolling_Cur,rStoreChip_CC,rStoreChip_NN,rNNChipMth_BF )	
		SELECT 0,'H',@pDate,
		ISNULL((SELECT SUM(ISNULL(b.rNNChip_BF,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rNNChip_Buy,0)) FROM @TmpCoutnerBal b WHERE  b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rCompCapital_Lend,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rStoreChip_Lend,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rNNChip_Cur,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rCChip_Cur,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rCash,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rCompCapital,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rMthBuyChipTot,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rIOU,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0),
		ISNULL((SELECT SUM(ISNULL(b.rCheque,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rMthRollingTot,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rRollingDaily,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		0,
		0,
		0,
		0,
		0,
		ISNULL((SELECT SUM(ISNULL(b.rRollingShift,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		0,0,0,0,0,0
		FROM @TmpCoutnerBal WHERE rType ='D' GROUP BY rType 
		
		UPDATE @TmpCoutnerBal 
		SET rCounterBalAmt	= (( rNNChip_Cur + rCChip_Cur + rIOU + rCash) - 
								(rCompCapital_Lend + rCompCapital + rStoreChip_Lend)),
		rCounterBalNoIOU	= rCompCapital 	- rCompCapital_Lend - rStoreChip_Lend , 
		rMthRollingTot		= ISNULL((SELECT SUM(rRolling) FROM @TmpRollTranDtl) / 10000, 0),
		rRollingDaily		= ISNULL((SELECT SUM(rRolling) FROM @TmpRollTranDtl WHERE rDate=@pDate) / 10000, 0),
		rMthBuyChipTot		= ISNULL((SELECT SUM(wAmount)
								FROM [dbo].[eCounterBal] cb WITH (NOLOCK)
								INNER JOIN [dbo].[eCounterBalDtl] cbt WITH (NOLOCK)
									ON cb.wTranNo = cbt.wTranNo
										AND cbt.wChipCode = cb.wChipCode
								INNER JOIN @TmpMthCounterBalTranNo tn
									ON tn.rTranNo = cbt.wTranNo
								WHERE cb.wCounterChipCode = @pCounterChipCode
								),0) / 10000
		WHERE rType ='H'

	UPDATE @TmpCoutnerBal 
		SET rCanUsedCompCapital= rCompCapital + rCompCapital_Lend + rStoreChip_Lend ,
		rRollingBalAmt		= (ISNULL(rNNChip_BF ,0) + ISNULL(rNNChip_Buy ,0) - ISNULL(rRollingDaily,0)) - ( ISNULL(rNNChip_Cur ,0))
	WHERE rType ='H'

	SELECT * FROM @TmpCoutnerBal WHERE rType ='H'

	IF OBJECT_ID('tempdb..#sRollCombo') IS NOT NULL 
		DROP TABLE #sRollCombo
	IF OBJECT_ID('tempdb..#TmpGroupCompSet') IS NOT NULL 
		DROP TABLE #TmpGroupCompSet
	IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
		DROP TABLE #sSettlePeriod
	IF OBJECT_ID('tempdb..#sAllCounterBal') IS NOT NULL
		DROP TABLE #sAllCounterBal		
	IF OBJECT_ID('tempdb..#sCounterBalDtl') IS NOT NULL
		DROP TABLE #sCounterBalDtl		
END

GO
