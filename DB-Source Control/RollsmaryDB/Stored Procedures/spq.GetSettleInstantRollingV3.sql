SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantRollingV3]
(
	/*
		----------------------------------------------------------
		-- RollsMary 即出佣金V3
		版面:即出V3 - 轉碼數List
		--------------------------------------------------------
		2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾
		2020-09-15, OP#40651, 越南會安場館B數即出功能封鎖
		2020-02-10, OP#42775, B數即出加本金類型"卡錢" (CC)

		Sample:	
		
		exec [spq].[GetSettleInstantRollingV3] 10,'','2015-10-02', 1, '201510', '1000010233', '', 1000000000, '', 'I'
	*/
	@pCompNo int,
	@pCageCodeIn varchar(14),
 	@pDate datetime,
	@pShift char(1),
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pUpdBy bigint,
	@pLocationGrp varchar(15) = '',
	@pSettleType varchar(2)	='I'				-- I 即出 MI 月結即出 佣金不同

)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

	--for dbml
	/*
	DECLARE @sReturnRowID TABLE (
		wYearMth					NVARCHAR(6),
		wCompCName					NVARCHAR(30),
		wCompNo						INT not null,
		wAgentCodeIn				VARCHAR(14),
		wCurrCode					VARCHAR(3),
		wSettleCurrCode				varchar(3),
		w_TotalRoll					NUMERIC(18,4) not null,
		wC_Roll						NUMERIC(18,4) not null,
		wCommRate_C					NUMERIC(12,6) not null,
		wDrinkRate_C				NUMERIC(12,6) not null,
		wS_Roll						NUMERIC(18,4) not null,
		wCommRate_S					NUMERIC(12,6) not null,
		wDrinkRate_S				NUMERIC(12,6) not null,
		wI_Roll						NUMERIC(18,4) not null,
		wCommRate_I					NUMERIC(12,6) not null,
		wDrinkRate_I				NUMERIC(12,6) not null,
		wCI_Roll					NUMERIC(18,4) not null,
		wCommRate_CI				NUMERIC(12,6) not null,
		wDrinkRate_CI				NUMERIC(12,6) not null,
		wMI_Roll					NUMERIC(18,4) not null,
		wCommRate_MI				NUMERIC(12,6) not null,
		wDrinkRate_MI				NUMERIC(12,6) not null,
		wRtnStatus					NVARCHAR(100),
		wRtnSettleTran				NVARCHAR(100),
		wCurDateTime				DATETIME,
		wMinRolling					NUMERIC(18,4),
		wGlobalPointFxRateToLocal	NUMERIC(12,6),
		wLocationGrp				NVARCHAR(15),
		wShowType_Display			varchar(10),
		wChipCode					VARCHAR(10),
		wPlayType					VARCHAR(10),
		wPlayTypeDesc				NVARCHAR(20),
		wHaveMthInstant				VARCHAR(1),
		wHavePoint					VARCHAR(1),
		wSortSeq					INT,
		wGuid						VARCHAR(30),
		wRefNo						VARCHAR(15) not null
    )
	SELECT * FROM @sReturnRowID; RETURN
	--*/
	---------------------------------------------------------------------------------------
	
	DECLARE 
		@sRtnStatus			NVARCHAR(MAX), 
		@sYear				VARCHAR(4), 
		@sMonth				VARCHAR(2), 
		@sCommRateXML		XML, 
		@sLogXML			XML, 
		@sHavePoint			VARCHAR(1),
		@sCurrCode			VARCHAR(3),
		@sGuid				VARCHAR(30),
		@sLocationGrpSet	VARCHAR(100),
		@sGlobalPointFxRate NUMERIC(12,6),
		@sLineGrp			NVARCHAR(10),
		@sAgentCodeIn		VARCHAR(14), 
		@sCustCodeIn		VARCHAR(14),
		@sMinRolling		NUMERIC(18,4),
		@sCurYearMth		VARCHAR(6),
		@sHasLastMthEnd		INT,
		@sProcessType		VARCHAR(20),
		@sErrMsg			NVARCHAR(200), 
		@sErrCode			INT,
		@sCurDateTime		DATETIME2(7), 
		@sYearMth			VARCHAR(6),
		@sSettleYearMth		VARCHAR(6)

	---
	SET @sHasLastMthEnd = 0
	SET @sMinRolling = 0
	SET @sRtnStatus=''
	SET @sCurDateTime = SYSDATETIME()

	------------------------------------------------------------------------------------------------
    CREATE TABLE #sLocCompList
	(
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wCName				NVARCHAR(30),
		wCurr				VARCHAR(3),
		wSortSeq			INT,
		wStatus				CHAR(1),
		wMain				SMALLINT,
		wNotForRolling		SMALLINT,
		wLocationGrp		VARCHAR(15)
	);

	------------------------------------------------------------------------------------------------
	CREATE TABLE #sResult
	(
		wRowId						INT identity(1,1) primary key,
		wYearMth					NVARCHAR(6),
		wCompCName					NVARCHAR(30),
		wCompNo						INT,
		wAgentCodeIn				VARCHAR(14),
		wCurrCode					VARCHAR(3),
		wSettleCurrCode				VARCHAR(3),
		w_TotalRoll					NUMERIC(18,4),
		wC_Roll						NUMERIC(18,4),
		wCommRate_C					NUMERIC(12,6),
		wDrinkRate_C				NUMERIC(12,6),
		wS_Roll						NUMERIC(18,4),
		wCommRate_S					NUMERIC(12,6),
		wDrinkRate_S				NUMERIC(12,6),
		wI_Roll						NUMERIC(18,4),
		wCommRate_I					NUMERIC(12,6),
		wDrinkRate_I				NUMERIC(12,6),
		wCI_Roll					NUMERIC(18,4),
		wCommRate_CI				NUMERIC(12,6),
		wDrinkRate_CI				NUMERIC(12,6),
		wMI_Roll					NUMERIC(18,4),
		wCommRate_MI				NUMERIC(12,6),
		wDrinkRate_MI				NUMERIC(12,6),		
		wRtnStatus					NVARCHAR(100),
		wRtnSettleTran				NVARCHAR(100),
		wCurDateTime				DATETIME,
		wMinRolling					NUMERIC(18,4),
		wGlobalPointFxRateToLocal	NUMERIC(12,6),
		wLocationGrp				NVARCHAR(15),
		wShowType_Display			varchar(10),
		wChipCode					VARCHAR(10),
		wPlayType					VARCHAR(10),
		wPlayTypeDesc				NVARCHAR(20),
		wHaveMthInstant				VARCHAR(1),
		wHavePoint					VARCHAR(1),
		wRefNo						VARCHAR(15),
		wSortSeq					INT
	)

    Create table #sCurrListTmp
    (
		wCurrCode				VARCHAR(3),
		wCName					NVARCHAR(20),
		wEName					NVARCHAR(20),
		wFxRate					NUMERIC(12,6) DEFAULT 0,
		wFxRateDivide			NUMERIC(12,6) DEFAULT 0,
		wFxRate_Mth				NUMERIC(12,6) DEFAULT 0,
		wFxRateDivide_Mth		NUMERIC(12,6) DEFAULT 0,
		wToCurr					VARCHAR(3),
		wCurrCodeAvailable		CHAR(1)
    );

	CREATE TABLE #sTmpRateList
    (
    	wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
    	wRollTypeCode		VARCHAR(5) NULL,
		wPlayType			VARCHAR(5) NULL,
		wChipCode			VARCHAR(10) NULL,
		wCurrCode			VARCHAR(3) NULL,
		wAgentCodeIn		VARCHAR(14) NULL,
		wLvlAgentCodeIn		VARCHAR(14) NULL,
		wCommRate			NUMERIC(18,6) DEFAULT 0,
		wDrinkRate			NUMERIC(18,6) DEFAULT 0,
		wStatus				VARCHAR(1)
    );

	CREATE TABLE #sRateList
    (
    	wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
    	wRollTypeCode		VARCHAR(5) NULL,
		wPlayType			VARCHAR(5) NULL,
		wChipCode			VARCHAR(10) NULL,
		wCurrCode			VARCHAR(3) NULL,
		wAgentCodeIn		VARCHAR(14) NULL,
		wLvlAgentCodeIn		VARCHAR(14) NULL,
		wCommRate			NUMERIC(18,6) DEFAULT 0,
		wDrinkRate			NUMERIC(18,6) DEFAULT 0
    );

	CREATE TABLE #sRollList
    (
        wCompNo				INT,
        wAgentCodeIn		VARCHAR(14),
        wRollTypeCode		NVARCHAR(10),
		wRefNo				VARCHAR(15),
		wChipCode			NVARCHAR(10),
        wCurr				VARCHAR(3),
		wSettleCurrCode		VARCHAR(3),
		wCardCode			NVARCHAR(5),
        wRolling			NUMERIC(22,4) DEFAULT 0,
		wCommRate			NUMERIC(18,6) DEFAULT 0,	-- for BPlay
    	wComm				NUMERIC(18,4) DEFAULT 0,	-- for BPlay
		wShowType			VARCHAR(3),
		wPlayType			VARCHAR(10),
		wFxRateChip			NUMERIC(12, 6) DEFAULT (1),
		wIsUpLvlBX			CHAR(1) DEFAULT 'N'
    );

	CREATE TABLE #sEasyBetBPlayLst
	(
		RowID				BIGINT,
		wCompNo				INT,
		wRefNo				VARCHAR(20),
		wSessionID			BIGINT,
		wCommRate			NUMERIC(18,6) DEFAULT 0,
		wSettleCommission	NUMERIC(18,4) DEFAULT 0
	);

	CREATE TABLE #sEasyBetV3Lst
	(
		RowID				BIGINT,
		wCompNo				INT,
		wRefNo				VARCHAR(20),
		wSessionID			BIGINT,
		wCommRate			NUMERIC(18,6) DEFAULT 0,
		wSettleCommission	NUMERIC(18,4) DEFAULT 0,
		wIsSecretPlay		CHAR(1) DEFAULT 'N'
	);

	CREATE TABLE #sDefSettleInstantCommSet
	(
		wLevel				INT,
		wCompNo				INT, 
		wCageCodeIn			VARCHAR(14), 
		wAgentCodeIn		VARCHAR(14),
		wChipCode			VARCHAR(10), 
		wPlayType			VARCHAR(10), 
		wCurrCode			VARCHAR(3), 
		wCommRate_C			NUMERIC(12,6), 
		wCommRate_S			NUMERIC(12,6), 
		wCommRate_I			NUMERIC(12,6), 
		wCommRate_CI		NUMERIC(12,6), 
		wCommRate_MI		NUMERIC(12,6),
		wDrinkRate_C		NUMERIC(12,6), 
		wDrinkRate_S		NUMERIC(12,6), 
		wDrinkRate_I		NUMERIC(12,6), 
		wDrinkRate_CI		NUMERIC(12,6), 
		wDrinkRate_MI		NUMERIC(12,6), 
		wHaveMthInstant		CHAR(1), 
		wHavePoint			CHAR(1)
	)

	CREATE TABLE #sSettleInstantCommSet
	(
		wLevel				INT,
		wCompNo				INT, 
		wCageCodeIn			VARCHAR(14), 
		wAgentCodeIn		VARCHAR(14),
		wChipCode			VARCHAR(10), 
		wPlayType			VARCHAR(10), 
		wCurrCode			VARCHAR(3), 
		wCommRate_C			NUMERIC(12,6), 
		wCommRate_S			NUMERIC(12,6), 
		wCommRate_I			NUMERIC(12,6), 
		wCommRate_CI		NUMERIC(12,6), 
		wCommRate_MI		NUMERIC(12,6),
		wDrinkRate_C		NUMERIC(12,6), 
		wDrinkRate_S		NUMERIC(12,6), 
		wDrinkRate_I		NUMERIC(12,6), 
		wDrinkRate_CI		NUMERIC(12,6), 
		wDrinkRate_MI		NUMERIC(12,6), 
		wHaveMthInstant		CHAR(1), 
		wHavePoint			CHAR(1)
	)
	
	CREATE TABLE #sBPlaySet (
		wCompNo			INT,
		wAgentRatio		NUMERIC(12,6),
		wCommRate		NUMERIC(12,6),
		wCustType		CHAR(1),
		wChipCode		VARCHAR(10),
		wCurrCode		VARCHAR(3),
		wPlayType		VARCHAR(10),
		wCapitalType	VARCHAR(15),
		wIsOverWrite	CHAR(1)
	)

	CREATE TABLE #sDefAPlayDeductSetting (
		wLocationGrp		VARCHAR(15),
		wDeductComm			INT
	)

	CREATE TABLE #sDefBPlayDeductSetting (
		wLocationGrp		VARCHAR(15),
		wDeductComm			INT
	)

	CREATE TABLE #sInstantTelebetList (
		AdmissionID			BIGINT
	)

	CREATE TABLE #sBplayExcludeSetting (
		wAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sBplayExcludeAgentList (
		wAgentCodeIn		VARCHAR(14)
	)

	-- Get 綜合轉碼地區
	SELECT @sLocationGrpSet = msics.wValue from dbo.mSettleInstantCardSet msics
	WHERE msics.wType = 'ROLLGRP'

	------------------------------------------------------------------------------------------------
	-- Get Comp List
	INSERT INTO #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
	SELECT m.wCompNo, cg.wCageCodeIn, m.wCName, m.wCurrCode, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, m.wLocationGrp
	FROM dbo.mCompany m
	LEFT JOIN (SELECT wCompNo, MIN(wCageCodeIn) AS wCageCodeIn FROM dbo.mCage GROUP BY wCompNo) cg 
		ON m.wCompNo = cg.wCompNo
	WHERE 
		(@pLocationGrp = '' OR wLocationGrp = @pLocationGrp OR (@sLocationGrpSet LIKE '%'+wLocationGrp+'%' AND @sLocationGrpSet LIKE '%'+@pLocationGrp+'%'))
		AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王
		AND m.wStatus = 'A'
	--------------------------------------------------------------------------------------
	/***************************************************
	Step 00 load Different type of Cards Setting from Table mSettleInstantSet
	****************************************************/
	SELECT Top 1 @sCurYearMth = msp.wYear + msp.wMonth 
	FROM eCompShift ec
	INNER JOIN dbo.mSettlePeriod msp
		ON msp.wCompNo = ec.wCompNo
		AND msp.wCageCodeIn = ec.wCageCodeIn
	WHERE 
		ec.wCompNo = @pCompNo 
		AND wComplete = 0
		AND ec.wStartDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	ORDER BY 
		wDate DESC, 
		wShift DESC
	
	SELECT @sHasLastMthEnd = COUNT(*) 
	FROM dbo.eSettleTran s WITH (NOLOCK)
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo= s.wCompNo
	WHERE 
		s.wYearMth = @pYearMth 
		AND s.wSettleLineGrp = @pLineGrp
	
	--- Set Process Type
	if @sHasLastMthEnd > 0
	begin
		set @sProcessType ='MONTH END DONE'				-- 已月結
		set @sRtnStatus = @sProcessType
	END
	ELSE if (@pYearMth < @sCurYearMth)
		set @sProcessType = 'EARLY PAID'				-- 即出上月, 又未月結
	ELSE
		set @sProcessType = 'CURRENT INSTANT PAID'		-- 本月即出
	-------------------------------------------------------------------------------------------------

	-- Get Agent Info
	SELECT @sLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wType = 'AGENT'

	--Get Min Rolling
	SELECT @sMinRolling = wValue FROM dbo.mSettleInstantCardSet WHERE wType = 'MIN_ROLL'
	SELECT @sLocationGrpSet = wValue FROM dbo.mSettleInstantCardSet WHERE wType = 'ROLLGRP'
	-------------------------------------
	-- Get Currency Code AND Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	SELECT @sCurrCode = wCurrCode FROM dbo.mCompany WHERE wCompNo = @pCompNo

	INSERT INTO #sCurrListTmp
	EXEC spq.GetCurrList 'HKD', @sCurrCode, @pYearMth, ''

	SELECT TOP 1 @sGlobalPointFxRate = wFxRate FROM #sCurrListTmp
	------------------------------------------------------------------------------------------------------------------------------------------

	-- Adjust Actual transaction by YearMth
	SELECT TOP 1 @sSettleYearMth = wYear + wMonth FROM dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND @pDate BETWEEN wStartDate AND wEndDate

	IF ISNULL(@sSettleYearMth,'') = ''
	BEGIN
		SET @sRtnStatus ='Missing Settle Period Record for transaction Date: ' + CONVERT(varchar(10), @pDate, 105) + ', CompNo=' + CAST(@pCompNo AS VARCHAR)
	END
	ELSE IF @sSettleYearMth <> @pYearMth
	BEGIN
		SELECT TOP 1 @pDate = wEndDate FROM dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND wYear + wMonth = @pYearMth
		SET @pShift = 3
	END

	-----------------------------------------
	SET @sYear = LEFT(@pYearMth, 4);
	SET @sMonth = SUBSTRING(@pYearMth, 5, 2);
	SET @sYearMth = @pYearMth	
	--------------------------------------------------------------------------------------
	-- 拎佣金率
	-- 拎即出佣金設定 (公司設定)
	INSERT INTO #sDefSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 0, sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
			   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
	FROM dbo.eSettleInstantCommSet sics
	WHERE 
		sics.wSettleType = @pSettleType
		AND sics.wStatus = 'O'
		AND sics.wType = 'D'
		AND sics.wAgentCodeIn = ''
		AND sics.wLineGrp = ''

	-- 更新線組公司Setting
	;WITH cteCompLineSet AS (
		SELECT sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
				   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
		FROM dbo.eSettleInstantCommSet sics
		WHERE 
			sics.wSettleType = @pSettleType
			AND sics.wStatus = 'O'
			AND sics.wType = 'D'
			AND sics.wAgentCodeIn = ''
			AND sics.wLineGrp = @sLineGrp
	)
	UPDATE sdsics
	SET
		sdsics.wCommRate_C = ccls.wCommRate_C,
		sdsics.wCommRate_S = ccls.wCommRate_S,
		sdsics.wCommRate_I = ccls.wCommRate_I,
		sdsics.wCommRate_CI = ccls.wCommRate_CI,
		sdsics.wCommRate_MI = ccls.wCommRate_MI,
		sdsics.wDrinkRate_C = ccls.wDrinkRate_C,
		sdsics.wDrinkRate_S = ccls.wDrinkRate_S,
		sdsics.wDrinkRate_I = ccls.wDrinkRate_I,
		sdsics.wDrinkRate_CI = ccls.wDrinkRate_CI,
		sdsics.wDrinkRate_MI = ccls.wDrinkRate_MI
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN cteCompLineSet ccls
		ON ccls.wCompNo = sdsics.wCompNo
		AND ccls.wCageCodeIn = sdsics.wCageCodeIn
		AND ccls.wChipCode = sdsics.wChipCode
		AND ccls.wCurrCode = sdsics.wCurrCode
		AND ccls.wPlayType = sdsics.wPlayType

	-- 拎連下線即出佣金設定
	;WITH cteAgentLevel AS (
		SELECT 
			ROW_NUMBER() OVER (ORDER by mal.wAgentLevel DESC) AS wSeq, 
			mal.wLvlAgentCodeIn AS wAgentCodeIn 
		FROM dbo.mAgentLevel mal
		WHERE 
			mal.wAgentCodeIn = @pAgentCodeIn
			AND mal.wLvlAgentCodeIn <> mal.wAgentCodeIn
			AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @pYearMth)
			AND mal.wEffectYearMth <= @pYearMth		
	)
	INSERT INTO #sDefSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 99-cal.wSeq, sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
			   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
	FROM dbo.eSettleInstantCommSet sics
	INNER JOIN cteAgentLevel cal
		ON cal.wAgentCodeIn = sics.wAgentCodeIn
	WHERE 
		sics.wSettleType = @pSettleType
		AND sics.wStatus = 'O'
		AND sics.wType = 'D'
		AND sics.wAgentCodeIn <> ''

	-- 拎個人即出設定
	INSERT INTO #sDefSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 99, sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
			   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
	FROM dbo.eSettleInstantCommSet sics	
	WHERE 
		sics.wSettleType = @pSettleType
		AND sics.wStatus = 'O'
		AND sics.wType = 'I'
		AND sics.wAgentCodeIn = @pAgentCodeIn

	-----------------------------------------
	/* 當使用月結佣金設定, Get 月結佣金率 (eg. BX)  */
	
	-- Get 月結佣金率 from eSettleItemSet Table (temp List)
	INSERT INTO #sTmpRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wStatus )
	EXEC [spq].[GetCommRate_Instant] 0, '', @pYearMth, @pAgentCodeIn, @pAgentCodeIn, '', 'Y', 'Y'
	
	-- 越南用IOU佣, update IOU佣金率update去另外4種
	-- 2018-09-03 OP#21671, 越南又改 ... 唔用IOU, 用返A數扣20 !!! 
	-- 2018-09-06 OP#21772, 所有佣金率都跟現金佣金率, 用返越南個位去做Update ***
	;WITH cteCommRate AS (
		SELECT srl.*
		FROM #sTmpRateList srl 
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = srl.wCompNo
		WHERE 
			srl.wRollTypeCode = 'C'
	)	
	UPDATE srl 
	SET 
		srl.wCommRate = cri.wCommRate,
		srl.wDrinkRate = cri.wDrinkRate,
		srl.wStatus = cri.wStatus
	FROM #sTmpRateList srl
	INNER JOIN cteCommRate cri
		ON cri.wCompNo = srl.wCompNo
		AND cri.wCageCodeIn = srl.wCageCodeIn
		AND cri.wPlayType = srl.wPlayType
		AND cri.wChipCode = srl.wChipCode
		AND cri.wCurrCode = srl.wCurrCode
		AND cri.wAgentCodeIn = srl.wAgentCodeIn
		AND cri.wLvlAgentCodeIn = srl.wLvlAgentCodeIn
	WHERE 
		srl.wRollTypeCode <> 'C'

	-- Clear Setting WHEN status = 'O', 令可以自動拎返公司Setting
	DELETE #sTmpRateList WHERE wStatus = 'O'

	-- insert into RateList base on @pLocationGrp (只 insert 相關 CompNo 的月結佣金率) (eg. wCommRate 200, wDrinkRate 5)
	-- 2017-11-16 OP#14310 馬尼拉地區即出不用給食津部分
	INSERT INTO #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate )
	SELECT strl.wCompNo, strl.wCageCodeIn, strl.wRollTypeCode, strl.wPlayType, strl.wChipCode, strl.wCurrCode,
			strl.wAgentCodeIn, strl.wLvlAgentCodeIn, strl.wCommRate, CASE WHEN slcl.wLocationGrp = 'philip02' THEN 0 ELSE strl.wDrinkRate END AS wDrinkRate
	FROM #sTmpRateList strl
	INNER JOIN #sLocCompList slcl
		ON slcl.wCompNo = strl.wCompNo
		AND slcl.wCageCodeIn = strl.wCageCodeIn

	-- 正常A數如果唔比積分, 要比gei wCommRate = 月結 CommRate + 月結 DrinkRate (205 = 200 + 5) [5積分轉為佣金]
	;WITH cteRollCombo AS (
		SELECT 
			DISTINCT
			mrc.wLocationGrp, 
			mrc.wChipCode, 
			mrc.wPlayType, 	
			mrc.wCurrCode
		FROM dbo.mRollCombo mrc
		WHERE 
			mrc.wShowType IN ('', 'E', 'BX')
	)
	INSERT INTO #sDefSettleInstantCommSet
				( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
					wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
					wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 1, 
		srl.wCompNo, 
		srl.wCageCodeIn, 	
		srl.wAgentCodeIn,
		mrc.wChipCode, 
		mrc.wPlayType, 	
		mrc.wCurrCode,
		SUM(CASE WHEN srl.wRollTypeCode = 'C' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000, 
		SUM(CASE WHEN srl.wRollTypeCode = 'S' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000,
		SUM(CASE WHEN srl.wRollTypeCode = 'I' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000,
		SUM(CASE WHEN srl.wRollTypeCode = 'CI' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000,
		SUM(CASE WHEN srl.wRollTypeCode = 'MI' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000,
		0, 0, 0, 0, 0, 'N', 'N'
	FROM #sRateList srl
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = srl.wCompNo
	INNER JOIN cteRollCombo mrc
		ON mrc.wLocationGrp = mc.wLocationGrp
	WHERE 
		((mc.wLocationGrp NOT IN ('kor01', 'aust01') 
		AND srl.wChipCode = mrc.wChipCode
		AND srl.wCurrCode = mrc.wCurrCode
		AND srl.wPlayType = mrc.wPlayType)
		OR mc.wLocationGrp IN ('kor01', 'aust01'))
	GROUP BY
		srl.wCompNo, 
		srl.wCageCodeIn, 
		srl.wAgentCodeIn,
		mrc.wChipCode, 
		mrc.wPlayType, 	
		mrc.wCurrCode

	-- 因為即出, 所以A數 月結佣金 (上面已將5積分轉為佣金), 必須扣 20 (即 205-20 = 185)
	-- OP#13556 更改馬尼拉地區即出設定 (之前只有 PHP), 馬尼拉地區即出佣金率跟月結佣金一樣 (包括卡卡灣)
	-- OP#20118 澳洲更改扣15
	-- 2018-07-11 因越南用IOU佣, 所以唔洗扣
	-- 2018-09-03 OP#21671, 越南又改 ... 唔用IOU, 用返A數扣20 !!! 
	DECLARE @sDeductComm		INT = 20;

	INSERT INTO #sDefAPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'aust01', 15
	--INSERT INTO #sDefAPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'philip01', 0 -- 已合併到philip02
	INSERT INTO #sDefAPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'philip02', 0
	--INSERT INTO #sDefAPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'viet01', 0


	UPDATE sdsics SET		
		sdsics.wCommRate_C = sdsics.wCommRate_C - CASE WHEN sdsics.wCommRate_C = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END, 
		sdsics.wCommRate_S = sdsics.wCommRate_S - CASE WHEN sdsics.wCommRate_S = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END, 
		sdsics.wCommRate_I = sdsics.wCommRate_I - CASE WHEN sdsics.wCommRate_I = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END, 
		sdsics.wCommRate_CI = sdsics.wCommRate_CI - CASE WHEN sdsics.wCommRate_CI = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END,
		sdsics.wCommRate_MI = sdsics.wCommRate_MI - CASE WHEN sdsics.wCommRate_MI = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = sdsics.wCompNo
	LEFT JOIN #sDefAPlayDeductSetting sdapds
		ON sdapds.wLocationGrp = mc.wLocationGrp
	WHERE sdsics.wLevel = 1

	-- 如果A數設定係扣減後大過公司預設, 就用返公司預設 (A數設定未確定的話, 會唔拎, 用返公司預設)
	-- 馬尼拉地區唔洗對公司預設, 直接用A數佣金率
	;WITH cteCompDef AS (
		SELECT 
			sdsics.wLevel, sdsics.wCompNo, sdsics.wCageCodeIn, sdsics.wAgentCodeIn, sdsics.wChipCode, sdsics.wPlayType,
			sdsics.wCurrCode, sdsics.wCommRate_C, sdsics.wCommRate_S, sdsics.wCommRate_I, sdsics.wCommRate_CI,
			sdsics.wCommRate_MI, sdsics.wDrinkRate_C, sdsics.wDrinkRate_S, sdsics.wDrinkRate_I, sdsics.wDrinkRate_CI,
			sdsics.wDrinkRate_MI, sdsics.wHaveMthInstant, sdsics.wHavePoint 
		FROM #sDefSettleInstantCommSet sdsics
		WHERE sdsics.wLevel = 0
	)
	UPDATE sdsics SET		
		sdsics.wCommRate_C = CASE WHEN  (sdsics.wCommRate_C > ccd.wCommRate_C	AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_C ELSE sdsics.wCommRate_C END,
		sdsics.wCommRate_S = CASE WHEN  (sdsics.wCommRate_S > ccd.wCommRate_S	AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_S ELSE sdsics.wCommRate_S END, 
		sdsics.wCommRate_I = CASE WHEN  (sdsics.wCommRate_I > ccd.wCommRate_I	AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_I ELSE sdsics.wCommRate_I END, 
		sdsics.wCommRate_CI = CASE WHEN (sdsics.wCommRate_CI > ccd.wCommRate_CI AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_CI ELSE sdsics.wCommRate_CI END,
		sdsics.wCommRate_MI = CASE WHEN (sdsics.wCommRate_MI > ccd.wCommRate_MI AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_MI ELSE sdsics.wCommRate_MI END
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = sdsics.wCompNo
	INNER JOIN cteCompDef ccd
		ON ccd.wCompNo = sdsics.wCompNo
		AND ccd.wCageCodeIn = sdsics.wCageCodeIn
		AND ccd.wCurrCode = sdsics.wCurrCode
		AND ccd.wChipCode = sdsics.wChipCode
		AND ccd.wPlayType = sdsics.wPlayType
	WHERE 
		sdsics.wLevel = 1

	-- 拎最大level既Setting, 99 = 個人, 0 = 公司預訂, 1 = A數佣金設定表, 2 - 98 = 連下線設定 
	;WITH cteMaxLevel AS (
		SELECT 
			MAX(sdsics.wLevel) AS wLevel,
			sdsics.wCompNo,
			sdsics.wCageCodeIn,
			sdsics.wChipCode,
			sdsics.wCurrCode,
			sdsics.wPlayType
		FROM #sDefSettleInstantCommSet sdsics
		GROUP BY
			sdsics.wCompNo,
			sdsics.wCageCodeIn,
			sdsics.wChipCode,
			sdsics.wCurrCode,
			sdsics.wPlayType
	)
	INSERT INTO #sSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT DISTINCT
		sdsics.wLevel, sdsics.wCompNo, sdsics.wCageCodeIn, sdsics.wAgentCodeIn, sdsics.wChipCode, sdsics.wPlayType,
		sdsics.wCurrCode, sdsics.wCommRate_C, sdsics.wCommRate_S, sdsics.wCommRate_I, sdsics.wCommRate_CI,
		sdsics.wCommRate_MI, sdsics.wDrinkRate_C, sdsics.wDrinkRate_S, sdsics.wDrinkRate_I, sdsics.wDrinkRate_CI,
		sdsics.wDrinkRate_MI, sdsics.wHaveMthInstant, sdsics.wHavePoint 
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN cteMaxLevel cml
		ON cml.wCompNo = sdsics.wCompNo
		AND cml.wCageCodeIn = sdsics.wCageCodeIn
		AND cml.wChipCode = sdsics.wChipCode
		AND cml.wCurrCode = sdsics.wCurrCode
		AND cml.wPlayType = sdsics.wPlayType
		AND cml.wLevel = sdsics.wLevel


	-- Check Agent Comm Rate
	-- SELECT * FROM #sSettleInstantCommSet

	-- 開始拎轉碼數
	-- 2019-05-27 加入Checking, E城未sync晒Rolling數既唔做得即出
	;WITH cteAdmissionID AS (
		SELECT trt.AdmissionID,
			SUM(ertd.wRolling) AS wCurRolling
		FROM SUNERP.dbo.TelebetTran tt
		INNER JOIN SUNERP.dbo.TelebetRollTran trt
			ON trt.AdmissionID = tt.AdmissionID
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.wGuid = trt.UUID
				AND tt.AgentCodeIn = ertd.wAgentCodeIn
		WHERE tt.SysStatus = 'C'
			AND ertd.wAgentCodeIn = @pAgentCodeIn
		GROUP BY trt.AdmissionID
	)
	INSERT INTO #sInstantTelebetList ( AdmissionID )
	SELECT ca.AdmissionID
	FROM cteAdmissionID ca
	INNER JOIN SUNERP.dbo.TelebetGameHistBal tghb
		ON tghb.AdmissionID = ca.AdmissionID
	WHERE ca.wCurRolling = tghb.RollingAmt

	-- For e城
	SET @sDeductComm = 20;
	INSERT INTO #sDefBPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'aust01', 15
	--INSERT INTO #sDefBPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'philip01', 0 -- 已合併到philip02
	INSERT INTO #sDefBPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'philip02', 0
	--INSERT INTO #sDefBPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'viet01', 0

	--------------------------------------------------------------------------------------
	-- Get 好E投 B Play List (舊Flow, up to ShowType E, BE 出現為止) ***** 舊舊舊Flow
	INSERT INTO #sEasyBetBPlayLst ( RowID, wCompNo, wRefNo, wSessionID, wCommRate, wSettleCommission )		
	SELECT
		DISTINCT 
		bps.RowID, bps.wCompNo, bps.wRefNo, ett.wSessionID, bps.wCommRate*100, bps.wSettleCommission
	FROM eBPlayTranSettle bps
	INNER JOIN dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = bps.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd
		ON ebptd.wBPlayTranRID = ebpt.RowID
		AND ebptd.wSeqNo = 1
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wBPlayRefNo = bps.wRefNo
	INNER JOIN dbo.eTelebetTran ett
		ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN #sInstantTelebetList sitl
		ON sitl.AdmissionID = ett.wSessionID
	Where 
		bps.wRollTranYearMth = @sYear + @sMonth
		AND ISNULL(bps.wSettleInstantTranNo,'') = ''
		AND bps.wType = 'MTHCOMM_EB'
		AND (ebpt.wAgentCodeIn = @pAgentCodeIn)
		AND (@pSettleType = 'MI' OR ISNULL(ebptd.wCapitalType,'') IN ('C','CM', 'CC'))

	INSERT INTO #sRollList
			( wCompNo, wAgentCodeIn, wRollTypeCode, wRefNo, wChipCode, wCurr, wSettleCurrCode, wCardCode,
				wRolling, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )		
	SELECT 
		ert.wCompNo, ebpts.wBPlayAgentCodeIn, ertr.wRollTypeCode, '', ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
		SUM(ISNULL(ertr.wRollRatio, 0)), sebbpl.wCommRate, sebbpl.wSettleCommission, ert.wShowType, ert.wPlayType, MAX(ertd.wFxRateChip)
	FROM #sEasyBetBPlayLst sebbpl
	INNER JOIN dbo.eBPlayTranSettle ebpts
		ON ebpts.RowID = sebbpl.RowID
	INNER JOIN dbo.eRollTran ert
		ON ert.wTelbSessionID = sebbpl.wSessionID
		AND ert.wCompNo = sebbpl.wCompNo
	INNER JOIN dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertr 
		ON ertd.RowID = ertr.wReferRID
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo= ert.wCompNo
	Where 
		((ISNULL(ert.wShowType, '') IN ('B') AND sebbpl.wSettleCommission <> 0) OR ISNULL(ert.wShowType, '') = 'BX')
		AND (@pSettleType = 'MI' OR ertr.wRollTypeCode IN ('C', 'MI'))
		AND ISNULL(ert.wProgramCentreRID, 0) = 0
	GROUP BY
		ert.wCompNo, ebpts.wBPlayAgentCodeIn, ertr.wRollTypeCode, ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
		sebbpl.wCommRate, sebbpl.wSettleCommission, ert.wShowType, ert.wPlayType
	Having SUM(ISNULL(ertr.wRollRatio,0)) <> 0


	-- E城 B單Flow
	INSERT INTO #sEasyBetV3Lst ( RowID, wCompNo, wRefNo, wSessionID, wCommRate, wSettleCommission, wIsSecretPlay )		
	SELECT
	DISTINCT 
		bps.RowID, ebpt.wCompNo, ebpt.wRefNo, ttpti.AdmissionID, bps.wCommRate * 100, bps.wSettleCommission, CASE WHEN ebpta.wRatio = 0 THEN 'Y' ELSE 'N' END
	FROM eBPlayTranSettle bps
	INNER JOIN dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = bps.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd
		ON ebptd.wBPlayTranRID = ebpt.RowID
		AND ebptd.wSeqNo = 1
	INNER JOIN dbo.eBPlayTranAgent ebpta
		ON ebpta.wAgentCodeIn = ebpt.wAgentCodeIn
		AND ebpta.wBPlayTranRID = ebpt.RowID
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti
		ON ttpti.PlayType = 'BPLAY'
		AND ttpti.RefNo = bps.wRefNo
	INNER JOIN #sLocCompList slcl
		ON slcl.wCompNo = ebpt.wCompNo
		AND slcl.wCageCodeIn = ebpt.wCageCodeIn
	INNER JOIN #sInstantTelebetList sitl
		ON sitl.AdmissionID = ttpti.AdmissionID
	Where 
		bps.wRollTranYearMth = @sYear + @sMonth
		AND ISNULL(bps.wSettleInstantTranNo,'') = ''
		AND bps.wType = 'MTHCOMM'
		AND (ebpt.wAgentCodeIn = @pAgentCodeIn)
		AND (@pSettleType = 'MI' OR ebptd.wCapitalType IN ('C','CM', 'CC'))
		AND ttpti.AdmissionID NOT IN (		
			3151759,
			3154833,
			3155926,
			3155050,
			3157166,
			3156983,
			3153455,
			3158474
		)

	--UPDATE sebvl SET		
	--	sebvl.wCommRate = sebvl.wCommRate - CASE WHEN sebvl.wCommRate = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END
	--FROM #sEasyBetV3Lst sebvl
	--INNER JOIN dbo.mCompany mc
	--	ON mc.wCompNo = sebvl.wCompNo
	--LEFT JOIN #sDefAPlayDeductSetting sdapds
	--	ON sdapds.wLocationGrp = mc.wLocationGrp


	INSERT INTO #sRollList
			( wCompNo, wAgentCodeIn, wRollTypeCode, wRefNo, wChipCode, wCurr, wSettleCurrCode, wCardCode,
				wRolling, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )		
	SELECT 
		ert.wCompNo, ebpts.wBPlayAgentCodeIn, ertr.wRollTypeCode, sebbpl.wRefNo, ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
		SUM(ISNULL(ertr.wRollRatio, 0)), sebbpl.wCommRate - CASE WHEN sebbpl.wCommRate = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END, 
		sebbpl.wSettleCommission, ert.wShowType + CASE WHEN sebbpl.wIsSecretPlay = 'Y' THEN 'X' ELSE '' END, 
		ert.wPlayType, MAX(ertd.wFxRateChip)
	FROM #sEasyBetV3Lst sebbpl
	INNER JOIN dbo.eBPlayTranSettle ebpts
		ON ebpts.RowID = sebbpl.RowID
	INNER JOIN dbo.eRollTran ert
		ON ert.wTelbSessionID = sebbpl.wSessionID
		AND sebbpl.wRefNo = ert.wRefNoBPlay
	INNER JOIN dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertr 
		ON ertd.RowID = ertr.wReferRID
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo= ert.wCompNo
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ert.wCompNo
	LEFT JOIN #sDefAPlayDeductSetting sdapds
		ON sdapds.wLocationGrp = mc.wLocationGrp
	Where 		
		ISNULL(ert.wShowType, '') = 'BE'
		AND (@pSettleType = 'MI' OR ertr.wRollTypeCode IN ('C', 'MI'))
		AND ISNULL(ert.wProgramCentreRID, 0) = 0
	GROUP BY
		ert.wCompNo, ebpts.wBPlayAgentCodeIn, ertr.wRollTypeCode, sebbpl.wRefNo, ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
		sebbpl.wCommRate - CASE WHEN sebbpl.wCommRate = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END, sebbpl.wSettleCommission, ert.wShowType, ert.wPlayType, sebbpl.wIsSecretPlay
	Having SUM(ISNULL(ertr.wRollRatio,0)) <> 0


	-- Get 好E投 B Play List (新Flow)
	;WITH cteTempEasyBetNewFlowLst AS (
		SELECT e.wCompNo, e.wCageCodeIn, e.wSessionID, e.wYearMth, e.wAgentCodeIn, e.wSettleCurrCode, e.wCommRate, e.wSettleCommission
		FROM eTelebetTranSettle e
		INNER JOIN #sInstantTelebetList sitl
			ON sitl.AdmissionID = e.wSessionID
		WHERE 
			e.wAgentCodeIn = @pAgentCodeIn
			AND e.wYearMth = @sYear + @sMonth
			AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
			AND ISNULL(e.wSettleInstantTranNo, '') = ''
			AND (@pSettleType = 'MI' OR e.wRollTypeCode IN ('C', 'MI'))
			AND e.wRollingAmt <> 0

		UNION ALL
        
		SELECT 
			tts.CompNo AS wCompNo, 
			tts.CageCodeIn AS wCageCodeIn, 
			tts.AdmissionID AS wSessionID, 
			tts.YearMth AS wYearMth, 
			tts.AgentCodeIn AS wAgentCodeIn, 
			tts.SettleCurrCode AS wSettleCurrCode, 
			tts.CommRate AS wCommRate, 
			tts.SettleCommission AS wSettleCommission
		FROM SUNERP.dbo.TelebetTranSettle tts
		INNER JOIN #sInstantTelebetList sitl
			ON sitl.AdmissionID = tts.AdmissionID
		WHERE 
			tts.AgentCodeIn = @pAgentCodeIn
			AND tts.YearMth = @sYear + @sMonth
			AND tts.RecType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
			AND ISNULL(tts.SettleInstantTranNo, '') = ''
			AND (@pSettleType = 'MI' OR tts.RollTypeCode IN ('C', 'MI'))
			AND tts.RollingAmt > 0
	), cteEasyBetNewFlowLst AS (
		SELECT 
			ct.wCompNo,
            ct.wCageCodeIn,
            ct.wSessionID,
            ct.wYearMth,
            ct.wAgentCodeIn,
            ct.wSettleCurrCode,
            (ct.wCommRate * 10000) - CASE WHEN ct.wCommRate = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END AS wCommRate,
            ct.wSettleCommission 
		FROM cteTempEasyBetNewFlowLst ct
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = ct.wCompNo
		LEFT JOIN #sDefAPlayDeductSetting sdapds
			ON sdapds.wLocationGrp = mc.wLocationGrp
	)
	INSERT INTO #sRollList
			( wCompNo, wAgentCodeIn, wRollTypeCode, wRefNo, wChipCode, wCurr, wSettleCurrCode, wCardCode,
				wRolling, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )		
	SELECT 
		ert.wCompNo, ceb.wAgentCodeIn, ertr.wRollTypeCode, '', ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
		SUM(ISNULL(ertr.wRollRatio, 0)), ceb.wCommRate, (SUM(ISNULL(ertr.wRollRatio, 0)) * ceb.wCommRate) / 10000, ert.wShowType, ert.wPlayType, MAX(ertd.wFxRateChip)
	FROM cteEasyBetNewFlowLst ceb
	INNER JOIN dbo.eRollTran ert
		ON ert.wTelbSessionID = ceb.wSessionID
		AND ert.wCompNo = ceb.wCompNo
		AND ert.wCageCodeIn = ceb.wCageCodeIn
		AND ert.wAgentCodeIn = ceb.wAgentCodeIn
	INNER JOIN dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertr 
		ON ertd.RowID = ertr.wReferRID
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo= ert.wCompNo
	WHERE 
		(ISNULL(ert.wShowType,'') = 'BE' AND ceb.wSettleCommission <> 0)
		AND (@pSettleType = 'MI' OR ertr.wRollTypeCode IN ('C', 'MI'))
		AND ertr.wRollRatio <> 0
		AND ertd.wYear + ertd.wMonth = @pYearMth
		AND ISNULL(ert.wProgramCentreRID, 0) = 0
	GROUP BY
		ert.wCompNo, ceb.wAgentCodeIn, ertr.wRollTypeCode, ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
		ceb.wCommRate, ceb.wSettleCommission, ert.wShowType, ert.wPlayType

	-- A Play Only
	;WITH cteRolling AS (
		SELECT 
			rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, 
			t.wChipCode, t.wCurrCode AS wCurr,
			rd.wSettleCurrCode, t.wCardCode,
			SUM(ISNULL(rr.wRollRatio, 0)) AS wRoll, 
			0 AS wCommRate, 0 AS wComm, t.wShowType, ISNULL(t.wPlayType, '') AS wPlayType,
			MAX(rd.wFxRateChip) AS wFxRateChip
		FROM dbo.eRollTranDtl rd WITH (NOLOCK)
		INNER JOIN dbo.eRollTran ert
			ON ert.wTranNo = rd.wTranNo
		INNER JOIN #sLocCompList c 
			ON c.wCompNo = rd.wCompNo
		LEFT JOIN dbo.eRollTran t WITH (NOLOCK) 
			ON t.wTranNo = rd.wTranNo
		LEFT JOIN dbo.eRollTranDtlRatio rr WITH (NOLOCK) 
			ON rr.wReferRID = rd.RowID
		LEFT JOIN #sInstantTelebetList sitl
			ON sitl.AdmissionID = t.wTelbSessionID
		WHERE 
			rd.wYear = @sYear 
			AND rd.wMonth = @sMonth
			AND t.wAgentCodeIn = @pAgentCodeIn
			AND (@pSettleType = 'MI' OR rr.wRollTypeCode IN ('C', 'MI'))
			-- 不包括海外 團 轉碼數
			AND rd.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM dbo.eRollTranDtlForeign)
			AND ISNULL(t.wShowType,'') IN ('', 'E')  -- A Play only
			AND rd.wCompNo IN (SELECT wCompNo FROM #sLocCompList)
			AND (ISNULL(t.wTelbSessionID, 0) = 0 OR sitl.AdmissionID IS NOT NULL)
			AND ISNULL(t.wProgramCentreRID, 0) = 0
			AND ert.wIsCheckOutSettle = 'N'
		GROUP BY 
			rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, t.wCurrCode, rd.wSettleCurrCode,
			t.wCardCode, t.wChipCode, t.wPlayType, t.wShowType
		HAVING SUM(ISNULL(rr.wRollRatio,0)) <> 0
	),
	cteSettleTran AS (
		SELECT 
			wAgentCodeIn 
		FROM dbo.eSettleTran WITH (NOLOCK)
		WHERE 
			wAgentCodeIn = @pAgentCodeIn 
			AND wYearMth = @sYearMth 
			AND wSettleType='M'
	)
	INSERT INTO #sRollList ( wCompNo, wAgentCodeIn, wRollTypeCode, wRefNo, wChipCode, wCurr, wSettleCurrCode, wCardCode, wRolling, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )		
	SELECT rd.wCompNo, rd.wAgentCodeIn, rd.wRollTypeCode, '', rd.wChipCode, rd.wCurr, rd.wSettleCurrCode,
			rd.wCardCode, rd.wRoll, rd.wCommRate, rd.wComm, rd.wShowType, wPlayType, rd.wFxRateChip
	FROM cteRolling rd 
	LEFT JOIN cteSettleTran st WITH (NOLOCK) 
		ON st.wAgentCodein = rd.wAgentCodeIn
	WHERE 
		st.wAgentCodeIn IS NULL -- Test skip Month END Checking

	-- OP#17764
	/*
		澳洲 aust01						: 非全佔扣15
		柬埔寨 camb01					: 非全佔扣20
		韓國 kor01						: 非全佔扣20
		澳門 mac01						: 非全佔扣20
		馬尼拉 philip01, philip02		: 唔扣
		X越南 viet01						: 直接用IOU佣 ***
		越南 viet01 (2018-09-03)			: 非全佔扣20 (OP#21671)
	
	*/

	INSERT INTO #sBplayExcludeSetting
	(
	    wAgentCodeIn
	)
	VALUES
	('8500023063'),
	('9500057248'),
	('9500031108'),
	('9500026263')

	INSERT INTO #sBplayExcludeAgentList
	(
	    wAgentCodeIn
	)	
	SELECT mal.wAgentCodeIn
	FROM dbo.mAgentLevel mal
	INNER JOIN #sBplayExcludeSetting sbes
		ON sbes.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE 
		mal.wExpireYearMth = ''

	-- 2018-09-03 因OP#21671 ... 唔用了
	--INSERT INTO #sBPlaySet ( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType, wCapitalType, wIsOverWrite )		
	--SELECT 
	--	mbps.wCompNo,
	--	mbps.wAgentRatio,
	--	mbps.wCommRate,
	--	mbps.wCustType,
	--	mbps.wChipCode,
	--	mbps.wCurrCode,
	--	mbps.wPlayType,
	--	'' AS wCapitalType,
	--	'Y' AS wIsOverWrite
	--FROM dbo.mBPlaySet mbps
	--INNER JOIN dbo.mCompany mc
	--	ON mc.wCompNo = mbps.wCompNo
	--WHERE 
	--	mc.wLocationGrp = 'viet01' -- 越南
	--	AND mbps.wExpireDate IS NULL
	--	AND mbps.wCapitalType = 'I'

	INSERT INTO #sBPlaySet ( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType, wCapitalType, wIsOverWrite )		
	SELECT 
		mbps.wCompNo,
		mbps.wAgentRatio,
		-0.20 AS wCommRate,
		mbps.wCustType,
		CASE WHEN mc.wLocationGrp IN ('mac01', 'kor01') THEN '' ELSE mbps.wChipCode END AS wChipCode,
		CASE WHEN mc.wLocationGrp IN ('mac01', 'kor01') THEN '' ELSE mbps.wCurrCode END AS wCurrCode,
		CASE WHEN mc.wLocationGrp IN ('mac01', 'kor01') THEN 'ALL' ELSE mbps.wPlayType END AS wPlayType,
		mbps.wCapitalType,
		'N' AS wIsOverWrite
	FROM dbo.mBPlaySet mbps
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = mbps.wCompNo
	WHERE 
		mc.wLocationGrp IN ('mac01', 'kor01', 'camb01', 'viet01') -- 澳門, 韓國, 柬埔寨
		AND mbps.wExpireDate IS NULL
		AND (@pSettleType = 'MI' OR mbps.wCapitalType IN ('C', 'CM', 'CC'))
		AND mbps.wCommRate > 0
		AND mbps.wYearMth = @pYearMth;  --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾

	INSERT INTO #sBPlaySet ( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType, wCapitalType, wIsOverWrite )		
	SELECT 
		mbps.wCompNo,
		mbps.wAgentRatio,
		-0.15 AS wCommRate,
		mbps.wCustType,
		'' AS wChipCode,
		'' AS wCurrCode,
		'ALL' AS wPlayType,
		mbps.wCapitalType,
		'N' AS wIsOverWrite
	FROM dbo.mBPlaySet mbps
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = mbps.wCompNo
	WHERE 
		mc.wLocationGrp = 'aust01' -- 澳洲
		AND mbps.wExpireDate IS NULL
		AND (@pSettleType = 'MI' OR mbps.wCapitalType IN ('C', 'CM', 'CC'))
		AND mbps.wCommRate > 0
		AND mbps.wYearMth = @pYearMth;  --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾


	INSERT INTO #sBPlaySet ( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType, wCapitalType, wIsOverWrite )		
	SELECT 
		mbps.wCompNo,
		mbps.wAgentRatio,
		0 AS wCommRate,
		mbps.wCustType,
		mbps.wChipCode,
		mbps.wCurrCode,
		mbps.wPlayType,
		mbps.wCapitalType,
		'N' AS wIsOverWrite
	FROM dbo.mBPlaySet mbps
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = mbps.wCompNo
	WHERE 
		mc.wLocationGrp IN ('philip01', 'philip02') -- 澳門, 韓國, 柬埔寨
		AND mbps.wExpireDate IS NULL
		AND (@pSettleType = 'MI' OR mbps.wCapitalType IN ('C', 'CM', 'CC'))
		AND mbps.wCommRate > 0
		AND mbps.wYearMth = @pYearMth;  --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾
	
	IF (SELECT COUNT(1) FROM #sBplayExcludeAgentList sbeal WHERE sbeal.wAgentCodeIn = @pAgentCodeIn) > 0 
	BEGIN
		UPDATE sbps SET sbps.wCommRate = 0
		FROM #sBPlaySet sbps
		WHERE sbps.wCommRate <> 0
	END

	-- B Play / BX 偷食
	;WITH cteBPlayComm AS (
		SELECT 
			bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn AS wAgentCodeIn, 'C' AS wRollTypeCode,
			bps.wRefNo, ISNULL(rt.wPlayType,'') AS wPlayType, rt.wChipCode, bps.wSettleCurrCode AS wCurr, ebpt.wSourceCurrCode AS wSettleCurrCode, rd.wFxRateChip,			
			CASE WHEN ISNULL(sbps.wIsOverWrite, 'N') = 'Y' THEN ISNULL(sbps.wCommRate, bps.wCommRate) ELSE bps.wCommRate + ISNULL(sbps.wCommRate, 0) END /100 AS wCommRate, 
			SUM(ISNULL(bps.wSettleCommission,0)) AS wComm, 
			ISNULL(rt.wShowType, '') AS wShowType, bpd.wBPlayTranRID, ISNULL(rt.wCardCode,'') AS wCardCode,
			rt.wTranNo
		FROM dbo.eBPlayTranSettle bps
		INNER JOIN dbo.eRollTranDtlBPlay rbp 
			ON rbp.wBPlayTranRefNo = bps.wRefNo
		INNER JOIN dbo.eBPlayTranDtl bpd 
			ON bpd.RowID = rbp.wBPlayTranDtlRID
		INNER JOIN dbo.eBPlayTran ebpt 
			ON ebpt.wRefNo = bps.wRefNo
		INNER JOIN dbo.eBPlayTranAgent ebpta 
			ON ebpta.wAgentCodeIn = bpd.wAgentCodeIn 
			AND ebpta.wBPlayTranRID = bpd.wBPlayTranRID
		INNER JOIN dbo.eRollTranDtl rd 
			ON rd.wTranNo = rbp.wTranNo
		INNER JOIN dbo.eRollTran rt 
			ON rt.wTranNo = rd.wTranNo
		INNER JOIN #sLocCompList lc 
			ON lc.wCompNo= rt.wCompNo 
		LEFT JOIN dbo.mAgent m 
			ON m.wAgentCodeIn = bps.wBPlayAgentCodeIn
		LEFT JOIN #sEasyBetBPlayLst sebbpl 
			ON sebbpl.wRefNo = bps.wRefNo
		LEFT JOIN #sBPlaySet sbps 
			ON sbps.wCompNo = bpd.wCompNo 
			AND (sbps.wChipCode = bpd.wChipCode OR sbps.wChipCode = '')
			AND (sbps.wCurrCode = ebpt.wCurrCode OR sbps.wCurrCode = '')
			AND (sbps.wPlayType = bpd.wPlayType OR sbps.wPlayType = 'ALL')
			AND sbps.wCustType = bpd.wCustType
			AND sbps.wAgentRatio = ebpta.wRatio
			AND (sbps.wCapitalType = bpd.wCapitalType OR sbps.wCapitalType = '')
		WHERE 
			bps.wRollTranYearMth = @sYear + @sMonth
			AND ISNULL(bps.wSettleInstantTranNo,'') = ''
			AND bps.wType = 'MTHCOMM'
			AND ((ISNULL(rt.wShowType,'') IN ('B') AND bps.wSettleCommission<>0) OR ISNULL(rt.wShowType,'') = 'BX')
			AND ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
			AND (@pSettleType = 'MI' OR ISNULL(bpd.wCapitalType,'') IN ('C','CM', 'CC'))
			AND sebbpl.wRefNo IS NULL
			AND ISNULL(rt.wProgramCentreRID, 0) = 0
		GROUP BY 
			bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn, bps.wRefNo,
			rt.wChipCode, ISNULL(rt.wPlayType,'') , bps.wSettleCurrCode, ebpt.wSourceCurrCode, rd.wFxRateChip, bps.wCommRate, 
			ISNULL(rt.wShowType, ''), bpd.wBPlayTranRID, ISNULL(rt.wCardCode,''),
			rt.wTranNo, sbps.wCommRate, sbps.wIsOverWrite
	)
	INSERT INTO #sRollList (wCompNo, wAgentCodeIn, wRollTypeCode, wRefNo, wPlayType, wChipCode, wCurr, wSettleCurrCode, wCardCode, wRolling, wCommRate, wComm, wShowType, wFxRateChip)
	SELECT 
		bpc.wCompNo, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wRefNo, wPlayType, wChipCode, bpc.wCurr, bpc.wSettleCurrCode, bpc.wCardCode,
		SUM(ISNULL(ertr.wRollRatio,0)) AS wRollingRollTranDtl, (CASE WHEN bpc.wShowType IN ('B') THEN bpc.wCommRate * 10000 ELSE 0 END) AS wCommRate,
		0 AS wComm, bpc.wShowType, MAX(ertd.wFxRateChip) AS wFxRateChip
	FROM cteBPlayComm bpc
	INNER JOIN eBPlayTran bp 
		ON bp.RowID = bpc.wBPlayTranRID
	INNER JOIN dbo.eRollTranDtl ertd 
		ON bpc.wTranNo = ertd.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertr 
		ON ertd.RowID = ertr.wReferRID
	WHERE
		(@pSettleType = 'MI' OR ertr.wRollTypeCode IN ('C', 'MI'))
		AND ertr.wRollRatio != 0
		AND ((bpc.wShowType = 'BX' AND bpc.wCompNo = 55) OR bpc.wCompNo != 55) -- OP#40651 越南會安場館B數即出功能封鎖
	GROUP BY 
		bpc.wCompNo, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wRefNo, wPlayType, wChipCode, bpc.wCurr, bpc.wSettleCurrCode, bpc.wCardCode,
		bpc.wCommRate, bpc.wComm, bpc.wShowType

	-- B數偷食即出再即出既轉碼數
	;WITH cteRoll_BXX AS (
		SELECT 
			rd.wCompNo, 
			t.wAgentCodeIn, 
			rr.wRollTypeCode, 
			t.wChipCode,
			t.wCurrCode AS wCurr,
			rd.wSettleCurrCode,
			t.wCardCode,
			SUM(ISNULL(rr.wRollRatio,0)) AS wRoll,
			0 AS wCommRate, 
			0 AS wComm, 
			t.wShowType, 
			ISNULL(t.wPlayType,'') AS wPlayType,
			MAX(rd.wFxRateChip) AS wFxRateChip,
			rd.wSettleInstantRefNo AS wRefNo
		FROM dbo.eRollTranDtl rd WITH (NOLOCK)
		INNER JOIN #sLocCompList c 
			ON c.wCompNo = rd.wCompNo
		LEFT JOIN dbo.eRollTran t WITH (NOLOCK) 
			ON t.wTranNo = rd.wTranNo
		LEFT JOIN dbo.eRollTranDtlRatio rr WITH (NOLOCK) 
			ON rr.wReferRID = rd.RowID		
		WHERE 
			rd.wYear = @sYear 
			AND rd.wMonth = @sMonth
			AND t.wAgentCodeIn = @pAgentCodeIn
			AND (@pSettleType = 'MI' OR rr.wRollTypeCode IN ('C', 'MI'))		
			AND ISNULL(t.wShowType,'') = 'BX'
			AND t.wRefNoBPlay = ''
			AND rd.wCompNo IN (SELECT wCompNo FROM #sLocCompList)
			AND ISNULL(t.wProgramCentreRID, 0) = 0
		GROUP BY 
			rd.wCompNo, 
			rd.wYear, 
			rd.wMonth, 
			t.wAgentCodeIn, 
			rr.wRollTypeCode, 
			t.wCurrCode, 
			rd.wSettleCurrCode,
			t.wCardCode, 
			t.wChipCode, 
			t.wPlayType, 
			t.wShowType,
			rd.wSettleInstantRefNo
		HAVING 
			SUM(ISNULL(rr.wRollRatio,0)) <> 0
	),
	cteBPlatSettle AS (
		SELECT 
			ebpts.wRefNo,
			SUM(ebpts.wCommRate * 100) AS wCommRate,
			SUM(ebpts.wSettleCommission) AS wComm
		FROM dbo.eBPlayTranSettle ebpts
		INNER JOIN cteRoll_BXX rbx
			ON rbx.wRefNo = ebpts.wRefNo
		WHERE 
			ebpts.wRollTranYearMth = @sYear + @sMonth
			AND 
				((ebpts.wType = 'MTHCOMM' AND ISNULL(ebpts.wSettleInstantTranNo,'') <> '') OR
				(ebpts.wType = 'LVLMTHCOMM' AND ebpts.wBPlayAgentCodeIn = @pAgentCodeIn AND ISNULL(ebpts.wSettleInstantTranNo,'') = ''))
		GROUP BY 
			ebpts.wRefNo
	)
	INSERT INTO #sRollList (wCompNo, wAgentCodeIn, wRollTypeCode, wRefNo, wPlayType, wChipCode, wCurr, wSettleCurrCode, wCardCode, wRolling, wCommRate, wComm, wShowType, wFxRateChip, wIsUpLvlBX)
	SELECT 
		crx.wCompNo,
        crx.wAgentCodeIn,
        crx.wRollTypeCode,
        crx.wRefNo,
		crx.wPlayType,
		crx.wChipCode,
        crx.wCurr,
        crx.wSettleCurrCode,
        crx.wCardCode,
        crx.wRoll,
        cb.wCommRate,
        cb.wComm,
        crx.wShowType,        
        crx.wFxRateChip,
		'Y'
	FROM cteRoll_BXX crx
	INNER JOIN cteBPlatSettle cb
		ON cb.wRefNo = crx.wRefNo


	;WITH cteMinCage AS (
		SELECT 
			mc.wCompNo,
			MIN(mc.wCageCodeIn) AS wCageCodeIn 
		FROM dbo.mCage mc
		GROUP BY
			mc.wCompNo
	)
	DELETE ssics
	FROM #sSettleInstantCommSet ssics
	LEFT JOIN cteMinCage cmc
		ON cmc.wCageCodeIn = ssics.wCageCodeIn
		AND cmc.wCompNo = ssics.wCompNo
	WHERE cmc.wCageCodeIn IS NULL


	--select * from #sRollList
	/********************/
	-----------------------------------
	DELETE FROM #sLocCompList WHERE wCageCodeIn NOT IN (SELECT wCageCodeIn FROM #sRollList WHERE wRolling <> 0)

	SET @sRtnStatus ='OK'
	;WITH cteMthEnd AS (
		SELECT
			wShowType,
			wCompNo, wAgentCodeIn, wCurr AS wCurrCode, wSettleCurrCode, wChipCode, wPlayType,
			SUM((CASE WHEN wRollTypeCode='C' THEN wRolling * wFxRateChip ELSE 0 END)) AS wC_Roll,
			SUM((CASE WHEN wRollTypeCode='S' THEN wRolling * wFxRateChip ELSE 0 END)) AS wS_Roll,
			SUM((CASE WHEN wRollTypeCode='I' THEN wRolling * wFxRateChip ELSE 0 END)) AS wI_Roll,
			SUM((CASE WHEN wRollTypeCode='CI' THEN wRolling * wFxRateChip ELSE 0 END)) AS wCI_Roll,
			SUM((CASE WHEN wRollTypeCode='MI' THEN wRolling * wFxRateChip ELSE 0 END)) AS wMI_Roll,
			wCommRate,
			wRefNo,
			wIsUpLvlBX
		FROM #sRollList
		GROUP BY
			wCompNo, wAgentCodeIn, wCurr, wSettleCurrCode, wChipCode, wPlayType, wShowType, wCommRate, wRefNo, wIsUpLvlBX
	),
	cteRollCommList AS (
		SELECT
			e.wCompNo,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wSettleCurrCode,
			e.wChipCode,
			e.wPlayType,
			e.wC_Roll AS wC_Roll,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN e.wCommRate ELSE ssics.wCommRate_C END), 0) AS wCommRate_C,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN 0 ELSE ssics.wDrinkRate_C END), 0) AS wDrinkRate_C,
			e.wS_Roll AS wS_Roll,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN e.wCommRate ELSE ssics.wCommRate_S END), 0) AS wCommRate_S,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN 0 ELSE ssics.wDrinkRate_S END), 0) AS wDrinkRate_S,
			e.wI_Roll AS wI_Roll,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN e.wCommRate ELSE ssics.wCommRate_I END), 0) AS wCommRate_I,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN 0 ELSE ssics.wDrinkRate_I END), 0) AS wDrinkRate_I,
			e.wCI_Roll AS wCI_Roll,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN e.wCommRate ELSE ssics.wCommRate_CI END), 0) AS wCommRate_CI,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN 0 ELSE ssics.wDrinkRate_CI END), 0) AS wDrinkRate_CI,
			e.wMI_Roll AS wMI_Roll,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN e.wCommRate ELSE ssics.wCommRate_MI END), 0) AS wCommRate_MI,
			ISNULL((CASE WHEN e.wShowType IN ('B', 'BE') OR e.wIsUpLvlBX = 'Y' THEN 0 ELSE ssics.wDrinkRate_MI END), 0) AS wDrinkRate_MI,
			(CASE WHEN ISNULL(e.wShowType,'') = '' THEN 'A' ELSE e.wShowType END) AS wShowType_Display,
			e.wRefNo,
			ssics.wHaveMthInstant,
			ssics.wHavePoint
		FROM cteMthEnd e
		LEFT JOIN #sSettleInstantCommSet ssics
			ON ssics.wCompNo = e.wCompNo
			AND ssics.wChipCode = e.wChipCode
			AND ssics.wCurrCode = e.wCurrCode
			AND ssics.wPlayType = e.wPlayType
	),
	cteRollCommByPlayA_B AS (
		SELECT
			e.wCompNo,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wSettleCurrCode,
			e.wChipCode,
			e.wPlayType,
			SUM(wC_Roll) AS wC_Roll,
			MAX(e.wCommRate_C) AS wCommRate_C,
			MAX(e.wDrinkRate_C) AS wDrinkRate_C,
			SUM(wS_Roll) AS wS_Roll,
			MAX(wCommRate_S) AS wCommRate_S,
			MAX(wDrinkRate_S) AS wDrinkRate_S,
			SUM(wI_Roll) AS wI_Roll,
			MAX(wCommRate_I) AS wCommRate_I,
			MAX(wDrinkRate_I) AS wDrinkRate_I,
			SUM(wCI_Roll) AS wCI_Roll,
			MAX(e.wCommRate_CI) AS wCommRate_CI,
			MAX(e.wDrinkRate_CI) AS wDrinkRate_CI,
			SUM(wMI_Roll) AS wMI_Roll,
			MAX(wCommRate_MI) AS wCommRate_MI,
			MAX(wDrinkRate_MI) AS wDrinkRate_MI,			
			e.wShowType_Display,
			e.wRefNo,
			MAX(e.wHaveMthInstant) AS wHaveMthInstant,
			MAX(e.wHavePoint) AS wHavePoint
		FROM cteRollCommList e
		GROUP BY
			e.wCompNo,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wSettleCurrCode,
			e.wChipCode,
			e.wPlayType,
			e.wShowType_Display,
			e.wRefNo
	)
	INSERT INTO #sResult
	(
	    wYearMth,
	    wCompCName,
	    wCompNo,
	    wAgentCodeIn,
	    wCurrCode,
	    wSettleCurrCode,
	    w_TotalRoll,
	    wC_Roll,
	    wCommRate_C,
	    wDrinkRate_C,
	    wS_Roll,
	    wCommRate_S,
	    wDrinkRate_S,
	    wI_Roll,
	    wCommRate_I,
	    wDrinkRate_I,
	    wCI_Roll,
	    wCommRate_CI,
	    wDrinkRate_CI,
	    wMI_Roll,
	    wCommRate_MI,
	    wDrinkRate_MI,
	    wRtnStatus,
	    wRtnSettleTran,
	    wCurDateTime,
	    wMinRolling,
	    wGlobalPointFxRateToLocal,
	    wLocationGrp,
	    wShowType_Display,
	    wChipCode,
	    wPlayType,
	    wPlayTypeDesc,
	    wHaveMthInstant,
	    wHavePoint,
	    wRefNo,
	    wSortSeq
	)	
	SELECT
		@pYearMth AS wYearMth, 
		c.wCName AS wCompCName, 
		c.wCompNo,
		e.wAgentCodeIn, 
		e.wCurrCode,
		e.wSettleCurrCode,
		CASE WHEN @pSettleType = 'I' THEN (e.wC_Roll+e.wMI_Roll) ELSE (e.wC_Roll + e.wCI_Roll + e.wMI_Roll + e.wI_Roll + e.wS_Roll) END AS w_TotalRoll,
		e.wC_Roll,
		e.wCommRate_C,
		e.wDrinkRate_C,
		e.wS_Roll,
		e.wCommRate_S,
		e.wDrinkRate_S,
		e.wI_Roll,
		e.wCommRate_I,
		e.wDrinkRate_I,
		e.wCI_Roll,
		e.wCommRate_CI,
		e.wDrinkRate_CI,
		e.wMI_Roll,
		e.wCommRate_MI,
		e.wDrinkRate_MI,		
		'OK' AS wRtnStatus, 
		CAST(@sProcessType AS VARCHAR(100)) AS wRtnSettleTran,
		@sCurDateTime AS wCurDateTime, 
		@sMinRolling AS wMinRolling,
		@sGlobalPointFxRate,
		c.wLocationGrp,
		e.wShowType_Display,
		e.wChipCode,
		e.wPlayType,
		(CASE WHEN wPlayType ='LIVE' THEN N'現場' WHEN wPlayType='TEL' THEN N'電話' ELSE '' END),
		e.wHaveMthInstant,
		e.wHavePoint,
		e.wRefNo,
		c.wSortSeq
	FROM #sLocCompList c
	LEFT JOIN cteRollCommByPlayA_B e 
		ON c.wCompNo = e.wCompNo	
	WHERE
		c.wStatus ='A'
		AND ((@pSettleType = 'I' AND (e.wC_Roll<>0 OR e.wMI_Roll<>0)) 
			OR (@pSettleType = 'MI' AND (e.wC_Roll<>0 OR e.wCI_Roll<>0 OR e.wMI_Roll<>0 OR e.wI_Roll<>0 OR e.wS_Roll<>0)))
	ORDER BY
		e.wCompNo, e.wCurrCode, c.wSortSeq


	-- Save log at eSettleInstantLog for reference
	IF (SELECT COUNT(1) FROM #sResult sr) > 0 BEGIN
		IF (@pSettleType = 'MI')
		BEGIN
			SET @sCommRateXML = (
				SELECT
					wChipCode,			
					wCommRate_C, 
					wCommRate_S, 
					wCommRate_I, 
					wCommRate_CI, 
					wCommRate_MI, 
					wDrinkRate_C, 
					wDrinkRate_S, 
					wDrinkRate_I, 
					wDrinkRate_CI, 
					wDrinkRate_MI
					wCompNo, 
					wCurrCode,
					wPlayType, 
					wShowType_Display
				FROM #sResult
				FOR XML RAW('CommSet'), ROOT('CommSetLst')
			);
		END
		ELSE IF (@pSettleType = 'I')
		BEGIN
			SET @sCommRateXML = (
				SELECT
					wChipCode,			
					wCommRate_C,  
					wCommRate_MI,
					wCompNo, 
					wCurrCode,
					wPlayType, 
					wShowType_Display
				FROM #sResult
				FOR XML RAW('CommSet'), ROOT('CommSetLst')
			);
		END

		SELECT TOP 1 @sHavePoint = ISNULL(wHavePoint,'N')
		FROM #sResult

		--Generate GUID to chase whole transcation from preview to execute
		SET @sGuid = dbo.fnGetGuid(@pCompNo,'INS')

		SET @sLogXML = (
			SELECT
				@pCompNo AS wCompNo, 
				ISNULL(@pCageCodeIn,'') AS wCageCodeIn, 
				'GetSettleInstantRollingV3' AS wPage, 
				@pDate AS wDate, 
				@sCurDateTime AS wCurDateTime, 
				@pShift AS wShift, 
				@pYearMth AS wYearMth, 
				@pAgentCodeIn AS wAgentCodeIn, 
				@pLineGrp AS wLineGrp, 
				'' AS wShowType, 
				'' AS wCreateRec,
				'V' AS wMode, 
				'' AS wSettleTranNo, 
				@pUpdBy AS wUpdBy, 
				'' AS wDeductExpOpt, 
				'' AS wInstantCardCodeIn,
				@pLocationGrp AS wLocationGrp,
				@sGlobalPointFxRate AS wGlobalPointFxRate,
				0 AS wCustomerRid,
				'' AS wRemark,
				1 AS wCounter,
				'' AS wCurrLst,
				CAST(@sCommRateXML AS NVARCHAR(MAX)) AS wCommLst,
				'' AS wTransferCentreDataSet,
				@pSettleType AS wSettleType,
				@sHavePoint AS wHavePoint,
				@sGuid AS wGuid
			FOR XML RAW('Record'), ROOT('DataSet')
		);

		EXEC [spa].[SetSettleInstantLog] @sLogXML, 'I', 0, '',@sErrCode,@sErrMsg
	END
	

	-- Return Final Records
	SELECT
		wYearMth, 
		wCompCName,
		wCompNo, 
		wAgentCodeIn, 
		wCurrCode,
		wSettleCurrCode,
		w_TotalRoll,
		wC_Roll,
		wCommRate_C,
		wDrinkRate_C,
		wS_Roll,
		wCommRate_S,
		wDrinkRate_S,
		wI_Roll,
		wCommRate_I,
		wDrinkRate_I,
		wCI_Roll,
		wCommRate_CI,
		wDrinkRate_CI,
		wMI_Roll,
		wCommRate_MI,
		wDrinkRate_MI,		
		wRtnStatus, 
		wRtnSettleTran,
		wCurDateTime, 
		wMinRolling,
		wGlobalPointFxRateToLocal,
		wLocationGrp,
		wShowType_Display, 
		wChipCode , 
		wPlayType, 
		ISNULL(wHaveMthInstant,'N') AS wHaveMthInstant,
		ISNULL(wHavePoint,'N') AS wHavePoint,
		wSortSeq,
		wRefNo,
		@sGuid AS wGuid
	FROM #sResult
	ORDER BY
		wAgentCodeIn, wSortSeq, wShowType_Display, wPlayType, wChipCode, wCurrCode


	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult
	IF OBJECT_ID('tempdb..#sEasyBetBPlayLst') IS NOT NULL
		DROP TABLE #sEasyBetBPlayLst
	IF OBJECT_ID('tempdb..#sEasyBetV3Lst') IS NOT NULL
		DROP TABLE #sEasyBetV3Lst
	IF OBJECT_ID('tempdb..#sCurrListTmp') IS NOT NULL
		DROP TABLE #sCurrListTmp
	IF OBJECT_ID('tempdb..#sDefSettleInstantCommSet') IS NOT NULL
		DROP TABLE #sDefSettleInstantCommSet
	IF OBJECT_ID('tempdb..#sSettleInstantCommSet') IS NOT NULL
		DROP TABLE #sSettleInstantCommSet
	IF OBJECT_ID('tempdb..#sTmpRateList') IS NOT NULL
		DROP TABLE #sTmpRateList
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sBPlaySet') IS NOT NULL
		DROP TABLE #sBPlaySet
	IF OBJECT_ID('tempdb..#sInstantTelebetList') IS NOT NULL
		DROP TABLE #sInstantTelebetList
	IF OBJECT_ID('tempdb..#sDefBPlayDeductSetting') IS NOT NULL
		DROP TABLE #sDefBPlayDeductSetting
	IF OBJECT_ID('tempdb..#sDefAPlayDeductSetting') IS NOT NULL
		DROP TABLE #sDefAPlayDeductSetting
	IF OBJECT_ID('tempdb..#sBplayExcludeSetting') IS NOT NULL
		DROP TABLE #sBplayExcludeSetting
	IF OBJECT_ID('tempdb..#sBplayExcludeAgentList') IS NOT NULL
		DROP TABLE #sBplayExcludeAgentList
END
SET ANSI_NULLS ON



GO
