SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetCRM30Report_Lego] (
	/*		
		(1)		exec dbo.spqGetCRM30Report 'GetSubstandardVIPRollingAgent', 10, '', '', '201302', '', '', 'mac01'
		(2)		exec dbo.spqGetCRM30Report 'GetAgentHasRollingNoCredit', 10, '2014-01-01', '2014-04-07', '', '', '', 'mac01'
		(3)		exec dbo.spqGetCRM30Report 'GetAgentRolling3Months', 10, '', '', '201303', '', '', 'mac01'
		(4)		exec dbo.spqGetCRM30Report 'GetMonthlyActiveAgent', 10, '', '', '201209', '', '', 'mac01'
		(5)		exec dbo.spqGetCRM30Report 'GetAgentWinLossTop20', 10, '2012-08-31', '2012-09-07', '', '', '', 'mac01'
		(6)		exec dbo.spqGetCRM30Report 'GetAgentHighCapitalNoCredit', 10, '2013-01-29', '2013-01-30', '', '', '', 'mac01'
		(8)		exec dbo.spqGetCRM30Report 'GetSubstandardAgentCreditOver1M', 10, '', '', '201302', '', '', 'mac01'
		(9)		exec dbo.spqGetCRM30Report 'GetAgentCreditOver100KRollUnder1M', 0, '', '', '201302', '', '', 'mac01'
		(10)	exec dbo.spqGetCRM30Report 'GetAgentRollingOver10MNoCredit', 10, '', '', '201302', '', '', 'mac01'
		(11)	exec dbo.spqGetCRM30Report 'GetNewAgentRollingRanking', 10, '2013-02-01', '2013-02-28', '', '', '', 'mac01'
		(14)	exec dbo.spqGetCRM30Report 'GetAgentBookingProgressive', 10, '', '', '', '2013', '1', 'mac01'
		(15)	exec dbo.spqGetCRM30Report 'GetAgentBookingRegressive', 10, '', '', '201304', '', '', 'mac01'
		(16)	exec dbo.spqGetCRM30Report 'GetMarkerOutstandingAppointment', 10, '2010-01-01', '2010-01-30', '', '', '', 'mac01'
		(20)	exec dbo.spqGetCRM30Report 'GetNoMarkerList', 10, '2013-11-01', '2014-02-28', '', '', '', 'mac01'
		(22)	exec dbo.spqGetCRM30Report 'GetLatest30DaysFirstMarkerAccount', 10, '', '', '201404', '', '', 'mac01'
		(27)	exec dbo.spqGetCRM30Report 'GetCreditAndRollingList', 10, '', '', '201302', '', '', 'mac01'
		(28)	exec dbo.spqGetCRM30Report 'GetFollowZZSAccount', 10, '', '', '201302', '', '', 'mac01'
		(29)	exec dbo.spqGetCRM30Report 'GetAgentCreditAmount', 10, '2009-01-21 00:00:00.000', '2014-04-28 00:00:00.000', '', '', '', 'mac01'
		(30)	exec dbo.spqGetCRM30Report 'GetNewAgentCreditRolling', 10, '2009-01-21 00:00:00.000', '2014-04-28 00:00:00.000', '', '', '', 'mac01'
		(32)	exec dbo.spqGetCRM30Report 'GetAgentChipBookMoreThanMarker', 10, '', '', '201302', '', '', 'mac01' 
		(33)	exec dbo.spqGetCRM30Report 'GetCreditRollingNonCompliance', 10, '', '', '201302', '', '', 'mac01' 	
		(36)	exec dbo.spqGetCRM30Report 'GetCreditIncreaseAgent', 10, '', '', '201302', '', '', 'mac01' 
		(37)	exec dbo.spqGetCRM30Report 'GetWeekRolling5Times', 10, '2009-01-21 00:00:00.000', '2014-04-28 00:00:00.000', '', '', '', 'mac01' 
		
		(C1)	exec dbo.spqGetCRM30Report 'VIPSubstandardRolling', 0, '', '', '201405', '', '', 'mac01'
		(C2)	exec dbo.spqGetCRM30Report 'AgentCheckInRanking', 0, '', '', '201405', '', '', 'mac01'
		(C3)	exec test.spqGetCRM30Report_Lego 'AgentCheckInRolling', 0, '', '', '201405', '', '', 'mac01'
		(C4)	exec dbo.spqGetCRM30Report 'AgentHasCreditNoRolling', 0, '', '', '201406', '', '', 'mac01'		
		(C5)	exec test.spqGetCRM30Report_Lego 'AgentNotReachRollingGoal', 0, '', '', '201405', '', '', 'mac01', 1000000000
		(C6)	exec dbo.spqGetCRM30Report 'AgentHasCreditRolling', 0, '', '', '201406', '', '', 'mac01', 1000000000
		(C7)	exec test.spqGetCRM30Report_lego 'AgentHasCreditSummary', 0, '', '', '201406', '', '', 'mac01'
		(NC2)	exec dbo.spqGetCRM30Report 'AgentNoCreditHasInterestHasRolling', 0, '', '', '201406', '', '', 'mac01'
		(NC3)	exec dbo.spqGetCRM30Report 'AgentNoCreditHighCapital', 0, '2010-05-20', '2014-05-27', '', '', '', 'mac01'
		(NC4)	exec dbo.spqGetCRM30Report 'AgentNoCreditRollingOver10M', 10, '', '', '201405', '', '', 'mac01'
		(NC5)	exec dbo.spqGetCRM30Report 'NewAgentRollingRanking', 10, '', '', '201406', '', '', 'mac01'
		(J8)	exec dbo.spqGetCRM30Report 'AgentFirstMarkerRolling', 10, '', '', '201404', '', '', 'mac01'

	*/
	@pAPIName NVARCHAR(50)
	,@pCompNo INT
	,@pFromDate DATETIME2(7)
	,@pToDate DATETIME2(7)
	,@pYearMth NVARCHAR(6)
	,@pYear NVARCHAR(4)
	,@pSeason NVARCHAR(1)
	,@pLocationGrp NVARCHAR(15) = ''
	,@pCreditAmt NUMERIC(18,4)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sRtnLst TABLE (
		wRecType VARCHAR(1)
		,
		--agent info
		wAgentCodeIn varchar(18)
		,wAgentCode NVARCHAR(20)
		,wAgentCName NVARCHAR(30)
		,wAgentCode_Display NVARCHAR(40)
		,wTel NVARCHAR(150)
		,wProvince NVARCHAR(30)
		,wLang1 NVARCHAR(5)
		,wLineGrp NVARCHAR(10)
		,wShareGrp NVARCHAR(10)
		,wAccountType NVARCHAR(15)
		,wAgentType NVARCHAR(15)
		,wLevelType NVARCHAR(15)
		,wOverseasFrequency NVARCHAR(30)
		,wRemark NVARCHAR(500)
		,wUpLvlAgentCodeIn varchar(18)
		,wUpLvlAgentCName NVARCHAR(30)
		,wFollowBusAssistant NVARCHAR(40)
		,wFollowMktAssistant NVARCHAR(40)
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
		,wFreezeAmt NUMERIC(18, 4) DEFAULT 0
		,wRollingCashIOU NUMERIC(18, 4) DEFAULT 0
		,
		--game info
		wRollingPast7Day NUMERIC(18, 4) DEFAULT 0
		,wRollingPast3Month NUMERIC(18, 4) DEFAULT 0
		,wRollingAvgPast3Mth NUMERIC(18, 4) DEFAULT 0
		,wRollingThisMonth NUMERIC(18, 4) DEFAULT 0
		,wGameTime VARCHAR(10) DEFAULT 0
		,wCapital1stCheckIn DATETIME
		,wCapitalCheckIn NUMERIC(18, 4) DEFAULT 0
		,wCapitalMax NUMERIC(18, 4) DEFAULT 0
		,wCheckInCnt INT DEFAULT 0
		,wRolling NUMERIC(18, 4) DEFAULT 0
		,wRollingDnLvl NUMERIC(18, 4) DEFAULT 0
		,wRollingTotal NUMERIC(18, 4) DEFAULT 0
		,wRollingDiffRatio NUMERIC(18, 4) DEFAULT 0
		,wWinLoss NUMERIC(18, 4) DEFAULT 0
		,wCompWinLossRatio NUMERIC(18, 4) DEFAULT 0	
		,
		-- IOU
		wCashIOUOutAmt NUMERIC(18, 4) DEFAULT 0
		,wCashIOUOutCnt	INT DEFAULT 0
		,wChip_B NUMERIC(18, 4) DEFAULT 0
		,wMaxOverdueDay INT DEFAULT 0
		,wTotOverdueAmt NUMERIC(18, 4) DEFAULT 0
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
		wYear NVARCHAR(4)
		,wMonth NVARCHAR(2)
		,
		-- (32)
		wTotCashChip DECIMAL(18, 4) DEFAULT 0
		,wRefNo NVARCHAR(20)
		,wIOUOverDueAmt DECIMAL(18, 4) DEFAULT 0
		);

	--select * from @sRtnLst
	--return;
	-- The AgentCodeIn List Filter will be stored here
	CREATE TABLE #sAgentCodeInLst (
		wAgentCodeIn varchar(18)
		,
		)

	-- Store the rest agent info according to #sAgentCodeInLst
	CREATE TABLE #sAgentLst (
		--agent info
		wAgentCodeIn varchar(18)
		,wAgentCode NVARCHAR(20)
		,wAgentCName NVARCHAR(30)
		,wAgentCode_Display NVARCHAR(40)
		,wTel NVARCHAR(150)
		,wProvince NVARCHAR(30)
		,wLang1 NVARCHAR(5)
		,wLineGrp NVARCHAR(10)
		,wShareGrp NVARCHAR(20)
		,wAccountType NVARCHAR(15)
		,wAgentType NVARCHAR(15)
		,wLevelType NVARCHAR(15)
		,wOverseasFrequency NVARCHAR(30)
		,wRemark NVARCHAR(500)
		,wUpLvlAgentCodeIn varchar(18)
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
		,wCreditType NVARCHAR(10)
		,wNewCrQty INT
		,wAddCrQty INT
		,wLessCrQty INT
		,wMPauseQty INT	
		,wCashLoanAmt  DECIMAL(18, 4)
		)

	CREATE TABLE #sAgentLstTemp (
		wAgentCodeIn VARCHAR(18)
		,wCreditAmt DECIMAL(18, 4)
		)

	DECLARE @sDefaultMainCompNo INT
		,@sCompNo INT
		,@sCapitalAmt2 NUMERIC(18, 4) = 1000000
		,@sFromDate DATETIME2(7)
		,@sToDate DATETIME2(7)
		,@s7DaysB4ToDate DATETIME2(7)
		,@sYear NVARCHAR(4)
		,@sMonth NVARCHAR(2)
		,@sYearMth NVARCHAR(6)
		,@sPastYearMth1 NVARCHAR(6)
		,@sPastYearMth2 NVARCHAR(6)
		,@sPastYearMth3 NVARCHAR(6)
		,@sPeriodCodeIn NVARCHAR(12)
		,@sPastPeriodCodeIn NVARCHAR(12)
		,@sSorting NVARCHAR(12)

	SET @pCompNo = 0;
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(- 1, @pLocationGrp)
	SET @sCompNo = CASE WHEN @pCompNo = 0 THEN @sDefaultMainCompNo ELSE @pCompNo END

	IF (ISNULL(@pYearMth, '') != '')
	BEGIN
		SET @sYearMth = @pYearMth
		SET @sYear = LEFT(@sYearMth, 4)
		SET @sMonth = RIGHT(@sYearMth, 2)

		SELECT @sToDate = wEndDate
			,@sFromDate = wStartDate
		FROM mSettlePeriod
		WHERE wCompNo = @sCompNo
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
			AND wYear = @pYear
			AND wMonth = (CASE WHEN @pSeason = 1 THEN '01' WHEN @pSeason = 2 THEN '04' WHEN @pSeason = 3 THEN '07' ELSE '10' END)

		SELECT @sToDate = wEndDate
		FROM mSettlePeriod
		WHERE wCompNo = @sCompNo
			AND wYear = @pYear
			AND wMonth = (CASE WHEN @pSeason = 1 THEN '03' WHEN @pSeason = 2 THEN '06' WHEN @pSeason = 3 THEN '09' ELSE '12' END)

		-- should not be using these
		SELECT @sYearMth = wYear + wMonth
		FROM mSettlePeriod
		WHERE wCompNo = @sCompNo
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

		SET @sYear = LEFT(@sYearMth, 4)
		SET @sMonth = RIGHT(@sYearMth, 2)
	END

	SET @s7DaysB4ToDate = DATEADD(day, - 7, @sToDate)
	SET @sPastYearMth1 = substring(convert(NVARCHAR, (dateadd(month, - 1, convert(DATE, @sYearMth + '01'))), 112), 1, 6)
	SET @sPastYearMth2 = substring(convert(NVARCHAR, (dateadd(month, - 2, convert(DATE, @sYearMth + '01'))), 112), 1, 6)
	SET @sPastYearMth3 = substring(convert(NVARCHAR, (dateadd(month, - 3, convert(DATE, @sYearMth + '01'))), 112), 1, 6)
	SET @sSorting = ''

	SELECT TOP 1 @sPeriodCodeIn = wPeriodCodeIn
	FROM mSettlePeriod
	WHERE wCompNo = @sCompNo
		AND wYear = @sYear
		AND wMonth = @sMonth

	SELECT @sPastPeriodCodeIn = wPeriodCodeIn
	FROM mSettlePeriod
	WHERE wYear + wMonth = @sPastYearMth1
		AND wCompNo = @sCompNo

	-- (C1) VIPSubstandardRolling
	IF (@pApiName = 'VIPSubstandardRolling')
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
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT r.wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM magent m
			LEFT JOIN eRollTran r
				ON m.wAgentCodeIn = r.wAgentCodeIn
					AND m.wAccountType IN ('VVIP', 'VIP')
					AND wPeriodCodeIn = @sPeriodCodeIN
					AND r.wAgentCodeIn NOT IN (
						SELECT wAgentCodeIn
						--FROM eRollTran
						--WHERE wPeriodCodeIn = @sPastPeriodCodeIn
						FROM eRollTranDtl
						WHERE wYear = @sYear AND wMonth = @sMonth
						GROUP BY wAgentCodeIn
						HAVING sum(wRolling) > 100000000
						)
			GROUP BY r.wAgentCodeIn
			HAVING sum(wRolling) < 100000000
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
	-- (C2) AgentCheckInRanking 
	ELSE IF (@pApiName = 'AgentCheckInRanking')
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
			,'wIsEmployed' = (
				CASE WHEN (
							wRelation IS NOT NULL
							OR wRelation <> ''
							) THEN '有' WHEN (
							wRelativeDepartment IS NOT NULL
							OR wRelativeDepartment <> ''
							) THEN '有' WHEN (
							wRelativeName IS NOT NULL
							OR wRelativeName <> ''
							) THEN '有' ELSE '沒有' END
				)
		FROM (
			SELECT TOP 20 wAgentCodeIn
			FROM eRollTranDtl
			--WHERE wRollDateTime BETWEEN @pFromDate AND @pToDate
			WHERE wYear = @sYear AND wMonth = @sMonth
				AND wCompNo = @sCompNo
				AND wSetType = 'KEY'
			GROUP BY wAgentCodeIn
			HAVING count(1) >= 5
			ORDER BY count(1) DESC
			) a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
	END
	-- (C3) AgentCheckInRolling 
	ELSE IF (@pApiName = 'AgentCheckInRolling')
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
			,'wIsEmployed' = (
				CASE WHEN (
							wRelation IS NOT NULL
							OR wRelation <> ''
							) THEN '有' WHEN (
							wRelativeDepartment IS NOT NULL
							OR wRelativeDepartment <> ''
							) THEN '有' WHEN (
							wRelativeName IS NOT NULL
							OR wRelativeName <> ''
							) THEN '有' ELSE '沒有' END
				)
		FROM (
			SELECT TOP 20 wAgentCodeIn
			FROM eRollTranDtl d with (nolock)
			LEFT JOIN eRollTranDtlRatio r with (nolock) on r.wReferRID =d.RowID 
			WHERE wYear+wMonth in (@sPastYearMth1, @sPastYearMth2, @sYear+@sMonth)
				AND r.wRollTypeCode in ('C', 'I')				
			GROUP BY wAgentCodeIn
			ORDER BY sum(r.wRollInput) DESC
			) a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
	END
	-- (C4) AgentHasCreditNoRolling
	ELSE IF (@pApiName = 'AgentHasCreditNoRolling')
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
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT C.wAgentCodeIn
			FROM eCreditTran C
			WHERE C.wCreateDate <= @sToDate
				AND C.wAgentCodeIn IN (
					SELECT R.wAgentCodeIn
					FROM eRollTran R
					WHERE wPeriodCodeIn = @sPeriodCodeIn
					--WHERE wInDateTime BETWEEN @sFromDate AND @sToDate
					GROUP BY R.wAgentCodeIn
					HAVING SUM(R.wRolling) = 0
					)
				AND (
					C.wAgentCodeIn IN (
						SELECT A.wAgentCodeIn
						FROM eCreditTran C
						INNER JOIN (
							SELECT wAgentCodeIn
								,Max(wCreateDate) AS wCreateDate
							FROM eCreditTran
							WHERE wCreateDate <= @sFromDate
							GROUP BY wAgentCodeIn
							) A
						ON A.wAgentCodeIn = C.wAgentCodeIn
							AND A.wCreateDate = C.wCreateDate
						WHERE wCreditAmt != 0
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM eCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
									AND (wCreditAmt != 0
										OR wCapitalAmt != 0
										OR wMthInterestAmt != 0
										OR wCreditCapitalAmt != 0
										OR wMasterCasinoCreditAmt != 0
										OR wCashLoanAmt != 0) 
								GROUP BY c.wAgentCodeIn
								--HAVING SUM(wCreditAmt) != 0
								)
						)
					OR C.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM eCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
							AND (wCreditAmt != 0
								OR wCapitalAmt != 0
								OR wMthInterestAmt != 0
								OR wCreditCapitalAmt != 0
								OR wMasterCasinoCreditAmt != 0
								OR wCashLoanAmt != 0) 
						GROUP BY c.wAgentCodeIn
						--HAVING SUM(wCreditAmt) != 0
						)
					)
			) A
		LEFT JOIN mAgent m
			ON A.wAgentCodeIn = m.wAgentCodeIn
	END
	-- (C5) AgentNotReachRollingGoal
	ELSE IF (@pApiName = 'AgentNotReachRollingGoal')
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
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,a.wRolling	
			,a.wCreditAmt		
			,a.wCashLoanAmt
		FROM  (Select d.wAgentCodeIn, 
				sum(d.wRolling) as wRolling,
				max(wCreditAmt) as wCreditAmt, 
				max(wCashLoanAmt) as wCashLoanAmt 				 			
				from eRollTranDtl d	left join eCreditTran c on c.wAgentCodeIn =d.wAgentCodeIn 
							where 	(c.wCreditAmt+ c.wCapitalAmt +
													c.wMthInterestAmt+ c.wCreditCapitalAmt+ 
													c.wMasterCasinoCreditAmt+c.wCashLoanAmt+
													c.wCreditAmtYellow+c.wCreditAmtForeign)<@pCreditAmt
									and c.wStatus='O'						
							and d.wYear +d.wMonth =@pYearMth
				group by d.wAgentCodeIn	) as a								
		LEFT JOIN mAgent m ON m.wAgentCodeIn = a.wAgentCodeIn AND m.wType ='AGENT'
		WHERE m.wType in ('AGENT')				


	END
	-- (C6) AgentHasCreditRolling
	ELSE IF (@pApiName = 'AgentHasCreditRolling')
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
		FROM (
			(
				SELECT c.wAgentCodeIn
				FROM eCreditTran c
				INNER JOIN (
					SELECT wAgentCodeIn
						,Max(wCreateDate) AS wCreateDate
					FROM eCreditTran
					WHERE wCreateDate <= @sFromDate
					GROUP BY wagentcodein
					) a
					ON c.wAgentCodeIn = a.wAgentCodeIn
						AND c.wCreateDate = a.wCreateDate
				WHERE wCreditAmt != 0 OR wCreditCapitalAmt !=0 OR wMthInterestAmt !=0 OR wCapitalAmt != 0
					OR wMasterCasinoCreditAmt != 0 OR wCashLoanAmt !=0
			)
			
			UNION
			
			SELECT c.wAgentCodeIn
			FROM eCreditTran C
			WHERE wCreateDate <= @sToDate
				AND wCreateDate >= @sFromDate
				AND (wCreditAmt != 0
					OR wCapitalAmt != 0
					OR wMthInterestAmt != 0
					OR wCreditCapitalAmt != 0
					OR wMasterCasinoCreditAmt != 0
					OR wCashLoanAmt != 0) 
			GROUP BY c.wAgentCodeIn
			--HAVING SUM(wCreditAmt) != 0
			) a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
			AND m.wAgentType in ('AGENT', 'ALL')
	END
	-- (C7) AgentHasCreditSummary
	ELSE IF (@pApiName = 'AgentHasCreditSummary')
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
			,a.wCreditType 
		FROM  (Select	wAgentCodeIn, 
						'NEW' as wCreditType 
						from eCreditTran where wCreateDate between @sFromDate and @sToDate
							and	wAgentCodeIn not in (SELECT  wAgentCodeIn FROM eCreditTran 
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
								FROM  eCreditTran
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
							from eCreditTran where wCreateDate between @sFromDate and @sToDate	and wURemarkDiff='PAUSE'
			) as a								
		LEFT JOIN mAgent m ON m.wAgentCodeIn = a.wAgentCodeIn AND m.wType ='AGENT'
		WHERE m.wType in ('AGENT')	
			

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
	END
	-- (NC2) AgentNoCreditHasInterestHasRolling 
	ELSE IF (@pAPIName = 'AgentNoCreditHasInterestHasRolling')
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
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT C.wAgentCodeIn
			FROM eCapitalTran C
			INNER JOIN eRollTran R
				ON C.wAgentCodeIn = R.wAgentCodeIn
			WHERE C.wType = 'M'
				AND C.wStatus = 'O'
				AND wOrgDate >= @sFromDate
				AND wOrgDate <= @sToDate
				AND R.wInDateTime >= @sFromDate
				AND R.wInDateTime <= @sToDate
				AND (
					C.wAgentCodeIn IN (
						SELECT A.wAgentCodeIn
						FROM eCreditTran C
						INNER JOIN (
							SELECT wAgentCodeIn
								,Max(wCreateDate) AS wCreateDate
							FROM eCreditTran
							WHERE wCreateDate <= @sFromDate
							GROUP BY wAgentCodeIn
							) A
							ON A.wAgentCodeIn = C.wAgentCodeIn
								AND A.wCreateDate = C.wCreateDate
						WHERE (wCreditAmt = 0
								AND wCreditCapitalAmt = 0
								AND wCapitalAmt = 0
								AND wMthInterestAmt = 0
								AND wMasterCasinoCreditAmt = 0
								AND wCashLoanAmt = 0
								)
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM eCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING (SUM(wCreditAmt) = 0
										AND SUM(wCreditCapitalAmt) = 0
										AND SUM(wCapitalAmt) = 0
										AND SUM(wMthInterestAmt) = 0
										AND SUM(wMasterCasinoCreditAmt) = 0
										AND SUM(wCashLoanAmt) = 0
								)
							)
						)
					OR C.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM eCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING (SUM(wCreditAmt) = 0
								AND SUM(wCreditCapitalAmt) = 0
								AND SUM(wCapitalAmt) = 0
								AND SUM(wMthInterestAmt) = 0
								AND SUM(wMasterCasinoCreditAmt) = 0
								AND SUM(wCashLoanAmt) = 0
								)
						)
					)
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
	-- (NC3) AgentNoCreditHighCapital
	ELSE IF (@pApiName = 'AgentNoCreditHighCapital')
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
		FROM (
			SELECT DISTINCT R.wAgentCodeIn
			FROM eRollTran R
			WHERE R.wInDateTime >= @sFromDate
				AND R.wInDateTime <= @sToDate
				AND R.wRolling > 3000000
				AND (
					R.wAgentCodeIn IN (
						SELECT A.wAgentCodeIn
						FROM eCreditTran C
						INNER JOIN (
							SELECT wAgentCodeIn
								,Max(wCreateDate) AS wCreateDate
							FROM eCreditTran
							WHERE wCreateDate <= @sFromDate
							GROUP BY wAgentCodeIn
							) A
							ON A.wAgentCodeIn = C.wAgentCodeIn
								AND A.wCreateDate = C.wCreateDate
						WHERE (wCreditAmt = 0
								AND wCreditCapitalAmt = 0
								AND wCapitalAmt = 0
								AND wMthInterestAmt = 0
								AND wMasterCasinoCreditAmt = 0
								AND wCashLoanAmt = 0
								)
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM eCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING (SUM(wCreditAmt) = 0
									AND SUM(wCreditCapitalAmt) = 0
									AND SUM(wCapitalAmt) = 0
									AND SUM(wMthInterestAmt) = 0
									AND SUM(wMasterCasinoCreditAmt) = 0
									AND SUM(wCashLoanAmt) = 0
								)
							)
						)
					OR R.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM eCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING (SUM(wCreditAmt) = 0
							AND SUM(wCreditCapitalAmt) = 0
							AND SUM(wCapitalAmt) = 0
							AND SUM(wMthInterestAmt) = 0
							AND SUM(wMasterCasinoCreditAmt) = 0
							AND SUM(wCashLoanAmt) = 0
							)
						)
					)
			) a
		LEFT JOIN magent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
	-- (NC4) AgentNoCreditRollingOver10M
	ELSE IF (@pApiName = 'AgentNoCreditRollingOver10M')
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
			FROM eRollTran r
			WHERE r.wPeriodCodeIn = @sPeriodCodeIN
				AND wRolling >= 100000000
				AND (
					r.wAgentCodeIn IN (
						SELECT A.wAgentCodeIn
						FROM eCreditTran C
						INNER JOIN (
							SELECT wAgentCodeIn
								,Max(wCreateDate) AS wCreateDate
							FROM eCreditTran
							WHERE wCreateDate <= @sFromDate
							GROUP BY wAgentCodeIn
							) A
							ON A.wAgentCodeIn = C.wAgentCodeIn
								AND A.wCreateDate = C.wCreateDate
						WHERE (wCreditAmt = 0
								AND wCreditCapitalAmt = 0
								AND wCapitalAmt = 0
								AND wMthInterestAmt = 0
								AND wMasterCasinoCreditAmt = 0
								AND wCashLoanAmt = 0
								)
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM eCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING (SUM(wCreditAmt) = 0
									AND SUM(wCreditCapitalAmt) = 0
									AND SUM(wCapitalAmt) = 0
									AND SUM(wMthInterestAmt) = 0
									AND SUM(wMasterCasinoCreditAmt) = 0
									AND SUM(wCashLoanAmt) = 0
									)
								)
						)
					OR r.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM eCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING (SUM(wCreditAmt) = 0
							AND SUM(wCreditCapitalAmt) = 0
							AND SUM(wCapitalAmt) = 0
							AND SUM(wMthInterestAmt) = 0
							AND SUM(wMasterCasinoCreditAmt) = 0
							AND SUM(wCashLoanAmt) = 0
							)
						)
					)
			) R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
	END
	-- (NC5) NewAgentRollingRanking
	ELSE IF (@pApiName = 'NewAgentRollingRanking')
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
			,Sum(r.wRolling) AS wRolling
		FROM magent m
		INNER JOIN eRollTran r
			ON m.wAgentCodeIn = r.wAgentCodeIn
		--WHERE (DATEDIFF(DAY, m.wCreateDate, @sToDate) <= 7)
		WHERE wCreateDate <= @sToDate
				AND wCreateDate >= @sFromDate
		GROUP BY r.wAgentCodeIn
			,m.wAgentCode
			,m.wCName
			,m.wTel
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
			,m.wSort1
			,m.wSort2
			,m.wSort3
		ORDER BY wRolling DESC
	END
	-- (J8) AgentFirstMarkerRolling
	ELSE IF (@pApiName = 'AgentFirstMarkerRolling')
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
		FROM (
			SELECT DISTINCT C.wAgentCodeIn
			FROM eCreditTran c
			WHERE DATEDIFF(DAY, c.wCreateDate, @sToDate) <= 30
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
			/*** END Get Agent List ***/
			--SELECT * from #sAgentLst;
			/** Header **/
			;

	WITH cteRolling
	AS (
		SELECT rt.wAgentCodeIn AS wAgentCodeIn
			,SUM(CASE WHEN rt.wDate BETWEEN @sFromDate AND @sToDate THEN ISNULL(rt.wRolling, 0) ELSE 0 END) AS wRolling
			,SUM(CASE WHEN rt.wDate BETWEEN @s7DaysB4ToDate AND @sToDate THEN ISNULL(rt.wRolling, 0) ELSE 0 END) AS wRollingPast7Day
			,SUM(ISNULL(rt.wRolling, 0)) AS wRollingTotal
		FROM eRollTran rt
		--INNER JOIN 	#sAgentLst a ON rt.wAgentCodeIn = a.wAgentCodeIn
		WHERE (
				@pCompNo = 0
				OR rt.wCompNo = @pCompNo
				)
			AND wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLst
				)
		GROUP BY rt.wAgentCodeIn
		)
		--, cteRollingDnLvl AS 
		--(
		--   	SELECT 
		--		rt.wAgentCodeIn as wAgentCodeIn,
		--       	SUM(CASE WHEN rt.wDate BETWEEN @sFromDate AND @sToDate THEN ISNULL(rt.wRolling, 0) ELSE 0 END) as wRollDnLvl
		--       FROM
		--       	eRollTran rt
		--       LEFT JOIN mAgent m2 ON m2.wAgentCodeIn = rt.wLvlAgentCodeIn
		--	WHERE rt.wCompNo = @sDefaultMainCompNo
		--		AND wAgentCodeIn in (SELECT wAgentCodeIn from #sAgentLst) 
		--       GROUP BY 
		--       	rt.wAgentCodeIn
		--)
		,cteRollingMonth
	AS (
		SELECT rtd.wAgentCodeIn AS wAgentCodeIn
			,SUM(CASE WHEN rtd.wYear = @sYear
						AND rtd.wMonth = @sMonth THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingThisMonth
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth1, @sPastYearMth2, @sPastYearMth3) THEN ISNULL(rtd.wRolling, 0) ELSE 0 END) AS wRollingPast3Month
			--,SUM(CASE WHEN rtd.wYear + rtd.wMonth IN (@sPastYearMth1, @sPastYearMth2, @sPastYearMth3) THEN ISNULL(rtd.wCustWinLoss, 0) ELSE 0 END) AS wWinLoss
		FROM eRollTran rt WITH (NOLOCK)
		INNER JOIN #sAgentLst a
			ON rt.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN eRollTranDtl rtd WITH (NOLOCK)
			ON rtd.wTranNo = rt.wTranNo
		WHERE (
				@pCompNo = 0
				OR rtd.wCompNo = @pCompNo
				)
		GROUP BY rtd.wAgentCodeIn
		)
		,cteCheckInCnt
	AS (
		SELECT wAgentCodeIn
			,COUNT(*) AS wCnt
			,avg(datediff(second, wInDateTime, wOutDateTime)) AS wAvgPlayTime
			,MIN(wInDateTime) AS wMinInDateTime
		FROM eRollTran
		WHERE wInDateTime > @sFromDate
			AND wInDateTime < @sToDate
			AND (
				@pCompNo = 0
				OR wCompNo = @pCompNo
				)
			AND wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLst
				)
		GROUP BY wAgentCodeIn
		)
		,cteCheckInCapital
	AS (
		SELECT rtd.wAgentCodeIn
			,sum(ISNULL(rtd.wRolling, 0)) AS wCapitalAmt
		FROM eRollTranDtl rtd
		--INNER JOIN cteCheckInCnt cnt on rtd.wAgentCodeIn = cnt.wAgentCodeIn
		WHERE rtd.wSetType = 'KEY'
			--AND wRollDateTime BETWEEN @sFromDate AND @sToDate
			AND wYear = @sYear AND wMonth = @sMonth
			AND (
				@pCompNo = 0
				OR wCompNo = @pCompNo
				)
			AND wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLst
				)
		GROUP BY rtd.wAgentCodeIn
		)
		,cteCapitalMax
	AS (
		SELECT A.wAgentCodeIn
			,Max(a.wMaxCapitalAmt) AS wMaxCapitalAmt
		FROM (
			SELECT rtd.wAgentCodeIn
				,sum(ISNULL(rtd.wRolling, 0)) AS wMaxCapitalAmt
			FROM eRollTranDtl rtd
			--INNER JOIN cteCheckInCnt cnt on rtd.wAgentCodeIn = cnt.wAgentCodeIn
			WHERE rtd.wSetType = 'KEY'
				AND wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				AND (
					@pCompNo = 0
					OR wCompNo = @pCompNo
					)
				--AND wRollDateTime BETWEEN @sFromDate AND @sToDate
				AND wYear = @sYear AND wMonth = @sMonth
			GROUP BY rtd.wAgentCodeIn
				,wTranNo
			) A
		GROUP BY A.wAgentCodeIn
		)
		--, cteAgentFilterCapital as (
		--		Select a.wAgentCodeIn, sum(ISNULL(rd.wRolling,0)) as wCapitalAmt from eRollTranDtl rd
		--			inner join #sAgentLst a on a.wAgentCodeIn = rd.wAgentCodeIn
		--		Where rd.wSetType = 'KEY'
		--		Group by a.wAgentCodeIn
		--)
		--, cteAgentFilterCapitalMax as (
		--		Select top 1 a.wAgentCodeIn, sum(ISNULL(rd.wRolling,0)) as wCapitalAmt from eRollTranDtl rd
		--			inner join #sAgentLst a on a.wAgentCodeIn = rd.wAgentCodeIn
		--		Where rd.wSetType = 'KEY'
		--		Group by a.wAgentCodeIn, wTranNo
		--		Order by wCapitalAmt DESC
		--)
		--, cteAgentCapitalInfo as (
		--	Select t.wAgentCodeIn, t.wCapitalAmt, min(rt.wInDateTime) as wMinInDateTime,
		--	tMax.wCapitalAmt as wMaxCapitalAmt --, count(*) as wCheckInCount
		--		From eRollTran rt 
		--		inner join cteAgentFilterCapital t on t.wAgentCodeIn=rt.wAgentCodeIn
		--		inner join cteAgentFilterCapitalMax tMax on tMax.wAgentCodeIn=rt.wAgentCodeIn 
		--	WHERE rt.wInDateTime BETWEEN @sFromDate and @sToDate
		--	Group by t.wAgentCodeIn, t.wCapitalAmt, tMax.wCapitalAmt
		--)
		,cteAgentWinLossInfo
	AS (
		SELECT rt.wAgentCodeIn
			,SUM(ISNULL(wl.wWinLoss, 0)) AS wWinLoss
		FROM eCustWinLossTran wl
		INNER JOIN eRollTran rt
			ON wl.wRollTranNo = rt.wTranNo
		WHERE rt.wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLst
				)
			AND (
				@pCompNo = 0
				OR wl.wCompNo = @pCompNo
				)
			AND wl.wDate BETWEEN @sFromDate AND @sToDate
		GROUP BY rt.wAgentCodeIn
		)
		,cteAgentChipInfo
	AS (
		SELECT c.wAgentCodeIn
			,SUM(ISNULL(wCashChip, 0)) AS wTotCashChip
		FROM eChipTran c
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
			FROM eIOUTran
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
			
			UNION ALL
			
			SELECT wAgentCodeIn
				,wAmount
				,wRefNo
			FROM eSpecialIOUTran
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				AND wDate BETWEEN @sFromDate AND @sToDate
				AND wReturnType = 'C'
				AND RIGHT(wTranType, 1) = 'R'
			) AS I
		GROUP BY i.wAgentCodeIn
		)
		,cteAgentIOUOverdue
	AS (
		SELECT i.wAgentCodeIn
			,SUM(ISNULL(i.wIOUExpireAmount, 0)) AS wTotIOUExpiredAmt
			,max(i.wOverdueDay) AS wMaxOverDueDay
		FROM (
			SELECT wAgentCodeIn
				,wAmount
				,wRefNo
				,(CASE WHEN DateAdd(d, wCreditDay - 1, Convert(DATE, wCurDateTime)) < @sToDate THEN isnull(wAmount, 0) - isnull(wTotSetAmt, 0) ELSE 0 END) AS wIOUExpireAmount
				,(CASE WHEN (datediff(day, CONVERT(DATE, wCurDateTime), @sToDate)) + 1 - wCreditDay < 0 THEN 0 ELSE (datediff(day, CONVERT(DATE, wCurDateTime), @sToDate)) + 1 - wCreditDay END) AS wOverdueDay
			FROM eIOUTran
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				AND RIGHT(wTranType, 1) = 'O'
				AND wDate BETWEEN @sFromDate AND @sToDate
				AND wStatus = 'O'
			
			UNION ALL
			
			SELECT wAgentCodeIn
				,wAmount
				,wRefNo
				,(CASE WHEN DateAdd(d, wCreditDay - 1, Convert(DATE, wCurDateTime)) < @sToDate THEN isnull(wAmount, 0) - isnull(wTotSetAmt, 0) ELSE 0 END) AS wIOUExpireAmount
				,(datediff(day, CONVERT(DATE, wCurDateTime), @sToDate)) + 1 - wCreditDay AS wOverdueDay
			FROM eSpecialIOUTran
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
				AND RIGHT(wTranType, 1) = 'O'
				AND wDate BETWEEN @sFromDate AND @sToDate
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
		FROM (
			SELECT ct.wAgentCodeIn
				,MAX(wCurDateTime) AS wCurDateTime
			FROM vwAgentCredit ct
			WHERE wCurDateTime <= @sToDate
				AND ct.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
			GROUP BY ct.wAgentCodeIn
			) A
		INNER JOIN vwAgentCredit ct
			ON A.wAgentCodeIn = ct.wAgentCodeIn
		GROUP BY A.wAgentCodeIn
		)
		,cteCapitalTran
	AS (
		SELECT ct.wAgentCodeIn
			,SUM(ISNULL(ct.wAmount, 0)) AS wMthInterestDespoit
		FROM eCapitalTran ct
		--INNER JOIN #sAgentLst a on a.wAgentCodeIn = ct.wAgentCodeIn
		WHERE wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sAgentLst
				)
			AND wCurDateTime BETWEEN @sFromDate AND @sToDate
			AND ct.wType = 'M'
			AND ct.wIsVoid = 'N'
			AND ct.wStatus = 'O'
		GROUP BY ct.wAgentCodeIn
		)
		,cteAgentBal
	AS (
		SELECT ab.wAgentCodeIn
			,SUM(ISNULL(ab.wFreezeAmt, 0)) AS wFreezeAmt
		FROM mAgentBal ab
		--INNER JOIN #sAgentLst a on a.wAgentCodeIn = ab.wAgentCodeIn
		WHERE (
				@pCompNo = 0
				OR wCompNo = @pCompNo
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
			,substring((
					SELECT ',' + ass.wCName AS [text()]
					FROM mAgent ass
					WHERE ass.wAgentCode_Old = ag.wAgentCode_Old
						AND ass.wType = 'AUTH'
						AND ass.wAuthIdentity = 'ASSISTANT'
					ORDER BY ass.wAgentCode_Old
					FOR XML PATH('')
					), 2, 1000) [wFollowBusAssistant]
			,substring((
					SELECT ',' + ass.wCName AS [text()]
					FROM mAgent ass
					WHERE ass.wAgentCode_Old = ag.wAgentCode_Old
						AND ass.wType = 'AUTH'
						AND ass.wAuthIdentity = 'MARKETNG'
					ORDER BY ass.wAgentCode_Old
					FOR XML PATH('')
					), 2, 1000) [wFollowMktAssistant]
		FROM (
			SELECT *
			FROM mAgent
			WHERE wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sAgentLst
					)
			) ag
		)
		,cteRollingCashIOU
	AS (
		SELECT TOP 20 wAgentCodeIn, sum(r.wRollInput) as wRollingCashIOU
			FROM eRollTranDtl d with (nolock)
			LEFT JOIN eRollTranDtlRatio r with (nolock) on r.wReferRID =d.RowID 
			WHERE wYear+wMonth in (@sPastYearMth1 , @sPastYearMth2, @sYearMth)		
				AND r.wRollTypeCode in ('C', 'I')				
			GROUP BY wAgentCodeIn
			ORDER BY sum(r.wRollInput) DESC
		)
	SELECT
		--agent info
		'H' AS wRecType
		,a.wAgentCodeIn
		,a.wAgentCode
		,a.wAgentCName
		,a.wAgentCode_Display
		,a.wTel
		,
		--a.wProvince as wProvince, a.wLang1 as wLang1, 
		provi.wTitle AS wProvince
		,lang.wCName AS wLang1
		,a.wLineGrp
		,a.wShareGrp
		,
		--a.wAccountType as wAccountType, a.wAgentType as wAgentType, a.wLevelType as wLevelType,
		lvType.wTitle AS wLevelType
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
		,ab.wFreezeAmt AS wFreezeAmt
		,rollCashIOU.wRollingCashIOU as wRollingCashIOU
		,
		--game info
		roll.wRollingPast7Day AS wRollingPast7Day
		,rollM.wRollingPast3Month AS wRollingPast3Month
		,(rollM.wRollingPast3Month / 3) AS wRollingAvgPast3Mth
		,rollM.wRollingThisMonth AS wRollingThisMonth
		,(CASE WHEN (chk.wAvgPlayTime / 3600) > 0 THEN convert(VARCHAR(5), (chk.wAvgPlayTime / 3600)) + N'小時 ' ELSE '' END) + convert(VARCHAR(5), chk.wAvgPlayTime % 60) + N'分鐘' AS wGameTime
		,chk.wMinInDateTime AS wCapital1stCheckIn
		,ci.wCapitalAmt AS wCapitalCheckIn
		,ciMax.wMaxCapitalAmt AS wCapitalMax
		,chk.wCnt AS wCheckInCnt
		,roll.wRolling AS wRolling
		,CAST(0 AS DECIMAL(18, 4)) AS wRollingDnLvl
		,roll.wRollingTotal AS wRollingTotal
		,CAST(0 AS DECIMAL(18, 4)) AS wRollingDiffRatio
		,wl.wWinLoss AS wWinLoss
		,(CASE WHEN roll.wRolling = 0 THEN 0 ELSE wl.wWinloss / roll.wRolling * -1 END) AS wCompWinLossRatio
		,
		-- IOU
		iou.wCashIOUOutAmt AS wCashIOUOutAmt
		,iou.wCashIOUOutCnt AS wCashIOUOutCnt
		,chip.wTotCashChip AS wChip_B
		,od.wMaxOverdueDay AS wMaxOverdueDay
		,od.wTotIOUExpiredAmt AS wTotOverdueAmt
		,
		-- CapitalTran
		cap.wMthInterestDespoit AS wMthInterestDespoit
		,
		-- Sorting
		a.wSort1 AS wSort1
		,a.wSort2 AS wSort2
		,a.wSort3 AS wSort3
		,a.wCreditType
		,a.wNewCrQty
		,a.wAddCrQty 
		,a.wLessCrQty 
		,a.wMPauseQty 
		-- (29), (30)
		,'' AS wYear
		,'' AS wMonth
		-- (32)
		,NULL AS wTotCashChip
		,'' AS wRefNo
		,NULL AS wIOUOverDueAmt
		-- (37)
		,a.wIsEmployed AS wIsEmployed
		,cast((a.wRolling /a.wCashLoanAmt) as decimal(18,4))  as wRollingToCashLoanAmtRatio
		,cast((a.wRolling /a.wCreditAmt ) as decimal(18,4)) as wRollingToCreditAmtRatio
		,cast((a.wCashLoanAmt /a.wCreditAmt ) as decimal(18,4)) as wCashLoanToCreditAmtRatio
	FROM #sAgentLst a
	LEFT JOIN cteRolling roll
		ON a.wAgentCodeIn = roll.wAgentCodeIn
	LEFT JOIN cteRollingMonth rollM
		ON a.wAgentCodeIn = rollM.wAgentCodeIn
	--LEFT JOIN cteAgentCapitalInfo ci on a.wAgentCodeIn = ci.wAgentCodeIn
	LEFT JOIN cteAgentWinLossInfo wl
		ON a.wAgentCodeIn = wl.wAgentCodeIn
	LEFT JOIN cteAgentChipInfo chip
		ON a.wAgentCodeIn = chip.wAgentCodeIn
	LEFT JOIN cteAgentIOUInfo iou
		ON a.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cteAgentIOUOverdue od
		ON a.wAgentCodeIn = od.wAgentCodeIn
	LEFT JOIN cteCreditInfo cre
		ON a.wAgentCodeIn = cre.wAgentCodeIn
	LEFT JOIN cteCapitalTran cap
		ON a.wAgentCodeIn = cap.wAgentCodeIn
	LEFT JOIN cteAgentBal ab
		ON a.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN cteCheckInCnt chk
		ON a.wAgentCodeIn = chk.wAgentCodeIn
	LEFT JOIN cteCheckInCapital ci
		ON a.wAgentCodeIn = ci.wAgentCodeIn
	LEFT JOIN cteCapitalMax ciMax
		ON a.wAgentCodeIn = ciMax.wAgentCodeIn
	LEFT JOIN mLookup provi
		ON a.wProvince = provi.wCode
			AND provi.wType = 'PROVI'
	LEFT JOIN mAgentLang lang
		ON a.wLang1 = lang.wLangCode
	LEFT JOIN mLookUp accType
		ON a.wAccountType = accType.wCode
			AND accType.wType = 'AGENT_ACCT_TYPE'
	LEFT JOIN mLookUp agType
		ON a.wAgentType = agType.wCode
			AND agType.wType = 'AGENTTYPE'
	LEFT JOIN mLookUp lvType
		ON a.wLevelType = lvType.wCode
			AND lvType.wType = 'AGENTLEVEL'
	LEFT JOIN cteAssistant ass
		ON a.wAgentCodeIn = ass.wAgentCodeIn
	LEFT JOIN cteRollingCashIOU rollCashIOU
		ON a.wAgentCodeIn = rollCashIOU.wAgentCodeIn 

			/** End Header **/
			/* exec dbo.spqGetCRM30Report 'GetAgentCreditAmount', 10, '2014-01-01', '2014-03-31', '' */

