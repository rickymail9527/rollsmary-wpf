SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	市場部報表
*/
CREATE PROCEDURE [spq].[GetRptCRM30] (
	/*	
	#### 1-37 are old ####	
		(1)		exec dbo.spqGetCRM30Report 'GetSubstandardVIPRollingAgent', 10, '2015-01-01', '2017-08-18', '', '', '', 'mac01'
		(2)		exec dbo.spqGetCRM30Report 'GetAgentHasRollingNoCredit', 10, '2014-01-01', '2014-04-07', '', '', '', 'mac01'
		(3)		exec dbo.spqGetCRM30Report 'GetAgentRolling3Months', 10, '', '2015-01-01', '2017-08-18', '', '', 'mac01'
		(4)		exec dbo.spqGetCRM30Report 'GetMonthlyActiveAgent', 10, '', '', '201209', '', '', 'mac01'
		(5)		exec dbo.spqGetCRM30Report 'GetAgentWinLossTop20', 10, '2014-05-26', '2014-05-27', '', '', '', 'mac01'
		(6)		exec dbo.spqGetCRM30Report 'GetAgentHighCapitalNoCredit', 10, '2013-01-29', '2013-01-30', '', '', '', 'mac01'
		(8)		exec dbo.spqGetCRM30Report 'GetSubstandardAgentCreditOver1M', 10, '', '', '', '', '', 'mac01'
		(9)		exec dbo.spqGetCRM30Report 'GetAgentCreditOver100KRollUnder1M', 0, '', '', '', '', '', 'mac01'
		(10)	exec dbo.spqGetCRM30Report 'GetAgentRollingOver10MNoCredit', 10, '2013-02-01', '2017-02-28', '', '', '', 'mac01'
		(11)	exec dbo.spqGetCRM30Report 'GetNewAgentRollingRanking', 10, '2013-02-01', '2013-02-28', '', '', '', 'mac01'
		(14)	exec dbo.spqGetCRM30Report 'GetAgentBookingProgressive', 10, '2013-02-01', '2013-02-28', '', '', '', 'mac01'
		(15)	exec dbo.spqGetCRM30Report 'GetAgentBookingRegressive', 10, '2015-01-01', '2017-08-18', '', '', '', 'mac01'
		(16)	exec dbo.spqGetCRM30Report 'GetMarkerOutstandingAppointment', 10, '2010-01-01', '2010-01-30', '', '', '', 'mac01'
		(20)	exec dbo.spqGetCRM30Report 'GetNoMarkerList', 10, '2013-11-01', '2014-02-28', '', '', '', 'mac01'
		(22)	exec dbo.spqGetCRM30Report 'GetLatest30DaysFirstMarkerAccount', 10, '2013-11-01', '2014-02-28', '', '', '', 'mac01'
		(27)	exec dbo.spqGetCRM30Report 'GetCreditAndRollingList', 10, '', '', '201302', '', '', 'mac01'
		(28)	exec dbo.spqGetCRM30Report 'GetFollowZZSAccount', 10, '', '', '201302', '', '', 'mac01'
		(29)	exec dbo.spqGetCRM30Report 'GetAgentCreditAmount', 10, '2014-01-01 00:00:00.000', '2014-03-31 00:00:00.000', '', '', '', 'mac01'
		(30)	exec dbo.spqGetCRM30Report 'GetNewAgentCreditRolling', 10, '2009-01-21 00:00:00.000', '2014-04-28 00:00:00.000', '', '', '', 'mac01'
		(32)	exec dbo.spqGetCRM30Report 'GetAgentChipBookMoreThanMarker', 10, '', '', '201302', '', '', 'mac01' 
		(33)	exec dbo.spqGetCRM30Report 'GetCreditRollingNonCompliance', 10, '', '', '201302', '', '', 'mac01' 	
		(36)	exec dbo.spqGetCRM30Report 'GetCreditIncreaseAgent', 10, '', '', '201302', '', '', 'mac01' 
		(37)	exec dbo.spqGetCRM30Report 'GetWeekRolling5Times', 10, '2009-01-21 00:00:00.000', '2014-04-28 00:00:00.000', '', '', '', 'mac01' 
		
		(C1)	exec dbo.spqGetCRM30Report 'VIPSubstandardRolling', 0, '', '', '', '201405', '', '', 'mac01', 0, 1 
		(C2)	exec dbo.spqGetCRM30Report 'AgentCheckInRanking', 0, '', '', '', '201405', '', '', 'mac01', 0, 1
		(C3)	exec dbo.spqGetCRM30Report 'AgentCheckInRolling', 0, '', '', '', '201405', '', '', 'mac01', 0, 1
		(C4)	exec dbo.spqGetCRM30Report 'AgentHasCreditNoRolling', 0, '', '', '', '201405', '', '', 'mac01', 0, 1
		(C5)	exec dbo.spqGetCRM30Report 'AgentRollingToCreditRatio', 0, '', '', '', '201405', '', '', 'mac01', 1000000000, 0 
		(C6)	exec dbo.spqGetCRM30Report 'AgentHasCreditRolling', 0, '', '', '', '201406', '', '', 'mac01', 0, 1
		(C7)	exec dbo.spqGetCRM30Report 'AgentHasCreditSummary', 0, '', '', '', '201406', '', '', 'mac01', 0, 1
		(C8)	exec dbo.spqGetCRM30Report 'AgentLikeAccountRolling', 0, '1000010016', '', '', '201405', '', '', 'mac01', 0, 1
		(NC1)	exec dbo.spqGetCRM30Report 'AgentNoCreditSummary', 0, '', '', '', '201404', '', '', 'mac01', 0, 1
		(NC2)	exec dbo.spqGetCRM30Report 'AgentNoCreditHasInterestHasRolling', 0, '', '', '', '201404', '', '', 'mac01', 0, 1
		(NC3)	exec dbo.spqGetCRM30Report 'AgentNoCreditHighCapital', 0, '', '2010-05-20', '2014-05-27', '', '', '', 'mac01', 100000000, 1
		(NC4)	exec dbo.spqGetCRM30Report 'AgentNoCreditRollingOver10M', 0, '', '', '', '201405', '', '', 'mac01', 0, 1
		(NC5)	exec dbo.spqGetCRM30Report 'AgentNoCreditRollingRanking', 0, '', '', '', '201405', '', '', 'mac01', 0, 1
		(J2)	exec dbo.spqGetCRM30Report 'AgentRollingUpDown', 0, '', '', '', '', '2014', '1', 'mac01', 0, 1
		(J3)	exec dbo.spqGetCRM30Report 'AgentOutstandingIOU', 0, '', '2014-04-23', '2014-04-24', '', '', '', 'mac01', 0, 1
		(J8)	exec dbo.spqGetCRM30Report 'AgentFirstMarkerRolling', 0, '', '', '', '201404', '', '', 'mac01', 0, 1
		(J10)   exec dbo.spqGetCRM30Report 'AgentOperateExternal', 0, '', '2014-05-23', '2014-05-30', '', '', '', 'mac01', 0, 1
		(J12)	exec dbo.spqGetCRM30Report 'AgentRollingNewRecord', 0, '', '', '', '201404', '', '', 'mac01', 0, 1
		(J1,J4,J5,J6,J11) exec dbo.spqGetCRM30Report 'AgentSingleInfo', 0, '1000010180',  '2014-05-23', '2014-05-30', '', '', '', 'mac01', 0, 1 
		(J9)
	*/
	@pAPIName NVARCHAR(50)
	,@pCompNo INT
	,@pCageCodeIn VARCHAR(14)
	,@pAgentCodeIn VARCHAR(MAX)
	,@pFromDate DATETIME2(7)
	,@pToDate DATETIME2(7)
	,@pYearMth VARCHAR(6)
	,@pYear VARCHAR(4)
	,@pSeason VARCHAR(1)
	,@pLocationGrp VARCHAR(15) = ''
	,@pCreditAmt NUMERIC(18,4) = -1
	,@pPageNo INT = 0
	,@pLineGrp VARCHAR(14) 
	)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sPageSize INT = 500

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFromDate, '1900-01-01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCapitalTran VARCHAR(1),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eCapitalTran';
		SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCapitalTran OUTPUT;	--varchar(1)

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	DECLARE @sRtnLst TABLE (
		wRecType VARCHAR(1)
		,
		--agent info
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(20)
		,wAgentCName NVARCHAR(50)
		,wAgentCode_Display NVARCHAR(40)
		,wTel NVARCHAR(150)
		,wProvince NVARCHAR(30)
		,wLang1 VARCHAR(5)
		,wLineGrp NVARCHAR(10)
		,wShareGrp NVARCHAR(10)
		,wAccountType VARCHAR(15)
		,wAgentType VARCHAR(15)
		,wLevelType VARCHAR(15)
		,wOverseasFrequency NVARCHAR(30)
		,wRemark NVARCHAR(500)
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCName NVARCHAR(30)
		,wFollowBusAssistant NVARCHAR(40)
		,wFollowMktAssistant NVARCHAR(40)
		,wIsEmployed NVARCHAR(5)
		,wCreateDate DATETIME
		,wIOUPenaltyAmt NUMERIC(18, 4) DEFAULT 0
		,
		--credit info
		wCapitalAmt NUMERIC(18, 4) DEFAULT 0
		,wCapitalAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wURemark VARCHAR(20)
		,wURemarkDiff VARCHAR(20)
		,wMthInterestAmt NUMERIC(18, 4) DEFAULT 0
		,wMthInterestAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wMasterCasinoCreditAmt NUMERIC(18, 4) DEFAULT 0
		,wMasterCasinoCreditAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditAmt NUMERIC(18, 4) DEFAULT 0
		,wCreditAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditCapitalAmt NUMERIC(18, 4) DEFAULT 0
		,wCreditCapitalAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wCashLoanAmt NUMERIC(18, 4) DEFAULT 0
		,wCashLoanAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditAmtYellow NUMERIC(18, 4) DEFAULT 0
		,wCreditAmtYellowDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditYellow_Type VARCHAR(2)
		,wCreditYellow_TypeDiff VARCHAR(2)
		,wCreditAmtForeign NUMERIC(18, 4) DEFAULT 0
		,wCreditAmtForeignDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditForeign_Type VARCHAR(2)
		,wCreditForeign_TypeDiff VARCHAR(2)
		,wFreezeAmt NUMERIC(18, 4) DEFAULT 0
		,wCreditType VARCHAR(10) 
		,wNewCrQty INT	--	首批
		,wAddCrQty INT	--	加額 
		,wLessCrQty INT	--	減額
		,wMPauseQty INT	-- 停M
		,
		--game info
		wRollingPast7Day NUMERIC(22, 4) DEFAULT 0
		,wRollingPast3Month NUMERIC(22, 4) DEFAULT 0
		,wRollingAvgPast3Mth NUMERIC(22, 4) DEFAULT 0
		,wRollingThisMonth NUMERIC(22, 4) DEFAULT 0
		,wRollingCashIOU NUMERIC(22, 4) DEFAULT 0
		,wGameTime NVARCHAR(20) DEFAULT 0
		,wCapital1stCheckIn DATETIME
		,wCapitalCheckIn NUMERIC(22, 4) DEFAULT 0
		,wCapitalMax NUMERIC(22, 4) DEFAULT 0
		,wCapitalAvg NUMERIC(22, 4) DEFAULT 0
		,wCheckInCnt INT DEFAULT 0
		,wCheckInCntThisMonth INT DEFAULT 0
		,wCheckInCntPrevious1Month INT DEFAULT 0
		,wCheckInCntPrevious2Month INT DEFAULT 0
		,wCheckInCntPrevious3Month INT DEFAULT 0
		,wLastCheckInDateTime	DATETIME
		,wRolling NUMERIC(22, 4) DEFAULT 0
		,wRollingDnLvl NUMERIC(22, 4) DEFAULT 0
		,wRollingTotal NUMERIC(22, 4) DEFAULT 0
		,wRollingDiffRatio NUMERIC(22, 4) DEFAULT 0
		,wWinLoss NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatio NUMERIC(22, 4) DEFAULT 0
		,wRollingUpDn NVARCHAR(5)
		,wRollToCash NUMERIC(18,4)	DEFAULT 0	-- 本戶轉碼和現金轉碼比例
		,wRollToIOU NUMERIC(18,4)	DEFAULT 0	-- 本戶轉碼和批額轉碼比例
		,wRollCashToIOU NUMERIC(18,4)	DEFAULT 0 -- 現金轉碼和批額轉碼比例
		,wRollingPrevious3Month  NUMERIC(22, 4) DEFAULT 0
		,wWinlossPrevious3Month  NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatioPrevious3Month  NUMERIC(22, 4) DEFAULT 0 			
		,wRollingPrevious2Month  NUMERIC(22, 4) DEFAULT 0
		,wWinlossPrevious2Month  NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatioPrevious2Month  NUMERIC(22, 4) DEFAULT 0				
		,wRollingPrevious1Month	 NUMERIC(22, 4) DEFAULT 0
		,wWinlossPrevious1Month	 NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatioPrevious1Month  NUMERIC(22, 4) DEFAULT 0		
		,wWinlossThisMonth	 NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatioThisMonth  NUMERIC(22, 4) DEFAULT 0
		,wRollingMax NUMERIC(22, 4) DEFAULT 0
		,wRollingMaxPast NUMERIC(22, 4) DEFAULT 0
		,wRollingMaxRatio NUMERIC(18,4)	DEFAULT 0
		,wRollingMonthRatio NUMERIC(18,4)	DEFAULT 0
		,
		-- IOU
		wCashIOUOutAmt NUMERIC(18, 4) DEFAULT 0
		,wCashIOUOutCnt	INT DEFAULT 0
		,wChip_B NUMERIC(18, 4) DEFAULT 0
		,wMaxOverdueDay INT DEFAULT 0
		,wTotOverdueAmt NUMERIC(18, 4) DEFAULT 0
		,wLastIOUDateTime DATETIME
		,wFirstIOUDateTime DATETIME
		,
		-- CapitalTran
		wMthInterestDespoit NUMERIC(18, 4) DEFAULT 0
		,
		-- Sorting
		wSort1 NVARCHAR(20)
		,wSort2 NVARCHAR(20)
		,wSort3 NVARCHAR(20)
		,
		-- (29), (30)
		wYear VARCHAR(4)
		,wMonth VARCHAR(2)
		,
		-- (32)
		wTotCashChip DECIMAL(18, 4) DEFAULT 0
		,wRefNo VARCHAR(15)
		,wIOUOverDueAmt DECIMAL(18, 4) DEFAULT 0

		,wPageNo INT DEFAULT 0
		);

	--select * from @sRtnLst
	--return;
	-- The AgentCodeIn List Filter will be stored here
	CREATE TABLE #sTmpLevelLst (
		wAgentCodeIn varchar(14)
		,wLvlAgentCodeIn varchar(14)
		)

	-- Store the rest agent info according to #sAgentCodeInLst
	CREATE TABLE #sAgentLst (
		--agent info
		wAgentCodeIn varchar(14)
		,wAgentCode NVARCHAR(20)
		,wAgentCName NVARCHAR(50)
		,wAgentCode_Display NVARCHAR(40)
		,wTel NVARCHAR(150)
		,wProvince NVARCHAR(30)
		,wLang1 VARCHAR(5)
		,wLineGrp nvarchar(10)
		,wShareGrp NVARCHAR(20)
		,wAccountType VARCHAR(15)
		,wAgentType VARCHAR(15)
		,wLevelType VARCHAR(15)
		,wOverseasFrequency NVARCHAR(30)
		,wRemark NVARCHAR(500)
		,wUpLvlAgentCodeIn varchar(14)
		,wUpLvlAgentCName NVARCHAR(30)
		,
		-- Sorting
		wSort1 NVARCHAR(20)
		,wSort2 NVARCHAR(20)
		,wSort3 NVARCHAR(20)
		,
		--extent
		wRolling DECIMAL(18, 4)
		,wPercentage DECIMAL(18, 4)
		,wMonth INT
		,wCreditAmt DECIMAL(18, 4)
		-- (37)
		,wIsEmployed NVARCHAR(5)
		,wCreateDate DATETIME
		,wRollingUpDn	NVARCHAR(3)
		,wCreditType VARCHAR(10)
		,wNewCrQty INT
		,wAddCrQty INT
		,wLessCrQty INT
		,wMPauseQty INT	
		,wCashLoanAmt  NUMERIC(18, 4)
		,wPageNo int DEFAULT 0
		,wRollingCashIOU NUMERIC(22, 4)
		,wIOUPenaltyAmt NUMERIC(18, 4) DEFAULT 0
		)

	CREATE TABLE #sAgentLstTemp (
		wAgentCodeIn varchar(14)
		,wCreditAmt DECIMAL(18, 4)
		)

	DECLARE @sDefaultMainCompNo INT
		,@sDefaultMainCageCodeIn varchar(14)
		,@sCompNo INT
		,@sCageCodeIn varchar(14)
		,@sCapitalAmt2 NUMERIC(18, 4) = 1000000
		,@sFromDate DATETIME2(7)
		,@sToDate DATETIME2(7)
		,@s7DaysB4ToDate DATETIME2(7)
		,@sYear varchar(4)
		,@sMonth varchar(2)
		,@sYearMth varchar(6)
		,@sPastYearMth1 NVARCHAR(6)
		,@sPastYearMth2 NVARCHAR(6)
		,@sPastYearMth3 NVARCHAR(6)
		,@sPeriodCodeIn varchar(14)
		,@sPastPeriodCodeIn varchar(14)
		,@sSorting NVARCHAR(12)

	SET @pCompNo = 0;
	SET @pCageCodeIn = '';
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @pLocationGrp)
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @pCompNo AND wCageCode ='001'
	SET @sCompNo = CASE WHEN @pCompNo = 0 THEN @sDefaultMainCompNo ELSE @pCompNo END
	SET @sCageCodeIn = CASE WHEN @pCageCodeIn ='' THEN @sDefaultMainCageCodeIn ELSE @pCageCodeIn END
	SET @pLineGrp = ISNULL(@pLineGrp,'')

	;WITH cteAATT AS (
	   SELECT vaatt.RowID,
			vaatt.wDate,
			vaatt.wAgentCodeIn,
			vaatt.wAccountTypeToNum,
			vaatt.wCompNo FROM arch.vwAgentAccountTypeTran AS vaatt
	   UNION ALL
	   SELECT eaatt.RowID,
			eaatt.wDate,
			eaatt.wAgentCodeIn,
			eaatt.wAccountTypeToNum,
			eaatt.wCompNo FROM dbo.eAgentAccountTypeTran AS eaatt
	)
	SELECT * INTO #sAllAgentAccountTypeTran FROM cteAATT;

	IF (ISNULL(@pYearMth, '') != '')
	BEGIN
		SET @sYearMth = @pYearMth
		SET @sYear = LEFT(@sYearMth, 4)
		SET @sMonth = RIGHT(@sYearMth, 2)

		SELECT @sToDate = wEndDate
			,@sFromDate = wStartDate
		FROM mSettlePeriod
		WHERE wCompNo = @sCompNo
			AND wCageCodeIn = @sCageCodeIn
			AND wYear = @sYear
			AND wMonth = @sMonth
	END
	ELSE IF (
			ISNULL(@pYear, '') != ''
			AND ISNULL(@pSeason, '') != ''
			)
	BEGIN
		SELECT @sFromDate = wStartDate
		FROM mSettlePeriod
		WHERE wCompNo = @sCompNo
			AND wCageCodeIn = @sCageCodeIn
			AND wYear = @pYear
			AND wMonth = (CASE WHEN @pSeason = 1 THEN '01' WHEN @pSeason = 2 THEN '04' WHEN @pSeason = 3 THEN '07' ELSE '10' END)

		SELECT @sToDate = wEndDate
		FROM mSettlePeriod
		WHERE wCompNo = @sCompNo
			AND wCageCodeIn = @sCageCodeIn
			AND wYear = @pYear
			AND wMonth = (CASE WHEN @pSeason = 1 THEN '03' WHEN @pSeason = 2 THEN '06' WHEN @pSeason = 3 THEN '09' ELSE '12' END)

		-- should not be using these
		SELECT @sYearMth = wYear + wMonth
		FROM mSettlePeriod
		WHERE wCompNo = @sCompNo
			AND wCageCodeIn = @sCageCodeIn
			AND wEndDate = @sToDate

		SET @sYear = LEFT(@sYearMth, 4)
		SET @sMonth = RIGHT(@sYearMth, 2)
	END
	ELSE IF (
			@pFromDate IS NOT NULL
			AND @pToDate IS NOT NULL
			)
	BEGIN
		SET @sToDate = @pToDate
		SET @sFromDate = @pFromDate

		SELECT @sYearMth = wYear + wMonth
		FROM mSettlePeriod
		WHERE @sToDate BETWEEN wStartDate AND wEndDate
			AND wCompNo = @sCompNo
			AND wCageCodeIn = @sCageCodeIn
		SET @sYear = LEFT(@sYearMth, 4)
		SET @sMonth = RIGHT(@sYearMth, 2)
	END

	SET @s7DaysB4ToDate = DATEADD(day, - 7, @sToDate)
	SET @sPastYearMth1 = substring(convert(VARCHAR, (dateadd(month, - 1, convert(DATE, @sYearMth + '01'))), 112), 1, 6)
	SET @sPastYearMth2 = substring(convert(VARCHAR, (dateadd(month, - 2, convert(DATE, @sYearMth + '01'))), 112), 1, 6)
	SET @sPastYearMth3 = substring(convert(VARCHAR, (dateadd(month, - 3, convert(DATE, @sYearMth + '01'))), 112), 1, 6)
	SET @sSorting = ''

	SELECT TOP 1 @sPeriodCodeIn = wPeriodCodeIn
	FROM mSettlePeriod
	WHERE wCompNo = @sCompNo
		AND wCageCodeIn = @sCageCodeIn
		AND wYear = @sYear
		AND wMonth = @sMonth

	SELECT @sPastPeriodCodeIn = wPeriodCodeIn
	FROM mSettlePeriod
	WHERE wYear + wMonth = @sPastYearMth1
		AND wCompNo = @sCompNo
		AND wCageCodeIn = @sCageCodeIn
	/*** Get Agent List ***/
	--testing
	--INSERT INTO #sAgentLst VALUES ('1000010239', 'AAV616', '2Flat', N'aav組616', '123123123', '1', 'HKG', '', 'NORMAL', 'AGENT', 'Lvl', 'everyday', 'no comment', '1000010180', 'AA1', '1', '2', '3', 0 , 0)

	--SELECT @sPeriodCodeIn as PeriodCodeIn, @sCompNo as CompNo, @sYear as wYear, @sMonth as wMonth, @sToDate as ToDate, @sFromDate as FromDate, @pSeason as Season

	/*#####################
	  #	1-37 are old but still in use for V-line and reports!
	*/	
	--GetSubstandardVIPRollingAgent (1)
	IF (@pApiName = 'GetSubstandardVIPRollingAgent')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteExcludeAgent AS
		(
			SELECT wAgentCodeIn
			FROM cteAllRollTran
			WHERE wPeriodCodeIn = @sPastPeriodCodeIn
			GROUP BY wAgentCodeIn
			HAVING sum(wRolling) > 100000000
		), cteRollingSum AS
		(
			SELECT  r.wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM magent m
			LEFT JOIN cteAllRollTran r
				ON m.wAgentCodeIn = r.wAgentCodeIn
					AND m.wAccountType IN ('3', '4', '5', '6', '7')
					AND wPeriodCodeIn = @sPeriodCodeIN
					AND NOT EXISTS (
							Select 1 FROM cteExcludeAgent ea Where ea.wAgentCodeIn = r.wAgentCodeIn
						)
					AND ISNULL(wRefNoBPlay,'') = ''
					AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)  --20170512  R#30577 加上wLineGrp處理
			GROUP BY r.wAgentCodeIn
			HAVING sum(wRolling) < 100000000
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT A.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM cteRollingSum A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN mAgent upA 
			ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
	END
			--GetAgentHasRollingNoCredit (2)
	ELSE IF (@pAPIName = 'GetAgentHasRollingNoCredit')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wInDateTime, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wInDateTime, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		),
		cteAllCapitalTran AS (
			SELECT RowID, wAgentCodeIn, wType, wStatus, wOrgDate FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wType, wStatus, wOrgDate FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArchCapitalTran = 'Y'
		),
		cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT A.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT C.wAgentCodeIn
			FROM cteAllCapitalTran C
			INNER JOIN cteAllRollTran R
				ON C.wAgentCodeIn = R.wAgentCodeIn
			WHERE C.wType = 'M'
				AND C.wStatus = 'O'
				AND wOrgDate >= @sFromDate
				AND wOrgDate <= @sToDate
				AND R.wInDateTime >= @sFromDate
				AND R.wInDateTime <= @sToDate
				AND ISNULL(R.wRefNoBPlay,'') = ''
				AND (
					C.wAgentCodeIn IN (
						SELECT A.wAgentCodeIn
						FROM cteAllCreditTran C
						INNER JOIN (
							SELECT wAgentCodeIn
								,Max(wCreateDate) AS wCreateDate
							FROM cteAllCreditTran
							WHERE wCreateDate <= @sFromDate
							GROUP BY wAgentCodeIn
							) A
							ON A.wAgentCodeIn = C.wAgentCodeIn
								AND A.wCreateDate = C.wCreateDate
						WHERE wCreditAmt = 0
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM cteAllCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING SUM(wCreditAmt) = 0
								)
						)
					OR C.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM cteAllCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING SUM(wCreditAmt) = 0
						)
					)
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetAgentRolling3Months (3)
	ELSE IF (@pApiName = 'GetAgentRolling3Months')
	BEGIN

		DECLARE @sPastYearMth varchar(6)
			,@sPastTwoYearMth varchar(6)
			,
			--@sPastPeriodCodeIn varchar(14),
			@sPastTwoPeriodCodeIn varchar(14)

		SELECT @sPastTwoPeriodCodeIn = wPeriodCodeIn
		FROM mSettlePeriod
		WHERE wYear + wMonth = @sPastTwoYearMth
			AND wCompNo = @sCompNo
			AND wCageCodeIn = @sCageCodeIn

		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteMatchList AS
		(
			SELECT *
			FROM cteAllRollTran
			WHERE wRolling > 0
				AND wPeriodCodeIn = @sPeriodCodeIn
				AND ISNULL(wRefNoBPlay,'') = ''
				
			UNION
				
			SELECT *
			FROM cteAllRollTran
			WHERE wRolling > 0
				AND wPeriodCodeIn = @sPastPeriodCodeIn
				AND ISNULL(wRefNoBPlay,'') = ''
				
			UNION
				
			SELECT *
			FROM cteAllRollTran
			WHERE wRolling > 0
				AND wPeriodCodeIn = @sPastTwoPeriodCodeIn
				AND ISNULL(wRefNoBPlay,'') = ''
		), cteAgentList AS 
		(
			SELECT DISTINCT A.wAgentCodeIn From cteMatchList A 
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT m.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM cteAgentList R
		LEFT JOIN magent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN dbo.mAgent upA ON m.wUpLvlAgentCodeIn = upA.wAgentCodeIn
		WHERE m.wAccountType NOT IN ('3', '4', '5', '6', '7')
			AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetMonthlyActiveAgent (4)
	ELSE IF (@pApiName = 'GetMonthlyActiveAgent')
	BEGIN
		--INSERT INTO #sAgentLst VALUES ('1000010239', 'AAV616', '2Flat', N'aav組616', '123123123', '1', 'HKG', '', 'NORMAL', 'AGENT', 'Lvl', 'everyday', 'no comment', '1000010180', 'AA1', '1', '2', '3', 0 , 0)
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wPeriodCodeIn, wRolling, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wPeriodCodeIn, wRolling, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteAgentList AS
		(
			SELECT DISTINCT wAgentCodeIn
			FROM cteAllRollTran
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND wRolling > 0
				AND ISNULL(wRefNoBPlay,'') = ''
			GROUP BY wAgentCodeIn
			HAVING count(wAgentCodeIn) >= 10
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT TOP 20 r.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM cteAgentList R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN mAgent upA
			ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetAgentWinLossTop20 (5)
	ELSE IF (@pApiName = 'GetAgentWinLossTop20')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteAllCustWinLossTran AS (
			SELECT RowID, wWinLoss, wRollTranNo, wDate, wCompNo, wCageCodeIn FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wWinLoss, wRollTranNo, wDate, wCompNo, wCageCodeIn FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
		) ,cteAgentList AS
		(
			SELECT r.wAgentCodeIn
				,sum(c.wWinLoss) AS TotWinLoss
			FROM cteAllCustWinLossTran c
			INNER JOIN cteAllRollTran r
				ON c.wRollTranNo = r.wTranNo
			WHERE c.wDate BETWEEN @sFromDate AND @sToDate
				AND c.wCompNo = 10
				AND c.wCageCodeIn =''
				AND ISNULL(r.wRefNoBPlay,'') = ''
			GROUP BY r.wAgentCodeIn
			HAVING sum(c.wWinLoss) < 0
				--order by TotWinLoss
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM cteAgentList A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN mAgent upA
			ON m.wUpLvlAgentCodeIn = upA.wAgentCodeIn
		WHERE  (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
		ORDER BY A.TotWinLoss
	END
			--GetAgentHighCapitalNoCredit (6)
	ELSE IF (@pApiName = 'GetAgentHighCapitalNoCredit')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wInDateTime, wRolling, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wInDateTime, wRolling, wRefNoBPlay  from dbo.eRollTran WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT R.wAgentCodeIn
			FROM cteAllRollTran R
			WHERE R.wInDateTime >= @sFromDate
				AND R.wInDateTime <= @sToDate
				AND R.wRolling > 3000000
				AND ISNULL(R.wRefNoBPlay,'') = ''
				AND (
					R.wAgentCodeIn IN (
						SELECT A.wAgentCodeIn
						FROM cteAllCreditTran C
						INNER JOIN (
							SELECT wAgentCodeIn
								,Max(wCreateDate) AS wCreateDate
							FROM cteAllCreditTran
							WHERE wCreateDate <= @sFromDate
							GROUP BY wAgentCodeIn
							) A
							ON A.wAgentCodeIn = C.wAgentCodeIn
								AND A.wCreateDate = C.wCreateDate
						WHERE wCreditAmt = 0
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM cteAllCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING SUM(wCreditAmt) = 0
								)
						)
					OR R.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM cteAllCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING SUM(wCreditAmt) = 0
						)
					)
			) a
		LEFT JOIN magent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetSubstandardAgentCreditOver1M (8)
	ELSE IF (@pApiName = 'GetSubstandardAgentCreditOver1M')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wRolling, wRefNoBPlay, wPeriodCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wRefNoBPlay, wPeriodCodeIn from dbo.eRollTran WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT A.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT C.wAgentCodeIn
			FROM cteAllCreditTran C
			WHERE C.wCreateDate <= @sToDate
				AND C.wAgentCodeIn IN (
					SELECT R.wAgentCodeIn
					FROM cteAllRollTran R
					WHERE wPeriodCodeIn = @sPeriodCodeIn
					AND ISNULL(R.wRefNoBPlay,'') = ''
					GROUP BY R.wAgentCodeIn
					HAVING SUM(R.wRolling) = 0
					)
				AND (
					C.wAgentCodeIn IN (
						SELECT A.wAgentCodeIn
						FROM cteAllCreditTran C
						INNER JOIN (
							SELECT wAgentCodeIn
								,Max(wCreateDate) AS wCreateDate
							FROM cteAllCreditTran
							WHERE wCreateDate <= @sFromDate
							GROUP BY wAgentCodeIn
							) A
							ON A.wAgentCodeIn = C.wAgentCodeIn
								AND A.wCreateDate = C.wCreateDate
						WHERE wCreditAmt != 0
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM cteAllCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING SUM(wCreditAmt) != 0
								)
						)
					OR C.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM cteAllCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING SUM(wCreditAmt) != 0
						)
					)
			) A
		LEFT JOIN mAgent m
			ON A.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetAgentCreditOver100KRollUnder1M (9)
	ELSE IF (@pApiName = 'GetAgentCreditOver100KRollUnder1M')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wRolling
			)
		SELECT R.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,R.wRolling
		FROM (
			SELECT wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM cteAllRollTran
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND wAgentCodeIn IN (
					SELECT A.wAgentCodeIn
					FROM cteAllCreditTran C
					INNER JOIN (
						SELECT wAgentCodeIn
							,Max(wCreateDate) AS wCreateDate
						FROM cteAllCreditTran
						WHERE wCreateDate <= @sToDate
						GROUP BY wAgentCodeIn
						) A
						ON A.wAgentCodeIn = C.wAgentCodeIn
							AND A.wCreateDate = C.wCreateDate
					WHERE wCreditAmt >= 10000000
					)
				AND ISNULL(wRefNoBPlay,'') = ''
			GROUP BY wAgentCodeIn
			HAVING sum(wRolling) < 100000000
			) R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetAgentRollingOver10MNoCredit (10)
	ELSE IF (@pApiName = 'GetAgentRollingOver10MNoCredit')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wPeriodCodeIn, wRolling, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wPeriodCodeIn, wRolling, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT R.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT *
			FROM cteAllRollTran r
			WHERE r.wPeriodCodeIn = @sPeriodCodeIn
				AND wRolling >= 100000000
				AND ISNULL(r.wRefNoBPlay,'') = ''
				AND (
					r.wAgentCodeIn IN (
						SELECT A.wAgentCodeIn
						FROM cteAllCreditTran C
						INNER JOIN (
							SELECT wAgentCodeIn
								,Max(wCreateDate) AS wCreateDate
							FROM cteAllCreditTran
							WHERE wCreateDate <= @sFromDate
							GROUP BY wAgentCodeIn
							) A
							ON A.wAgentCodeIn = C.wAgentCodeIn
								AND A.wCreateDate = C.wCreateDate
						WHERE wCreditAmt = 0
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM cteAllCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING SUM(wCreditAmt) = 0
								)
						)
					OR r.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM cteAllCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING SUM(wCreditAmt) = 0
						)
					)
			) R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetNewAgentRollingRanking (11)
	ELSE IF (@pApiName = 'GetNewAgentRollingRanking')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wPeriodCodeIn, wRolling, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wPeriodCodeIn, wRolling, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wRolling
			)
		SELECT r.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCname AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,Sum(r.wRolling) AS wRolling
		FROM magent m
		INNER JOIN cteAllRollTran r
			ON m.wAgentCodeIn = r.wAgentCodeIn
		LEFT JOIN dbo.mAgent upA ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
		WHERE (DATEDIFF(DAY, m.wCreateDate, @sToDate) <= 7)
		AND ISNULL(r.wRefNoBPlay,'') = ''
		AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
		GROUP BY r.wAgentCodeIn
			,m.wAgentCode
			,m.wCName
			,m.wTel
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCname
			,m.wSort1
			,m.wSort2
			,m.wSort3
		ORDER BY wRolling DESC
	END
			--GetAgentBookingProgressive (14)
	ELSE IF (@pApiName = 'GetAgentBookingProgressive')
	BEGIN
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT DISTINCT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT wAgentCodeIn
				,max(wdate) AS maxDate
				,min(wdate) AS minDate
			FROM #sAllAgentAccountTypeTran
			WHERE wDate >= @sFromDate
				AND wDate <= @sToDate
			GROUP BY wAgentCodeIn
			) A
		LEFT JOIN (
			SELECT RowId
				,wdate
				,wAccountTypeToNum
				,wAgentCodeIn
			FROM #sAllAgentAccountTypeTran
			) B
			ON A.maxDate = B.wdate
				AND A.wAgentCodeIn = B.wAgentCodeIn
		LEFT JOIN (
			SELECT RowId
				,wdate
				,wAccountTypeToNum
				,wAgentCodeIn
			FROM #sAllAgentAccountTypeTran
			) C
			ON A.minDate = C.wdate
				AND A.wAgentCodeIn = C.wAgentCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = A.wAgentCodeIn
		WHERE B.wAccountTypeToNum > C.wAccountTypeToNum
		AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetAgentBookingRegressive (15)
	ELSE IF (@pApiName = 'GetAgentBookingRegressive')
	BEGIN
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT wAgentCodeIn
				,max(wdate) AS maxDate
				,min(wdate) AS minDate
			FROM #sAllAgentAccountTypeTran
			WHERE wDate >= @sFromDate
				AND wDate <= @sToDate
			GROUP BY wAgentCodeIn
			) A
		LEFT JOIN (
			SELECT RowId
				,wdate
				,wAccountTypeToNum
				,wAgentCodeIn
			FROM #sAllAgentAccountTypeTran
			) B
			ON A.maxDate = B.wdate
				AND A.wAgentCodeIn = B.wAgentCodeIn
		LEFT JOIN (
			SELECT RowId
				,wdate
				,wAccountTypeToNum
				,wAgentCodeIn
			FROM #sAllAgentAccountTypeTran
			) C
			ON A.minDate = C.wdate
				AND A.wAgentCodeIn = C.wAgentCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = A.wAgentCodeIn
		WHERE B.wAccountTypeToNum < C.wAccountTypeToNum
			AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetMarkerOutstandingAppointment (16)
	ELSE IF (@pApiName = 'GetMarkerOutstandingAppointment')
	BEGIN
		WITH cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wStatus, wdate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wStatus, wdate FROM arch.vwIOUTran AS vit
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wStatus, wCheckOutDateTime FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wStatus, wCheckOutDateTime FROM arch.vwSpecialIOUTran AS vsit
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT iou.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT wAgentCodeIn
			FROM cteAllIOUTran cait
			WHERE wStatus = 'O'
				AND wdate <= @sToDate
			
			UNION
			
			SELECT DISTINCT wAgentCodeIn
			FROM cteAllSpecialIOUTran
			WHERE wStatus = 'O'
				AND wCheckOutDateTime <= @sToDate
			) iou
		LEFT JOIN mAgent m
			ON iou.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetNoMarkerList (20)
	ELSE IF (@pApiName = 'GetNoMarkerList')
	BEGIN
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wURemark FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wURemark FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT A.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT c.wAgentCodeIn
			FROM cteAllCreditTran c
			WHERE wURemark = 'PAUSE'
				AND c.wCreateDate >= @sFromDate
				AND c.wCreateDate <= @sToDate
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetLatest30DaysFirstMarkerAccount (22)
	ELSE IF (@pApiName = 'GetLatest30DaysFirstMarkerAccount')
	BEGIN
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT C.wAgentCodeIn
			FROM cteAllCreditTran c
			WHERE DATEDIFF(DAY, c.wCreateDate, @sToDate) <= 30
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetVVIPInDecreaseAgentList (26)
	ELSE IF (@pApiName = 'GetVVIPInDecreaseAgentList')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteCurrMth AS
		(
			SELECT a.wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM cteAllRollTran R
			INNER JOIN mAgent a
				ON R.wAgentCodeIn = a.wAgentCodeIn
			WHERE wPeriodCodeIn = @sPeriodCodeIn AND
				 a.wAccountType IN ('3', '4', '5', '6', '7')
				AND ISNULL(R.wRefNoBPlay,'') = ''
				AND (@pLineGrp = '' OR  a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
			GROUP BY a.wAgentCodeIn
		), ctePastMth AS
		(
			SELECT a.wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM cteAllRollTran R
			INNER JOIN mAgent a
				ON R.wAgentCodeIn = a.wAgentCodeIn
			WHERE wPeriodCodeIn = @sPastPeriodCodeIn AND
				 a.wAccountType IN ('3', '4', '5', '6', '7')
				AND ISNULL(R.wRefNoBPlay,'') = ''
				AND (@pLineGrp = '' OR  a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
			GROUP BY a.wAgentCodeIn
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wPercentage
			)
		SELECT CurrMth.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,((CurrMth.wRolling - PastMth.wRolling) / CASE WHEN (PastMth.wRolling = 0) THEN 1 ELSE PastMth.wRolling END) * 100 AS wPercentage
		FROM cteCurrMth AS CurrMth
		INNER JOIN ctePastMth PastMth
			ON CurrMth.wAgentCodeIn = PastMth.wAgentCodeIn
		LEFT JOIN mAgent m
			ON CurrMth.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN dbo.mAgent upA
			ON m.wUpLvlAgentCodeIn = upA.wAgentCodeIn
		WHERE abs(((CurrMth.wRolling - PastMth.wRolling) / CASE WHEN (PastMth.wRolling = 0) THEN 1 ELSE PastMth.wRolling END)) > 0.25
	END
			--GetCreditAndRollingList (27)
	ELSE IF (@pApiName = 'GetCreditAndRollingList')
	BEGIN
		DECLARE @sLineGrpName VARCHAR(100)

		SET @sLineGrpName = ''

		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			(
				SELECT c.wAgentCodeIn
				FROM cteAllCreditTran c
				INNER JOIN (
					SELECT wAgentCodeIn
						,MAX(wCreateDate) AS wCreateDate
					FROM cteAllCreditTran
					WHERE wCreateDate <= @sFromDate
					GROUP BY wagentcodein
					) a
					ON c.wAgentCodeIn = a.wAgentCodeIn
						AND c.wCreateDate = a.wCreateDate
				WHERE wCreditAmt != 0
				)
			
			UNION
			
			SELECT c.wAgentCodeIn
			FROM cteAllCreditTran C
			WHERE wCreateDate <= @sToDate
				AND wCreateDate >= @sFromDate
			GROUP BY c.wAgentCodeIn
			HAVING SUM(wCreditAmt) != 0
			) a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetFollowZZSAccount (28)
	ELSE IF (@pApiName = 'GetFollowZZSAccount')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteAgentList AS
		(
			SELECT DISTINCT r.wAgentCodeIn
			FROM cteAllRollTran r
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND wRolling > 1000000
				AND ISNULL(r.wRefNoBPlay,'') = ''
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM cteAgentList a
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN mAgent upA
			ON m.wUpLvlAgentCodeIn = upA.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetAgentCreditAmount (29)
	ELSE IF (@pApiName = 'GetAgentCreditAmount')
	BEGIN
		INSERT INTO @sRtnLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wLineGrp
			,wYear
			,wMonth
			,wCapitalAmt
			,wMthInterestAmt
			,wMasterCasinoCreditAmt
			,wCreditAmt
			,wCreditCapitalAmt
			,wCashLoanAmt
			)
		SELECT vw.wAgentCodeIn
			,max(m.wAgentCode) AS wAgentCode
			,max(m.wCName) AS wCName
			,max(m.wAgentCode_Display) AS wAgentCode_Display
			,max(m.wTel) AS wTel
			,max(m.wLineGrp)
			,Year(vw.wCreateDate) wYear
			,Month(vw.wCreateDate) wMonth
			,SUM(ISNULL(vw.wCapitalAmt, 0)) AS wCapitalAmt
			,SUM(ISNULL(wMthInterestAmt, 0)) AS wMthInterestAmt
			,SUM(ISNULL(wMasterCasinoCreditAmt, 0)) AS wMasterCasinoCreditAmt
			,SUM(ISNULL(wCreditAmt, 0)) AS wCreditAmt
			,SUM(ISNULL(wCreditCapitalAmt, 0)) AS wCreditCapitalAmt
			,SUM(ISNULL(wCashLoanAmt, 0)) AS wCashLoanAmt
		FROM vwAgentCredit vw
		LEFT JOIN mAgent m
			ON vw.wAgentCodeIn = m.wAgentCodeIn
		WHERE vw.wCreateDate BETWEEN @sFromDate AND @sToDate
			AND m.wType = 'Agent'
			AND m.wAccountType NOT IN ('NEW')
			AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
		GROUP BY vw.wAgentCodeIn
			,Year(vw.wCreateDate)
			,Month(vw.wCreateDate)
		HAVING SUM(ISNULL(vw.wCapitalAmt, 0)) + SUM(ISNULL(wMthInterestAmt, 0)) + SUM(ISNULL(wMasterCasinoCreditAmt, 0)) + SUM(ISNULL(wCreditAmt, 0)) + SUM(ISNULL(wCreditCapitalAmt, 0)) + SUM(ISNULL(wCashLoanAmt, 0)) > 0
		ORDER BY vw.wAgentCodeIn
			,wYear
			,wMonth

		SELECT *
		FROM @sRtnLst

		RETURN
	END
			--GetNewAgentCreditRolling (30)
	ELSE IF (@pApiName = 'GetNewAgentCreditRolling')
	BEGIN
		INSERT INTO @sRtnLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wLineGrp
			,wYear
			,wMonth
			,wCapitalAmt
			,wMthInterestAmt
			,wMasterCasinoCreditAmt
			,wCreditAmt
			,wCreditCapitalAmt
			,wCashLoanAmt
			)
		SELECT vw.wAgentCodeIn
			,max(m.wAgentCode)
			,max(m.wCName) AS wCName
			,max(m.wAgentCode_Display)
			,max(m.wTel) AS wTel
			,max(m.wLineGrp)
			,Year(vw.wCreateDate) wYear
			,Month(vw.wCreateDate) wMonth
			,SUM(ISNULL(vw.wCapitalAmt, 0)) AS wCapitalAmt
			,SUM(ISNULL(wMthInterestAmt, 0)) AS wMthInterestAmt
			,SUM(ISNULL(wMasterCasinoCreditAmt, 0)) AS wMasterCasinoCreditAmt
			,SUM(ISNULL(wCreditAmt, 0)) AS wCreditAmt
			,SUM(ISNULL(wCreditCapitalAmt, 0)) AS wCreditCapitalAmt
			,SUM(ISNULL(wCashLoanAmt, 0)) AS wCashLoanAmt
		FROM vwAgentCredit vw
		LEFT JOIN mAgent m
			ON vw.wAgentCodeIn = m.wAgentCodeIn
		WHERE vw.wCreateDate BETWEEN @sFromDate AND @sToDate AND 
			m.wType = 'Agent'
			AND m.wAccountType IN ('NEW') AND
			 (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
		GROUP BY vw.wAgentCodeIn
			,Year(vw.wCreateDate)
			,Month(vw.wCreateDate)
		HAVING SUM(ISNULL(vw.wCapitalAmt, 0)) + SUM(ISNULL(wMthInterestAmt, 0)) + SUM(ISNULL(wMasterCasinoCreditAmt, 0)) + SUM(ISNULL(wCreditAmt, 0)) + SUM(ISNULL(wCreditCapitalAmt, 0)) + SUM(ISNULL(wCashLoanAmt, 0)) > 0
		ORDER BY vw.wAgentCodeIn
			,wYear
			,wMonth

		SELECT *
		FROM @sRtnLst

		RETURN
	END
			--GetAgentChipBookMoreThanMarker (32)
	ELSE IF (@pApiName = 'GetAgentChipBookMoreThanMarker')
	BEGIN
		DECLARE @sCutOffDateTime DATETIME

		SELECT @sCutOffDateTime = wEndDateTime
			,@sPeriodCodeIn = wPeriodCodeIn
		FROM mSettlePeriod
		WHERE wYear + wMonth = @sYearMth
			AND wCompNo = @sDefaultMainCompNo
			AND wCageCodeIn = @sDefaultMainCageCodeIn;

		WITH cteAllChipTran AS (
			SELECT RowID, wAgentCodeIn, wCashChip, wIsInterest, wType, wTranType, wStatus, wPeriodCodeIn 
			FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCashChip, wIsInterest, wType, wTranType, wStatus, wPeriodCodeIn  
			FROM arch.vwChipTran AS vct WITH (nolock) 
		), cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wRefNo, wAmount, wTranType, wCheckOutDateTime, wCurDateTime, wCreditDay FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wRefNo, wAmount, wTranType, wCheckOutDateTime, wCurDateTime, wCreditDay FROM arch.vwIOUTran AS vit
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wRefNo, wAmount, wTranType, wCurDateTime, wCreditDay, wType FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wRefNo, wAmount, wTranType, wCurDateTime, wCreditDay, wType FROM arch.vwSpecialIOUTran AS vsit
		), cteChipTran
		AS (
			SELECT wAgentCodeIn
				,SUM(wCashChip) AS wTotCashChip
				,SUM(CASE WHEN wIsInterest = 'Y' THEN wCashChip ELSE 0 END) AS wInterest
			FROM cteAllChipTran
			WHERE wtype = 'B'
				AND wTranType = 'CS'
				AND wStatus = 'O'
				AND wPeriodCodeIn = @sPeriodCodeIN
			GROUP BY wAgentCodeIn
			)
			,cteIOUTran
		AS (
			SELECT i.wAgentCodeIn
				,wRefNo
				,SUM(wAmount * (CASE WHEN wTranType LIKE '%O' THEN 1 WHEN wTranType LIKE '%R' THEN - 1 END)) AS wAmount
				,((datediff(day, CONVERT(DATE, ISNULL(i.wCheckOutDateTime,i.wCurDateTime)), @sCutOffDateTime)) + 1 - wCreditDay) AS wOverdueDay
			FROM cteAllIOUTran i
			WHERE ((datediff(day, CONVERT(DATE,ISNULL(i.wCheckOutDateTime,i.wCurDateTime)), @sCutOffDateTime)) + 1 - wCreditDay) < 0
			GROUP BY wAgentCodeIn
				,wRefNo
				,ISNULL(wCheckOutDateTime,wCurDateTime)
				,wCreditDay
			HAVING SUM(wAmount * (CASE WHEN wTranType LIKE '%O' THEN 1 WHEN wTranType LIKE '%R' THEN - 1 END)) > 0
			
			UNION ALL
			
			SELECT s.wAgentCodeIn
				,wRefNo
				,SUM(wAmount * (CASE WHEN wTranType LIKE '%O' THEN 1 WHEN wTranType LIKE '%R' THEN - 1 END)) AS wAmount
				,((datediff(day, CONVERT(DATE, wCurDateTime), @sCutOffDateTime)) + 1 - wCreditDay) AS wOverdueDay
			FROM cteAllSpecialIOUTran s
			WHERE ((datediff(day, CONVERT(DATE, wCurDateTime), @sCutOffDateTime)) + 1 - wCreditDay) < 0
				AND wType IN ('Y', 'F')
			GROUP BY wAgentCodeIn
				,wRefNo
				,wCurDateTime
				,wCreditDay
			HAVING SUM(wAmount * (CASE WHEN wTranType LIKE '%O' THEN 1 WHEN wTranType LIKE '%R' THEN - 1 END)) > 0
			)
			,cteTotMarkerAmt
		AS (
			SELECT wAgentCodeIn
				,sum(wAmount) AS TotAmount
			FROM cteIOUTran
			GROUP BY wAgentCodeIn
			HAVING sum(wAmount) > 0
			)
			,cteCreditInfo
		AS (
			SELECT A.wAgentCodeIn
				,SUM(ISNULL(ct.wCreditAmt, 0)) AS wCreditAmt
			FROM (
				SELECT ct.wAgentCodeIn
					,MAX(wCurDateTime) AS wCurDateTime
				FROM vwAgentCredit ct
				WHERE wCurDateTime <= @sCutOffDateTime
				GROUP BY ct.wAgentCodeIn
				) A
			INNER JOIN vwAgentCredit ct
				ON A.wAgentCodeIn = ct.wAgentCodeIn
			GROUP BY A.wAgentCodeIn
			)
		INSERT INTO @sRtnLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wLineGrp
			,wCreditAmt
			,wRefNo
			,wMaxOverdueDay
			,wIOUOverDueAmt
			,wTotOverdueAmt
			,wTotCashChip
			,wMthInterestDespoit
			)
		SELECT c.wAgentCodeIn
			,MAX(m.wAgentCode) AS wAgentCode
			,MAX(m.wCName) AS wAgentCName
			,MAX(m.wAgentCode_Display) AS wAgentCode_Display
			,MAX(m.wTel) AS wTel
			,MAX(m.wLineGrp) AS wLineGrp
			,ct.wCreditAmt AS wCreditAmt
			,i.wRefNo
			,i.wOverdueday AS wMaxOverdueDay
			,SUM(ISNULL(i.wAmount, 0)) AS wAmount
			,t.TotAmount AS wTotOverdueAmt
			,Max(c.wTotCashChip) AS wTotCashChip
			,MAX(c.wInterest) AS Interest
		FROM cteChipTran c
		LEFT JOIN cteIOUTran i
			ON c.wAgentCodeIn = i.wAgentCodeIn
		LEFT JOIN cteTotMarkerAmt t
			ON c.wAgentCodeIn = t.wAgentCodeIn
		INNER JOIN cteCreditInfo ct
			ON c.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN mAgent m
			ON c.wAgentCodeIn = m.wAgentCodeIn
		WHERE c.wTotCashChip > t.TotAmount AND
			 (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
		GROUP BY c.wAgentCodeIn
			,i.wRefNo
			,i.wOverdueday
			,t.TotAmount
			,ct.wCreditAmt
		ORDER BY c.wAgentCodeIn
			,wRefNo
			,wOverDueDay DESC

		SELECT *
		FROM @sRtnLst

		RETURN;
	END
			--GetCreditRollingNonCompliance (33)
	ELSE IF (@pApiName = 'GetCreditRollingNonCompliance')
	BEGIN
		;WITH cteAllCreditTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCreateDate, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCreateDate, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLstTemp (
			wAgentCodeIn
			,wCreditAmt
			)
		SELECT c.wAgentCodeIn
			,c.wCreditAmt
		FROM cteAllCreditTran c
		INNER JOIN (
			SELECT wAgentCodeIn
				,max(wCreateDate) AS wLastCreateDate
			FROM cteAllCreditTran
			WHERE wCreateDate BETWEEN @sFromDate AND @sToDate
				AND wCompNo = @sCompNo
				AND wCageCodeIn = @sCageCodeIn
				AND wCreditAmt > 0
			GROUP BY wAgentCodeIn
			) a
			ON a.wAgentCodeIn = c.wAgentCodeIn
				AND a.wLastCreateDate = c.wCreateDate
		WHERE wCreditAmt > 0
		
		UNION
		
		SELECT c.wAgentCodeIn
			,c.wCreditAmt
		FROM cteAllCreditTran c
		INNER JOIN (
			SELECT wAgentCodeIn
				,max(wCreateDate) AS wLastCreateDate
			FROM cteAllCreditTran
			WHERE wCreateDate < @sFromDate
				AND wCompNo = @sCompNo
				AND wCageCodeIn = @sCageCodeIn
			GROUP BY wAgentCodeIn
			) a
			ON a.wAgentCodeIn = c.wAgentCodeIn
				AND a.wLastCreateDate = c.wCreateDate
		WHERE wCreditAmt > 0;

		WITH cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wPeriodCodeIn, wRefNoBPlay from dbo.eRollTran WITH (nolock)
		), cteRollingAmt
		AS (
			SELECT wAgentCodeIn
				,SUM(wRolling) AS totRollingAmt
			FROM cteAllRollTran
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM mAgentLevel
					WHERE wLvlAgentCodeIn IN (
							SELECT wAgentCodeIn
							FROM #sAgentLstTemp
							)
					)
				AND ISNULL(wRefNoBPlay,'') = ''
			GROUP BY wAgentCodeIn
			)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT a.wLvlAgentCodeIn
			,MAX(m.wAgentCode)
			,MAX(m.wCName) AS wAgentCName
			,MAX(m.wAgentCode_Display)
			,MAX(m.wTel)
			,MAX(m.wProvince)
			,MAX(m.wLang1)
			,MAX(m.wLineGrp)
			,MAX(m.wAccountType)
			,MAX(m.wAgentType)
			,MAX(m.wLevelType)
			,MAX(m.wOverseasFrequency)
			,MAX(m.wRemark)
			,MAX(m.wUpLvlAgentCodeIn)
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = MAX(m.wUpLvlAgentCodeIn)
				) AS wUpLvlAgentCName
			,MAX(m.wSort1)
			,MAX(m.wSort2)
			,MAX(m.wSort3)
		--SELECT wLvlAgentCodeIn
		--	,SUM(r.totRollingAmt) AS wLvlAgentRollingAmt
		--	,SUM(al.wCreditAmt) AS wLvlAgentCreditAmt
		FROM mAgentLevel a
		INNER JOIN cteRollingAmt r
			ON a.wAgentCodeIn = r.wAgentCodeIn
		INNER JOIN #sAgentLstTemp al
			ON al.wAgentCodeIn = a.wLvlAgentCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wLvlAgentCodeIn
		WHERE wLvlAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLstTemp
				)
			AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
		GROUP BY wLvlAgentCodeIn
		HAVING SUM(r.totRollingAmt) / SUM(al.wCreditAmt) < 6
	END
			--GetCreditIncreaseAgent (36)
	ELSE IF (@pApiName = 'GetCreditIncreaseAgent')
	BEGIN
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			)
		SELECT curr.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT c.wAgentCodeIn
				,wCreditAmt
			FROM cteAllCreditTran c
			INNER JOIN (
				SELECT wAgentCodeIn
					,MAX(wCreateDate) AS wLastCreateDate
				FROM cteAllCreditTran
				WHERE wCreateDate BETWEEN @sFromDate AND @sToDate
				GROUP BY wAgentCodeIn
				) a
				ON c.wAgentCodeIn = a.wAgentCodeIn
					AND c.wCreateDate = a.wLastCreateDate
			) curr
		INNER JOIN (
			SELECT c.wAgentCodeIn
				,wCreditAmt
			FROM cteAllCreditTran c
			INNER JOIN (
				SELECT wAgentCodeIn
					,Max(wCreateDate) AS wLastCreateDate
				FROM cteAllCreditTran
				WHERE wCreateDate < @sFromDate
				GROUP BY wAgentCodeIn
				) a
				ON c.wAgentCodeIn = a.wAgentCodeIn
					AND c.wCreateDate = a.wLastCreateDate
			) past
			ON curr.wAgentCodeIn = past.wAgentCodeIn
		LEFT JOIN mAgent m
			ON curr.wAgentCodeIn = m.wAgentCodeIn
		WHERE curr.wCreditAmt > past.wCreditAmt
			AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
			--GetWeekRolling5Times (37)
	ELSE IF (@pApiName = 'GetWeekRolling5Times')
	BEGIN
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wRollDateTime from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wRollDateTime from dbo.eRollTranDtl WITH (nolock)
		), cteAgentList AS
		(
			SELECT wAgentCodeIn
			FROM cteAllRollTranDtl
			WHERE wRollDateTime BETWEEN @sFromDate AND @sToDate
				AND wCompNo = @sCompNo
				AND wCageCodeIn = @sCageCodeIn
			GROUP BY wAgentCodeIn
			HAVING COUNT(1) >= 5
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,'wIsEmployed' = (
				CASE WHEN (
							m.wRelation IS NOT NULL
							OR m.wRelation <> ''
							) THEN '有' WHEN (
							m.wRelativeDepartment IS NOT NULL
							OR m.wRelativeDepartment <> ''
							) THEN '有' WHEN (
							m.wRelativeName IS NOT NULL
							OR m.wRelativeName <> ''
							) THEN '有' ELSE '沒有' END
				)
		FROM cteAgentList a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mAgent upA
			On m.wUpLvlAgentCodeIn = upA.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END

	-- (C1) VIPSubstandardRolling
	IF (@pApiName = 'VIPSubstandardRolling')
	BEGIN
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wRolling, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT A.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wAgentCode
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (wRelation IS NOT NULL OR wRelation <> '') THEN N'有' 
					WHEN (wRelativeDepartment IS NOT NULL OR wRelativeDepartment <> '') THEN N'有' 
					WHEN (wRelativeName IS NOT NULL	OR wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM (
			SELECT r.wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM magent m
			LEFT JOIN cteAllRollTranDtl r
				ON m.wAgentCodeIn = r.wAgentCodeIn
					AND m.wAccountType IN ('3', '4', '5', '6', '7')
					AND r.wYear = @sYear AND r.wMonth = @sMonth
					AND r.wAgentCodeIn IN (
					SELECT wAgentCodeIn
						FROM cteAllRollTranDtl
						WHERE wYear = LEFT(@sPastYearMth1, 4) AND wMonth = RIGHT(@sPastYearMth1, 2)
						GROUP BY wAgentCodeIn
						HAVING sum(wRolling) > 100000000
					)
					AND m.wAgentCodeIn IN (
					Select wAgentCodeIn
					From  cteAllCreditTran t1
					where wCreateDate = (select max(wCreateDate) from cteAllCreditTran where t1.wAgentCodeIn =cteAllCreditTran.wAgentCodeIn)
						AND (wCreditAmt != 0 OR wCreditCapitalAmt !=0 OR wMthInterestAmt !=0 OR wCapitalAmt != 0
										OR wMasterCasinoCreditAmt != 0 OR wCashLoanAmt !=0 OR wCreditAmtYellow !=0 OR wCreditAmtForeign !=0)
					)
					AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
			GROUP BY r.wAgentCodeIn
			HAVING sum(r.wRolling) < 100000000
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
			WHERE m.wStatus = 'A'
	END
	-- (C2) AgentCheckInRanking 
	ELSE IF (@pApiName = 'AgentCheckInRanking')
	BEGIN
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wYear, wMonth, wSetType from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wYear, wMonth, wSetType from dbo.eRollTranDtl WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgentList AS
		(
			SELECT TOP 20 wAgentCodeIn
			FROM cteAllRollTranDtl
			WHERE wYear = @sYear AND wMonth = @sMonth
				AND wSetType = 'KEY'
				AND wAgentCodeIn IN (
				Select wAgentCodeIn
				From  cteAllCreditTran t1
				where wCreateDate = (select max(wCreateDate) from cteAllCreditTran where t1.wAgentCodeIn =cteAllCreditTran.wAgentCodeIn)
					AND (wCreditAmt != 0 OR wCreditCapitalAmt !=0 OR wMthInterestAmt !=0 OR wCapitalAmt != 0
									OR wMasterCasinoCreditAmt != 0 OR wCashLoanAmt !=0 OR wCreditAmtYellow !=0 OR wCreditAmtForeign !=0)
				)
			GROUP BY wAgentCodeIn
			HAVING count(wAgentCodeIn) >= 5
			ORDER BY count(wAgentCodeIn) DESC
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM cteAgentList a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mAgent upA
			ON m.wUpLvlAgentCodeIn = upA.wAgentCode
			WHERE m.wStatus = 'A' 
				 AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	-- (C3) AgentCheckInRolling 
	ELSE IF (@pApiName = 'AgentCheckInRolling')
	BEGIN
		;With cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgentFilter AS
		(
			Select wAgentCodeIn
			From  cteAllCreditTran t1
			where wCreateDate = (select max(wCreateDate) from cteAllCreditTran where t1.wAgentCodeIn =cteAllCreditTran.wAgentCodeIn)
			AND (wCreditAmt != 0 OR wCreditCapitalAmt !=0 OR wMthInterestAmt !=0 OR wCapitalAmt != 0
			OR wMasterCasinoCreditAmt != 0 OR wCashLoanAmt !=0 OR wCreditAmtYellow !=0 OR wCreditAmtForeign !=0)
		), cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput FROM dbo.eRollTranDtlRatio AS ertdr with (nolock)
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput FROM arch.vwRollTranDtlRatio AS vrtdr with (nolock) WHERE @sUseArchRollTran = 'Y'
	     ), cteAgentList AS
		(
			SELECT TOP 20 d.wAgentCodeIn,
			SUM(wRollInput) as wRollingCashIOU
			FROM cteAllRollTranDtl d with (nolock)
			INNER JOIN cteAgentFilter a ON a.wAgentCodeIn = d.wAgentCodeIn
			LEFT JOIN cteAllRollTranDtlRatio r on r.wReferRID =d.RowID 
			WHERE wYear+wMonth in (@sPastYearMth1, @sPastYearMth2, @sYear+@sMonth)
				AND r.wRollTypeCode in ('C', 'I')
				AND d.wAgentCodeIn IN (
				Select wAgentCodeIn
				From  cteAllCreditTran t1
				where wCreateDate = (select max(wCreateDate) from cteAllCreditTran where t1.wAgentCodeIn =cteAllCreditTran.wAgentCodeIn)
					AND (wCreditAmt != 0 OR wCreditCapitalAmt !=0 OR wMthInterestAmt !=0 OR wCapitalAmt != 0
									OR wMasterCasinoCreditAmt != 0 OR wCashLoanAmt !=0 OR wCreditAmtYellow !=0 OR wCreditAmtForeign !=0)
				)			
			GROUP BY d.wAgentCodeIn
			ORDER BY sum(r.wRollInput) DESC
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			,wRollingCashIOU
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m. wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
			,a.wRollingCashIOU
		FROM cteAgentList a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN dbo.mAgent upA
			ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
			WHERE m.wStatus = 'A' 
				AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	-- (C4) AgentHasCreditNoRolling
	ELSE IF (@pApiName = 'AgentHasCreditNoRolling')
	BEGIN
	;With cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		),cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgentList AS
		(
			SELECT wAgentCodeIn
			FROM eRollTranDtl
			WHERE wYear = @sYear AND wMonth = @sMonth AND
				 wAgentCodeIn IN (
				Select wAgentCodeIn
				From  cteAllCreditTran t1
				where wCreateDate = (select max(wCreateDate) from cteAllCreditTran where t1.wAgentCodeIn =cteAllCreditTran.wAgentCodeIn)
					AND (wCreditAmt != 0 OR wCreditCapitalAmt !=0 OR wMthInterestAmt !=0 OR wCapitalAmt != 0
									OR wMasterCasinoCreditAmt != 0 OR wCashLoanAmt !=0 OR wCreditAmtYellow !=0 OR wCreditAmtForeign !=0)
				)
			GROUP BY wAgentCodeIn
			Having sum(wRolling) = 0
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT A.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM cteAgentList A
		LEFT JOIN mAgent m
			ON A.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN dbo.mAgent upA ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
			WHERE m.wStatus = 'A'
				AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	-- (C5) AgentRollingToCreditRatio
	ELSE IF (@pApiName = 'AgentRollingToCreditRatio')
	BEGIN
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		),cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign, wStatus
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign, wStatus 
			FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgentList AS
		(
			Select d.wAgentCodeIn, 
				sum(d.wRolling) as wRolling,
				max(wCreditAmt) as wCreditAmt, 
				max(wCashLoanAmt) as wCashLoanAmt 				 			
				from eRollTranDtl d	left join cteAllCreditTran c on c.wAgentCodeIn =d.wAgentCodeIn 
							where 	(c.wCreditAmt+ c.wCapitalAmt +
													c.wMthInterestAmt+ c.wCreditCapitalAmt+ 
													c.wMasterCasinoCreditAmt+c.wCashLoanAmt+
													c.wCreditAmtYellow+c.wCreditAmtForeign)<@pCreditAmt -- 批額由輸入決定
									and c.wStatus='O'						
							and d.wYear +d.wMonth =@sYearMth
				group by d.wAgentCodeIn
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			,wRolling 
			,wCreditAmt
			,wCashLoanAmt 
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
			,a.wRolling	
			,a.wCreditAmt		
			,a.wCashLoanAmt
		FROM  cteAgentList as a								
		LEFT JOIN mAgent m ON m.wAgentCodeIn = a.wAgentCodeIn AND m.wType ='AGENT'
		LEFT JOIN dbo.mAgent upA ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
		WHERE m.wType in ('AGENT')				
		AND m.wStatus = 'A'
		AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理

	END
	-- (C6) AgentHasCreditRolling
	ELSE IF (@pApiName = 'AgentHasCreditRolling')
	BEGIN
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wCapitalAmt,
			wMasterCasinoCreditAmt, wCashLoanAmt ,wCreditAmtYellow ,wCreditAmtForeign 
			FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (wRelation IS NOT NULL OR wRelation <> '') THEN N'有' 
					WHEN (wRelativeDepartment IS NOT NULL OR wRelativeDepartment <> '') THEN N'有' 
					WHEN (wRelativeName IS NOT NULL	OR wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM (
			Select wAgentCodeIn
				From  cteAllCreditTran t1
				where wCreateDate = (select max(wCreateDate) from cteAllCreditTran where t1.wAgentCodeIn =cteAllCreditTran.wAgentCodeIn)
					AND (wCreditAmt != 0 OR wCreditCapitalAmt !=0 OR wMthInterestAmt !=0 OR wCapitalAmt != 0
									OR wMasterCasinoCreditAmt != 0 OR wCashLoanAmt !=0 OR wCreditAmtYellow !=0 OR wCreditAmtForeign !=0)
			) a
		INNER JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
			AND m.wAgentType in ('AGENT', 'ALL')
			AND wStatus = 'A'
			AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	-- (C7) AgentHasCreditSummary
	ELSE IF (@pApiName = 'AgentHasCreditSummary')
	BEGIN
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate, wURemarkDiff, wCreditAmtDiff, wCapitalAmtDiff, wMthInterestAmtDiff,
			wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate, wURemarkDiff, wCreditAmtDiff, wCapitalAmtDiff, wMthInterestAmtDiff,
			wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff
			FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			,wCreditType 
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (wRelation IS NOT NULL OR wRelation <> '') THEN N'有' 
					WHEN (wRelativeDepartment IS NOT NULL OR wRelativeDepartment <> '') THEN N'有' 
					WHEN (wRelativeName IS NOT NULL	OR wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
			,a.wCreditType 
		FROM  (Select	wAgentCodeIn, 
						'NEW' as wCreditType 
						from cteAllCreditTran where wCreateDate between @sFromDate and @sToDate
							and	wAgentCodeIn not in (SELECT  wAgentCodeIn FROM cteAllCreditTran 
													where  wCreateDate < @sToDate)
							and wURemarkDiff <>'PAUSE'
						group by wAgentCodeIn
						having count(*)=1
				union		-- Add/Less
					SELECT  g.wAgentCodeIn,
							(case when g.wCreditAmt>0 then 'ADD' else 'LESS' end) as wCreditType 
						from (Select wAgentCodeIn,	sum(wCreditAmtDiff+ 
														wCapitalAmtDiff+ 
														wMthInterestAmtDiff+ 
														wCreditCapitalAmtDiff+ 
														wMasterCasinoCreditAmtDiff+ 
														wCashLoanAmtDiff+ 
														wCreditAmtYellowDiff+ 
														wCreditAmtForeignDiff) as wCreditAmt
								FROM  cteAllCreditTran
								WHERE wCreateDate between @sFromDate and @sToDate 
										and wURemarkDiff <>'PAUSE'
								GROUP BY wAgentCodeIn 
								HAVING sum(wCreditAmtDiff+ 
											wCapitalAmtDiff+ 
											wMthInterestAmtDiff+ 
											wCreditCapitalAmtDiff+ 
											wMasterCasinoCreditAmtDiff+ 
											wCashLoanAmtDiff+ 
											wCreditAmtYellowDiff+ 
											wCreditAmtForeignDiff)<>0 and count(*)>1 ) as g						
				union		-- Stop M 
					Select wAgentCodeIn, 
							'MPAUSE' as wCreditType 
							from cteAllCreditTran where wCreateDate between @sFromDate and @sToDate	and wURemarkDiff='PAUSE'
			) as a								
		LEFT JOIN mAgent m ON m.wAgentCodeIn = a.wAgentCodeIn AND m.wType ='AGENT' AND m.wStatus = 'A'
		WHERE m.wType in ('AGENT')	
				AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
			

		update t set	t.wNewCrQty =s.wNewCrQty, 
						t.wAddCrQty=s.wAddCrQty, 
						t.wLessCrQty =s.wLessCrQty,
						t.wMPauseQty =s.wMPauseQty    
		from #sAgentLst t 
		left join (Select wAgentCodeIn, 
					sum((case when wCreditType='NEW' then 1 else 0 end)) as wNewCrQty,
					sum((case when wCreditType='ADD' then 1 else 0 end)) as wAddCrQty,
					sum((case when wCreditType='LESS' then 1 else 0 end)) as wLessCrQty, 
					sum((case when wCreditType='MPause' then 1 else 0 end)) as wMPauseQty
					from #sAgentLst 
					group by wAgentCodeIn) as s on s.wAgentCodeIn =t.wAgentCodeIn
		
		update #sAgentLst set wCreditType= (case when wCreditType='NEW' then 
													N'首批' else 
													(case when wCreditType='ADD' then
														N'加額'	else 
															(case when wCreditType='LESS' then
																N'減額'	else N'停M' 
															 end) 
													 end) 
											end)
		/** find dn lv agent for use in rolling **/
		INSERT INTO #sTmpLevelLst SELECT lvl.wAgentCodeIn, lvl.wlvlAgentCodeIn 
		FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N','', '', '0', 'Y')  AS lvl
		INNER JOIN #sAgentLst a ON a.wAgentCodeIn = lvl.wlvlAgentCodeIn
		
	END
	-- (C8) AgentLikeAccountRolling
	ELSE IF (@pApiName = 'AgentLikeAccountRolling')
	BEGIN
		DECLARE @sCName NVARCHAR(30)
		DECLARE @sIDNo	NVARCHAR(25)

		SELECT 
			@sCName = wCName,
			@sIDNo  = wIDNo
		FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT m.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (wRelation IS NOT NULL OR wRelation <> '') THEN N'有' 
					WHEN (wRelativeDepartment IS NOT NULL OR wRelativeDepartment <> '') THEN N'有' 
					WHEN (wRelativeName IS NOT NULL	OR wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM 
			mAgent m
		WHERE ((wCName = @sCName  AND ISNULL(wCName,'') != '')OR (wIDNo = @sIDNo AND ISNULL(wIDNo,'') != '' AND wIDNo != '--'))
			AND	wAgentCodeIn != @pAgentCodeIn
			AND	wType = 'AGENT'
			AND	wStatus ='A' 
			AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	-- (NC1) AgentNoCreditSummary
	ELSE IF (@pApiName = 'AgentNoCreditSummary')
	BEGIN
		;With cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wStatus, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wStatus, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgentList AS
		(			 
			SELECT wAgentCodeIn
			FROM cteAllRollTranDtl
			WHERE wYear + wMonth = @sYearMth
				AND wAgentCodeIn  NOT IN (
					Select distinct wAgentCodeIn From cteAllCreditTran WHERE wStatus ='O'
				)
			GROUP BY wAgentCodeIn
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT TOP 20 r.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM cteAgentList R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN mAgent upA
			ON m.wUpLvlAgentCodeIn = upA.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	-- (NC2) AgentNoCreditHasInterestHasRolling 
	ELSE IF (@pAPIName = 'AgentNoCreditHasInterestHasRolling')
	BEGIN
		;With cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		),
		cteAllCapitalTran AS (
			SELECT RowID, wAgentCodeIn, wType, wStatus, wOrgDate FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wType, wStatus, wOrgDate FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArchCapitalTran = 'Y'
		), 
		cteAllCreditTran AS (
			SELECT RowID, wStatus, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wStatus, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		),
		cteAgentList AS
		(			 
			SELECT DISTINCT C.wAgentCodeIn
			FROM cteAllCapitalTran C
			INNER JOIN eRollTranDtl R
				ON C.wAgentCodeIn = R.wAgentCodeIn
			WHERE C.wType = 'M'
				AND C.wStatus = 'O'
				AND wOrgDate >= @sFromDate
				AND wOrgDate <= @sToDate
				AND R.wYear + R.wMonth = @sYearMth
				AND C.wAgentCodeIn IN (
						SELECT wAgentCodeIn
						FROM cteAllRollTranDtl
						WHERE wYear + wMonth = @sYearMth
							AND wAgentCodeIn  NOT IN (
								Select distinct wAgentCodeIn From cteAllCreditTran WHERE wStatus ='O'
							)
						GROUP BY wAgentCodeIn
					)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT A.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM cteAgentList A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN dbo.mAgent upA on upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理

	END
	-- (NC3) AgentNoCreditHighCapital
	ELSE IF (@pApiName = 'AgentNoCreditHighCapital')
	BEGIN
		;With cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wRolling, wDate, wSetType from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wDate, wSetType  from dbo.eRollTranDtl WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wStatus, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wStatus, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgentList AS
		(			 
			SELECT wAgentCodeIn
			FROM cteAllRollTranDtl
			WHERE wDate BETWEEN @sFromDate AND @sToDate
				AND wSetType = 'KEY'
				AND wAgentCodeIn  NOT IN (
					Select distinct wAgentCodeIn From cteAllCreditTran WHERE wStatus ='O'
				)
			GROUP BY wAgentCodeIn
			Having MAX(wRolling) >= @pCreditAmt -- 高額由輸入決定
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM cteAgentList a
		LEFT JOIN magent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN dbo.mAgent upA
			ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理

	END
	-- (NC4) AgentNoCreditRollingOver10M
	ELSE IF (@pApiName = 'AgentNoCreditRollingOver10M')
	BEGIN
		;With cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wRolling, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wYear, wMonth  from dbo.eRollTranDtl WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wStatus, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wStatus, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgentList AS
		(			 
			SELECT wAgentCodeIn
			FROM cteAllRollTranDtl with (nolock)
			WHERE wYear + wMonth = @sYearMth
				AND wAgentCodeIn  NOT IN (
					Select distinct wAgentCodeIn From cteAllCreditTran WHERE wStatus ='O'
				)
			GROUP BY wAgentCodeIn
			Having SUM(wRolling) >= 100000000
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT R.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM cteAgentList R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN mAgent upA
			ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	-- (NC5) AgentNoCreditRollingRanking
	ELSE IF (@pApiName = 'AgentNoCreditRollingRanking')
	BEGIN
		;With cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wRolling, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wYear, wMonth  from dbo.eRollTranDtl WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wStatus, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wStatus, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgentList AS
		(			 
			SELECT TOP 20 wAgentCodeIn
			FROM cteAllRollTranDtl d with (nolock)
			WHERE wYear+wMonth = @sYearMth
				AND wAgentCodeIn  NOT IN (
					Select distinct wAgentCodeIn From cteAllCreditTran WHERE wStatus ='O'
				)
			GROUP BY wAgentCodeIn
			ORDER BY sum(d.wRolling) DESC
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM cteAgentList a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mAgent upA
			ON upA.wAgentCodeIn = m.wAgentCodeIn
			WHERE m.wStatus = 'A'
					AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	-- (J2) AgentRollingUpDown
	ELSE IF (@pApiName = 'AgentRollingUpDown')
	BEGIN
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			,wRollingUpDn
			)
		SELECT DISTINCT m.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (wRelation IS NOT NULL OR wRelation <> '') THEN N'有' 
					WHEN (wRelativeDepartment IS NOT NULL OR wRelativeDepartment <> '') THEN N'有' 
					WHEN (wRelativeName IS NOT NULL	OR wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
			,at.wStatus
	from mAgent m INNER JOIN eAgentAccountTypeTran at ON m.wAgentCodeIn = at.wAgentCodeIn
	WHERE at.wDate >= @sFromDate
		AND at.wDate <= @sToDate
		AND (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	--ORDER By at.wStatus DESC
	END
	-- (J3) AgentOutstandingIOU
	ELSE IF (@pApiName = 'AgentOutstandingIOU')
	BEGIN
		WITH cteAllIOUPenalty AS 
	     (
		    SELECT wAgentCodeIn, wCurPenalty, wTotSettleAmt, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wDate FROM dbo.eIOUPenalty AS eip
		    -- UNION ALL
		    -- SELECT wAgentCodeIn, wCurPenalty, wTotSettleAmt, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wDate FROM arch.vwIOUPenalty AS vip
	     ),
		cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wStatus, wdate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wStatus, wdate FROM arch.vwIOUTran AS vit
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wStatus, wCheckOutDateTime FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wStatus, wCheckOutDateTime FROM arch.vwSpecialIOUTran AS vsit
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			,wCreateDate
			,wIOUPenaltyAmt
			)
		SELECT iou.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (wRelation IS NOT NULL OR wRelation <> '') THEN N'有' 
					WHEN (wRelativeDepartment IS NOT NULL OR wRelativeDepartment <> '') THEN N'有' 
					WHEN (wRelativeName IS NOT NULL	OR wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
			,m.wCreateDate
			,p.pAmt
		FROM (
			SELECT DISTINCT wAgentCodeIn
			FROM cteAllIOUTran cait
			WHERE wStatus = 'O'
				AND wdate <= @sToDate
			
			UNION
			
			SELECT DISTINCT wAgentCodeIn
			FROM cteAllSpecialIOUTran
			WHERE wStatus = 'O'
				AND wCheckOutDateTime <= @sToDate
			) iou
		LEFT JOIN
			(
			SELECT wAgentCodeIn, sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0)) as pAmt
			  from cteAllIOUPenalty ip 
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O'
				  AND wDate <= @sToDate
			group by wAgentCodeIn
			) p on iou.wAgentCodeIn = p.wAgentCodeIn 
		LEFT JOIN mAgent m
			ON iou.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
			ORDER By m.wSort1 ,m.wSort2 ,m.wSort3
	END
	-- (J8) AgentFirstMarkerRolling
	ELSE IF (@pApiName = 'AgentFirstMarkerRolling')
	BEGIN
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreateDate FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCreateDate FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (wRelation IS NOT NULL OR wRelation <> '') THEN N'有' 
					WHEN (wRelativeDepartment IS NOT NULL OR wRelativeDepartment <> '') THEN N'有' 
					WHEN (wRelativeName IS NOT NULL	OR wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM (
			SELECT C.wAgentCodeIn
			FROM cteAllCreditTran c
			WHERE DATEDIFF(DAY, c.wCreateDate, @sToDate) <= 30
			GROUP BY c.wAgentCodeIn
			Having Count(wAgentCodeIn) = 1
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
-- (J10) AgentOperateExternal
	ELSE IF (@pApiName = 'AgentOperateExternal')
	BEGIN
	;WITH  cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCustWinLoss, wInDateTime, wOutDateTime, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran= 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCustWinLoss, wInDateTime, wOutDateTime, wRefNoBPlay from dbo.eRollTran WITH (nolock)
	), cteAllCustWinLossTran AS (
		SELECT RowID, wOperateType, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wOperateType, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	),cteCustWinLossSummary AS (
    	SELECT
        	rt.wTranNo,
            RowID = MAX(cwt.RowID),
            wIsEXOP = SUM(CASE WHEN cwt.wOperateType = 'EXOP' THEN 1 ELSE 0 END)
        FROM
        	cteAllCustWinLossTran cwt  WITH (NOLOCK)
        INNER JOIN
        	cteAllRollTran rt  WITH (NOLOCK) ON cwt.wRollTranNo = rt.wTranNo
        WHERE
        	@sFromDate <= rt.wOutDateTime AND ISNULL(rt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @sToDate
			AND ISNULL(rt.wRefNoBPlay,'') = ''
        GROUP BY
        	rt.wTranNo
        HAVING 
        	SUM(CASE WHEN cwt.wOperateType = 'EXOP' THEN 1 ELSE 0 END) > 0
	)
	SELECT
			MIN(a.wCName) as wAgentCName, MIN(a.wAgentCode) as wAgentCode, MIN(a.wAgentCode_Display) as wAgentCode_Display, MIN(a.wProvince) as wProvince,
        	rt.wAgentCodeIn as wAgentCodeIn, 
			MIN(a.wTel) as wTel, MIN(a.wShareGrp) as wLineGrp, 
			wAgentType = MIN(CASE WHEN a.wAcctType = 'AGENT' THEN N'代理' WHEN a.wAcctType = 'BTMMEMBER' THEN N'玩家' ELSE NULL END),
            wCapital1stCheckIn = MIN(CASE WHEN ISNULL(fil.wIsEXOP, 0) > 0 THEN rt.wInDateTime ELSE GETDATE() END),
            wWinLoss = SUM(CASE WHEN ISNULL(fil.wIsEXOP, 0) > 0 THEN ISNULL(rt.wCustWinLoss, 0) ELSE 0 END),
            wRolling = SUM(CASE WHEN ISNULL(fil.wIsEXOP, 0) > 0 THEN ISNULL(rt.wrolling, 0) ELSE 0 END),
            wCheckInCnt = SUM(CASE WHEN ISNULL(fil.wIsEXOP, 0) > 0 THEN 1 ELSE 0 END),
			MIN(a.wRemark) as wRemark,
			'' as wRecType, '' as wLang1, '' as wLineGrp, '' as wAccountType, '' as wLevelType, '' as wOverseasFrequency, '' as wUpLvlAgentCodeIn, '' as wUpLvlAgentCName,
			'' as wFollowBusAssistant, '' as wFollowMktAssistant, '' as wIsEmployed, MIN(a.wCreateDate) as wCreateDate, 0.0 as wIOUPenaltyAmt, '' as wSort1, '' as wSort2, '' as wSort3, '' as wYear, '' as wMonth, '' as wRefNo, '' as wShareGrp,
			0 as wNewCrQty, 0 as wAddCrQty, 0 as wLessCrQty, 0 as wMPauseQty, 0.0 as wCapitalAmt, 0.0 as wCapitalAmtDiff, '' as wURemark, '' as wURemarkDiff,
			0.0 as wMthInterestAmt, 0.0 as wMthInterestAmtDiff, 0.0 as wMasterCasinoCreditAmt, 0.0 as wMasterCasinoCreditAmtDiff, 0.0 as wCreditAmt, 0.0 as wCreditAmtDiff,
			0.0 as wCreditCapitalAmt, 0.0 as wCreditCapitalAmtDiff, 0.0 as wCashLoanAmt, 0.0 as wCashLoanAmtDiff, 0.0 as wCreditAmtYellow, 0.0 as wCreditAmtYellowDiff,
			'' as wCreditYellow_Type, '' as wCreditYellow_TypeDiff, 0.0 as wCreditAmtForeign, 0.0 as wCreditAmtForeignDiff, '' as wCreditForeign_Type, '' as wCreditForeign_TypeDiff,
			0.0 as wFreezeAmt, '' as wCreditType, 0.0 as wRollingPast7Day, 0.0 as wRollingPast3Month, 0.0 as wRollingAvgPast3Mth, 0.0 as wRollingThisMonth, 0.0 as wRollingCashIOU,
			'' as wGameTime, 0.0 as wCapitalCheckIn, 0.0 as wCapitalMax, 0.0 as wCapitalAvg, 
			0 AS wCheckInCnt, 0 AS wCheckInCntThisMonth, 0 AS wCheckInCntPrevious1Month, 0 AS wCheckInCntPrevious2Month, 0 AS wCheckInCntPrevious3Month, null AS wLastCheckInDateTime,
			0.0 as wRollingDnLvl, 0.0 as wRollingTotal, 0.0 as wRollingDiffRatio, 0.0 as wCompWinLossRatio, '' as wRollingUpDn, 0.0 as wRollToCash, 0.0 as wRollToIOU, 0.0 as wRollCashToIOU,
			0.0 as wRollingPrevious3Month, 0.0 as wWinlossPrevious3Month, 0.0 as wCompWinLossRatioPrevious3Month, 0.0 as wRollingPrevious2Month, 0.0 as wWinlossPrevious2Month, 0.0 as wCompWinLossRatioPrevious2Month,
			0.0 as wRollingPrevious1Month, 0.0 as wWinlossPrevious1Month, 0.0 as wCompWinLossRatioPrevious1Month, 0.0 as wWinlossThisMonth, 0.0 as wCompWinLossRatioThisMonth,
			0.0 as wRollingMax, 0.0 as wRollingMaxPast, 0.0 as wRollingMaxRatio, 0.0 as wRollingMonthRatio, 0.0 as wCashIOUOutAmt, 0 as wCashIOUOutCnt, 0.0 as wChip_B, 0 as wMaxOverdueDay, 0.0 as wTotOverdueAmt, null as wLastIOUDateTime, null as wFirstIOUDateTime,
			0.0 as wMthInterestDespoit, 0.0 as wTotCashChip, 0.0 as wIOUOverDueAmt, @pPageNo as wPageNo
        FROM
        	cteAllRollTran rt
        INNER JOIN
        	cteCustWinLossSummary fil ON rt.wTranNo = fil.wTranNo
		INNER JOIN mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wLineGrp in ('Z', 'X', 'E', 'A')
		WHERE ISNULL(rt.wRefNoBPlay,'') = ''
			AND (@pLineGrp = '' OR  a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
        GROUP BY
        	rt.wAgentCodeIn
	RETURN;
	END
	-- (J12) AgentRollingNewRecord
	ELSE IF (@pApiName = 'AgentRollingNewRecord')
	BEGIN
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wRolling, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteL AS
		(
			SELECT wAgentCodeIn, MAX(wRolling) as wRollingMax
			FROM cteAllRollTranDtl  WITH (NOLOCK)
			WHERE wYear + wMonth = @sYearMth
			GROUP BY wAgentCodeIn
		), cteR AS
		(
			SELECT wAgentCodeIn, MAX(wRolling) as wRollingMaxPast
			FROM cteAllRollTranDtl  WITH (NOLOCK)
			WHERE (wYear < @sYear OR (wYear = @sYear AND wMonth < @sMonth))
			GROUP BY wAgentCodeIn
		), cteAgentList AS
		(
			SELECT L.wAgentCodeIn FROM
				cteL L
				INNER JOIN 
				cteR R
				on L.wAgentCodeIn = R.wAgentCodeIn
				WHERE  L.wRollingMax >= 50000000 AND L.wRollingMax > R.wRollingMaxPast 
		)
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT a.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,upA.wCName AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (m.wRelation IS NOT NULL OR m.wRelation <> '') THEN N'有' 
					WHEN (m.wRelativeDepartment IS NOT NULL OR m.wRelativeDepartment <> '') THEN N'有' 
					WHEN (m.wRelativeName IS NOT NULL	OR m.wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM cteAgentList A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		LEFT JOIN dbo.mAgent upA
			ON upA.wAgentCodeIn = m.wUpLvlAgentCodeIn
		WHERE (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	--(J1,J4,J5,J6,J9,J11) AgentSingleInfo
	ELSE IF (@pApiName = 'AgentSingleInfo')
	BEGIN
		INSERT INTO #sAgentLst (
			wAgentCodeIn
			,wAgentCode
			,wAgentCName
			,wAgentCode_Display
			,wTel
			,wProvince
			,wLang1
			,wLineGrp
			,wShareGrp
			,wAccountType
			,wAgentType
			,wLevelType
			,wOverseasFrequency
			,wRemark
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCName
			,wSort1
			,wSort2
			,wSort3
			,wIsEmployed
			)
		SELECT m.wAgentCodeIn
			,m.wAgentCode
			,m.wCName AS wAgentCName
			,m.wAgentCode_Display
			,m.wTel
			,m.wProvince
			,m.wLang1
			,m.wLineGrp
			,m.wShareGrp
			,m.wAccountType
			,m.wAgentType
			,m.wLevelType
			,m.wOverseasFrequency
			,m.wRemark
			,m.wUpLvlAgentCodeIn
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,wIsEmployed = CASE WHEN (wRelation IS NOT NULL OR wRelation <> '') THEN N'有' 
					WHEN (wRelativeDepartment IS NOT NULL OR wRelativeDepartment <> '') THEN N'有' 
					WHEN (wRelativeName IS NOT NULL	OR wRelativeName <> '') THEN N'有' 
					ELSE N'沒有' END
		FROM 
			mAgent m
		WHERE wAgentCodeIn = @pAgentCodeIn AND
			 (@pLineGrp = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170512  R#30577 加上wLineGrp處理
	END
	
	----------------------------
	-- Filter only ZAXE line
	DELETE FROM #sAgentLst where wLineGrp not in ('Z', 'X') AND wShareGrp not in ('EE', 'AA')

	update t set t.wPageNo= cast((s.wPageNo / @sPageSize)+1 as int)
 	from #sAgentLst t 
	left join ( Select wAgentCodeIn, (ROW_NUMBER() OVER(ORDER BY wAgentCode_Display)) as wPageNo from #sAgentLst) as s on s.wAgentCodeIn=t.wAgentCodeIn
	
	--SELECT * from  #sTmpLevelLst where wlvlAgentCodeIn='1000010222' ; return
	--SELECT * from #sAgentLst; return;
	/*** END Get Agent List ***/
	IF (SELECT COUNT(*) from #sAgentLst) < 1
	BEGIN
		SELECT * from @sRtnLst;
		return;
	END
	
	;
	WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wInDateTime, wOutDateTime, wDate, wRolling, wCustWinLoss, wCompNo, wCageCodeIn, wRefNoBPlay 
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wInDateTime, wOutDateTime, wDate, wRolling, wCustWinLoss, wCompNo, wCageCodeIn, wRefNoBPlay  
		from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wRolling, wYear, wMonth, wSetType, wSeqNo, wAgentCodeIn, wCompNo, wCageCodeIn, wRollDateTime
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wRolling, wYear, wMonth, wSetType, wSeqNo, wAgentCodeIn, wCompNo, wCageCodeIn, wRollDateTime
		from dbo.eRollTranDtl WITH (nolock)
	), cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmount, wRefNo, wReturnType, wTranType, wCheckOutDateTime, wCurDateTime, wTotSetAmt, wCreditDay, wStatus FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT wAgentCodeIn, wAmount, wRefNo, wReturnType, wTranType, wCheckOutDateTime, wCurDateTime, wTotSetAmt, wCreditDay, wStatus FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wRefNo, wAmount, wReturnType, wTranType, wCurDateTime, wCreditDay, wStatus, wType, wTotSetAmt 
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wRefNo, wAmount, wReturnType, wTranType, wCurDateTime, wCreditDay, wStatus, wType, wTotSetAmt  
		FROM arch.vwSpecialIOUTran AS vsit
	), cteRolling
	AS (
		SELECT rt.wAgentCodeIn AS wAgentCodeIn
			,AVG(DATEDIFF(SECOND, wInDateTime, wOutDateTime)) AS wAvgPlayTime
			,MIN(wInDateTime) AS wMinInDateTime
			,SUM(CASE WHEN rt.wDate BETWEEN @sFromDate AND @sToDate THEN ISNULL(rt.wRolling, 0) ELSE 0 END) AS wRolling
			,SUM(CASE WHEN rt.wDate BETWEEN @sFromDate AND @sToDate THEN ISNULL(rt.wCustWinLoss, 0) ELSE 0 END) AS wWinLoss
			,SUM(CASE WHEN rt.wDate BETWEEN @s7DaysB4ToDate AND @sToDate THEN ISNULL(rt.wRolling, 0) ELSE 0 END) AS wRollingPast7Day
			--,SUM(ISNULL(rt.wRolling, 0)) AS wRollingTotal
		FROM cteAllRollTran rt WITH (NOLOCK)
		INNER JOIN 	#sAgentLst a ON rt.wAgentCodeIn = a.wAgentCodeIn
		WHERE
		(
			@pCompNo = 0 AND @pCageCodeIn = ''
			OR rt.wCompNo = @sDefaultMainCompNo
			OR rt.wCageCodeIn = @sDefaultMainCageCodeIn
			)
			AND ISNULL(rt.wRefNoBPlay,'') = ''

		GROUP BY rt.wAgentCodeIn
		)
		, cteRollingDnLvl AS 
		(
		SELECT tmp.wlvlAgentCodeIn AS wAgentCodeIn
			,SUM(CASE WHEN rt.wDate BETWEEN @sFromDate AND @sToDate THEN ISNULL(rt.wRolling, 0) ELSE 0 END) AS wRollDnLvl
		FROM cteAllRollTran rt WITH (NOLOCK)
		INNER JOIN 	#sTmpLevelLst tmp ON rt.wAgentCodeIn = tmp.wAgentCodeIn
		WHERE rt.wAgentCodeIn <> tmp.wlvlAgentCodeIn
			AND	(
				@pCompNo = 0 AND @pCageCodeIn =''
				OR rt.wCompNo = @sDefaultMainCompNo
				OR rt.wCageCodeIn = @sDefaultMainCageCodeIn
				)
			AND
				rt.wDate BETWEEN @sFromDate AND @sToDate
			AND 
				ISNULL(rt.wRefNoBPlay,'') = ''
		GROUP BY tmp.wlvlAgentCodeIn
		)
		,cteRollingMonth
	AS (
		SELECT rtd.wAgentCodeIn AS wAgentCodeIn
			,SUM(CASE WHEN rtd.wYear = @sYear AND rtd.wMonth = @sMonth THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingThisMonth
			,SUM(CASE WHEN rtd.wYear = @sYear AND rtd.wMonth = @sMonth AND rtd.wSeqNo=1 THEN ISNULL(rt.wCustWinLoss, 0) ELSE 0 END) AS wWinLossThisMonth
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth1, @sPastYearMth2, @sPastYearMth3) THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingPast3Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth1, @sPastYearMth2, @sPastYearMth3) THEN ISNULL(rt.wCustWinLoss, 0) ELSE 0 END) AS wWinLossPast3Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sYearMth) AND rtd.wSetType ='KEY' THEN 1 ELSE 0 END) AS wCheckInCntThisMonth
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth1) AND rtd.wSetType ='KEY' THEN 1 ELSE 0 END) AS wCheckInCntPrevious1Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth2) AND rtd.wSetType ='KEY' THEN 1 ELSE 0 END) AS wCheckInCntPrevious2Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth3) AND rtd.wSetType ='KEY' THEN 1 ELSE 0 END) AS wCheckInCntPrevious3Month			
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth1) THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingPrevious1Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth2) THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingPrevious2Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth3) THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingPrevious3Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth1) AND rtd.wSeqNo=1 THEN ISNULL(rt.wCustWinLoss, 0) ELSE 0 END) AS wWinLossPrevious1Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth2) AND rtd.wSeqNo=1 THEN ISNULL(rt.wCustWinLoss, 0) ELSE 0 END) AS wWinLossPrevious2Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth3) AND rtd.wSeqNo=1 THEN ISNULL(rt.wCustWinLoss, 0) ELSE 0 END) AS wWinLossPrevious3Month
			,MAX(CASE WHEN rtd.wYear = @sYear AND rtd.wMonth = @sMonth THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingMax
			,MAX(CASE WHEN (rtd.wYear < @sYear OR (rtd.wYear = @sYear AND rtd.wMonth < @sMonth)) THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingMaxPast
			,MAX(CASE WHEN rt.wInDateTime <= @sToDate AND rtd.wSetType ='KEY' THEN rt.wInDateTime ELSE CAST(0 AS DATETIME) END) AS wLastCheckInDateTime
			,MIN(CASE WHEN rt.wInDateTime <= @sToDate AND rtd.wSetType ='KEY' THEN rt.wInDateTime ELSE GETDATE() END) AS wFirstCheckInDateTime
			,SUM(CASE WHEN rt.wInDateTime <= @sToDate AND rtd.wSetType ='KEY' THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingAcc
		FROM cteAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN cteAllRollTran rt WITH (NOLOCK)
			ON rtd.wTranNo = rt.wTranNo
		WHERE (
				@pCompNo = 0 AND @pCageCodeIn =''
				OR rtd.wCompNo = @sDefaultMainCompNo
				OR rt.wCageCodeIn = @sDefaultMainCageCodeIn
				)
			AND rtd.wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLst
			)
			AND ISNULL(rt.wRefNoBPlay,'') = ''
			--AND rtd.wYear+ rtd.wMonth in (@sPastYearMth1, @sPastYearMth2, @sPastYearMth3, @sYearMth)
		GROUP BY rtd.wAgentCodeIn
		)
		,cteCapitalMax
	AS (
		SELECT A.wAgentCodeIn
			,SUM(a.wCapitalAmt) AS wCapitalAmt
			,COUNT(*) AS wCnt
			,MAX(a.wCapitalAmt) AS wMaxCapitalAmt
		FROM (
			SELECT rtd.wAgentCodeIn
				,SUM(ISNULL(rtd.wRolling, 0)) AS wCapitalAmt
			FROM cteAllRollTranDtl rtd WITH (NOLOCK)
			--INNER JOIN cteCheckInCnt cnt on rtd.wAgentCodeIn = cnt.wAgentCodeIn
			WHERE rtd.wSetType = 'KEY'
				AND wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				AND (
					@pCompNo = 0 AND @pCageCodeIn =''
					OR wCompNo = @sDefaultMainCompNo
					OR wCageCodeIn = @sDefaultMainCageCodeIn
					)
				AND rtd.wRollDateTime < @sToDate
				--AND wRollDateTime BETWEEN @sFromDate AND @sToDate
				--AND wYear = @sYear AND wMonth = @sMonth
			GROUP BY rtd.wAgentCodeIn
				,wTranNo
			) A
		GROUP BY A.wAgentCodeIn
		)
		,cteAgentChipInfo
	AS (
		SELECT c.wAgentCodeIn
			,SUM(ISNULL(wCashChip,0) + ISNULL(wNNChip,0)) AS wTotCashChip
		FROM eChipTran c WITH (NOLOCK)
		--INNER JOIN #sAgentLst a on a.wAgentCodeIn = c.wAgentCodeIn
		WHERE c.wDate BETWEEN @sFromDate AND @sToDate
			AND c.wType = 'B'
			AND c.wTranType = 'CS'
			AND wStatus = 'O'
			AND wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLst
				)
		GROUP BY c.wAgentCodeIn
		)
		,cteAgentIOUInfo
	AS (
		SELECT i.wAgentCodeIn
			,SUM(i.wAmount) AS wCashIOUOutAmt
			,COUNT(1) AS wCashIOUOutCnt
		FROM (
			SELECT wAgentCodeIn
				,wAmount
				,wRefNo
			FROM cteAllIOUTran cait
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				--AND wDate BETWEEN @sFromDate AND @sToDate
				AND wReturnType = 'C'
				AND RIGHT(wTranType, 1) = 'R'
			UNION ALL
			
			SELECT wAgentCodeIn
				,wAmount
				,wRefNo
			FROM cteAllSpecialIOUTran WITH (NOLOCK)
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				--AND wDate BETWEEN @sFromDate AND @sToDate
				AND wReturnType = 'C'
				AND RIGHT(wTranType, 1) = 'R'
			) AS I
		GROUP BY i.wAgentCodeIn
		)
		,cteAgentIOUOverdue
	AS (
		SELECT i.wAgentCodeIn
			,SUM(ISNULL(i.wIOUExpireAmount, 0)) AS wTotIOUExpiredAmt
			,MAX(i.wOverdueDay) AS wMaxOverDueDay
			,MAX(i.wCurDateTime) AS wLastIOUDateTime
			,MIN(i.wCurDateTime) AS wFirstIOUDateTime
		FROM (
			SELECT wAgentCodeIn
				,wAmount
				,wRefNo
				,(CASE WHEN DATEADD(d, wCreditDay - 1, CONVERT(DATE, ISNULL(wCheckOutDateTime,wCurDateTime))) < @sToDate THEN ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0) ELSE 0 END) AS wIOUExpireAmount
				,(CASE WHEN (DATEDIFF(DAY, CONVERT(DATE, ISNULL(wCheckOutDateTime,wCurDateTime)), @sToDate)) + 1 - wCreditDay < 0 THEN 0 ELSE (DATEDIFF(DAY, CONVERT(DATE, ISNULL(wCheckOutDateTime,wCurDateTime)), @sToDate)) + 1 - wCreditDay END) AS wOverdueDay
				,ISNULL(wCheckOutDateTime,wCurDateTime) AS wCurDateTime
			FROM cteAllIOUTran
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				AND RIGHT(wTranType, 1) = 'O'
				--AND wDate BETWEEN @sFromDate AND @sToDate
				AND wStatus = 'O'
			
			UNION ALL
			
			SELECT wAgentCodeIn
				,wAmount
				,wRefNo
				,(CASE WHEN DATEADD(d, wCreditDay - 1, CONVERT(DATE, wCurDateTime)) < @sToDate THEN ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0) ELSE 0 END) AS wIOUExpireAmount
				,(DATEDIFF(DAY, CONVERT(DATE, wCurDateTime), @sToDate)) + 1 - wCreditDay AS wOverdueDay
				,wCurDateTime AS wCurDateTime
			FROM cteAllSpecialIOUTran WITH (NOLOCK)
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				AND RIGHT(wTranType, 1) = 'O'
				--AND wDate BETWEEN @sFromDate AND @sToDate
				AND wStatus = 'O'
				AND wType IN ('F', 'Y')
			) AS I
		GROUP BY i.wAgentCodeIn
		)
		,cteCreditInfo
	AS (
		SELECT A.wAgentCodeIn
			,SUM(ISNULL(ct.wCapitalAmt, 0)) AS wCapitalAmt
			,SUM(ISNULL(ct.wCapitalAmtDiff, 0)) AS wCapitalAmtDiff
			,MAX(ISNULL(ct.wURemark, '')) AS wURemark
			,MAX(ISNULL(ct.wURemarkDiff, '')) AS wURemarkDiff
			,SUM(ISNULL(ct.wMthInterestAmt, 0)) AS wMthInterestAmt
			,SUM(ISNULL(ct.wMthInterestAmtDiff, 0)) AS wMthInterestAmtDiff
			,SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0)) AS wMasterCasinoCreditAmt
			,SUM(ISNULL(ct.wMasterCasinoCreditAmtDiff, 0)) AS wMasterCasinoCreditAmtDiff
			,SUM(ISNULL(ct.wCreditAmt, 0)) AS wCreditAmt
			,SUM(ISNULL(ct.wCreditAmtDiff, 0)) AS wCreditAmtDiff
			,SUM(ISNULL(ct.wCreditCapitalAmt, 0)) AS wCreditCapitalAmt
			,SUM(ISNULL(ct.wCreditCapitalAmtDiff, 0)) AS wCreditCapitalAmtDiff
			,SUM(ISNULL(ct.wCashLoanAmt, 0)) AS wCashLoanAmt
			,SUM(ISNULL(ct.wCashLoanAmtDiff, 0)) AS wCashLoanAmtDiff
			,SUM(ISNULL(ct.wCreditAmtYellow, 0)) AS wCreditAmtYellow
			,SUM(ISNULL(ct.wCreditAmtYellowDiff, 0)) AS wCreditAmtYellowDiff
			,SUM(ISNULL(ct.wCreditAmtForeign, 0)) AS wCreditAmtForeign
			,SUM(ISNULL(ct.wCreditAmtForeignDiff, 0)) AS wCreditAmtForeignDiff
			,MAX(ISNULL(ct.wCreditYellow_Type, '')) AS wCreditYellow_Type
			,MAX(ISNULL(ct.wCreditYellow_Type, '')) AS wCreditYellow_TypeDiff
			,MAX(ISNULL(ct.wCreditForeign_Type, '')) AS wCreditForeign_Type
			,MAX(ISNULL(ct.wCreditForeign_TypeDiff, '')) AS wCreditForeign_TypeDiff
		FROM (
			SELECT ct1.wAgentCodeIn
				,MAX(ct1.wCurDateTime) AS wCurDateTime
			FROM vwAgentCredit ct1 WITH (NOLOCK)
			WHERE wCurDateTime <= @sToDate
				AND ct1.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
			GROUP BY ct1.wAgentCodeIn
			) A
		INNER JOIN vwAgentCredit ct
			ON A.wAgentCodeIn = ct.wAgentCodeIn
		GROUP BY A.wAgentCodeIn
		)
	--	,cteCapitalTran
	--AS (
	--	SELECT ct.wAgentCodeIn
	--		,SUM(ISNULL(ct.wAmount, 0)) AS wMthInterestDespoit
	--	FROM eCapitalTran ct
	--	--INNER JOIN #sAgentLst a on a.wAgentCodeIn = ct.wAgentCodeIn
	--	WHERE wAgentCodeIn IN (
	--			SELECT wAgentCodeIn
	--			FROM #sAgentLst
	--			)
	--		AND wCurDateTime BETWEEN @sFromDate AND @sToDate
	--		AND ct.wType = 'M'
	--		AND ct.wIsVoid = 'N'
	--		AND ct.wStatus = 'O'
	--	GROUP BY ct.wAgentCodeIn
	--	)
		,cteAgentBal
	AS (
		SELECT ab.wAgentCodeIn
			,SUM(ISNULL(ab.wFreezeAmt, 0)) AS wFreezeAmt
		FROM mAgentBal ab WITH (NOLOCK)
		--INNER JOIN #sAgentLst a on a.wAgentCodeIn = ab.wAgentCodeIn
		WHERE (
				@pCompNo = 0 AND @pCageCodeIn =''
				OR wCompNo = @sDefaultMainCompNo
				OR wCageCodeIn = @sDefaultMainCageCodeIn
				)
			AND wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLst
				)
		GROUP BY ab.wAgentCodeIn
		)
		,cteAssistant
	AS (
		SELECT DISTINCT ag.wAgentCodeIn
			,SUBSTRING((
					SELECT ',' + ass.wCName AS [text()]
					FROM mAgent ass WITH (NOLOCK)
					WHERE ass.wAgentCode_Old = ag.wAgentCode_Old
						AND ass.wType = 'AUTH'
						AND ass.wAuthIdentity = 'ASSISTANT'
					ORDER BY ass.wAgentCode_Old
					FOR XML PATH('')
					), 2, 1000) [wFollowBusAssistant]
			,SUBSTRING((
					SELECT ',' + ass.wCName AS [text()]
					FROM mAgent ass WITH (NOLOCK)
					WHERE ass.wAgentCode_Old = ag.wAgentCode_Old
						AND ass.wType = 'AUTH'
						AND ass.wAuthIdentity = 'MARKETNG'
					ORDER BY ass.wAgentCode_Old
					FOR XML PATH('')
					), 2, 1000) [wFollowMktAssistant]
		FROM (
			SELECT *
			FROM mAgent WITH (NOLOCK)
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
			) ag
		)
	--	,cteRollingCashIOU
	--AS (
	--	SELECT TOP 20 wAgentCodeIn, sum(r.wRollInput) as wRollingCashIOU
	--		FROM eRollTranDtl d with (nolock)
	--		LEFT JOIN eRollTranDtlRatio r with (nolock) on r.wReferRID =d.RowID 
	--		WHERE wYear+wMonth in (@sPastYearMth1 , @sPastYearMth2, @sYearMth)		
	--			AND r.wRollTypeCode in ('C', 'I')				
	--		GROUP BY wAgentCodeIn
	--		ORDER BY sum(r.wRollInput) DESC
	--	)
	SELECT
		--agent info
		'H' AS wRecType
		,a.wAgentCodeIn
		,a.wAgentCode
		,a.wAgentCName
		,a.wAgentCode_Display
		,a.wTel
		,provi.wCName + provi.wCSuffix AS wProvince
		,lang.wCName AS wLang1
		,a.wLineGrp
		,a.wShareGrp
		,lvType.wTitle AS wLevelType
		,agType.wTitle AS wAgentType
		,(CASE WHEN wLevelType = 'NEW' THEN N'新開戶' ELSE accType.wTitle END) AS wAccountType
		,a.wOverseasFrequency AS wOverseasFrequency
		,a.wRemark AS wRemark
		,a.wUpLvlAgentCodeIn AS wUpLvlAgentCodeIn
		,a.wUpLvlAgentCName
		,ISNULL(ass.wFollowBusAssistant, '') AS wFollowBusAssistant
		,ISNULL(ass.wFollowMktAssistant, '') AS wFollowMktAssistant
		,
		--credit info
		cre.wCapitalAmt AS wCapitalAmt
		,cre.wCapitalAmtDiff AS wCapitalAmtDiff
		,cre.wURemark AS wURemark
		,cre.wURemarkDiff AS wURemarkDiff
		,cre.wMthInterestAmt AS wMthInterestAmt
		,cre.wMthInterestAmtDiff AS wMthInterestAmtDiff
		,cre.wMasterCasinoCreditAmt AS wMasterCasinoCreditAmt
		,cre.wMasterCasinoCreditAmtDiff AS wMasterCasinoCreditAmtDiff
		,cre.wCreditAmt AS wCreditAmt
		,cre.wCreditAmtDiff AS wCreditAmtDiff
		,cre.wCreditCapitalAmt AS wCreditCapitalAmt
		,cre.wCreditCapitalAmtDiff AS wCreditCapitalAmtDiff
		,cre.wCashLoanAmt AS wCashLoanAmt
		,cre.wCashLoanAmtDiff AS wCashLoanAmtDiff
		,cre.wCreditAmtYellow AS wCreditAmtYellow
		,cre.wCreditAmtYellowDiff AS wCreditAmtYellowDiff
		,cre.wCreditAmtForeign AS wCreditAmtForeign
		,cre.wCreditAmtForeignDiff AS wCreditAmtForeignDiff
		,cre.wCreditYellow_Type AS wCreditYellow_Type
		,cre.wCreditYellow_TypeDiff AS wCreditYellow_TypeDiff
		,cre.wCreditForeign_Type AS wCreditForeign_Type
		,cre.wCreditForeign_TypeDiff AS wCreditForeign_TypeDiff
		,ab.wFreezeAmt AS wFreezeAmt
		,a.wCreditType
		,a.wNewCrQty
		,a.wAddCrQty 
		,a.wLessCrQty 
		,a.wMPauseQty 
		,
		--game info
		roll.wRollingPast7Day AS wRollingPast7Day
		,rollM.wRollingPast3Month AS wRollingPast3Month
		,(rollM.wRollingPast3Month / 3) AS wRollingAvgPast3Mth
		,rollM.wRollingThisMonth AS wRollingThisMonth
		,(CASE WHEN (roll.wAvgPlayTime / 3600) > 0 THEN CONVERT(VARCHAR(5), (roll.wAvgPlayTime / 3600)) + N'小時 ' ELSE '' END) + CONVERT(VARCHAR(5), roll.wAvgPlayTime % 60) + N'分鐘' AS wGameTime
		,od.wFirstIOUDateTime AS wFirstIOUDateTime
		,ciMax.wCapitalAmt AS wCapitalCheckIn
		,NULL AS wCapital1stCheckIn
		,ciMax.wMaxCapitalAmt AS wCapitalMax
		,(CASE WHEN DATEDIFF(MONTH, rollM.wFirstCheckInDateTime, @sToDate) = 0 THEN rollM.wRollingAcc ELSE rollM.wRollingAcc / DATEDIFF(MONTH, rollM.wFirstCheckInDateTime, @sToDate) END)  AS wCapitalAvg    -- 首次進場至今每月平均進場金額
		,ciMax.wCnt AS wCheckInCnt
		,rollM.wCheckInCntThisMonth AS wCheckInCntThisMonth
		,rollM.wCheckInCntPrevious1Month AS wCheckInCntPrevious1Month
		,rollM.wCheckInCntPrevious2Month AS wCheckInCntPrevious2Month
		,rollM.wCheckInCntPrevious3Month AS wCheckInCntPrevious3Month
		,rollM.wLastCheckInDateTime AS wLastCheckInDateTime
		,roll.wRolling AS wRolling
		,rollDnlvl.wRollDnLvl AS wRollingDnLvl
		,roll.wRolling + rollDnlvl.wRollDnLvl AS wRollingTotal
		,CAST(0 AS DECIMAL(22, 4)) AS wRollingDiffRatio
		,roll.wWinLoss AS wWinLoss
		,(CASE WHEN roll.wRolling = 0 THEN 0 ELSE roll.wWinloss / roll.wRolling * -1 END) AS wCompWinLossRatio
		,(CASE WHEN rollM.wRollingThisMonth = 0 THEN 0 ELSE rollM.wWinlossThisMonth / rollM.wRollingThisMonth  * -1 END) AS wCompWinLossRatioThisMonth
		,(CASE WHEN rollM.wRollingPrevious1Month = 0 THEN 0 ELSE rollM.wWinlossPrevious1Month / rollM.wRollingPrevious1Month   * -1 END) AS wCompWinLossRatioPrevious1Month 
		,(CASE WHEN rollM.wRollingPrevious2Month = 0 THEN 0 ELSE rollM.wWinlossPrevious2Month / rollM.wRollingPrevious2Month   * -1 END) AS wCompWinLossRatioPrevious2Month 
		,(CASE WHEN rollM.wRollingPrevious3Month = 0 THEN 0 ELSE rollM.wWinlossPrevious3Month / rollM.wRollingPrevious3Month   * -1 END) AS wCompWinLossRatioPrevious3Month 		
		,rollM.wRollingPrevious1Month 
		,rollM.wRollingPrevious2Month
		,rollM.wRollingPrevious3Month 
		,rollM.wWinlossPrevious1Month 
		,rollM.wWinlossPrevious2Month
		,rollM.wWinlossPrevious3Month 
		--,rollCashIOU.wRollingCashIOU as wRollingCashIOU
		,a.wRollingCashIOU
		,rollM.wRollingThisMonth 
		,rollM.wWinLossThisMonth
		,rollM.wRollingMax AS wRollingMax
		,rollM.wRollingMaxPast AS wRollingMaxPast
		,(CASE WHEN rollM.wRollingMaxPast = 0 THEN 0 ELSE (rollM.wRollingMax - rollM.wRollingMaxPast) / rollM.wRollingMaxPast * 100 END) AS wRollingMaxRatio
		,(CASE WHEN rollM.wRollingPrevious1Month = 0 THEN 0 ELSE (1 - (rollM.wRollingThisMonth / rollM.wRollingPrevious1Month)) * 100 END) AS wRollingMonthRatio
		,
		-- IOU
		iou.wCashIOUOutAmt AS wCashIOUOutAmt
		,iou.wCashIOUOutCnt AS wCashIOUOutCnt
		,chip.wTotCashChip AS wChip_B
		,od.wMaxOverdueDay AS wMaxOverdueDay
		,od.wTotIOUExpiredAmt AS wTotOverdueAmt
		,od.wLastIOUDateTime AS wLastIOUDateTime
		,
		-- CapitalTran
		--cap.wMthInterestDespoit AS wMthInterestDespoit
		0.0 AS wMthInterestDespoit
		,
		-- Sorting
		a.wSort1 AS wSort1
		,a.wSort2 AS wSort2
		,a.wSort3 AS wSort3
		-- (29), (30)
		,'' AS wYear
		,'' AS wMonth
		-- (32)
		,NULL AS wTotCashChip
		,'' AS wRefNo
		,NULL AS wIOUOverDueAmt
		-- (37)
		,a.wIsEmployed AS wIsEmployed
		,a.wCreateDate AS wCreateDate
		,a.wIOUPenaltyAmt AS wIOUPenaltyAmt
		,(CASE WHEN a.wRollingUpDn = 'U' THEN N'升' WHEN a.wRollingUpDn = 'D' THEN N'跌' ELSE NULL END) AS wRollingUpDn 
		,CAST((CASE WHEN ISNULL(a.wCashLoanAmt,0)=0 THEN 
				NULL ELSE (ISNULL(a.wRolling,0) / ISNULL(a.wCashLoanAmt,0) ) END) AS DECIMAL(18,4))  AS wRollToCash
		,CAST((CASE WHEN ISNULL(a.wCreditAmt,0)=0 THEN 
				NULL ELSE (ISNULL(a.wRolling,0) / ISNULL(a.wCreditAmt,0) ) END) AS DECIMAL(18,4))  AS wRollToIOU
		,CAST((CASE WHEN ISNULL(a.wCreditAmt,0)=0 THEN 
				NULL ELSE (ISNULL(a.wCashLoanAmt,0) / ISNULL(a.wCreditAmt,0) ) END) AS DECIMAL(18,4))  AS wRollCashToIOU
		,a.wPageNo AS wPageNo
	FROM #sAgentLst a
	LEFT JOIN cteRolling roll
		ON a.wAgentCodeIn = roll.wAgentCodeIn
	LEFT JOIN cteRollingMonth rollM
		ON a.wAgentCodeIn = rollM.wAgentCodeIn
	--LEFT JOIN cteAgentCapitalInfo ci on a.wAgentCodeIn = ci.wAgentCodeIn
	--LEFT JOIN cteAgentWinLossInfo wl
	--	ON a.wAgentCodeIn = wl.wAgentCodeIn
	LEFT JOIN cteAgentChipInfo chip
		ON a.wAgentCodeIn = chip.wAgentCodeIn
	LEFT JOIN cteAgentIOUInfo iou
		ON a.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cteAgentIOUOverdue od
		ON a.wAgentCodeIn = od.wAgentCodeIn
	LEFT JOIN cteCreditInfo cre
		ON a.wAgentCodeIn = cre.wAgentCodeIn
	--LEFT JOIN cteCapitalTran cap
	--	ON a.wAgentCodeIn = cap.wAgentCodeIn
	LEFT JOIN cteAgentBal ab
		ON a.wAgentCodeIn = ab.wAgentCodeIn
	--LEFT JOIN cteGameStat game
	--	ON a.wAgentCodeIn = game.wAgentCodeIn
	--LEFT JOIN cteCheckInCapital ci
	--	ON a.wAgentCodeIn = ci.wAgentCodeIn
	LEFT JOIN cteCapitalMax ciMax
		ON a.wAgentCodeIn = ciMax.wAgentCodeIn
	LEFT JOIN mCountryDtl provi WITH (NOLOCK)
		ON a.wProvince = provi.wCountryDtlCode
	LEFT JOIN mAgentLang lang WITH (NOLOCK)
		ON a.wLang1 = lang.wLangCode
	LEFT JOIN mLookUp accType WITH (NOLOCK)
		ON a.wAccountType = accType.wCode
			AND accType.wType = 'AGENT_ACCT_TYPE'
	LEFT JOIN mLookUp agType WITH (NOLOCK)
		ON a.wAgentType = agType.wCode
			AND agType.wType = 'AGENTTYPE'
	LEFT JOIN mLookUp lvType WITH (NOLOCK)
		ON a.wLevelType = lvType.wCode
			AND lvType.wType = 'AGENTLEVEL'
	LEFT JOIN cteAssistant ass
		ON a.wAgentCodeIn = ass.wAgentCodeIn
	--LEFT JOIN cteRollingCashIOU rollCashIOU
	--	ON a.wAgentCodeIn = rollCashIOU.wAgentCodeIn
	LEFT JOIN cteRollingDnLvl rollDnlvl
		ON a.wAgentCodeIn = rollDnlvl.wAgentCodeIn

	WHERE a.wPageNo = @pPageNo OR @pPageNo = 0
			/** End Header **/
			-- (NC4)	exec dbo.spqGetCRM30Report 'AgentNoCreditRollingOver10M', 0, '', '', '', '201405', '', '', 'mac01', 0, 1
