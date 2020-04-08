SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetCRM30Report_v1] (
	/*		
		(1)		exec test.spqGetCRM30Report_v1 'GetSubstandardVIPRollingAgent', 10, '', '', '201302', '', '', 'mac01'
		(2)		exec test.spqGetCRM30Report_v1 'GetAgentHasRollingNoCredit', 10, '2014-01-01', '2014-04-07', '', '', '', 'mac01'
		(3)		exec test.spqGetCRM30Report_v1 'GetAgentRolling3Months', 10, '', '', '201303', '', '', 'mac01'
		(4)		exec test.spqGetCRM30Report_v1 'GetMonthlyActiveAgent', 10, '', '', '201209', '', '', 'mac01'
		(5)		exec test.spqGetCRM30Report_v1 'GetAgentWinLossTop20', 10, '2012-08-31', '2012-09-07', '', '', '', 'mac01'
		(6)		exec test.spqGetCRM30Report_v1 'GetAgentHighCapitalNoCredit', 10, '2013-01-29', '2013-01-30', '', '', '', 'mac01'
		(8)		exec test.spqGetCRM30Report_v1 'GetSubstandardAgentCreditOver1M', 10, '', '', '201302', '', '', 'mac01'
		(9)		exec test.spqGetCRM30Report_v1 'GetAgentCreditOver100KRollUnder1M', 0, '', '', '201302', '', '', 'mac01'
		(10)	exec test.spqGetCRM30Report_v1 'GetAgentRollingOver10MNoCredit', 10, '', '', '201302', '', '', 'mac01'
		(11)	exec test.spqGetCRM30Report_v1 'GetNewAgentRollingRanking', 10, '2013-02-01', '2013-02-28', '', '', '', 'mac01'
		(14)	exec test.spqGetCRM30Report_v1 'GetAgentBookingProgressive', 10, '', '', '', '2013', '1', 'mac01'
		(15)	exec test.spqGetCRM30Report_v1 'GetAgentBookingRegressive', 10, '', '', '201304', '', '', 'mac01'
		(16)	exec test.spqGetCRM30Report_v1 'GetMarkerOutstandingAppointment', 10, '2010-01-01', '2010-01-30', '', '', '', 'mac01'
		(20)	exec test.spqGetCRM30Report_v1 'GetNoMarkerList', 10, '2013-11-01', '2014-02-28', '', '', '', 'mac01'
		(22)	exec test.spqGetCRM30Report_v1 'GetLatest30DaysFirstMarkerAccount', 10, '', '', '201404', '', '', 'mac01'
		(27)	exec test.spqGetCRM30Report_v1 'GetCreditAndRollingList', 10, '', '', '201302', '', '', 'mac01'
		(28)	exec test.spqGetCRM30Report_v1 'GetFollowZZSAccount', 10, '', '', '201302', '', '', 'mac01'
		(29)	exec test.spqGetCRM30Report_v1 'GetAgentCreditAmount', 10, '2009-01-21 00:00:00.000', '2014-04-28 00:00:00.000', '', '', '', 'mac01'
		(30)	exec test.spqGetCRM30Report_v1 'GetNewAgentCreditRolling', 10, '2009-01-21 00:00:00.000', '2014-04-28 00:00:00.000', '', '', '', 'mac01'
		(32)	exec test.spqGetCRM30Report_v1 'GetAgentChipBookMoreThanMarker', 10, '', '', '201302', '', '', 'mac01' 
		(33)	exec test.spqGetCRM30Report_v1 'GetCreditRollingNonCompliance', 10, '', '', '201302', '', '', 'mac01' 	
		(36)	exec test.spqGetCRM30Report_v1 'GetCreditIncreaseAgent', 10, '', '', '201302', '', '', 'mac01' 
		(37)	exec test.spqGetCRM30Report_v1 'GetWeekRolling5Times', 10, '2009-01-21 00:00:00.000', '2014-04-28 00:00:00.000', '', '', '', 'mac01' 
		

	*/
	@pAPIName NVARCHAR(50)
	,@pCompNo INT
	,@pFromDate DATETIME2(7)
	,@pToDate DATETIME2(7)
	,@pYearMth NVARCHAR(6)
	,@pYear NVARCHAR(4)
	,@pSeason NVARCHAR(1)
	,@pLocationGrp NVARCHAR(15) = ''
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
		,wMthInterestAmt NUMERIC(18, 4) DEFAULT 0
		,wMasterCasinoCreditAmt NUMERIC(18, 4) DEFAULT 0
		,wCreditAmt NUMERIC(18, 4) DEFAULT 0
		,wCreditCapitalAmt NUMERIC(18, 4) DEFAULT 0
		,wCashLoanAmt NUMERIC(18, 4) DEFAULT 0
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
	SET @sPastYearMth2 = substring(convert(NVARCHAR, (dateadd(month, - 3, convert(DATE, @sYearMth + '01'))), 112), 1, 6)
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

	/*** Get Agent List ***/
	--testing
	--INSERT INTO #sAgentLst VALUES ('1000010239', 'AAV616', '2Flat', N'aav組616', '123123123', '1', 'HKG', '', 'NORMAL', 'AGENT', 'Lvl', 'everyday', 'no comment', '1000010180', 'AA1', '1', '2', '3', 0 , 0)
	--GetSubstandardVIPRollingAgent (1)
	IF (@pApiName = 'GetSubstandardVIPRollingAgent')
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
			SELECT r.wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM magent m
			LEFT JOIN eRollTran r
				ON m.wAgentCodeIn = r.wAgentCodeIn
					AND m.wAccountType IN ('VVIP', 'VIP')
					AND wPeriodCodeIn = @sPeriodCodeIN
					AND r.wAgentCodeIn NOT IN (
						SELECT wAgentCodeIn
						FROM eRollTran
						WHERE wPeriodCodeIn = @sPastPeriodCodeIn
						GROUP BY wAgentCodeIn
						HAVING sum(wRolling) > 100000000
						)
			GROUP BY r.wAgentCodeIn
			HAVING sum(wRolling) < 100000000
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetAgentHasRollingNoCredit (2)
	ELSE IF (@pAPIName = 'GetAgentHasRollingNoCredit')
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
						WHERE wCreditAmt = 0
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM eCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING SUM(wCreditAmt) = 0
								)
						)
					OR C.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM eCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING SUM(wCreditAmt) = 0
						)
					)
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetAgentRolling3Months (3)
	ELSE IF (@pApiName = 'GetAgentRolling3Months')
	BEGIN
		DECLARE @sPastYearMth NVARCHAR(6)
			,@sPastTwoYearMth NVARCHAR(6)
			,
			--@sPastPeriodCodeIn varchar(12),
			@sPastTwoPeriodCodeIn VARCHAR(12)

		SELECT @sPastTwoPeriodCodeIn = wPeriodCodeIn
		FROM mSettlePeriod
		WHERE wYear + wMonth = @sPastTwoYearMth
			AND wCompNo = @sCompNo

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
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
		FROM (
			SELECT DISTINCT A.wAgentCodeIn
			FROM (
				SELECT *
				FROM eRollTran
				WHERE wRolling > 0
					AND wPeriodCodeIn = @sPeriodCodeIn
				
				UNION
				
				SELECT *
				FROM eRollTran
				WHERE wRolling > 0
					AND wPeriodCodeIn = @sPastPeriodCodeIn
				
				UNION
				
				SELECT *
				FROM eRollTran
				WHERE wRolling > 0
					AND wPeriodCodeIn = @sPastTwoPeriodCodeIn
				) A
			) R
		LEFT JOIN magent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
		WHERE m.wAccountType NOT IN ('VVIP', 'VIP')
	END
			--GetMonthlyActiveAgent (4)
	ELSE IF (@pApiName = 'GetMonthlyActiveAgent')
	BEGIN
		--INSERT INTO #sAgentLst VALUES ('1000010239', 'AAV616', '2Flat', N'aav組616', '123123123', '1', 'HKG', '', 'NORMAL', 'AGENT', 'Lvl', 'everyday', 'no comment', '1000010180', 'AA1', '1', '2', '3', 0 , 0)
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
			FROM eRollTran
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND wRolling > 0
			GROUP BY wAgentCodeIn
			HAVING count(wAgentCodeIn) >= 10
			) R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetAgentWinLossTop20 (5)
	ELSE IF (@pApiName = 'GetAgentWinLossTop20')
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
			SELECT r.wAgentCodeIn
				,sum(c.wWinLoss) AS TotWinLoss
			FROM eCustWinLossTran c
			INNER JOIN eRollTran r
				ON c.wRollTranNo = r.wTranNo
			WHERE c.wDate BETWEEN @sFromDate AND @sToDate
				AND c.wCompNo = 10
			GROUP BY r.wAgentCodeIn
			HAVING sum(c.wWinLoss) < 0
				--order by TotWinLoss
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
		ORDER BY A.TotWinLoss
	END
			--GetAgentHighCapitalNoCredit (6)
	ELSE IF (@pApiName = 'GetAgentHighCapitalNoCredit')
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
						WHERE wCreditAmt = 0
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM eCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING SUM(wCreditAmt) = 0
								)
						)
					OR R.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM eCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING SUM(wCreditAmt) = 0
						)
					)
			) a
		LEFT JOIN magent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetSubstandardAgentCreditOver1M (8)
	ELSE IF (@pApiName = 'GetSubstandardAgentCreditOver1M')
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
			FROM eCreditTran C
			WHERE C.wCreateDate <= @sToDate
				AND C.wAgentCodeIn IN (
					SELECT R.wAgentCodeIn
					FROM eRollTran R
					WHERE wPeriodCodeIn = @sPeriodCodeIn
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
								GROUP BY c.wAgentCodeIn
								HAVING SUM(wCreditAmt) != 0
								)
						)
					OR C.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM eCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING SUM(wCreditAmt) != 0
						)
					)
			) A
		LEFT JOIN mAgent m
			ON A.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetAgentCreditOver100KRollUnder1M (9)
	ELSE IF (@pApiName = 'GetAgentCreditOver100KRollUnder1M')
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
			FROM eRollTran
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND wAgentCodeIn IN (
					SELECT A.wAgentCodeIn
					FROM eCreditTran C
					INNER JOIN (
						SELECT wAgentCodeIn
							,Max(wCreateDate) AS wCreateDate
						FROM eCreditTran
						WHERE wCreateDate <= @sToDate
						GROUP BY wAgentCodeIn
						) A
						ON A.wAgentCodeIn = C.wAgentCodeIn
							AND A.wCreateDate = C.wCreateDate
					WHERE wCreditAmt >= 10000000
					)
			GROUP BY wAgentCodeIn
			HAVING sum(wRolling) < 100000000
			) R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetAgentRollingOver10MNoCredit (10)
	ELSE IF (@pApiName = 'GetAgentRollingOver10MNoCredit')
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
						WHERE wCreditAmt = 0
							AND A.wAgentCodeIn NOT IN (
								SELECT c.wAgentCodeIn
								FROM eCreditTran C
								WHERE wCreateDate <= @sToDate
									AND wCreateDate >= @sFromDate
								GROUP BY c.wAgentCodeIn
								HAVING SUM(wCreditAmt) = 0
								)
						)
					OR r.wAgentCodeIn IN (
						SELECT c.wAgentCodeIn
						FROM eCreditTran C
						WHERE wCreateDate <= @sToDate
							AND wCreateDate >= @sFromDate
						GROUP BY c.wAgentCodeIn
						HAVING SUM(wCreditAmt) = 0
						)
					)
			) R
		LEFT JOIN mAgent m
			ON R.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetNewAgentRollingRanking (11)
	ELSE IF (@pApiName = 'GetNewAgentRollingRanking')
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
		WHERE (DATEDIFF(DAY, m.wCreateDate, @sToDate) <= 7)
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
			FROM eAgentAccountTypeTran
			WHERE wDate >= @sFromDate
				AND wDate <= @sToDate
			GROUP BY wAgentCodeIn
			) A
		LEFT JOIN (
			SELECT RowId
				,wdate
				,wAccountTypeToNum
				,wAgentCodeIn
			FROM eAgentAccountTypeTran
			) B
			ON A.maxDate = B.wdate
				AND A.wAgentCodeIn = B.wAgentCodeIn
		LEFT JOIN (
			SELECT RowId
				,wdate
				,wAccountTypeToNum
				,wAgentCodeIn
			FROM eAgentAccountTypeTran
			) C
			ON A.minDate = C.wdate
				AND A.wAgentCodeIn = C.wAgentCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = A.wAgentCodeIn
		WHERE B.wAccountTypeToNum > C.wAccountTypeToNum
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
			FROM eAgentAccountTypeTran
			WHERE wDate >= @sFromDate
				AND wDate <= @sToDate
			GROUP BY wAgentCodeIn
			) A
		LEFT JOIN (
			SELECT RowId
				,wdate
				,wAccountTypeToNum
				,wAgentCodeIn
			FROM eAgentAccountTypeTran
			) B
			ON A.maxDate = B.wdate
				AND A.wAgentCodeIn = B.wAgentCodeIn
		LEFT JOIN (
			SELECT RowId
				,wdate
				,wAccountTypeToNum
				,wAgentCodeIn
			FROM eAgentAccountTypeTran
			) C
			ON A.minDate = C.wdate
				AND A.wAgentCodeIn = C.wAgentCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = A.wAgentCodeIn
		WHERE B.wAccountTypeToNum < C.wAccountTypeToNum
	END
			--GetMarkerOutstandingAppointment (16)
	ELSE IF (@pApiName = 'GetMarkerOutstandingAppointment')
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
			FROM eIOUTran
			WHERE wStatus = 'O'
				AND wdate <= @sToDate
			
			UNION
			
			SELECT DISTINCT wAgentCodeIn
			FROM eSpecialIOUTran
			WHERE wStatus = 'O'
				AND wCheckOutDateTime <= @sToDate
			) iou
		LEFT JOIN mAgent m
			ON iou.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetNoMarkerList (20)
	ELSE IF (@pApiName = 'GetNoMarkerList')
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
			FROM eCreditTran c
			WHERE wURemark = 'PAUSE'
				AND c.wCreateDate >= @sFromDate
				AND c.wCreateDate <= @sToDate
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetLatest30DaysFirstMarkerAccount (22)
	ELSE IF (@pApiName = 'GetLatest30DaysFirstMarkerAccount')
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
			SELECT DISTINCT C.wAgentCodeIn
			FROM eCreditTran c
			WHERE DATEDIFF(DAY, c.wCreateDate, @sToDate) <= 30
			) A
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
	END
			--GetVVIPInDecreaseAgentList (26)
	ELSE IF (@pApiName = 'GetVVIPInDecreaseAgentList')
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
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = m.wUpLvlAgentCodeIn
				) AS wUpLvlAgentCName
			,m.wSort1
			,m.wSort2
			,m.wSort3
			,((CurrMth.wRolling - PastMth.wRolling) / CASE WHEN (PastMth.wRolling = 0) THEN 1 ELSE PastMth.wRolling END) * 100 AS wPercentage
		FROM (
			SELECT a.wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM eRollTran R
			INNER JOIN magent a
				ON R.wAgentCodeIn = a.wAgentCodeIn
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND a.wAccountType IN ('VVIP', 'VIP')
			GROUP BY a.wAgentCodeIn
			) CurrMth
		INNER JOIN (
			SELECT a.wAgentCodeIn
				,sum(wRolling) AS wRolling
			FROM eRollTran R
			INNER JOIN magent a
				ON R.wAgentCodeIn = a.wAgentCodeIn
			WHERE wPeriodCodeIn = @sPastPeriodCodeIn
				AND a.wAccountType IN ('VVIP', 'VIP')
			GROUP BY a.wAgentCodeIn
			) PastMth
			ON CurrMth.wAgentCodeIn = PastMth.wAgentCodeIn
		LEFT JOIN mAgent m
			ON CurrMth.wAgentCodeIn = m.wAgentCodeIn
		WHERE abs(((CurrMth.wRolling - PastMth.wRolling) / CASE WHEN (PastMth.wRolling = 0) THEN 1 ELSE PastMth.wRolling END)) > 0.25
	END
			--GetCreditAndRollingList (27)
	ELSE IF (@pApiName = 'GetCreditAndRollingList')
	BEGIN
		DECLARE @sLineGrpName VARCHAR(100)

		SET @sLineGrpName = ''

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
				WHERE wCreditAmt != 0
				)
			
			UNION
			
			SELECT c.wAgentCodeIn
			FROM eCreditTran C
			WHERE wCreateDate <= @sToDate
				AND wCreateDate >= @sFromDate
			GROUP BY c.wAgentCodeIn
			HAVING SUM(wCreditAmt) != 0
			) a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
	END
			--GetFollowZZSAccount (28)
	ELSE IF (@pApiName = 'GetFollowZZSAccount')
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
			SELECT DISTINCT r.wAgentCodeIn
			FROM eRollTran r
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND wRolling > 1000000
			) a
		LEFT JOIN mAgent m
			ON a.wAgentCodeIn = m.wAgentCodeIn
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
		LEFT JOIN magent m
			ON vw.wAgentCodeIn = m.wAgentCodeIn
		WHERE vw.wCreateDate BETWEEN @pFromDate AND @pToDate
			AND m.wType = 'Agent'
			AND m.wAccountType NOT IN ('NEW')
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
		LEFT JOIN magent m
			ON vw.wAgentCodeIn = m.wAgentCodeIn
		WHERE vw.wCreateDate BETWEEN @pFromDate AND @pToDate
			AND m.wType = 'Agent'
			AND m.wAccountType IN ('NEW')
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
			,@sPeriodCodeIN = wPeriodCodeIn
		FROM mSettlePeriod
		WHERE wYear + wMonth = @sYearMth
			AND wCompNo = @sDefaultMainCompNo;

		WITH cteChipTran
		AS (
			SELECT wAgentCodeIn
				,SUM(wCashChip) AS wTotCashChip
				,SUM(CASE WHEN wIsInterest = 'Y' THEN wCashChip ELSE 0 END) AS wInterest
			FROM eChipTran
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
				,((datediff(day, CONVERT(DATE, wCurDateTime), @sCutOffDateTime)) + 1 - wCreditDay) AS wOverdueDay
			FROM eIOUTran i
			WHERE ((datediff(day, CONVERT(DATE, wCurDateTime), @sCutOffDateTime)) + 1 - wCreditDay) < 0
			GROUP BY wAgentCodeIn
				,wRefNo
				,wCurDateTime
				,wCreditDay
			HAVING SUM(wAmount * (CASE WHEN wTranType LIKE '%O' THEN 1 WHEN wTranType LIKE '%R' THEN - 1 END)) > 0
			
			UNION ALL
			
			SELECT s.wAgentCodeIn
				,wRefNo
				,SUM(wAmount * (CASE WHEN wTranType LIKE '%O' THEN 1 WHEN wTranType LIKE '%R' THEN - 1 END)) AS wAmount
				,((datediff(day, CONVERT(DATE, wCurDateTime), @sCutOffDateTime)) + 1 - wCreditDay) AS wOverdueDay
			FROM eSpecialIOUTran s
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
		WHERE c.wTotCashChip > t.TotAmount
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
		INSERT INTO #sAgentLstTemp (
			wAgentCodeIn
			,wCreditAmt
			)
		SELECT c.wAgentCodeIn
			,c.wCreditAmt
		FROM eCreditTran c
		INNER JOIN (
			SELECT wAgentCodeIn
				,max(wCreateDate) AS wLastCreateDate
			FROM eCreditTran
			WHERE wCreateDate BETWEEN @sFromDate AND @sToDate
				AND wCompNo = @sCompNo
				AND wCreditAmt > 0
			GROUP BY wAgentCodeIn
			) a
			ON a.wAgentCodeIn = c.wAgentCodeIn
				AND a.wLastCreateDate = c.wCreateDate
		WHERE wCreditAmt > 0
		
		UNION
		
		SELECT c.wAgentCodeIn
			,c.wCreditAmt
		FROM eCreditTran c
		INNER JOIN (
			SELECT wAgentCodeIn
				,max(wCreateDate) AS wLastCreateDate
			FROM eCreditTran
			WHERE wCreateDate < @sFromDate
				AND wCompNo = @sCompNo
			GROUP BY wAgentCodeIn
			) a
			ON a.wAgentCodeIn = c.wAgentCodeIn
				AND a.wLastCreateDate = c.wCreateDate
		WHERE wCreditAmt > 0;

		WITH cteRollingAmt
		AS (
			SELECT wAgentCodeIn
				,sum(wRolling) AS totRollingAmt
			FROM eRollTran
			WHERE wPeriodCodeIn = @sPeriodCodeIn
				AND wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM mAgentLevel
					WHERE wLvlAgentCodeIn IN (
							SELECT wAgentCodeIn
							FROM #sAgentLstTemp
							)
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
			,max(m.wAgentCode)
			,max(m.wCName) AS wAgentCName
			,max(m.wAgentCode_Display)
			,max(m.wTel)
			,max(m.wProvince)
			,max(m.wLang1)
			,max(m.wLineGrp)
			,max(m.wAccountType)
			,max(m.wAgentType)
			,max(m.wLevelType)
			,max(m.wOverseasFrequency)
			,max(m.wRemark)
			,max(m.wUpLvlAgentCodeIn)
			,(
				SELECT wCName
				FROM mAgent
				WHERE wAgentCodeIn = max(m.wUpLvlAgentCodeIn)
				) AS wUpLvlAgentCName
			,max(m.wSort1)
			,max(m.wSort2)
			,max(m.wSort3)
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
		GROUP BY wLvlAgentCodeIn
		HAVING SUM(r.totRollingAmt) / SUM(al.wCreditAmt) < 6
	END
			--GetCreditIncreaseAgent (36)
	ELSE IF (@pApiName = 'GetCreditIncreaseAgent')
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
			FROM eCreditTran c
			INNER JOIN (
				SELECT wAgentCodeIn
					,MAX(wCreateDate) AS wLastCreateDate
				FROM eCreditTran
				WHERE wCreateDate BETWEEN @sFromDate AND @sToDate
				GROUP BY wAgentCodeIn
				) a
				ON c.wAgentCodeIn = a.wAgentCodeIn
					AND c.wCreateDate = a.wLastCreateDate
			) curr
		INNER JOIN (
			SELECT c.wAgentCodeIn
				,wCreditAmt
			FROM eCreditTran c
			INNER JOIN (
				SELECT wAgentCodeIn
					,Max(wCreateDate) AS wLastCreateDate
				FROM eCreditTran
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
	END
			--GetWeekRolling5Times (37)
	ELSE IF (@pApiName = 'GetWeekRolling5Times')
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
			SELECT wAgentCodeIn
			FROM eRollTranDtl
			WHERE wRollDateTime BETWEEN @pFromDate AND @pToDate
				AND wCompNo = @sCompNo
			GROUP BY wAgentCodeIn
			HAVING count(1) >= 5
			) a
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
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
			AND wRollDateTime BETWEEN @sFromDate AND @sToDate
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
				AND wRollDateTime BETWEEN @sFromDate AND @sToDate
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
			,SUM(ISNULL(ct.wMthInterestAmt, 0)) AS wMthInterestAmt
			,SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0)) AS wMasterCasinoCreditAmt
			,SUM(ISNULL(ct.wCreditAmt, 0)) AS wCreditAmt
			,SUM(ISNULL(ct.wCreditCapitalAmt, 0)) AS wCreditCapitalAmt
			,SUM(ISNULL(ct.wCashLoanAmt, 0)) AS wCashLoanAmt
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
		,
		--a.wAccountType as wAccountType, a.wAgentType as wAgentType, a.wLevelType as wLevelType,
		lvType.wTitle AS wAccountType
		,agType.wTitle AS wAgentType
		,accType.wTitle AS wLevelType
		,a.wOverseasFrequency AS wOverseasFrequency
		,a.wRemark AS wRemark
		,a.wUpLvlAgentCodeIn AS wUpLvlAgentCodeIn
		,a.wUpLvlAgentCName
		,ISNULL(ass.wFollowBusAssistant, '') AS wFollowBusAssistant
		,ISNULL(ass.wFollowMktAssistant, '') AS wFollowMktAssistant
		,
		--credit info
		cre.wCapitalAmt
		,cre.wCapitalAmt AS wCapitalAmt
		,cre.wMthInterestAmt AS wMthInterestAmt
		,cre.wMasterCasinoCreditAmt AS wMasterCasinoCreditAmt
		,cre.wCreditAmt AS wCreditAmt
		,cre.wCreditCapitalAmt AS wCreditCapitalAmt
		,cre.wCashLoanAmt AS wCashLoanAmt
		,ab.wFreezeAmt AS wFreezeAmt
		,
		--game info
		roll.wRollingPast7Day AS wRollingPast7Day
		,rollM.wRollingPast3Month AS wRollingPast3Month
		,(rollM.wRollingPast3Month / 3) AS wRollingAvgPast3Mth
		,rollM.wRollingThisMonth AS wRollingThisMonth
		,(CASE WHEN (chk.wAvgPlayTime / 3600) > 0 THEN convert(VARCHAR(5), (chk.wAvgPlayTime / 3600)) + '小時 ' ELSE '' END) + convert(VARCHAR(5), chk.wAvgPlayTime % 60) + '分鐘' AS wGameTime
		,chk.wMinInDateTime AS wCapital1stCheckIn
		,ci.wCapitalAmt AS wCapitalCheckIn
		,ciMax.wMaxCapitalAmt AS wCapitalMax
		,chk.wCnt AS wCheckInCnt
		,roll.wRolling AS wRolling
		,CAST(0 AS DECIMAL(18, 4)) AS wRollingDnLvl
		,roll.wRollingTotal AS wRollingTotal
		,CAST(0 AS DECIMAL(18, 4)) AS wRollingDiffRatio
		,wl.wWinLoss AS wWinLoss
		,(CASE WHEN roll.wRolling = 0 THEN 0 ELSE wl.wWinloss / roll.wRolling * 100 END) AS wCompWinLossRatio
		,
		-- IOU
		iou.wCashIOUOutAmt AS wCashIOUOutAmt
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
		-- (29), (30)
		,'' AS wYear
		,'' AS wMonth
		-- (32)
		,NULL AS wTotCashChip
		,'' AS wRefNo
		,NULL AS wIOUOverDueAmt
		-- (37)
		,a.wIsEmployed AS wIsEmployed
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
			AND accType.wType = 'ACCT_APPTYPE'
	LEFT JOIN mLookUp agType
		ON a.wAgentType = agType.wCode
			AND agType.wType = 'AGENTTYPE'
	LEFT JOIN mLookUp lvType
		ON a.wLevelType = lvType.wCode
			AND lvType.wType = 'AGENTLEVEL'
	LEFT JOIN cteAssistant ass
		ON a.wAgentCodeIn = ass.wAgentCodeIn
			/** End Header **/
			/* exec test.spqGetCRM30Report_v1 'GetAgentCreditAmount', 10, '2014-01-01', '2014-03-31', '' */
END
	/** DETAIL **/
	--;WITH cteRolling AS
	--   (
	--   	SELECT 
	--       	TOP 4
	--       	rtd.wYear, rtd.wMonth, 
	--       	SUM(rtd.wRolling) AS wRolling
	--       FROM
	--       	eRollTran rt WITH (NOLOCK)
	--       INNER JOIN
	--       	#sAgentLst a ON rt.wAgentCodeIn = a.wAgentCodeIn
	--       INNER JOIN
	--   		eRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
	--       GROUP BY 
	--       	rtd.wYear, rtd.wMonth 
	--       ORDER BY 
	--       	rtd.wYear DESC, rtd.wMonth DESC
	--   )
	--SELECT
	--	rym.wYear, rym.wMonth, ISNULL(rtd.wRolling, 0) AS wRolling
	--FROM
	--   	cteRe1turnYearMonth rym
	--   LEFT JOIN
	--   	cteRolling rtd ON rym.wYear = rtd.wYear AND rym.wMonth = rtd.wMonth
	--   ORDER BY 
	--	rym.wYear DESC, rym.wMonth DESC
	/** END Detial **/



GO
