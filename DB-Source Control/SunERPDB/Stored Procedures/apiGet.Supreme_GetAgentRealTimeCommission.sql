SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Supreme_GetAgentRealTimeCommission]
(
	/*
		Agent回贈即時計佣金 (上月, 本月)

		[apiGet].[Supreme_GetAgentRealTimeCommission] '2500031035', 'TOTAL', '', '', 'MACAU'
		[apiGet].[Supreme_GetAgentRealTimeCommission] '2500031035', 'SUMMARY', '', '', 'MACAU'
		[apiGet].[Supreme_GetAgentRealTimeCommission] '2500031035', 'DETAIL', '202109', 'HKD', 'MACAU'
	*/

	@pAgentCodeIn		VARCHAR(14),	
	@pDisplayType		VARCHAR(10) = '',			-- DETAIL - List / SUMMARY - Sum數by Currcode / TOTAL - 總數in HKD
	@pDisplayYearMth	VARCHAR(6) = '',
	@pDisplayCurrCode	VARCHAR(3) = '',
	@pAppType			VARCHAR(20) = ''			-- (空白) 全部 / MACAU 澳門版 / INTERNATIONAL 國際版
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
		MACAU : 只出澳門數, 轉晒HKD出
		INTERNATIONAL : 只出澳門以外既數

		DisplayType
		TOTAL: 最出總數用
		SUMMARY: 出Sum數By CurrCode
		DETAIL: 細數連保密玩

		#1 new temp table
		#2 Get Setting
			#2.1 AppType Handle
			#2.2 匯率
			#2.3 本月佣金率
			#2.4 上月佣金率
			#2.5 Agent List
		#3 拎Rolling
			* 保密玩 跟A數1齊拎
			#3.1 拎Agent A數
			#3.2 未交易偷食數
			#3.3 即出A數詳細
			#3.4 現金客
			#3.5 Program
		#4 計佣
			* 保密玩 跟A數1齊計
			#4.1 A數
			#4.2 即出A數
			#4.3 B數
			#4.4 即出B數
			#4.5 B數偷食回佣, B數偷食中間LEVEL AGENT 回佣, 越南偷食禮遇金, 禮遇金俾回上線
			#4.6 現金客
			#4.7 Program 			
		#5 Set display Comm list
		#6 Group to display
			#6.1 DETAIL - Details List (所有轉碼數 by YearMth), Other (保密玩)
			#6.2 SUMMARY - 總數by Currcode, YearMth
			#6.3 TOTAL - 總數in HKD
	*/
	---------------------------------------------------------------------------------------------------
	DECLARE 
		@sYearMth			VARCHAR(6) = '',
		@sPrevYearMth		VARCHAR(6) = '',
		@sCurDate			DATE,
		@sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn,
		@sAppType			VARCHAR(20) = @pAppType,			-- (空白) 全部 / MACAU 澳門版 / INTERNATIONAL 國際版
		@sDisplayType		VARCHAR(10) = @pDisplayType,			-- DETAIL - List / SUMMARY - Sum數by Currcode / TOTAL - 總數in HKD
		@sDisplayYearMth	VARCHAR(6) = @pDisplayYearMth,
		@sDisplayCurrCode	VARCHAR(3) = @pDisplayCurrCode


	-- #1 new temp table
	CREATE TABLE #sResult
    (
    	CompNo						INT DEFAULT 0,		
		CageName					NVARCHAR(30) DEFAULT '',
		YearMth						VARCHAR(6),
		AgentCodeIn					VARCHAR(14) DEFAULT '',
		AgentDisplay				NVARCHAR(85) DEFAULT '',
		TranNo						VARCHAR(14) DEFAULT '',	
    	RollDateTime				DATETIME2(7) DEFAULT SYSDATETIME(),		
		CurrCode					VARCHAR(3) DEFAULT '',		
		Rolling						NUMERIC(18,4) DEFAULT 0,		
		Comm_Total					NUMERIC(18,4) DEFAULT 0,
		Comm_TotalHKD				NUMERIC(18,4) DEFAULT 0,
		RecType						VARCHAR(10) DEFAULT '',
		IsCurrent					VARCHAR(1) DEFAULT 'N'
    );


	CREATE TABLE #sRateList
    (
    	wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
    	wRollTypeCode	VARCHAR(10) NULL,
		wPlayType		VARCHAR(10) NULL,
		wChipCode		VARCHAR(10) NULL,
		wCurrCode		VARCHAR(3) NULL,			
		wAgentCodeIn	VARCHAR(14) NULL,
		wLvlAgentCodeIn VARCHAR(14) NULL,
		wCommRate		NUMERIC(18,6) DEFAULT 0,
		wDiffRate		NUMERIC(18,6) DEFAULT 0,
		wDrinkRate		NUMERIC(18,6) DEFAULT 0,
		wIsRewards		VARCHAR(1) DEFAULT 'N',
		wYearMth		VARCHAR(6) DEFAULT ''
    );

	CREATE TABLE #sTmpRollList
    (
		RowID						BIGINT,
    	wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wYearMth					VARCHAR(6),
		wAgentCodeIn				VARCHAR(14),
		wTranNo						VARCHAR(14),
		wSeqNo						INT,
    	wRollTypeCode				VARCHAR(10),
		wPlayType					VARCHAR(10),
		wChipCode					VARCHAR(10),
		wCurrCode					VARCHAR(3),		
		wRolling					NUMERIC(18,4) DEFAULT 0,
		wSettleInstantTranNo		VARCHAR(20),
		wSettleInstantComm			NUMERIC(18,4) DEFAULT 0,
		wIsHiddenPlay				VARCHAR(1) DEFAULT 'N',
		wIsCheckOutSettle			VARCHAR(1) DEFAULT 'N',
		wProgramCentreRID			BIGINT DEFAULT 0
    );

	CREATE TABLE #sTmpRollCommList
    (
    	wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wYearMth					VARCHAR(6),
		wAgentCodeIn				VARCHAR(14),
		wTranNo						VARCHAR(14),	
    	wRollTypeCode				VARCHAR(10),
		wPlayType					VARCHAR(10),
		wChipCode					VARCHAR(10),
		wCurrCode					VARCHAR(3),		
		wRolling					NUMERIC(18,4) DEFAULT 0,
		wComm_APlay					NUMERIC(18,4) DEFAULT 0,
		wComm_BPlay					NUMERIC(18,4) DEFAULT 0,
		wComm_Instant				NUMERIC(18,4) DEFAULT 0,
		wComm_Program				NUMERIC(18,4) DEFAULT 0,
		wComm_CheckOutSettle		NUMERIC(18,4) DEFAULT 0,
		wComm_Rewards				NUMERIC(18,4) DEFAULT 0,
		wIsHiddenPlay				VARCHAR(1) DEFAULT 'N'
    );

	CREATE TABLE #sCommList
    (
    	wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wCageName					NVARCHAR(30),
		wYearMth					VARCHAR(6),
		wAgentCodeIn				VARCHAR(14),
		wAgentDisplay				NVARCHAR(85),
		wTranNo						VARCHAR(14),	
    	wRollDateTime				DATETIME2(7),
		wPlayType					VARCHAR(10),
		wChipCode					VARCHAR(10),
		wCurrCode					VARCHAR(3),		
		wDisplayCurrCode			VARCHAR(3),	
		wRolling					NUMERIC(18,4) DEFAULT 0,
		wComm_APlay					NUMERIC(18,4) DEFAULT 0,
		wComm_BPlay					NUMERIC(18,4) DEFAULT 0,
		wComm_Instant				NUMERIC(18,4) DEFAULT 0,
		wComm_Program				NUMERIC(18,4) DEFAULT 0,
		wComm_CheckOutSettle		NUMERIC(18,4) DEFAULT 0,
		wComm_Rewards				NUMERIC(18,4) DEFAULT 0,
		wComm_Total					NUMERIC(18,4) DEFAULT 0,
		wComm_TotalHKD				NUMERIC(18,4) DEFAULT 0,
		wIsHiddenPlay				VARCHAR(1) DEFAULT 'N'
    );

	-- 匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode			VARCHAR(3),
		wCName				NVARCHAR(30),
		wEName				VARCHAR(30),
		wFxRate				DECIMAL(18,6),
		wFxRateDivide		DECIMAL(18,6),
		wFxRate_Mth			DECIMAL(18,6),
		wFxRateDivide_Mth	DECIMAL(18,6),
		wToCurrCode			VARCHAR(3),
		wCurrCodeAvailable	CHAR(1)
	)

	CREATE TABLE #sInstantBPlayList
	(
		wCompNo				INT,
		wRefNo				VARCHAR(20),
		wSettleTranNo		VARCHAR(20),
		wAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sAgentList
	(
		wAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sProgramList
	(
		wProgramCentreRID		BIGINT,
		ProgramRID				BIGINT,
		CapitalAmt				NUMERIC(18, 4),
		Rolling					NUMERIC(18, 4) DEFAULT 0,
		RollingMultiple			NUMERIC(12, 6) DEFAULT 0
	)

	
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)


	-- #2 Get Setting
	-- #2.1 AppType Handle
	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@sAppType = 'MACAU' OR mc.wLocation <> 'macau' OR @sAppType = '') 
		AND (@sAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau' OR @sAppType = '')

	-- Get YearMth
	SELECT TOP 1 @sCurDate = ecs.wDate 
	FROM RollsMary.dbo.eCompShift ecs
	WHERE 
		ecs.wCompNo = 95
		AND ecs.wComplete = 0
	
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE 
		@sCurDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime
		AND msp.wCompNo = 95
		
	SET @sPrevYearMth = CONCAT(YEAR(DATEADD(MONTH, -1 ,@sYearMth+'01')), FORMAT(DATEADD(MONTH, -1 ,@sYearMth+'01'), 'MM'))

	-- #2.2 匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')

	-- #2.3 本月佣金率
	IF (@pDisplayYearMth = '' OR @pDisplayYearMth = @sYearMth)
	BEGIN
		INSERT INTO #sRateList
		(
			wCompNo,
			wCageCodeIn,
			wRollTypeCode,
			wPlayType,
			wChipCode,
			wCurrCode,
			wAgentCodeIn,
			wLvlAgentCodeIn,
			wCommRate,
			wDiffRate,
			wDrinkRate,
			wIsRewards
		)
		EXEC Rollsmary.[spq].[GetCommRateV2_Settlement] 0, '', @sYearMth, @sAgentCodeIn, '', '', 'N', 'Y'

		UPDATE srl SET srl.wYearMth = @sYearMth
		FROM #sRateList srl
		WHERE srl.wYearMth = ''
	END

	-- #2.4 上月佣金率
	IF (@pDisplayYearMth = '' OR @pDisplayYearMth = @sPrevYearMth)
	BEGIN
		INSERT INTO #sRateList
		(
			wCompNo,
			wCageCodeIn,
			wRollTypeCode,
			wPlayType,
			wChipCode,
			wCurrCode,
			wAgentCodeIn,
			wLvlAgentCodeIn,
			wCommRate,
			wDiffRate,
			wDrinkRate,
			wIsRewards
		)
		EXEC Rollsmary.[spq].[GetCommRateV2_Settlement] 0, '', @sPrevYearMth, @sAgentCodeIn, '', '', 'N', 'Y'

		UPDATE srl SET srl.wYearMth = @sPrevYearMth
		FROM #sRateList srl
		WHERE srl.wYearMth = ''
	END
	-- check數用
	--SELECT * FROM #sRateList srl

	-- #2.5 Agent List
	INSERT INTO #sAgentList
	(
	    wAgentCodeIn
	)
	SELECT 
		DISTINCT
		srl.wAgentCodeIn
	FROM #sRateList srl

	-- check數用
	--SELECT * FROM #sAgentList sal

	-- #3.1 拎Agent A數	
	INSERT INTO #sTmpRollList
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
		wAgentCodeIn,
	    wTranNo,
	    wSeqNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
		wSettleInstantTranNo,
		wIsHiddenPlay
	)
	SELECT 
		ertd.RowID,
		ertd.wCompNo,
		ertd.wCageCodeIn,
		ertd.wYear + ertd.wMonth,
		ert.wAgentCodeIn,
		ertd.wTranNo,
		ertd.wSeqNo,
		ertdr.wRollTypeCode,
		ert.wPlayType,
		ert.wChipCode,
		ert.wSettleCurrCode,
		ertdr.wRollRatio AS wRolling,
		ertd.wSettleInstantTranNo,
		ert.wIsHiddenPlay
	FROM Rollsmary.dbo.eRollTranDtl ertd
	INNER JOIN #sAgentList cal
		ON cal.wAgentCodeIn = ertd.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON ert.wTranNo = ertd.wTranNo
	INNER JOIN Rollsmary.dbo.eRollTranDtlRatio ertdr WITH(INDEX(eRollTranDtlRatio_idx03))
		ON ertdr.wReferRID = ertd.RowID
	INNER JOIN @sCompList scl
		ON scl.wCompNo = ert.wCompNo
	WHERE 
		ertd.wYear + ertd.wMonth IN (@sYearMth, @sPrevYearMth)
		AND ert.wShowType = ''
		AND ertdr.wRollRatio <> 0
		AND ert.wIsCheckOutSettle = 'N'
		AND ISNULL(ert.wProgramCentreRID, 0) = 0

	-- #3.2 未交易偷食數
	INSERT INTO #sTmpRollList
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
		wAgentCodeIn,
	    wTranNo,
	    wSeqNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
		wSettleInstantTranNo,
		wIsHiddenPlay
	)
	SELECT 
		ertd.RowID,
		ertd.wCompNo,
		ertd.wCageCodeIn,
		ertd.wYear + ertd.wMonth,
		ert.wAgentCodeIn,
		ertd.wTranNo,
		ertd.wSeqNo,
		ertdr.wRollTypeCode,
		ert.wPlayType,
		ISNULL(mc.wSecretPlayGrpChip, ert.wChipCode) AS wChipCode,
		ert.wSettleCurrCode,
		ertdr.wRollRatio AS wRolling,
		ertd.wSettleInstantTranNo,
		ert.wIsHiddenPlay
	FROM Rollsmary.dbo.eRollTranDtl ertd
	INNER JOIN @sCompList scl
		ON scl.wCompNo = ertd.wCompNo
	INNER JOIN #sAgentList cal
		ON cal.wAgentCodeIn = ertd.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON ert.wTranNo = ertd.wTranNo
	INNER JOIN Rollsmary.dbo.eRollTranDtlRatio ertdr WITH(INDEX(eRollTranDtlRatio_idx03))
		ON ertdr.wReferRID = ertd.RowID
	INNER JOIN Rollsmary.dbo.eRollTranDtlBPlay ertdbp
		ON ertdbp.wTranNo = ert.wTranNo
	LEFT JOIN Rollsmary.dbo.eBPlayTranSettle ebpts
		ON ertdbp.wBPlayTranRefNo = ebpts.wRefNo
	LEFT JOIN Rollsmary.dbo.mChip mc
		ON mc.wCompNo = ert.wCompNo
		AND mc.wCageCodeIn = ert.wCageCodeIn
		AND mc.wChipCode = ert.wChipCode
	WHERE 
		ertd.wYear + ertd.wMonth IN (@sYearMth, @sPrevYearMth)
		AND ert.wShowType = 'BX'
		AND ertdr.wRollRatio <> 0
		AND ebpts.RowID IS NULL

	
	-- #3.3 即出數詳細
	;WITH cteInstantList AS (
		SELECT 
			DISTINCT
			strl.wAgentCodeIn,
			strl.wSettleInstantTranNo
		FROM #sTmpRollList strl
		WHERE strl.wSettleInstantTranNo <> ''
	)
	INSERT INTO #sTmpRollList
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
		wAgentCodeIn,
	    wTranNo,
	    wSeqNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
		wSettleInstantTranNo,
		wSettleInstantComm,
		wIsHiddenPlay
	)
	SELECT 
		0 AS RowID,
		estids.wSettleCompNo AS wCompNo,
		estids.wSettleCageCodeIn AS wCageCodeIn,
		esti.wYearMth,
		estids.wAgentCodeIn,
		estids.wReferRID AS wTranNo,
		0 AS wSeqNo,
		estids.wRollType AS wRollTypeCode,
		estids.wPlayType,
		estids.wChipCode,
		estids.wCurrCode,
		estids.wRolling * -1 AS wRolling,
		estids.wSettleTranNo,
		CASE WHEN estids.wAgentCodeIn = @sAgentCodeIn THEN estids.wComm ELSE 0 END,
		ert.wIsHiddenPlay
	FROM Rollsmary.dbo.eSettleTranInstantDtlSum estids
	INNER JOIN Rollsmary.dbo.eSettleTranInstant esti
		ON estids.wSettleTranNo = esti.wSettleTranNo
	INNER JOIN cteInstantList cil
		ON cil.wSettleInstantTranNo = estids.wSettleTranNo
		AND cil.wAgentCodeIn = estids.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON ert.RowID = estids.wReferRID
	WHERE
		esti.wSettleType IN ('I', 'MI')
		AND estids.wTranType = 'RD'
		AND esti.wType = 'NORMAL'
		AND esti.wYearMth IN (@sYearMth, @sPrevYearMth)

	-- #3.4 現金客
	INSERT INTO #sTmpRollList
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
		wAgentCodeIn,
	    wTranNo,
	    wSeqNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
		wSettleInstantTranNo,
		wSettleInstantComm,
		wIsCheckOutSettle
	)
	SELECT 
		estids.wReferRID AS RowID,
		estids.wSettleCompNo AS wCompNo,
		estids.wSettleCageCodeIn AS wCageCodeIn,
		esti.wYearMth,
		estids.wAgentCodeIn,
		estids.wReferRID AS wTranNo,
		0 AS wSeqNo,
		estids.wRollType AS wRollTypeCode,
		estids.wPlayType,
		estids.wChipCode,
		estids.wCurrCode,
		estids.wRolling,
		estids.wSettleTranNo,
		estids.wComm,
		'Y'
	FROM Rollsmary.dbo.eSettleTranInstantDtlSum estids
	INNER JOIN Rollsmary.dbo.eSettleTranInstant esti
		ON esti.wSettleTranNo = estids.wSettleTranNo
	WHERE 
		esti.wSettleType = 'RI'
		AND estids.wTranType = 'D'
		AND esti.wType = 'NORMAL'
		AND esti.wYearMth IN (@sYearMth, @sPrevYearMth)
		AND esti.wAgentCodeIn = @sAgentCodeIn
	

	-- #3.5 Program
	INSERT INTO #sTmpRollList
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
		wAgentCodeIn,
	    wTranNo,
	    wSeqNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
		wProgramCentreRID
	)
	SELECT 
		ertd.RowID,
		ertd.wCompNo,
		ertd.wCageCodeIn,
		ertd.wYear + ertd.wMonth,
		ert.wAgentCodeIn,
		ertd.wTranNo,
		ertd.wSeqNo,
		'',
		ert.wPlayType,
		ert.wChipCode,
		ert.wSettleCurrCode,
		ertd.wRolling,
		ert.wProgramCentreRID
	FROM Rollsmary.dbo.eRollTran ert
	INNER JOIN Rollsmary.dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	WHERE 
		ert.wAgentCodeIn = @sAgentCodeIn
		AND ertd.wYear + ertd.wMonth IN (@sYearMth, @sPrevYearMth)
		AND ISNULL(ert.wProgramCentreRID, 0) > 0

	-- check數用
	--SELECT * FROM #sTmpRollList strl


	-- #4.1 A數
	INSERT INTO #sTmpRollCommList
	(
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
	    wAgentCodeIn,
	    wTranNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
	    wComm_APlay,
		wComm_Rewards,
		wIsHiddenPlay
	)
	SELECT 		
        strl.wCompNo,
        strl.wCageCodeIn,
		strl.wYearMth,
		strl.wAgentCodeIn,
        strl.wTranNo,        
        strl.wRollTypeCode,
        strl.wPlayType,
        strl.wChipCode,
        strl.wCurrCode,
        SUM(strl.wRolling) AS wRolling,		
		SUM(strl.wRolling) * MAX(ISNULL(srl.wCommRate, 0)),
		SUM(strl.wRolling) * MAX(ISNULL(rrl.wCommRate, 0)),
		strl.wIsHiddenPlay
	FROM #sTmpRollList strl
	LEFT JOIN #sRateList srl
		ON srl.wAgentCodeIn = strl.wAgentCodeIn
		AND srl.wCompNo = strl.wCompNo
		AND srl.wCageCodeIn = strl.wCageCodeIn
		AND (srl.wPlayType = '' OR srl.wPlayType = strl.wPlayType)
		AND (srl.wChipCode = '' OR srl.wChipCode = strl.wChipCode)
		AND (srl.wCurrCode = '' OR srl.wCurrCode = strl.wCurrCode)
		AND srl.wRollTypeCode = strl.wRollTypeCode
		AND srl.wLvlAgentCodeIn = @sAgentCodeIn
		AND srl.wYearMth = strl.wYearMth
		AND srl.wIsRewards = 'N'
	LEFT JOIN #sRateList rrl
		ON rrl.wAgentCodeIn = strl.wAgentCodeIn
		AND rrl.wCompNo = strl.wCompNo
		AND rrl.wCageCodeIn = strl.wCageCodeIn
		AND (rrl.wPlayType = '' OR rrl.wPlayType = strl.wPlayType)
		AND (rrl.wChipCode = '' OR rrl.wChipCode = strl.wChipCode)
		AND (rrl.wCurrCode = '' OR rrl.wCurrCode = strl.wCurrCode)
		AND rrl.wRollTypeCode = strl.wRollTypeCode
		AND rrl.wLvlAgentCodeIn = @sAgentCodeIn
		AND rrl.wYearMth = strl.wYearMth
		AND rrl.wIsRewards = 'Y'
	WHERE 
		strl.wSettleInstantTranNo = ''
		OR (strl.wSettleInstantTranNo <> '' AND strl.RowID = 0)		
	GROUP BY 
		strl.wCompNo,
        strl.wCageCodeIn,
		strl.wYearMth,
		strl.wAgentCodeIn,
        strl.wTranNo,
        strl.wRollTypeCode,
        strl.wPlayType,
        strl.wChipCode,
        strl.wCurrCode,
		strl.wIsHiddenPlay
	HAVING SUM(strl.wRolling) <> 0


	-- #4.2 即出A數
	INSERT INTO #sTmpRollCommList
	(
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
	    wAgentCodeIn,
	    wTranNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
	    wComm_Instant,
		wIsHiddenPlay
	)
	SELECT 		
        strl.wCompNo,
        strl.wCageCodeIn,
		strl.wYearMth,
		strl.wAgentCodeIn,
        strl.wTranNo,        
        strl.wRollTypeCode,
        strl.wPlayType,
        strl.wChipCode,
        strl.wCurrCode,
        SUM(strl.wRolling * -1) AS wRolling,
		strl.wSettleInstantComm,
		strl.wIsHiddenPlay
	FROM #sTmpRollList strl
	WHERE 
		strl.RowID = 0
		AND strl.wSettleInstantTranNo <> ''
	GROUP BY 
		strl.wCompNo,
        strl.wCageCodeIn,
		strl.wYearMth,
        strl.wAgentCodeIn,
        strl.wTranNo,
        strl.wRollTypeCode,
        strl.wPlayType,
        strl.wChipCode,
        strl.wCurrCode,
        strl.wSettleInstantComm,
		strl.wIsHiddenPlay


	-- #4.3 B數
	INSERT INTO #sInstantBPlayList
	(
	    wCompNo,
	    wRefNo,
		wSettleTranNo,
		wAgentCodeIn
	)
	SELECT 
		ebpt.wCompNo,
		ebpts.wRefNo,
		ebpts.wSettleInstantTranNo,
		ebpts.wBPlayAgentCodeIn
	FROM Rollsmary.dbo.eBPlayTranSettle ebpts
	INNER JOIN Rollsmary.dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = ebpts.wRefNo
	INNER JOIN @sCompList scl
		ON scl.wCompNo = ebpt.wCompNo
	INNER JOIN #sAgentList sal
		ON sal.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
	WHERE ebpts.wType = 'MTHCOMM'
		AND ebpts.wRollTranYearMth IN (@sYearMth, @sPrevYearMth)
		AND ebpts.wSettleInstantTranNo IS NOT NULL
	GROUP BY 
		ebpt.wCompNo,
        ebpts.wRefNo,
        ebpts.wSettleInstantTranNo,
		ebpts.wBPlayAgentCodeIn


	;WITH cteBPlayList AS (
		SELECT 
			ebpts.RowID,
			ert.wCompNo,
			ert.wCageCodeIn,
			ebpts.wRollTranYearMth AS wYearMth,
			ebpts.wBPlayAgentCodeIn,
			ert.wTranNo,
			ert.wPlayType,
			ert.wChipCode,
			ebpts.wSettleCurrCode AS wCurrCode,
			ert.wRolling,
			ebpts.wSettleCommission,
			ebpts.wType
		FROM Rollsmary.dbo.eBPlayTranSettle ebpts
		INNER JOIN Rollsmary.dbo.eRollTran ert
			ON ert.wRefNoBPlay = ebpts.wRefNo
		INNER JOIN @sCompList scl
			ON scl.wCompNo = ert.wCompNo
		LEFT JOIN #sInstantBPlayList sibpl
			ON sibpl.wRefNo = ebpts.wRefNo
		WHERE 
			ebpts.wRollTranYearMth IN (@sYearMth, @sPrevYearMth)
			AND ebpts.wBPlayAgentCodeIn = @sAgentCodeIn
			AND ebpts.wType IN ('MTHCOMM', 'REWARDS')
			AND sibpl.wRefNo IS NULL
	)
	INSERT INTO #sTmpRollCommList
	(
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
	    wAgentCodeIn,
	    wTranNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
	    wComm_BPlay,
	    wComm_Rewards
	)
	SELECT 
		cbl.wCompNo,
		cbl.wCageCodeIn,
		cbl.wYearMth,
		cbl.wBPlayAgentCodeIn AS wAgentCodeIn,
		cbl.wTranNo,
		'',
		cbl.wPlayType,
		cbl.wChipCode,
		cbl.wCurrCode,
		MAX(cbl.wRolling) AS wRolling,
		SUM(CASE WHEN cbl.wType <> 'REWARDS' THEN cbl.wSettleCommission ELSE 0 END) AS wComm_BPlay,
		SUM(CASE WHEN cbl.wType = 'REWARDS' THEN cbl.wSettleCommission ELSE 0 END) AS wComm_Rewards
	FROM cteBPlayList cbl
	GROUP BY 
		cbl.wCompNo,
        cbl.wCageCodeIn,
		cbl.wYearMth,
        cbl.wBPlayAgentCodeIn,
        cbl.wTranNo,
        cbl.wPlayType,
        cbl.wChipCode,
        cbl.wCurrCode

	-- #4.4 即出B數
	INSERT INTO #sTmpRollCommList
	(
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
	    wAgentCodeIn,
	    wTranNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
	    wComm_Instant
	)
	SELECT 
		estids.wSettleCompNo AS wCompNo,
		estids.wSettleCageCodeIn AS wCageCodeIn,
		esti.wYearMth,
		estids.wAgentCodeIn,
		estids.wReferRID AS wTranNo,
		estids.wRollType AS wRollTypeCode,
		estids.wPlayType,
		estids.wChipCode,
		estids.wCurrCode,
		estids.wRolling,
		CASE WHEN estids.wAgentCodeIn = @sAgentCodeIn THEN estids.wComm ELSE 0 END
	FROM Rollsmary.dbo.eSettleTranInstantDtlSum estids
	INNER JOIN Rollsmary.dbo.eSettleTranInstant esti
		ON estids.wSettleTranNo = esti.wSettleTranNo
	INNER JOIN #sInstantBPlayList sibpl
		ON sibpl.wSettleTranNo = estids.wSettleTranNo
		AND sibpl.wRefNo = estids.wRefNoBPlay
		AND sibpl.wAgentCodeIn = estids.wAgentCodeIn
	WHERE
		estids.wTranType = 'RD'

	-- #4.5 B數偷食回佣, B數偷食中間LEVEL AGENT 回佣, 越南偷食禮遇金, 禮遇金俾回上線
	;WITH cteRewardsInstantList AS (
		SELECT 
			ebpts.wRefNo,
			ebpta.wAgentCodeIn,
			ebpts.wType
		FROM Rollsmary.dbo.eBPlayTranSettle ebpts
		INNER JOIN Rollsmary.dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = ebpts.wRefNo
		INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta
			ON ebpta.wBPlayTranRID = ebpt.RowID
		INNER JOIN #sInstantBPlayList sibpl
			ON sibpl.wRefNo = ebpts.wRefNo
		INNER JOIN #sAgentList sal
			ON sal.wAgentCodeIn = ebpta.wAgentCodeIn
		WHERE 
			ebpts.wType = 'REWARDS'
			AND ebpta.wRatio > 0
			AND ebpta.wAgentCodeIn <> ebpts.wBPlayAgentCodeIn
	)
	INSERT INTO #sTmpRollCommList
	(
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
	    wAgentCodeIn,
	    wTranNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
	    wComm_BPlay,
		wComm_Rewards,
		wIsHiddenPlay
	)
	SELECT 
		ebpt.wCompNo,
		rd.wCageCodeIn,
		ebpts.wRollTranYearMth,
		ISNULL(cri.wAgentCodeIn, ebpts.wBPlayAgentCodeIn) AS wAgentCodeIn,	
		rt.wTranNo,
		(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM', 'CC') THEN 'C' WHEN isnull(bpd.wCapitalType,'') In ('M') THEN 'MI' ELSE bpd.wCapitalType END) AS wRollTypeCode,
		ISNULL(rt.wPlayType, '') AS wPlayType,
		rt.wChipCode,
		rt.wSettleCurrCode,
		0,
		CASE WHEN (ebpts.wType = 'REWARDS') THEN 0 ELSE ebpts.wSettleCommission END,
		CASE WHEN (ebpts.wType = 'REWARDS') THEN ebpts.wSettleCommission ELSE 0 END,
		rt.wIsHiddenPlay
	FROM Rollsmary.dbo.eBPlayTranSettle ebpts
	INNER JOIN Rollsmary.dbo.eRollTranDtlBPlay rbp
		ON rbp.wReferRID = ebpts.wRollTranDtlRID
			AND rbp.wBPlayTranRefNo = ebpts.wRefNo
	INNER JOIN Rollsmary.dbo.eBPlayTranDtl bpd
		ON bpd.RowID = rbp.wBPlayTranDtlRID
	INNER JOIN Rollsmary.dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = ebpts.wRefNo
	INNER JOIN Rollsmary.dbo.eRollTranDtl rd
		ON rd.RowID = ebpts.wRollTranDtlRID
	INNER JOIN Rollsmary.dbo.eRollTran rt
		ON rt.wTranNo = rd.wTranNo
	INNER JOIN @sCompList scl
		ON scl.wCompNo = rt.wCompNo
	INNER JOIN #sAgentList sal
		ON sal.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
	LEFT JOIN Rollsmary.dbo.mAgent m
		ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
	LEFT JOIN cteRewardsInstantList cri
		ON cri.wRefNo = ebpts.wRefNo
		AND cri.wType = ebpts.wType
	WHERE ebpts.wType IN ('MTHCOMMRTN', 'LVLMTHCOMM', 'REWARDS')
		AND ebpts.wRollTranYearMth IN (@sYearMth, @sPrevYearMth)
		AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
		AND ISNULL(rt.wProgramCentreRID, 0) = 0
	

	-- #4.6 現金客
	INSERT INTO #sTmpRollCommList
	(
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
	    wAgentCodeIn,
	    wTranNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
	    wComm_CheckOutSettle
	)
	SELECT 		
        strl.wCompNo,
        strl.wCageCodeIn,
		strl.wYearMth,
		strl.wAgentCodeIn,
        strl.wTranNo,        
        strl.wRollTypeCode,
        strl.wPlayType,
        strl.wChipCode,
        strl.wCurrCode,
        SUM(strl.wRolling) AS wRolling,
		strl.wSettleInstantComm
	FROM #sTmpRollList strl
	WHERE 
		strl.wIsCheckOutSettle = 'Y'
	GROUP BY 
		strl.wCompNo,
        strl.wCageCodeIn,
		strl.wYearMth,
        strl.wAgentCodeIn,
        strl.wTranNo,
        strl.wRollTypeCode,
        strl.wPlayType,
        strl.wChipCode,
        strl.wCurrCode,
        strl.wSettleInstantComm


	-- #4.7 Program
	;WITH cteProgramList AS (
		SELECT 
			DISTINCT
			strl.wProgramCentreRID
		FROM #sTmpRollList strl
		WHERE strl.wProgramCentreRID > 0
	)
	INSERT INTO #sProgramList
	(
	    wProgramCentreRID,
	    ProgramRID,
	    CapitalAmt,
	    Rolling,
	    RollingMultiple
	)
	SELECT 
		pc.RowID,
		pc.ProgramRID,
		p.CapitalAmt,
		SUM(ert.wRolling),
		CASE WHEN p.CapitalAmt = 0 THEN 0 ELSE SUM(ert.wRolling) / p.CapitalAmt END
	FROM dbo.ProgramCentre pc
	INNER JOIN dbo.Program p
		ON pc.ProgramRID = p.RowID
	INNER JOIN cteProgramList cpl
		ON cpl.wProgramCentreRID = pc.RowID
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON ert.wProgramCentreRID = cpl.wProgramCentreRID
	GROUP BY 
		pc.RowID,
        pc.ProgramRID,
        p.CapitalAmt


	;WITH cteProgramCommRateList AS (
		SELECT 
			pl.wProgramCentreRID,
			pcompset.CompNo AS wCompNo,
			pcompset.CageCodeIn AS wCageCodeIn,
			pcomm.CommRate,
			pcomm.RangeStart,
			pcomm.RangeEnd,
			pl.RollingMultiple
		FROM #sProgramList pl		
		INNER JOIN dbo.ProgramDtl pd
			ON pd.ProgramRID = pl.ProgramRID
			AND pd.RecStatus = 'A'
		INNER JOIN dbo.ProgramCompSet pcompset 
			ON pcompset.ProgramDtlRID = pd.RowID 			
		INNER JOIN dbo.ProgramCommSet pcomm 
			ON pcompset.ProgramDtlRID = pcomm.ProgramDtlRID 
			AND pl.RollingMultiple >= pcomm.RangeStart 
			AND pl.RollingMultiple < IIF(pcomm.RangeEnd = 999, 999999999999999999, pcomm.RangeEnd)
	)
	INSERT INTO #sTmpRollCommList
	(
	    wCompNo,
	    wCageCodeIn,
		wYearMth,
	    wAgentCodeIn,
	    wTranNo,
	    wRollTypeCode,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wRolling,
	    wComm_Program
	)
	SELECT 		
        strl.wCompNo,
        strl.wCageCodeIn,
		strl.wYearMth,
		strl.wAgentCodeIn,
        strl.wTranNo,        
        strl.wRollTypeCode,
        strl.wPlayType,
        strl.wChipCode,
        strl.wCurrCode,
        SUM(strl.wRolling) AS wRolling,
		SUM(strl.wRolling) * ISNULL(MAX(cpcrl.CommRate),0) / 100
	FROM #sTmpRollList strl
	LEFT JOIN cteProgramCommRateList cpcrl
		ON cpcrl.wProgramCentreRID = strl.wProgramCentreRID
		AND cpcrl.wCompNo = strl.wCompNo
		AND cpcrl.wCageCodeIn = strl.wCageCodeIn
	WHERE 
		strl.wProgramCentreRID > 0
	GROUP BY 
		strl.wCompNo,
        strl.wCageCodeIn,
        strl.wYearMth,
        strl.wAgentCodeIn,
        strl.wTranNo,
        strl.wRollTypeCode,
        strl.wPlayType,
        strl.wChipCode,
        strl.wCurrCode


	-- #5 Set display Comm list
	;WITH cteCommList AS (
		SELECT 
			srcl.wCompNo,
			srcl.wCageCodeIn,
			srcl.wYearMth,
			srcl.wAgentCodeIn,
			srcl.wTranNo,
			srcl.wPlayType,
			srcl.wChipCode,
			srcl.wCurrCode,
			SUM(srcl.wRolling) AS wRolling,
			SUM(srcl.wComm_APlay) AS wComm_APlay,
			SUM(srcl.wComm_BPlay) AS wComm_BPlay,
			SUM(srcl.wComm_Instant) AS wComm_Instant,
			SUM(srcl.wComm_Program) AS wComm_Program,
			SUM(srcl.wComm_CheckOutSettle) AS wComm_CheckOutSettle,
			SUM(srcl.wComm_Rewards) AS wComm_Rewards,
			SUM(srcl.wComm_APlay + srcl.wComm_BPlay + srcl.wComm_Instant + srcl.wComm_Program + srcl.wComm_CheckOutSettle + srcl.wComm_Rewards) AS wComm_Total,
			srcl.wIsHiddenPlay
		FROM #sTmpRollCommList srcl
		GROUP BY 
			srcl.wCompNo,
			srcl.wCageCodeIn,
			srcl.wYearMth,
			srcl.wAgentCodeIn,
			srcl.wTranNo,
			srcl.wPlayType,
			srcl.wChipCode,
			srcl.wCurrCode,
			srcl.wIsHiddenPlay
	)
	INSERT INTO #sCommList
	(
	    wCompNo,
	    wCageCodeIn,
	    wCageName,
	    wYearMth,
	    wAgentCodeIn,
	    wAgentDisplay,
	    wTranNo,
	    wRollDateTime,
	    wPlayType,
	    wChipCode,
	    wCurrCode,
	    wDisplayCurrCode,
	    wRolling,
	    wComm_APlay,
	    wComm_BPlay,
	    wComm_Instant,
	    wComm_Program,
	    wComm_CheckOutSettle,
	    wComm_Rewards,
	    wComm_Total,
	    wComm_TotalHKD,
		wIsHiddenPlay
	)
	SELECT 
		ccl.wCompNo,
        ccl.wCageCodeIn,
		mc.wCName AS wCageName,
        ccl.wYearMth,
        ccl.wAgentCodeIn,
		ma.wAgentCode_Display + ' ' + ma.wCName AS wAgentDisplay,
        ccl.wTranNo,
		ert.wInDateTime,
        ccl.wPlayType,
        ccl.wChipCode,
        ccl.wCurrCode,
		CASE WHEN @sAppType = 'MACAU' THEN 'HKD' ELSE ccl.wCurrCode END AS wDisplayCurrCode,
        ccl.wRolling,
        ccl.wComm_APlay,
        ccl.wComm_BPlay,
        ccl.wComm_Instant,
        ccl.wComm_Program,
        ccl.wComm_CheckOutSettle,
        ccl.wComm_Rewards,
        ccl.wComm_Total,
		ccl.wComm_Total * tcr.wFxRate AS wComm_TotalHKD,
		ccl.wIsHiddenPlay
	FROM cteCommList ccl
	INNER JOIN Rollsmary.dbo.mCage mc
		ON mc.wCompNo = ccl.wCompNo
		AND mc.wCageCodeIn = ccl.wCageCodeIn
	INNER JOIN Rollsmary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ccl.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON ert.wTranNo = ccl.wTranNo
	INNER JOIN #tmpCurrRate tcr
		ON tcr.wCurrCode = ccl.wCurrCode

	-- check數用
	--SELECT '#sCommList', * FROM #sCommList scl


	-- #6.1 DETAIL - Details List (所有轉碼數 by YearMth)
	IF @sDisplayType IN ('DETAIL', '')
	BEGIN
		INSERT INTO #sResult
		(
		    CompNo,
		    CageName,
		    YearMth,
		    AgentCodeIn,
		    AgentDisplay,
		    TranNo,
		    RollDateTime,
		    CurrCode,
		    Rolling,
		    Comm_Total,
		    Comm_TotalHKD,
			RecType,
			IsCurrent
		)
		SELECT 
			scl.wCompNo,
            scl.wCageName,
            scl.wYearMth,
            scl.wAgentCodeIn,
            scl.wAgentDisplay,
            scl.wTranNo,
            scl.wRollDateTime,
			scl.wDisplayCurrCode AS wCurrCode,
            scl.wRolling,            
            scl.wComm_Total,
            scl.wComm_TotalHKD,
			'DETAIL',
			CASE WHEN scl.wYearMth = @sYearMth THEN 'Y' ELSE 'N' END
		FROM #sCommList scl
		WHERE 
			(scl.wYearMth = @sDisplayYearMth OR @sDisplayYearMth = '')
			AND (scl.wDisplayCurrCode = @sDisplayCurrCode OR @sDisplayCurrCode = '')
			AND scl.wIsHiddenPlay = 'N'
		ORDER BY scl.wRollDateTime

		-- 保密玩出Other
		INSERT INTO #sResult
		(
		    CompNo,
		    CageName,
		    YearMth,
		    AgentCodeIn,
		    AgentDisplay,
		    TranNo,
		    RollDateTime,
		    CurrCode,
		    Rolling,
		    Comm_Total,
		    Comm_TotalHKD,
			RecType,
			IsCurrent
		)
		SELECT 
			scl.wCompNo,
            scl.wCageName,
            scl.wYearMth,
            '' AS AgentCodeIn,
            '' AS AgentDisplay,
            '' AS TranNo,
            MAX(scl.wRollDateTime),
			scl.wDisplayCurrCode AS wCurrCode,
            SUM(scl.wRolling) AS wRolling,            
            SUM(scl.wComm_Total) AS wComm_Total,
            SUM(scl.wComm_TotalHKD) AS wComm_TotalHKD,
			'OTHER',
			CASE WHEN scl.wYearMth = @sYearMth THEN 'Y' ELSE 'N' END
		FROM #sCommList scl
		WHERE 
			(scl.wYearMth = @sDisplayYearMth OR @sDisplayYearMth = '')
			AND (scl.wDisplayCurrCode = @sDisplayCurrCode OR @sDisplayCurrCode = '')
			AND scl.wIsHiddenPlay = 'Y'
		GROUP BY 			            
            scl.wCompNo,
            scl.wCageName,
            scl.wYearMth,
            scl.wDisplayCurrCode		
	END


	-- #6.2 SUMMARY - 總數by Currcode, YearMth
	IF @sDisplayType IN ('SUMMARY', '')
	BEGIN
		INSERT INTO #sResult
		(
		    YearMth,
		    CurrCode,
		    Rolling,
		    Comm_Total,
		    Comm_TotalHKD,
			RecType,
			IsCurrent
		)
		SELECT 
            scl.wYearMth,            
			scl.wDisplayCurrCode AS wCurrCode,
            SUM(scl.wRolling) AS wRolling,
            SUM(scl.wComm_Total) AS wComm_Total,
            SUM(scl.wComm_TotalHKD) AS wComm_TotalHKD,
			'SUMMARY',
			CASE WHEN scl.wYearMth = @sYearMth THEN 'Y' ELSE 'N' END
		FROM #sCommList scl
		GROUP BY 
			scl.wYearMth,
            scl.wDisplayCurrCode
	END


	-- #6.3 TOTAL - 總數in HKD
	IF @sDisplayType IN ('TOTAL', '')
	BEGIN
		INSERT INTO #sResult
		(
		    YearMth,
		    Rolling,
		    Comm_Total,
		    Comm_TotalHKD,
			RecType,
			IsCurrent
		)
		SELECT 			
            scl.wYearMth,            
            SUM(scl.wRolling) AS wRolling,
            SUM(scl.wComm_Total) AS wComm_Total,
            SUM(scl.wComm_TotalHKD) AS wComm_TotalHKD,
			'TOTAL',
			CASE WHEN scl.wYearMth = @sYearMth THEN 'Y' ELSE 'N' END
		FROM #sCommList scl
		GROUP BY 
			scl.wYearMth
	END

	SELECT 
		sr.CompNo,
        sr.CageName,
        sr.YearMth,
        sr.AgentCodeIn,
        sr.AgentDisplay,
        sr.TranNo,
        sr.RollDateTime,
        sr.CurrCode,
        sr.Rolling,
        ISNULL(sr.Comm_Total, 0) AS Comm_Total,
        ISNULL(sr.Comm_TotalHKD, 0) AS Comm_TotalHKD,
        sr.RecType,
		sr.IsCurrent
	FROM #sResult sr
	ORDER BY sr.RecType, sr.RollDateTime

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList;
	IF OBJECT_ID('tempdb..#sTmpRollList') IS NOT NULL
		DROP TABLE #sTmpRollList;
	IF OBJECT_ID('tempdb..#sTmpRollCommList') IS NOT NULL
		DROP TABLE #sTmpRollCommList;
	IF OBJECT_ID('tempdb..#sCommList') IS NOT NULL
		DROP TABLE #sCommList;
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#sInstantBPlayList') IS NOT NULL
		DROP TABLE #sInstantBPlayList
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
	IF OBJECT_ID('tempdb..#sProgramList') IS NOT NULL
		DROP TABLE #sProgramList
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult
END
GO