/*
	-- For EDMX
	Declare  @edmxTable table(
		wRecType VARCHAR(1)
		,
		--agent info
		wAgentCodeIn varchar(14)
		,wAgentCode NVARCHAR(20)
		,wAgentCName NVARCHAR(30)
		,wAgentCode_Display NVARCHAR(40)
		,wTel NVARCHAR(150)
		,wProvince NVARCHAR(30)
		,wLang1 NVARCHAR(5)
		,wLineGrp nvarchar(10)
		,wShareGrp NVARCHAR(10)
		,wAccountType NVARCHAR(15)
		,wAgentType NVARCHAR(15)
		,wLevelType NVARCHAR(15)
		,wOverseasFrequency NVARCHAR(30)
		,wRemark NVARCHAR(500)
		,wUpLvlAgentCodeIn varchar(14)
		,wUpLvlAgentCName NVARCHAR(30)
		,wFollowBusAssistant NVARCHAR(40)
		,wFollowMktAssistant NVARCHAR(40)
		,wIsEmployed NVARCHAR(5)
		,wCreateDate DATETIME
		,wIOUPenaltyAmt NUMERIC(18, 4) DEFAULT 0
		,
		--credit info
		wCapitalAmt NUMERIC(18, 4) DEFAULT 0
		,wCapitalAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wURemark VARCHAR(20)
		,wURemarkDiff VARCHAR(20)
		,wMthInterestAmt NUMERIC(18, 4) DEFAULT 0
		,wMthInterestAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wMasterCasinoCreditAmt NUMERIC(18, 4) DEFAULT 0
		,wMasterCasinoCreditAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditAmt NUMERIC(18, 4) DEFAULT 0
		,wCreditAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditCapitalAmt NUMERIC(18, 4) DEFAULT 0
		,wCreditCapitalAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wCashLoanAmt NUMERIC(18, 4) DEFAULT 0
		,wCashLoanAmtDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditAmtYellow NUMERIC(18, 4) DEFAULT 0
		,wCreditAmtYellowDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditYellow_Type VARCHAR(2)
		,wCreditYellow_TypeDiff VARCHAR(2)
		,wCreditAmtForeign NUMERIC(18, 4) DEFAULT 0
		,wCreditAmtForeignDiff NUMERIC(18, 4) DEFAULT 0
		,wCreditForeign_Type VARCHAR(2)
		,wCreditForeign_TypeDiff VARCHAR(2)
		,wFreezeAmt NUMERIC(18, 4) DEFAULT 0
		,wCreditType NVARCHAR(10) 
		,wNewCrQty INT	--	首批
		,wAddCrQty INT	--	加額 
		,wLessCrQty INT	--	減額
		,wMPauseQty INT	-- 停M
		,
		--game info
		wRollingPast7Day NUMERIC(22, 4) DEFAULT 0
		,wRollingPast3Month NUMERIC(22, 4) DEFAULT 0
		,wRollingAvgPast3Mth NUMERIC(22, 4) DEFAULT 0
		,wRollingThisMonth NUMERIC(22, 4) DEFAULT 0
		,wRollingCashIOU NUMERIC(22, 4) DEFAULT 0
		,wGameTime NVARCHAR(20) DEFAULT 0
		,wCapital1stCheckIn DATETIME
		,wCapitalCheckIn NUMERIC(22, 4) DEFAULT 0
		,wCapitalMax NUMERIC(22, 4) DEFAULT 0
		,wCapitalAvg NUMERIC(22, 4) DEFAULT 0
		,wCheckInCnt INT DEFAULT 0
		,wCheckInCntThisMonth INT DEFAULT 0
		,wCheckInCntPrevious1Month INT DEFAULT 0
		,wCheckInCntPrevious2Month INT DEFAULT 0
		,wCheckInCntPrevious3Month INT DEFAULT 0
		,wLastCheckInDateTime	DATETIME
		,wRolling NUMERIC(22, 4) DEFAULT 0
		,wRollingDnLvl NUMERIC(22, 4) DEFAULT 0
		,wRollingTotal NUMERIC(22, 4) DEFAULT 0
		,wRollingDiffRatio NUMERIC(22, 4) DEFAULT 0
		,wWinLoss NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatio NUMERIC(22, 4) DEFAULT 0
		,wRollingUpDn NVARCHAR(5)
		,wRollToCash NUMERIC(18,4)	DEFAULT 0	-- 本戶轉碼和現金轉碼比例
		,wRollToIOU NUMERIC(18,4)	DEFAULT 0	-- 本戶轉碼和批額轉碼比例
		,wRollCashToIOU NUMERIC(18,4)	DEFAULT 0 -- 現金轉碼和批額轉碼比例
		,wRollingPrevious3Month  NUMERIC(22, 4) DEFAULT 0
		,wWinlossPrevious3Month  NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatioPrevious3Month  NUMERIC(22, 4) DEFAULT 0 			
		,wRollingPrevious2Month  NUMERIC(22, 4) DEFAULT 0
		,wWinlossPrevious2Month  NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatioPrevious2Month  NUMERIC(22, 4) DEFAULT 0				
		,wRollingPrevious1Month	 NUMERIC(22, 4) DEFAULT 0
		,wWinlossPrevious1Month	 NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatioPrevious1Month  NUMERIC(22, 4) DEFAULT 0		
		,wWinlossThisMonth	 NUMERIC(22, 4) DEFAULT 0
		,wCompWinLossRatioThisMonth  NUMERIC(22, 4) DEFAULT 0
		,wRollingMax NUMERIC(22, 4) DEFAULT 0
		,wRollingMaxPast NUMERIC(22, 4) DEFAULT 0
		,wRollingMaxRatio NUMERIC(18,4)	DEFAULT 0
		,wRollingMonthRatio NUMERIC(18,4)	DEFAULT 0
		,
		-- IOU
		wCashIOUOutAmt NUMERIC(18, 4) DEFAULT 0
		,wCashIOUOutCnt	INT DEFAULT 0
		,wChip_B NUMERIC(18, 4) DEFAULT 0
		,wMaxOverdueDay INT DEFAULT 0
		,wTotOverdueAmt NUMERIC(18, 4) DEFAULT 0
		,wLastIOUDateTime DATETIME
		,wFirstIOUDateTime DATETIME
		,
		-- CapitalTran
		wMthInterestDespoit NUMERIC(18, 4) DEFAULT 0
		,
		-- Sorting
		wSort1 NVARCHAR(20)
		,wSort2 NVARCHAR(20)
		,wSort3 NVARCHAR(20)
		,
		-- (29), (30)
		wYear varchar(4)
		,wMonth varchar(2)
		,
		-- (32)
		wTotCashChip DECIMAL(18, 4) DEFAULT 0
		,wRefNo varchar(15)
		,wIOUOverDueAmt DECIMAL(18, 4) DEFAULT 0

		,wPageNo int DEFAULT 0
	);
	SELECT * from @edmxTable
*/

	IF OBJECT_ID('tempdb..#sTmpLevelLst') IS NOT NULL
		DROP TABLE #sTmpLevelLst
	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst
	IF OBJECT_ID('tempdb..#sAgentLstTemp') IS NOT NULL
		DROP TABLE #sAgentLstTemp
     IF OBJECT_ID('tempdb..#sAllAgentAccountTypeTran') IS NOT NULL
		DROP TABLE #sAllAgentAccountTypeTran
END










GO