/*
	-- For EDMX
	Declare  @edmxTable table(
		wRecType VARCHAR(1)
		,
		--agent info
		wAgentCodeIn varchar(18)
		,wAgentCode NVARCHAR(20)
		,wAgentCName NVARCHAR(30)
		,wAgentCode_Display NVARCHAR(40)
		,wTel NVARCHAR(150)
		,wProvince NVARCHAR(30)
		,wLang1 NVARCHAR(5)
		,wLineGrp NVARCHAR(10)
		,wShareGrp NVARCHAR(10)
		,wAccountType NVARCHAR(15)
		,wAgentType NVARCHAR(15)
		,wLevelType NVARCHAR(15)
		,wOverseasFrequency NVARCHAR(30)
		,wRemark NVARCHAR(500)
		,wUpLvlAgentCodeIn varchar(18)
		,wUpLvlAgentCName NVARCHAR(30)
		,wFollowBusAssistant NVARCHAR(40)
		,wFollowMktAssistant NVARCHAR(40)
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
		,wFreezeAmt NUMERIC(18, 4) DEFAULT 0
		,
		--game info
		wRollingPast7Day NUMERIC(18, 4) DEFAULT 0
		,wRollingPast3Month NUMERIC(18, 4) DEFAULT 0
		,wRollingAvgPast3Mth NUMERIC(18, 4) DEFAULT 0
		,wRollingThisMonth NUMERIC(18, 4) DEFAULT 0
		,wGameTime VARCHAR(10) DEFAULT 0
		,wCapital1stCheckIn DATETIME
		,wCapitalCheckIn NUMERIC(18, 4) DEFAULT 0
		,wCapitalMax NUMERIC(18, 4) DEFAULT 0
		,wCheckInCnt INT DEFAULT 0
		,wRolling NUMERIC(18, 4) DEFAULT 0
		,wRollingDnLvl NUMERIC(18, 4) DEFAULT 0
		,wRollingTotal NUMERIC(18, 4) DEFAULT 0
		,wRollingDiffRatio NUMERIC(18, 4) DEFAULT 0
		,wWinLoss NUMERIC(18, 4) DEFAULT 0
		,wCompWinLossRatio NUMERIC(18, 4) DEFAULT 0
		,
		-- IOU
		wCashIOUOutAmt NUMERIC(18, 4) DEFAULT 0
		,wCashIOUOutCnt	INT DEFAULT 0
		,wChip_B NUMERIC(18, 4) DEFAULT 0
		,wMaxOverdueDay INT DEFAULT 0
		,wTotOverdueAmt NUMERIC(18, 4) DEFAULT 0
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
		wYear NVARCHAR(4)
		,wMonth NVARCHAR(2)
		,
		-- (32)
		wTotCashChip DECIMAL(18, 4) DEFAULT 0
		,wRefNo NVARCHAR(20)
		,wIOUOverDueAmt DECIMAL(18, 4) DEFAULT 0
	);
	SELECT * from @edmxTable
*/	
END


GO
