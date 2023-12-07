SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLabel_MD] (
	@pAgentCodeIn varchar(14),
	@pFunctionCd varchar(20),
	@pLang varchar(10) = 'zh-TW'
	
	/*
		EXEC [spq].[GetAgentLabel_MD] '1000010180', 'AGENTCRMDASHBOARD', 'zh-TW'
		EXEC [spq].[GetAgentLabel_MD] '1000010180', 'CRMDASH_AGENTINFO', 'zh-TW'
		EXEC [spq].[GetAgentLabel_MD] '1000010180', 'CRMDASH_AGENTACHIEVE', 'zh-TW'
		
		EXEC [spq].[GetAgentLabel_MD] '1000010180', 'CRMDASH_AGENTCREDIT', 'zh-TW'
		EXEC [spq].[GetAgentLabel_MD] '1000010180', 'CRMDASH_AGENTCHECKIN', 'zh-TW'

		EXEC [spq].[GetAgentLabel_MD] '1000010180', 'CRMBAR_AGENTTYPE', 'zh-TW'
		EXEC [spq].[GetAgentLabel_MD] '1000010180', 'AGENT_TOP_CRM_BAR', 'zh-TW'  查數易頂部CRM BAR
	*/
)
AS

--DECLARE 
--@pSP VARCHAR(100) = 'GetAgentLabel_MD',
--@pAgentCodeIn varchar(14) = '1000010601',
--@pFunctionCd varchar(20) = 'AGENT_SUMMARY',
--@pLang varchar(10) = 'zh-TW'

BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @rtnTable TABLE 
	(
		wAgentCodeIn	varchar(14),
		wLabel			varchar(20),
		wSeq			int,
		wColorA			varchar(20),
		wColorB			varchar(20),
		wTitle			nvarchar(100),
		wTextColor		varchar(20)
	)
	SELECT * FROM @rtnTable
	RETURN
	--*/

	DECLARE @LabelList TABLE (
		wLabel VARCHAR(30),
		wSeq INT,
		wColorA VARCHAR(20),
		wColorB VARCHAR(20),
		wTitle NVARCHAR(100),
		wTextColor VARCHAR(20)
		)

	DECLARE @sDepositAmt NUMERIC(18, 4) = 0
	DECLARE @sCreditAmt NUMERIC(18, 4) = 0
	DECLARE @sMonthDiffCnt INT = 0
	DECLARE @CreditBlackList CHAR(1) = 'N', @StopM CHAR(1) = 'N'
	DECLARE @sSIOUCMinDateDiff INT, @sIOUCMinDateDiff INT;
	DECLARE @sDayPassed INT = 0
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()
	DECLARE @sInCnt INT;
	DECLARE @sMthInterestAmt NUMERIC(18, 4) = 0;

	DECLARE @sCurYearMth VARCHAR(6)
	DECLARE @sBefore3YearMth VARCHAR(6)
	DECLARE @sBefore6YearMth VARCHAR(6)
	DECLARE @sBefore12YearMth VARCHAR(6)

	DECLARE @sOddMthCnt INT = 0, @sEvenMthCnt INT = 0;

	SELECT @sCurYearMth = msp.wYear + msp.wMonth
	FROM dbo.mSettlePeriod msp
	WHERE msp.wCompNo = 95
		AND dbo.fnUTC8Now() BETWEEN msp.wStartDate AND msp.wEndDate

	SET @sBefore3YearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, -2, convert(DATETIME, @sCurYearMth + '01')), 112) )
	SET @sBefore6YearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, -5, convert(DATETIME, @sCurYearMth + '01')), 112) )
	SET @sBefore12YearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, -11, convert(DATETIME, @sCurYearMth + '01')), 112) )
	
	CREATE TABLE #sRollTranCntLst (wYearMth VARCHAR(6), wCnt int)

	CREATE TABLE #resultTable (wLabel VARCHAR(30))

	CREATE TABLE #tmpDownLineAgent (wAgentCodeIn VARCHAR(14));

	CREATE TABLE #AgentSummaryCreditData
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)

		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)	
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditAmtForeign NUMERIC(18,4)
		,wPokerCreditAmt NUMERIC(18,4)

		,wFreezeAmt NUMERIC(18,4)
		,wTTLFreezeAmt NUMERIC(18,4)

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)
		,wOutstanding_MTH NUMERIC(18,4)
		,wOutstanding_MASTER NUMERIC(18,4)
		,wOutstanding_CREDIT NUMERIC(18,4)
		,wOutstanding_IOU NUMERIC(18,4)
		,wOutstanding_CIO NUMERIC(18,4)
		,wOutstanding_CH NUMERIC(18,4)
		,wOutstanding_Y NUMERIC(18,4)
		,wOutstanding_Y_loan NUMERIC(18,4)
		,wOutstanding_Y_Store NUMERIC(18,4)
		,wOutstanding_Y_NSettle NUMERIC(18,4)
		,wOutstanding_F NUMERIC(18,4)
		,wOutstanding_F_loan NUMERIC(18,4)
		,wOutstanding_F_Store NUMERIC(18,4)
		,wOutstanding_F_NSettle NUMERIC(18,4)
		,wOutstanding_POKER NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)
		,wOutstanding_MTH_N NUMERIC(18,4)
		,wOutstanding_MASTER_N NUMERIC(18,4)
		,wOutstanding_CREDIT_N NUMERIC(18,4)
		,wOutstanding_IOU_N NUMERIC(18,4)
		,wOutstanding_CIO_N NUMERIC(18,4)
		,wOutstanding_CH_N NUMERIC(18,4)
		,wOutstanding_Y_N NUMERIC(18,4)
		,wOutstanding_Y_N_loan NUMERIC(18,4)
		,wOutstanding_F_N NUMERIC(18,4)
		,wOutstanding_F_N_loan NUMERIC(18,4)
		,wOutstanding_POKER_N NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)
		,wOutstanding_MTH_OD NUMERIC(18,4)
		,wOutstanding_MASTER_OD NUMERIC(18,4)
		,wOutstanding_CREDIT_OD NUMERIC(18,4)
		,wOutstanding_IOU_OD NUMERIC(18,4)
		,wOutstanding_CIO_OD NUMERIC(18,4)
		,wOutstanding_CH_OD NUMERIC(18,4)
		,wOutstanding_Y_OD NUMERIC(18,4)
		,wOutstanding_Y_OD_loan NUMERIC(18,4)
		,wOutstanding_F_OD NUMERIC(18,4)
		,wOutstanding_F_OD_loan NUMERIC(18,4)
		,wOutstanding_POKER_OD NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)
		,wTTLOutstanding_MTH NUMERIC(18,4)
		,wTTLOutstanding_MASTER NUMERIC(18,4)
		,wTTLOutstanding_CREDIT NUMERIC(18,4)
		,wTTLOutstanding_IOU NUMERIC(18,4)
		,wTTLOutstanding_CIO NUMERIC(18,4)
		,wTTLOutstanding_CH NUMERIC(18,4)
		,wTTLOutstanding_Y NUMERIC(18,4)
		,wTTLOutstanding_Y_loan NUMERIC(18,4)
		,wTTLOutstanding_Y_Store NUMERIC(18,4)
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)
		,wTTLOutstanding_F NUMERIC(18,4)
		,wTTLOutstanding_F_loan NUMERIC(18,4)
		,wTTLOutstanding_F_Store NUMERIC(18,4)
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)
	    ,wTTLOutstanding_POKER NUMERIC(18,4)

		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)
		,wTTLOutstanding_MTH_N NUMERIC(18,4)
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)
		,wTTLOutstanding_IOU_N NUMERIC(18,4)
		,wTTLOutstanding_CIO_N NUMERIC(18,4)
		,wTTLOutstanding_CH_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)
		,wTTLOutstanding_F_N NUMERIC(18,4)
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)
		,wTTLOutstanding_POKER_N NUMERIC(18,4)

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)
		,wTTLOutstanding_CH_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_F_OD NUMERIC(18,4)
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)
		,wRealOutstanding_MTH NUMERIC(18,4)
		,wRealOutstanding_MASTER NUMERIC(18,4)
		,wRealOutstanding_CREDIT NUMERIC(18,4)
		,wRealOutstanding_IOU NUMERIC(18,4)
		,wRealOutstanding_CIO NUMERIC(18,4)
		,wRealOutstanding_CH NUMERIC(18,4)
		,wRealOutstanding_Y NUMERIC(18,4)
		,wRealOutstanding_F NUMERIC(18,4)
		,wRealOutstanding_POKER NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)
		,wRealOutstanding_MTH_N NUMERIC(18,4)
		,wRealOutstanding_MASTER_N NUMERIC(18,4)
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)
		,wRealOutstanding_IOU_N NUMERIC(18,4)
		,wRealOutstanding_CIO_N NUMERIC(18,4)
		,wRealOutstanding_CH_N NUMERIC(18,4)
		,wRealOutstanding_Y_N NUMERIC(18,4)
		,wRealOutstanding_F_N NUMERIC(18,4)
		,wRealOutstanding_POKER_N NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)
		,wRealOutstanding_MTH_OD NUMERIC(18,4)
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)
		,wRealOutstanding_IOU_OD NUMERIC(18,4)
		,wRealOutstanding_CIO_OD NUMERIC(18,4)
		,wRealOutstanding_CH_OD NUMERIC(18,4)
		,wRealOutstanding_Y_OD NUMERIC(18,4)
		,wRealOutstanding_F_OD NUMERIC(18,4)
		,wRealOutstanding_POKER_OD NUMERIC(18,4)

		----------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)
		,wIOUPenalty_Y NUMERIC(18,4)
		,wIOUPenalty_F NUMERIC(18,4)

		,wTTLIOUPenalty NUMERIC(18,4)
		,wTTLIOUPenalty_Y NUMERIC(18,4)
		,wTTLIOUPenalty_F NUMERIC(18,4)
		
	　　,wIOUPenalty_CH NUMERIC(18,4)				
	　　,wTTLIOUPenalty_CH NUMERIC(18,4)			
	　　,wIOUPenalty_CH_ExpiryDate DATE    

		,wDnLvlAgentCodeIn VARCHAR(14)

		,UNIQUE (wAgentCodeIn ASC,wAgentLevel ASC)
	)
	
	-----------------------------------------------------------------------------------------------------------
	INSERT INTO @LabelList (
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor
		)
	SELECT mal.wLabelCode,
		mal.wSeqNo,
		mal.wBackGroundColorA,
		mal.wBackGroundColorB,
		mal.wLabelTitle,
		mal.wForeGroundColor
	FROM dbo.mAgentLabel mal
	WHERE mal.wDepartmentCD IN ('SYSTEM', 'DEVELOP')
		AND mal.wLang = @pLang
	-----------------------------------------------------------------------------------------------------------
	SELECT RowID, wAgentCodeIn, wInDateTime, wOutDateTime, wStatus INTO #sAllRollTran
	FROM dbo.eRollTran rt
	WHERE rt.wAgentCodeIn = @pAgentCodeIn
	AND @pFunctionCd = 'CRMDASH_AGENTCHECKIN'
	UNION ALL
	SELECT RowID, wAgentCodeIn, wInDateTime, wOutDateTime, wStatus
	FROM arch.vwRollTran art
	WHERE art.wAgentCodeIn = @pAgentCodeIn
	AND @pFunctionCd = 'CRMDASH_AGENTCHECKIN'

	SELECT RowID, wAgentCodeIn, wYear, wMonth INTO #sAllRollTranDtl
	FROM dbo.eRollTranDtl rtd
	WHERE rtd.wAgentCodeIn = @pAgentCodeIn
	AND @pFunctionCd = 'CRMDASH_AGENTCHECKIN'
	UNION ALL
	SELECT RowID, wAgentCodeIn, wYear, wMonth
	FROM arch.vwRollTranDtl artd
	WHERE artd.wAgentCodeIn = @pAgentCodeIn
	AND @pFunctionCd = 'CRMDASH_AGENTCHECKIN'

	SELECT TOP 1 RowID, wAgentCodeIn INTO #sAllChipTran
	FROM dbo.eChipTran ect WITH (nolock)
	Where ect.wAgentCodeIn = @pAgentCodeIn
	UNION ALL
	SELECT TOP 1 RowID, wAgentCodeIn
	FROM arch.vwChipTran vct WITH (nolock)
	Where vct.wAgentCodeIn = @pAgentCodeIn

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wStatus, wCreditAmt, wCurrCode, wCreditExpiryDate, wCurDateTime
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wStatus, wCreditAmt, wCurrCode, wCreditExpiryDate, wCurDateTime
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT * INTO #sAllCreditTran
	FROM cteAllCreditTran WITH (nolock)
	WHERE wAgentCodeIn = @pAgentCodeIn
	AND wStatus = 'O'
	-----------------------------------------------------------------------------------------------------------
	-- 
	IF (@pFunctionCd = 'AGENTCRMDASHBOARD') -- CRM Dashboard
	BEGIN
		-- 自動轉帳 
		INSERT INTO #resultTable ( wLabel )
		SELECT 'AUTOPAY' FROM dbo.mAgentExt mae WHERE mae.wExpAutoPay = 'Y' AND mae.wAgentCodeIn = @pAgentCodeIn

		-- 兩者皆偷食
		INSERT INTO #resultTable ( wLabel )
		SELECT 'SECRETPLAY' FROM dbo.mAgentExt mae WHERE mae.wLabelCashSecretPlay = 'Y' AND mae.wLabelCreditSecretPlay = 'Y' AND mae.wAgentCodeIn = @pAgentCodeIn

		IF (SELECT COUNT(1) FROM dbo.mAgentExt mae WHERE mae.wLabelCashSecretPlay = 'Y' AND mae.wLabelCreditSecretPlay = 'Y' AND mae.wAgentCodeIn = @pAgentCodeIn) = 0 
		BEGIN
			-- 偷食現金
			INSERT INTO #resultTable ( wLabel )
			SELECT 'CASHSECRETPLAY' FROM dbo.mAgentExt mae WHERE mae.wLabelCashSecretPlay = 'Y' AND mae.wAgentCodeIn = @pAgentCodeIn
			
			-- 偷食批額
			INSERT INTO #resultTable ( wLabel )
			SELECT 'CREDITSECRETPLAY' FROM dbo.mAgentExt mae WHERE mae.wLabelCreditSecretPlay = 'Y' AND mae.wAgentCodeIn = @pAgentCodeIn
		END
		
		-- 免保證金 
		INSERT INTO #resultTable ( wLabel )
		SELECT 'FREEMARGIN' FROM dbo.mAgentExt mae WHERE mae.wLabelIsFreeMargin = 'Y' AND mae.wAgentCodeIn = @pAgentCodeIn

	END

	IF (@pFunctionCd = 'CRMDASH_AGENTINFO') -- 1.身份
	BEGIN
		-- MD 自定義的身份
		INSERT INTO #resultTable ( wLabel )
		SELECT mai.wType 
		FROM dbo.mAgentIdentity mai
		WHERE mai.wAgentCodeIn = @pAgentCodeIn
			AND mai.wValue = 'Y'
			AND mai.wType IN ('STAR', 'CELEBRITY', 'RELATED_USE', 'SPECIAL_ACCT', 'CHG_LINE_SUSPEND')
		
	   INSERT INTO #resultTable ( wLabel )
	   SELECT 'HEAD' FROM dbo.mAgentExt mae WHERE mae.wIsPatron = 'Y'and mae.wAgentCodeIn = @pAgentCodeIn
		
		-- 大額
		;WITH cteAgentBal
		AS (
			SELECT ab.wAgentCodeIn,
				wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
				wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1))
			FROM mAgentBal ab WITH (NOLOCK)
			LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp
				ON ab.wCurrCode = cp.wCurr
			INNER JOIN (
				SELECT wAgentCodeIn,
					wUpLvlAgentCodeIn
				FROM mAgent
				WHERE wAgentCodeIn = @pAgentCodeIn
				) AS aFil
				ON ab.wAgentCodeIn = aFil.wAgentCodeIn
					OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
			GROUP BY ab.wAgentCodeIn
			)
		SELECT @sDepositAmt = ISNULL(abUpLv.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0)
		FROM dbo.mAgent ma
		LEFT JOIN cteAgentBal ab
			ON ab.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN cteAgentBal abUpLv
			ON abUpLv.wAgentCodeIn = ma.wUpLvlAgentCodeIn
		WHERE ma.wAgentCodeIn = @pAgentCodeIn

		IF (@sDepositAmt >= 10000000)
		BEGIN
			INSERT INTO #resultTable (wLabel)
			VALUES ('HIGHDEPOSIT')
		END 
		
		-- Agent 身份
		INSERT INTO #resultTable ( wLabel )
		SELECT 'ACCTYPE' + CAST(ma.wAccountType AS VARCHAR(10))
		FROM mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn

	END 
	ELSE IF (@pFunctionCd = 'CRMDASH_AGENTACHIEVE') -- 2.業績
	BEGIN
		-- 大額
		;WITH cteAgentBal
		AS (
			SELECT ab.wAgentCodeIn,
				wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
				wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1))
			FROM mAgentBal ab WITH (NOLOCK)
			LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp
				ON ab.wCurrCode = cp.wCurr
			INNER JOIN (
				SELECT wAgentCodeIn,
					wUpLvlAgentCodeIn
				FROM mAgent
				WHERE wAgentCodeIn = @pAgentCodeIn
				) AS aFil
				ON ab.wAgentCodeIn = aFil.wAgentCodeIn
					OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
			GROUP BY ab.wAgentCodeIn
			)
		SELECT @sDepositAmt = ISNULL(abUpLv.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0)
		FROM dbo.mAgent ma
		LEFT JOIN cteAgentBal ab
			ON ab.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN cteAgentBal abUpLv
			ON abUpLv.wAgentCodeIn = ma.wUpLvlAgentCodeIn
		WHERE ma.wAgentCodeIn = @pAgentCodeIn

		IF (@sDepositAmt >= 10000000)
		BEGIN
			INSERT INTO #resultTable (wLabel)
			VALUES ('HIGHDEPOSIT')
		END 

		-- 資深戶口
		SELECT @sMonthDiffCnt = DATEDIFF(MONTH, ma.wCreateDate, dbo.fnUTC8Now())
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn

		IF (@sMonthDiffCnt >= 30)
		BEGIN
			INSERT INTO #resultTable (wLabel)
			VALUES ('SENIOR_ACCT')
		END 
		
		-- 轉賬交易用途
		IF EXISTS(SELECT TOP 1 ect.RowID FROM #sAllChipTran ect WHERE ect.wAgentCodeIn = @pAgentCodeIn)
		BEGIN 
			IF NOT EXISTS(SELECT TOP 1 ect.RowID FROM eRollTran ect WHERE ect.wAgentCodeIn = @pAgentCodeIn)
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('TRANSFER_USE')
			END 
		END 
	END
	ELSE IF (@pFunctionCd = 'CRMDASH_AGENTCHECKIN') -- 3.入場
	BEGIN
		DECLARE @AgentInOutPeriod TABLE (
			[wAgentCodeIn] VARCHAR(14),
			[wYear] VARCHAR(4),
			[wMonth] VARCHAR(2),
			[wInDateCount] INT,
			[wOutDateCount] INT,
			[wInCount] INT,
			[wOutCount] INT,
			[wCutOffDate]   DATETIME2(7)
			);

		INSERT INTO @AgentInOutPeriod
		SELECT maiop.wAgentCodeIn ,
               maiop.wYear ,
               maiop.wMonth ,
               maiop.wInDateCount ,
               maiop.wOutDateCount ,
               maiop.wInCount ,
               maiop.wOutCount,
			   maiop.wCutOffDate
		FROM dbo.mAgentInOutPeriod maiop
		WHERE maiop.wAgentCodeIn = @pAgentCodeIn AND maiop.wType = 'A';

		  WITH cteYearMonth AS
		  (
			 SELECT DISTINCT
				msp.wYear + msp.wMonth AS wYearMth
			 FROM dbo.mSettlePeriod AS msp
			 WHERE msp.wYear + msp.wMonth <= (FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
			 --AND msp.wYear + msp.wMonth > (FORMAT(DATEADD(MONTH, -12, dbo.fnUTC8Now()), 'yyyyMM'))
		  ),
			  cteInCnt AS
		  (
			 SELECT
				msp.wYear + msp.wMonth AS wYearMth,
				COUNT(1) AS wInCnt
			 FROM dbo.mSettlePeriod AS msp
			 INNER JOIN dbo.eRollTran AS ert ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
			 INNER JOIN dbo.eCustWinLossTran AS ecwlt ON ert.wTranNo = ecwlt.wRollTranNo
			 WHERE ert.wAgentCodeIn = @pAgentCodeIn
				  AND ISNULL(ecwlt.wRelateCustWLTranRID, 0) = 0
			 GROUP BY msp.wYear + msp.wMonth,
					ert.wAgentCodeIn
		  )
		  SELECT
			 cym.wYearMth,
			 ISNULL(cic.wInCnt, 0) AS wInCount
		  INTO #sInCnt
		  FROM cteYearMonth AS cym
		  LEFT JOIN cteInCnt cic ON cic.wYearMth = cym.wYearMth
		  ORDER BY cym.wYearMth;

		DECLARE @playerType NVARCHAR(30);
		SET @playerType = (	 SELECT CASE WHEN ISNULL(wAgentType, '') = '' THEN 'GAMBLERS' ELSE wAgentType END AS wType
						 FROM mAgent
						 WHERE wAgentCodeIn = @pAgentCodeIn
					  );

		IF @playerType = 'AGENT'
		BEGIN
			-- 無入場紀錄
			IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 0
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('NO_CHECKIN')
			END;
			ELSE
			-- 12個月無入場(不活躍)
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM #sInCnt
					WHERE (wYearMth) > FORMAT(DATEADD(MONTH, - 12, @sNow), 'yyyyMM')
					) = 0
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('TWELVE_MONTH_NOCHECKIN')
			END;
			ELSE
			-- 僅一次入場
			IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 1
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('CHECKIN_ONCE')
			END;
			ELSE
			-- 6個月無入場(不活躍)
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM #sInCnt
					WHERE (wYearMth) > FORMAT(DATEADD(MONTH, - 6, @sNow), 'yyyyMM')
					) = 0
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('SIX_MONTH_NOCHECKIN')
			END;
			ELSE
			-- 3個月無入場
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM #sInCnt
					WHERE (wYearMth) > FORMAT(DATEADD(MONTH, - 3, @sNow), 'yyyyMM')
					) = 0
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('THREE_MONTH_NOCHECKIN')
			END;
			ELSE
			-- 本月入場N次
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM #sInCnt
					WHERE (wYearMth) = FORMAT(@sNow, 'yyyyMM')
					) > 0
			BEGIN
				SELECT @sInCnt = ISNULL(SUM(wInCount), 0)
				FROM #sInCnt
				WHERE (wYearMth) = FORMAT(@sNow, 'yyyyMM');

				INSERT INTO #resultTable (wLabel)
				VALUES ('MONTH_CHECKIN_CNT')
			END;
		END;
		ELSE IF @playerType = 'GAMBLERS'
		BEGIN
			DECLARE @sActivePeriodInDays NUMERIC = 0,
				@sAvgCheckinStayInDays NUMERIC = 0,
				@sLastPeriodInDays NUMERIC = 0,
				@sLastStayInDays NUMERIC = 0,
				@sLastOutDateTime DATETIME2,
				@sLastInDateTime DATETIME2

			;WITH cteAgentInOutPeriod
			AS (
				SELECT maiop.wAgentCodeIn,
					ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
					ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
					ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
					ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
				FROM dbo.mAgentInOutPeriod AS maiop
				WHERE maiop.wAgentCodeIn = @pAgentCodeIn AND maiop.wType = 'A'
				GROUP BY maiop.wAgentCodeIn
				)
			SELECT @sActivePeriodInDays = CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END,
				@sAvgCheckinStayInDays = CASE WHEN iop.wInCount <> 0 THEN iop.wInDays / iop.wInCount ELSE 0 END
			FROM cteAgentInOutPeriod iop;

			-- 無入場紀錄
			IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 0
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('NO_CHECKIN')
			END;
			ELSE
			-- 僅一次入場
			IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 1
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('CHECKIN_ONCE')
			END;
			ELSE
				-- 活躍於週期, 週期不活躍
			BEGIN
				IF EXISTS (
						SELECT 1
						FROM #sAllRollTran AS ert
						WHERE ert.wAgentCodeIn = @pAgentCodeIn
							AND ert.wStatus = 'O'
							AND ISNULL(ert.wOutDateTime, '') = ''
						)
				BEGIN
					DECLARE @sLastCutOffDay DATE = (
							SELECT MAX(aiop.wCutOffDate)
							FROM @AgentInOutPeriod AS aiop
							);

					SELECT @sLastInDateTime = MIN(ert.wInDateTime)
					FROM #sAllRollTran  AS ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wStatus = 'O'
						AND ISNULL(ert.wOutDateTime, '') = ''
					GROUP BY ert.wAgentCodeIn;

					SELECT @sLastOutDateTime = MAX(ert.wOutDateTime)
					FROM #sAllRollTran  AS ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wStatus = 'C'
						AND ISNULL(ert.wOutDateTime, '') <> ''
						AND @sLastCutOffDay > DATEADD(DAY, 1, ert.wOutDateTime)
					GROUP BY ert.wAgentCodeIn;

					SELECT @sLastPeriodInDays = DATEDIFF(DAY, @sLastOutDateTime, @sLastCutOffDay) - 1;
						--SELECT @sLastPeriodInDays, @sLastOutDateTime, @sLastInDateTime, @sLastCutOffDay
				END;
				ELSE
				BEGIN
					SELECT @sLastOutDateTime = MAX(ert.wOutDateTime)
					FROM #sAllRollTran  AS ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wStatus = 'C'
						AND ISNULL(ert.wOutDateTime, '') <> ''
					GROUP BY ert.wAgentCodeIn;

					SELECT @sLastPeriodInDays = DATEDIFF(DAY, @sLastOutDateTime, @sNow);
				END;

				IF (@sLastPeriodInDays <= @sActivePeriodInDays)
				BEGIN
					-- 活躍於週期
					INSERT INTO #resultTable (wLabel)
					VALUES ('ACTIVE_IN_PERIOD')
				END;
				ELSE
				BEGIN
					-- 週期不活躍
					INSERT INTO #resultTable (wLabel)
					VALUES ('INACTIVE_IN_PERIOD')
				END;
			END;
		END;

		DECLARE @sRollYearMthRecCnt INT 
		
		INSERT INTO #sRollTranCntLst ( wYearMth, wCnt )
		SELECT (ertd.wYear + ertd.wMonth) wYearMth, COUNT(1) AS wCnt
		FROM #sAllRollTranDtl ertd WITH (nolock)
		WHERE ertd.wYear + ertd.wMonth BETWEEN @sBefore12YearMth AND @sCurYearMth
			AND ertd.wAgentCodeIn = @pAgentCodeIn
		GROUP BY ertd.wYear + ertd.wMonth
		HAVING COUNT(1) > 1

		-- 隔月活躍
		SELECT @sOddMthCnt = SUM(srtcl.wCnt) FROM #sRollTranCntLst AS srtcl WHERE srtcl.wYearMth % 2 <> 0
		SELECT @sEvenMthCnt = SUM(srtcl.wCnt) FROM #sRollTranCntLst AS srtcl WHERE srtcl.wYearMth % 2 = 0

		INSERT INTO #resultTable (wLabel)
		SELECT 'MONTH_INTERVAL_ACTIVE' WHERE (@sOddMthCnt = 0 AND @sEvenMthCnt <> 0) OR (@sOddMthCnt <> 0 AND @sEvenMthCnt = 0);
		
		IF NOT EXISTS(SELECT TOP 1 ertd.RowID FROM #sAllRollTranDtl ertd WITH (nolock) WHERE ertd.wAgentCodeIn = @pAgentCodeIn )
		BEGIN
			-- 從未開工
			INSERT INTO #resultTable (wLabel)
			VALUES ('NEVER_WORK')
		END
		ELSE
        BEGIN
			SELECT @sRollYearMthRecCnt = COUNT(1) 
			FROM #sRollTranCntLst srtcl
			WHERE srtcl.wYearMth BETWEEN @sBefore12YearMth AND @sCurYearMth
				
			IF (@sRollYearMthRecCnt = 12)
			BEGIN
				-- 忠誠-A+B數
				INSERT INTO #resultTable (wLabel)
				VALUES ('LOYALTY_AB')
			END
			ELSE
			BEGIN
				IF (@sRollYearMthRecCnt = 0 AND EXISTS(SELECT TOP 1 ertd.RowID FROM #sAllChipTran ertd WHERE ertd.wAgentCodeIn = @pAgentCodeIn))
				BEGIN
					-- 1年未交易
					INSERT INTO #resultTable (wLabel)
					VALUES ('YEAR_NOTRAN')
				END 

				SELECT @sRollYearMthRecCnt = COUNT(1) 
				FROM #sRollTranCntLst srtcl
				WHERE srtcl.wYearMth BETWEEN @sBefore6YearMth AND @sCurYearMth

				IF (@sRollYearMthRecCnt = 1)
				BEGIN
					-- 半年活躍
					INSERT INTO #resultTable (wLabel)
					VALUES ('HALFYEAR_ACTIVE')
				END
				ELSE
				BEGIN
					SELECT @sRollYearMthRecCnt = COUNT(1) 
					FROM #sRollTranCntLst srtcl
					WHERE srtcl.wYearMth BETWEEN @sBefore3YearMth AND @sCurYearMth
					IF (@sRollYearMthRecCnt = 1)
					BEGIN
						-- 季度活躍
						INSERT INTO #resultTable (wLabel)
						VALUES ('SEASON_ACTIVE')
					END
				END 
				
				IF (
					SELECT COUNT(1) 
					FROM #sRollTranCntLst srtcl
					WHERE srtcl.wYearMth BETWEEN @sBefore6YearMth AND @sCurYearMth
					) = 0 AND 
					(
					SELECT COUNT(1) 
					FROM #sRollTranCntLst srtcl
					WHERE srtcl.wYearMth BETWEEN @sBefore12YearMth AND @sBefore6YearMth
					) > 1
				BEGIN 
					-- 年活躍
					INSERT INTO #resultTable (wLabel)
					VALUES ('YEAR_ACTIVE')
				END 
			END
		END 
	END
	ELSE IF (@pFunctionCd = 'CRMDASH_AGENTIOU') -- 4.借貸
	BEGIN
		-- MD 自定義的身份－黑名單
		INSERT INTO #resultTable ( wLabel )
		SELECT mai.wType 
		FROM dbo.mAgentIdentity mai
		WHERE mai.wAgentCodeIn = @pAgentCodeIn
			AND mai.wValue = 'Y'
			AND mai.wType IN ('BLACKLIST')

		-- 壞賬, 停M
		SELECT 
			@CreditBlackList = ISNULL(wCreditBlackList, 'N'),
			@StopM = ISNULL(wStopM, 'N')
		FROM mAgentExt
		WHERE wAgentCodeIn = @pAgentCodeIn

		IF (@CreditBlackList = 'Y')
		BEGIN
			INSERT INTO #resultTable (wLabel)
			VALUES ('BADDEBT')
		END 
		
		IF (@CreditBlackList = 'Y')
		BEGIN
			INSERT INTO #resultTable (wLabel)
			VALUES ('STOPM')
		END 

		------------------------------------------------------------------------------------------------------
		;WITH cteDirectLevel AS (
			SELECT mal.wAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
			FROM dbo.mAgentLevel mal 				
			INNER JOIN dbo.mAgentLevel mal2
			ON mal.wAgentCodeIn = mal2.wAgentCodeIn
			AND ISNULL(mal2.wExpireYearMth,'') = ''
			INNER JOIN dbo.mAgent ma2 
			ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
			AND ma2.wIsDirectCreditAcc = 'Y'
			WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn
			AND ISNULL(mal.wExpireYearMth,'') = ''
			GROUP BY mal.wAgentCodeIn			
		)
		
		--直接授信Agent的下線,排除其他直接授信或其下線...
		INSERT INTO #tmpDownLineAgent												
		SELECT dl.wAgentCodeIn
		FROM cteDirectLevel dl
		INNER JOIN mAgentLevel mal
			ON dl.wAgentCodeIn = mal.wAgentCodeIn
				AND dl.wDirectLevel = mal.wAgentLevel
				AND ISNULL(mal.wExpireYearMth, '') = ''


		IF (
				SELECT COUNT(1)
				FROM dbo.mAgentIOU iou
				INNER JOIN #tmpDownLineAgent dla
					ON iou.wAgentCodeIn = dla.wAgentCodeIn
				WHERE iou.wOutstanding - iou.wFreezeAmt > 0 --扣除凍結數後仲有餘數的話
				AND iou.wOverdue = 'Y'
				) > 0
		BEGIN

			SELECT @sDayPassed = MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1)
					FROM dbo.mAgentIOU iou
					INNER JOIN #tmpDownLineAgent dla
						ON iou.wAgentCodeIn = dla.wAgentCodeIn
					WHERE iou.wOutstanding - iou.wFreezeAmt > 0
							

			-- 欠M100天或以上：過期天數已超過100天或以上戶口
			IF ( @sDayPassed >= 100)						
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('IOU_OVER100DAYS')
			END

			------------------------------------------------------------------------------------------------------	
			;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wCurDateTime, wAgentCodeIn, wTranType, wLastSettleDate, wIsVoid, wReturnType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
				UNION ALL
				SELECT RowID, wCurDateTime, wAgentCodeIn, wTranType, wLastSettleDate, wIsVoid, wReturnType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
			)
			SELECT @sSIOUCMinDateDiff = ISNULL(MIN(DATEDIFF(DAY, esit.wCurDateTime, @sNow)),9999)
			FROM cteAllSpecialIOUTran AS esit
			INNER JOIN #tmpDownLineAgent dla
				ON esit.wAgentCodeIn = dla.wAgentCodeIn
			WHERE RIGHT(esit.wTranType, 1) = 'R'
				AND esit.wLastSettleDate IS NOT NULL
				AND ISNULL(esit.wIsVoid, 'N') = 'N'
				AND esit.wReturnType = 'C'

			;WITH cteAllIOUTran AS (
				SELECT RowID, wCurDateTime, wAgentCodeIn, wTranType, wLastSettleDate, wIsVoid, wReturnType FROM dbo.eIOUTran AS eit WITH (nolock)
				UNION ALL
				SELECT RowID, wCurDateTime, wAgentCodeIn, wTranType, wLastSettleDate, wIsVoid, wReturnType FROM arch.vwIOUTran AS vit WITH (nolock)
			)
			SELECT @sIOUCMinDateDiff = ISNULL(MIN(DATEDIFF(DAY, eit.wCurDateTime, @sNow)),9999)
			FROM cteAllIOUTran AS eit
			INNER JOIN #tmpDownLineAgent dla
				ON eit.wAgentCodeIn = dla.wAgentCodeIn
			WHERE RIGHT(eit.wTranType, 1) = 'R'
				AND eit.wLastSettleDate IS NOT NULL
				AND ISNULL(eit.wIsVoid, 'N') = 'N'
				AND eit.wReturnType = 'C'

			--最後回數日期
			DECLARE @sMinDateDiff INT = CASE WHEN @sSIOUCMinDateDiff > @sIOUCMinDateDiff THEN @sIOUCMinDateDiff ELSE @sSIOUCMinDateDiff END 
			
			-- 欠M60天無回數：有欠M戶口, 超過60天無現碼回M戶口
			IF (@sMinDateDiff > 60 AND @sDayPassed >= 60)
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('60NORETURN')
			END;

			------------------------------------------------------------------------------------------------------
				
			DECLARE @Rolling CHAR(1) = 'N';

			WITH cteAllRollTranDtl AS
			(
				Select RowID, wAgentCodeIn, wRolling, wDate from arch.vwRollTranDtl WITH (nolock)
				UNION ALL
				Select RowID, wAgentCodeIn, wRolling, wDate from dbo.eRollTranDtl WITH (nolock)
			)
			SELECT @Rolling = CASE WHEN SUM(ertd.wRolling) > 0 THEN 'Y' ELSE 'N' END
			FROM cteAllRollTranDtl ertd
			INNER JOIN #tmpDownLineAgent dla
			ON ertd.wAgentCodeIn = dla.wAgentCodeIn
			WHERE DATEDIFF(DAY, ertd.wDate, @sNow) <= @sDayPassed

			--SELECT N'最後回數日期',@sMinDateDiff,N'最長天期',@sDayPassed,N'最長天期內有冇轉碼',@Rolling

			--OP#4283
			--3) 欠M+有轉碼且30天有回數：有欠M戶口, 30天內有轉碼而且有現碼回M
			--4) 欠M+有轉碼且30天無回數：有欠M戶口, 30天內有轉碼而且無現碼回M
			--5) 欠M+無轉碼且30天無回數：有欠M戶口, 30天內無轉碼而且無現碼回M
			--6) 欠M+無轉碼且30天有回數：有欠M戶口, 30天內無轉碼而且有現碼回M

			--OP#4730 
			--補充定義: 欠M為30天或以上,過期期間沒有轉碼,及無安排回數。睇最長天期 (數據需扣除本戶及連下線的凍結)
				
			IF (@sDayPassed >= 30)
			BEGIN
				IF (@sMinDateDiff > @sDayPassed)
				BEGIN
					--30天無回
					--過期期間無回數
					INSERT INTO #resultTable (wLabel)
					VALUES ('30NORETURN')
				END;
			END
		END;
		
		--出佣回M
		DECLARE @sIOUCnt INT = 0, @sSIOUCnt INT = 0;

		;WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wTranType, wStatus, wRollSource FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wTranType, wStatus, wRollSource FROM arch.vwIOUTran AS vit WITH (nolock)
		)
		SELECT @sIOUCnt = COUNT(1)
				FROM cteAllIOUTran
				WHERE wAgentCodeIn = @pAgentCodeIn
					AND RIGHT(wTranType, 1) = 'O'
					AND wStatus = 'O'
					AND wRollSource = 'HOLD_COMM';
		
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wTranType, wStatus, wRollSource FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranType, wStatus, wRollSource FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
	     SELECT @sSIOUCnt = COUNT(1)
							FROM cteAllSpecialIOUTran
							WHERE wAgentCodeIn = @pAgentCodeIn
							AND RIGHT(wTranType, 1) = 'O'
							AND wStatus = 'O'
							AND wRollSource = 'HOLD_COMM'

		IF ((@sIOUCnt) > 0 OR (@sSIOUCnt) > 0 )
		BEGIN
			INSERT INTO #resultTable (wLabel)
			VALUES ('MARKERHOLDCOMM')
		END

		--及時M
		SET @sIOUCnt = 0
		SET @sSIOUCnt = 0

		;WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wTranType, wStatus, wRollSource FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wTranType, wStatus, wRollSource FROM arch.vwIOUTran AS vit WITH (nolock)
		)
		SELECT @sIOUCnt = COUNT(1)
				FROM cteAllIOUTran
				WHERE wAgentCodeIn = @pAgentCodeIn
					AND RIGHT(wTranType, 1) = 'O'
					AND wStatus = 'O'
					AND wRollSource = 'TIMELY';
		
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wTranType, wStatus, wRollSource FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranType, wStatus, wRollSource FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
	     SELECT @sSIOUCnt = COUNT(1)
							FROM cteAllSpecialIOUTran
							WHERE wAgentCodeIn = @pAgentCodeIn
							AND RIGHT(wTranType, 1) = 'O'
							AND wStatus = 'O'
							AND wRollSource = 'TIMELY'

		IF ((@sIOUCnt) > 0 OR (@sSIOUCnt) > 0 )
		BEGIN
			INSERT INTO #resultTable (wLabel)
			VALUES ('MARKERTIMELY')
		END

		--沒有方案
		;WITH cteAllCreditControlContact AS (
			SELECT RowID, wAgentCodeIn, wSeq, wStatus, wSolution FROM dbo.eCreditControlContact AS eccc WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSeq, wStatus, wSolution  FROM arch.vwCreditControlContact AS vccc WITH (nolock)
		), cteLastSeq
		AS (
			SELECT wAgentCodeIn,
				wSeq = MAX(wSeq)
			FROM cteAllCreditControlContact
			WHERE wAgentCodeIn = @pAgentCodeIn
			GROUP BY wAgentCodeIn
			)
		INSERT INTO #resultTable (wLabel)
		SELECT TOP 1 'NORESPONSE'
		FROM cteAllCreditControlContact ccc
		INNER JOIN cteLastSeq cls
			ON ccc.wSeq = cls.wSeq
		WHERE ccc.wStatus = 'A'
			AND ISNULL(ccc.wSolution, '') = ''

	END
	ELSE IF (@pFunctionCd = 'CRMDASH_AGENTCREDIT') -- 5. 批額
	BEGIN
		-- MD 自定義的身份
		INSERT INTO #resultTable ( wLabel )
		SELECT mai.wType 
		FROM dbo.mAgentIdentity mai
		WHERE mai.wAgentCodeIn = @pAgentCodeIn
			AND mai.wValue = 'Y'
			AND mai.wType IN ('LOW_CREDIT', 'CANCEL_CREDIT', 'SPECIAL_ACCT')

		-- 大額批額
		SELECT @sCreditAmt = SUM(ect.wCreditAmt * ISNULL(cp.wFxRate, 1))
		FROM #sAllCreditTran ect
		LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp
			ON ect.wCurrCode = cp.wCurr
		WHERE ect.wAgentCodeIn = @pAgentCodeIn
			AND ect.wStatus = 'O'

		IF (@sCreditAmt >= 20000000)
		BEGIN
			INSERT INTO #resultTable (wLabel)
			VALUES ('HIGH_DEPOSIT_CREDIT')
		END 

		-- 批額到期
		IF ( SELECT ma.wIsDirectCreditAcc FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn ) = 'Y'
		BEGIN
			IF(
				SELECT CASE WHEN (MAX(ect.wCreditExpiryDate) IS NULL) THEN DATEADD(DAY, 90, MAX(ect.wCurDateTime)) ELSE MAX(ect.wCreditExpiryDate) END
				FROM #sAllCreditTran ect
				WHERE ect.wAgentCodeIn = @pAgentCodeIn
					AND ect.wStatus = 'O'
				GROUP BY ect.wAgentCodeIn
			  ) <= dbo.fnUTC8Now()
			BEGIN
				INSERT INTO #resultTable (wLabel)
				VALUES ('CREDITEXPIRE')
			END
		END

		-- 額度屆滿
		INSERT INTO #AgentSummaryCreditData
		EXEC [spq].[GetAgentSummaryCredit_UpLvl_V3] @pAgentCodeIn,'N','A','HKD'


		;WITH cteCreditOver2 AS (
			SELECT wAgentCodeIn,
			CASE WHEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) < 0 THEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) ELSE 0 END AS POKERShareIOU, --POKER拎左幾多普通額
			CASE WHEN (0.9 * wCreditAmtForeign - wRealOutstanding_F) < 0 THEN(0.9 * wCreditAmtForeign - wRealOutstanding_F) ELSE 0 END AS FShareIOU,
			CASE WHEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) < 0 THEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) ELSE 0 END AS YShareIOU
			 FROM #AgentSummaryCreditData
			)

			INSERT INTO #resultTable (wLabel)
			SELECT 'CREDITOVER'
			FROM  #AgentSummaryCreditData ascd 
			INNER JOIN cteCreditOver2 cco2 ON cco2.wAgentCodeIn = ascd.wAgentCodeIn
			where 0.9 * (ascd.wCapitalAmt + ascd.wMthInterestAmt + ascd.wCreditAmt +ascd.wCreditCapitalAmt + ascd.wMasterCasinoCreditAmt + cco2.POKERShareIOU + cco2.FShareIOU + cco2.YShareIOU) - (ascd.wRealOutstanding_CAP + ascd.wRealOutstanding_IOU + ascd.wRealOutstanding_CIO + ascd.wOutstanding_CH) < 0
			--0.9 * 總信貸 - 已簽 < 0 -->overCredit

		--IF (SELECT (wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wPokerCreditAmt) -
		--		   (wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER)
		--	FROM #AgentSummaryCreditData) < 0
		--BEGIN 
		--		INSERT INTO #resultTable (wLabel)
		--		VALUES ('CREDITOVER')
		--END
	END
	ELSE IF (@pFunctionCd = 'CRMDASH_AGENTMEETUP') -- 8.客戶接觸/禮遇
	BEGIN
		-- MD 自定義的身份
		INSERT INTO #resultTable ( wLabel )
		SELECT mai.wType 
		FROM dbo.mAgentIdentity mai
		WHERE mai.wAgentCodeIn = @pAgentCodeIn
			AND mai.wValue = 'Y'
			AND mai.wType IN ('DONT_CONTACT', 'CONTACT_FAIL', 'CHG_LINE_SUSPEND')
	END
	ELSE IF (@pFunctionCd in ('CRMBAR_AGENTTYPE','AGENT_TOP_CRM_BAR')) -- CRM BAR - 類型
    BEGIN
	   --AGENT_SUMMARY_CRMBAR_AGENTTYPE
	   -- MD 自定義的身份
	   IF(@pFunctionCd ='CRMBAR_AGENTTYPE')
	   BEGIN
		   INSERT INTO #resultTable (wLabel)
		   SELECT mai.wType
		   FROM dbo.mAgentIdentity mai
		   WHERE mai.wAgentCodeIn = @pAgentCodeIn
				AND mai.wValue = 'Y'
				AND mai.wType IN ('BLACK_LIST', 'BOSS_SPECIAL', 'CELEBRITY',
									'CHG_LINE_SUSPEND','CONTACT_FAIL', 'DONT_CONTACT',
									'HIGHLY_VALUED', 'NORMAL',
									'RELATED_USE', 'SMALL_CREDIT', 'SPECIAL_ACCT',
									'STAR','EXP_BOSS_SPECIAL', 'CF_INACTIVE', 'CF_NON_STANDARD'								
									); -- 增加[消費特批]的lable 20171225

		   INSERT INTO #resultTable ( wLabel )
		   SELECT 'HEAD' FROM dbo.mAgentExt mae WHERE mae.wIsPatron = 'Y'and mae.wAgentCodeIn = @pAgentCodeIn;
		END
	   -- 大額 & 月息

	   ;WITH cteAgentBal AS
	   (
		  SELECT
			 ab.wAgentCodeIn,
			 wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
			 wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1))
		  FROM mAgentBal ab WITH (NOLOCK)
		  LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
		  INNER JOIN (SELECT wAgentCodeIn, wUpLvlAgentCodeIn FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn) AS aFil ON ab.wAgentCodeIn = aFil.wAgentCodeIn
																								  OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
		  GROUP BY ab.wAgentCodeIn
	   )
	   SELECT
		  @sDepositAmt = ISNULL(abUpLv.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0),
		  @sMthInterestAmt = ISNULL(ab.wMthInterestAmt, 0)
	   FROM dbo.mAgent ma
	   LEFT JOIN cteAgentBal ab ON ab.wAgentCodeIn = ma.wAgentCodeIn
	   LEFT JOIN cteAgentBal abUpLv ON abUpLv.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	   WHERE ma.wAgentCodeIn = @pAgentCodeIn;

	   IF (@sDepositAmt >= 10000000)
	   BEGIN
		  INSERT INTO #resultTable (wLabel) VALUES ('HIGHDEPOSIT');
	   END;

	   IF (@sMthInterestAmt > 0)
	   BEGIN
		  INSERT INTO #resultTable (wLabel) VALUES ('MONTHLYINT');
	   END;

	   -- 活躍 = A/不活躍 = I/停用戶口 = T
	   INSERT INTO #resultTable (wLabel)
	   SELECT 'AGENT_STATUS_A' FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wStatus = 'A';
	   INSERT INTO #resultTable (wLabel)
	   SELECT 'AGENT_STATUS_I' FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wStatus = 'I';
	   INSERT INTO #resultTable (wLabel)
	   SELECT 'AGENT_STATUS_T' FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wStatus = 'T';

	   -- 失聯戶口
	   WITH cteAllCreditControlContact AS (
			SELECT RowID, wAgentCodeIn, wSeq, wStatus, wRefNo FROM dbo.eCreditControlContact AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSeq, wStatus, wRefNo  FROM arch.vwCreditControlContact AS vct WITH (nolock)
		), cteAllCreditControlContactDtl AS (
			SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
			UNION ALL
			SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
		), cteLastSeq AS
		(
			SELECT
			wAgentCodeIn,
			wSeq = MAX(wSeq)
			FROM cteAllCreditControlContact
			WHERE wAgentCodeIn = @pAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = ''
			GROUP BY wAgentCodeIn
		),
		   cteLastContact AS
		(
			SELECT ccc.wAgentCodeIn, ccc.RowID FROM cteAllCreditControlContact ccc INNER JOIN cteLastSeq cls ON ccc.wSeq = cls.wSeq
		), cteAllCreditControlCase AS (
			SELECT RowID, wRefNo, wStatus FROM dbo.eCreditControlCase AS eccc WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wRefNo, wStatus FROM arch.vwCreditControlCase AS vccc WITH (nolock)
		)
	   INSERT INTO #resultTable (wLabel)
	   SELECT 'DISCONNECT'
	   FROM cteAllCreditControlContact ccc
	   INNER JOIN cteAllCreditControlCase cCase ON ccc.wRefNo = cCase.wRefNo
	   INNER JOIN cteAllCreditControlContactDtl cccd ON ccc.RowID = cccd.wContactRID
	   INNER JOIN cteLastContact lc ON ccc.RowID = lc.RowID
								AND ccc.wAgentCodeIn = lc.wAgentCodeIn
	   WHERE cCase.wStatus = 'A'
		    AND ccc.wStatus = 'A'
		    AND cccd.wLabel = 'DISCONNECT'
	   HAVING COUNT(1) > 0;
    END
	ELSE IF (@pFunctionCd = 'AGENT_SUMMARY') -- 1.身份
	BEGIN
	-- MD 自定義的身份
		INSERT INTO #resultTable(wLabel)
		SELECT mai.wType
		FROM dbo.mAgentIdentity mai
		WHERE mai.wAgentCodeIn = @pAgentCodeIn
			  AND mai.wValue = 'Y'
			  AND mai.wType IN ( 'BLACK_LIST', 'BOSS_SPECIAL', 'CELEBRITY', 'CHG_LINE_SUSPEND', 'CONTACT_FAIL', 'DONT_CONTACT',
								 'EXP_BOSS_SPECIAL', 'HIGHLY_VALUED', 'RELATED_USE', 'SMALL_CREDIT', 'STAR',
								 'ONLINE_GAMING_PLAYER', 'ONLINE_BUSINESS_BACKGROUND', 'SUSPIOUS_WITH_ROLLING',
								 'SUSPIOUS_WITHOUT_ROLLING'
							   );
	END;
	-----------------------------------------------------------------------------------------------------------
	/*
	IF @pFunctionCd = 'CRMDASH_AGENTINFO'
	BEGIN
		INSERT INTO #resultTable
		SELECT wAgentCodeIn,
			ll.wLabel,
			ll.wSeq,
			ll.wColorA,
			ll.wColorB,
			ll.wTitle,
			ll.wTextColor
		FROM mAgentIdentity mai
		INNER JOIN @LabelList ll
			ON ll.wLabel = mai.wType
		WHERE wValue = 'Y'
			AND wAgentCodeIn = @pAgentCodeIn

		INSERT INTO #resultTable
		SELECT ma.wAgentCodeIn,
			(
				CASE WHEN ma.wAccountType = 1 THEN 'ACCTYPE1' 
					 WHEN ma.wAccountType = 2 THEN 'ACCTYPE2' 
					 WHEN ma.wAccountType = 3 THEN 'ACCTYPE3' 
					 WHEN ma.wAccountType = 4 THEN 'ACCTYPE4' 
					 WHEN ma.wAccountType = 5 THEN 'ACCTYPE5' 
					 WHEN ma.wAccountType = 6 THEN 'ACCTYPE6' 
					 WHEN ma.wAccountType = 7 THEN 'ACCTYPE7' END
				),
			101,
			'red',
			'blue',
			(
				CASE WHEN ma.wAccountType = 1 THEN 'ACCTYPE1' 
					 WHEN ma.wAccountType = 2 THEN 'ACCTYPE2' 
					 WHEN ma.wAccountType = 3 THEN 'ACCTYPE3' 
					 WHEN ma.wAccountType = 4 THEN 'ACCTYPE4' 
					 WHEN ma.wAccountType = 5 THEN 'ACCTYPE5' 
					 WHEN ma.wAccountType = 6 THEN 'ACCTYPE6' 
					 WHEN ma.wAccountType = 7 THEN 'ACCTYPE7' END
				),
			'white'
		FROM mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
	END
	ELSE IF @pFunctionCd = 'CRMDASH_AGENTACHIEVE'
	BEGIN
			;

		WITH cteAgentBal
		AS (
			SELECT ab.wAgentCodeIn,
				wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
				wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)),
				wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1)),
				wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.
						wFxRate, 1))
			FROM mAgentBal ab WITH (NOLOCK)
			LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp
				ON ab.wCurrCode = cp.wCurr
			INNER JOIN (
				SELECT wAgentCodeIn,
					wUpLvlAgentCodeIn
				FROM mAgent
				WHERE wAgentCodeIn = @pAgentCodeIn
				) AS aFil
				ON ab.wAgentCodeIn = aFil.wAgentCodeIn
					OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
			GROUP BY ab.wAgentCodeIn
			)
		INSERT INTO #resultTable
		SELECT wAgentCodeIn,
			'HIGHDEPOSIT',
			102,
			'red',
			'blue',
			'HIGHDEPOSIT',
			'white'
		FROM cteAgentBal ca
		WHERE ISNULL(ca.wStoreCashChip, 0) + ISNULL(ca.wMthInterestAmt, 0) >= 10000000
	END
	ELSE IF @pFunctionCd = 'CRMDASH_AGENTCHECKIN'
	BEGIN
		DECLARE @AgentInOutPeriod TABLE (
			[wAgentCodeIn] VARCHAR(14),
			[wYear] VARCHAR(4),
			[wMonth] VARCHAR(2),
			[wInDateCount] INT,
			[wOutDateCount] INT,
			[wInCount] INT,
			[wOutCount] INT,
			[wCutOffDate] DATETIME2(7),
			[wUpdBy] BIGINT,
			[wUpdDt] DATETIME2(7)
			);
		DECLARE @pErrCode INT = 0,
			@pErrMsg NVARCHAR(200) = N'';

		INSERT INTO @AgentInOutPeriod
		EXEC util.CalAgentInOutPeriod @pAgentCodeIn,
			1000000000,
			@pErrCode,
			@pErrMsg;

		DECLARE @sNow DATE = dbo.fnUTC8Now();
		DECLARE @playerType NVARCHAR(30);

		SET @playerType = (
				SELECT CASE WHEN ISNULL(wAgentType, '') = '' THEN 'GAMBLERS' ELSE wAgentType END AS wType
				FROM mAgent
				WHERE wAgentCodeIn = @pAgentCodeIn
				);

		IF @playerType = 'AGENT'
		BEGIN
			-- 無入場紀錄
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					) = 0
			BEGIN
				INSERT INTO #resultTable (
					wAgentCodeIn,
					wLabel,
					wSeq,
					wColorA,
					wColorB,
					wTitle,
					wTextColor
					)
				VALUES (
					@pAgentCodeIn,
					'NOCHECKIN',
					120,
					'#d75c5c',
					'#d75c5c',
					N'無入場紀錄',
					'#FFFFFF'
					);
			END;
			ELSE
			-- 12個月無入場(不活躍) OR 僅一次入場
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					WHERE (wYear + wMonth) > FORMAT(DATEADD(MONTH, - 12, @sNow), 
							'yyyyMM')
					) = 0
			BEGIN
				INSERT INTO #resultTable (
					wAgentCodeIn,
					wLabel,
					wSeq,
					wColorA,
					wColorB,
					wTitle,
					wTextColor
					)
				VALUES (
					@pAgentCodeIn,
					'12MTHNOCHECKIN',
					120,
					'#d75c5c',
					'#d75c5c',
					N'12個月無入場(不活躍)',
					'#FFFFFF'
					);
			END;
			ELSE
			-- 僅一次入場
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					) = 1
			BEGIN
				INSERT INTO #resultTable (
					wAgentCodeIn,
					wLabel,
					wSeq,
					wColorA,
					wColorB,
					wTitle,
					wTextColor
					)
				VALUES (
					@pAgentCodeIn,
					'CHECKINONCE',
					120,
					'#e565a3',
					'#e565a3',
					N'僅一次入場',
					'#FFFFFF'
					);
			END;
			ELSE
			-- 6個月無入場(不活躍)
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					WHERE (wYear + wMonth) > FORMAT(DATEADD(MONTH, - 6, @sNow), 'yyyyMM'
						)
					) = 0
			BEGIN
				INSERT INTO #resultTable (
					wAgentCodeIn,
					wLabel,
					wSeq,
					wColorA,
					wColorB,
					wTitle,
					wTextColor
					)
				VALUES (
					@pAgentCodeIn,
					'NOACTIVIES6MOTH',
					120,
					'#e565a3',
					'#e565a3',
					N'6個月無入場(不活躍)',
					'#FFFFFF'
					);
			END;
			ELSE
			-- 3個月無入場
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					WHERE (wYear + wMonth) > FORMAT(DATEADD(MONTH, - 3, @sNow), 'yyyyMM'
						)
					) = 0
			BEGIN
				INSERT INTO #resultTable (
					wAgentCodeIn,
					wLabel,
					wSeq,
					wColorA,
					wColorB,
					wTitle,
					wTextColor
					)
				VALUES (
					@pAgentCodeIn,
					'3MTHNOCHECKIN',
					120,
					'#e5b855',
					'#e5b855',
					N'3個月無入場',
					'#FFFFFF'
					);
			END;
			ELSE
			-- 本月入場N次
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					WHERE (wYear + wMonth) = FORMAT(@sNow, 'yyyyMM')
					) > 0
			BEGIN
				DECLARE @sCnt INT;

				SELECT @sCnt = ISNULL(SUM(wInCount), 0)
				FROM @AgentInOutPeriod
				WHERE (wYear + wMonth) = FORMAT(@sNow, 'yyyyMM');

				INSERT INTO #resultTable (
					wAgentCodeIn,
					wLabel,
					wSeq,
					wColorA,
					wColorB,
					wTitle,
					wTextColor
					)
				VALUES (
					@pAgentCodeIn,
					'MONTHCHECKIN',
					120,
					'#FFFFFF',
					'#FFFFFF',
					N'本月入場' + CAST(@sCnt AS VARCHAR(30)) + N'次',
					'#54b65c'
					);
			END;
		END;
		ELSE IF @playerType = 'GAMBLERS'
		BEGIN
			DECLARE @sActivePeriodInDays NUMERIC = 0,
				@sAvgCheckinStayInDays NUMERIC = 0,
				@sLastPeriodInDays NUMERIC = 0,
				@sLastStayInDays NUMERIC = 0,
				@sLastOutDateTime DATETIME2,
				@sLastInDateTime DATETIME2;

			WITH cteAgentInOutPeriod
			AS (
				SELECT maiop.wAgentCodeIn,
					ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
					ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
					ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
					ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
				FROM dbo.mAgentInOutPeriod AS maiop
				WHERE maiop.wAgentCodeIn = @pAgentCodeIn
				GROUP BY maiop.wAgentCodeIn
				)
			SELECT @sActivePeriodInDays = CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END,
				@sAvgCheckinStayInDays = CASE WHEN iop.wInCount <> 0 THEN iop.wInDays / iop.wInCount ELSE 0 END
			FROM cteAgentInOutPeriod iop;

			-- 無入場記錄
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					) = 0
			BEGIN
				INSERT INTO #resultTable (
					wAgentCodeIn,
					wLabel,
					wSeq,
					wColorA,
					wColorB,
					wTitle,
					wTextColor
					)
				VALUES (
					@pAgentCodeIn,
					'NOCHECKIN',
					120,
					'#d75c5c',
					'#d75c5c',
					N'無入場記錄',
					'#FFFFFF'
					);
			END;
			ELSE
			-- 僅一次入場
			IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					) = 1
			BEGIN
				INSERT INTO #resultTable (
					wAgentCodeIn,
					wLabel,
					wSeq,
					wColorA,
					wColorB,
					wTitle,
					wTextColor
					)
				VALUES (
					@pAgentCodeIn,
					'CHECKINONCE',
					120,
					'#FFFFFF',
					'#FFFFFF',
					N'僅一次入場',
					'#e565a3'
					);
			END;
			ELSE
				-- 活躍於週期, 週期不活躍
			BEGIN
				IF EXISTS (
						SELECT 1
						FROM dbo.eRollTran AS ert
						WHERE ert.wAgentCodeIn = @pAgentCodeIn
							AND ert.wStatus = 'O'
							AND ISNULL(ert.wOutDateTime, '') = ''
						)
				BEGIN
					DECLARE @sLastCutOffDay DATE = (
							SELECT MAX(aiop.wCutOffDate)
							FROM @AgentInOutPeriod AS aiop
							);

					SELECT @sLastInDateTime = MIN(ert.wInDateTime)
					FROM dbo.eRollTran AS ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wStatus = 'O'
						AND ISNULL(ert.wOutDateTime, '') = ''
					GROUP BY ert.wAgentCodeIn;

					SELECT @sLastOutDateTime = MAX(ert.wOutDateTime)
					FROM dbo.eRollTran AS ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wStatus = 'C'
						AND ISNULL(ert.wOutDateTime, '') <> ''
						AND @sLastCutOffDay > DATEADD(DAY, 1, ert.wOutDateTime)
					GROUP BY ert.wAgentCodeIn;

					SELECT @sLastPeriodInDays = DATEDIFF(DAY, @sLastOutDateTime, @sLastCutOffDay) - 1;
						--SELECT @sLastPeriodInDays, @sLastOutDateTime, @sLastInDateTime, @sLastCutOffDay
				END;
				ELSE
				BEGIN
					SELECT @sLastOutDateTime = MAX(ert.wOutDateTime)
					FROM dbo.eRollTran AS ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wStatus = 'C'
						AND ISNULL(ert.wOutDateTime, '') <> ''
					GROUP BY ert.wAgentCodeIn;

					SELECT @sLastPeriodInDays = DATEDIFF(DAY, @sLastOutDateTime, @sNow);
				END;

				IF (@sLastPeriodInDays <= @sActivePeriodInDays)
				BEGIN
					INSERT INTO #resultTable (
						wAgentCodeIn,
						wLabel,
						wSeq,
						wColorA,
						wColorB,
						wTitle,
						wTextColor
						)
					VALUES (
						@pAgentCodeIn,
						'ACTIVEINPERIOD',
						120,
						'#FFFFFF',
						'#FFFFFF',
						N'活躍於週期',
						'#54b65c'
						);
				END;
				ELSE
				BEGIN
					INSERT INTO #resultTable (
						wAgentCodeIn,
						wLabel,
						wSeq,
						wColorA,
						wColorB,
						wTitle,
						wTextColor
						)
					VALUES (
						@pAgentCodeIn,
						'INACTIVEINPERIOD',
						120,
						'#FFFFFF',
						'#FFFFFF',
						N'週期不活躍',
						'#d75c5c'
						);
				END;
			END;
		END

		DECLARE @Rolling VARCHAR(1) = 'N'

		IF (
				SELECT count(1)
				FROM eRollTran
				WHERE wAgentCodeIn = @pAgentCodeIn
				) > 0
			SET @Rolling = 'Y'
		ELSE
			SET @Rolling = 'N'

		IF @Rolling = 'N'
		BEGIN
			IF (
					SELECT count(1)
					FROM eChipTran
					WHERE wAgentCodeIn = @pAgentCodeIn
					) > 0
				INSERT INTO #resultTable
				VALUES (
					@pAgentCodeIn,
					'TRANSFERUSE',
					125,
					'RED',
					'RED',
					N'轉賬交易用途',
					'WHITE'
					)
			ELSE
				INSERT INTO #resultTable
				VALUES (
					@pAgentCodeIn,
					'NOWORK',
					125,
					'RED',
					'RED',
					N'從未開工',
					'WHITE'
					)
		END
		ELSE IF @Rolling = 'Y'
		BEGIN
			IF (
					SELECT COUNT(1)
					FROM (
						SELECT count(1) b
						FROM eRollTran ert
						WHERE ert.wAgentCodeIn = @pAgentCodeIn
							AND ert.wDate BETWEEN DATEADD(MONTH, - 3, @sNow) AND @sNow
						GROUP BY LEFT(wDAte, 7)
						) a
					) = 1
				INSERT INTO #resultTable
				VALUES (
					@pAgentCodeIn,
					'SEASONACTIVE',
					125,
					'RED',
					'RED',
					N'季度活躍',
					'WHITE'
					)
			ELSE IF (
					SELECT COUNT(1)
					FROM (
						SELECT count(1) b
						FROM eRollTran ert
						WHERE ert.wAgentCodeIn = @pAgentCodeIn
							AND ert.wDate BETWEEN DATEADD(MONTH, - 6, @sNow) AND @sNow
						GROUP BY LEFT(wDAte, 7)
						) a
					) = 1
				INSERT INTO #resultTable
				VALUES (
					@pAgentCodeIn,
					'HALFYEARACTIVE',
					125,
					'RED',
					'RED',
					N'半年活躍',
					'WHITE'
					)
			ELSE IF (
					SELECT ISNULL(SUM(wInCount), 0) AS wCnt
					FROM @AgentInOutPeriod
					WHERE (wYear + wMonth) > FORMAT(DATEADD(MONTH, - 6, @sNow), 'yyyyMM'
						)
					) = 0
				AND (
					SELECT COUNT(1)
					FROM (
						SELECT count(1) b
						FROM eRollTran ert
						WHERE ert.wAgentCodeIn = @pAgentCodeIn
							AND ert.wDate BETWEEN DATEADD(MONTH, - 12, @sNow) AND DATEADD(MONTH, - 6, @sNow)
						GROUP BY LEFT(wDAte, 7)
						) a
					) > 0
				INSERT INTO #resultTable
				VALUES (
					@pAgentCodeIn,
					'YEARACTIVE',
					125,
					'RED',
					'RED',
					N'年活躍',
					'WHITE'
					)
		END

		IF (
				SELECT count(1)
				FROM eRollTran ert
				WHERE ert.wAgentCodeIn = @pAgentCodeIn
					AND ert.wDate BETWEEN DATEADD(MONTH, - 12, @sNow) AND @sNow
				) = 0
			AND (
				SELECT count(1)
				FROM eChipTran ect
				WHERE ect.wAgentCodeIn = @pAgentCodeIn
					AND ect.wCurDateTime BETWEEN DATEADD(MONTH, - 12, @sNow) AND @sNow
				) = 0
			INSERT INTO #resultTable
			VALUES (
				@pAgentCodeIn,
				'YEARNOTRAN',
				125,
				'RED',
				'RED',
				N'1年未交易',
				'WHITE'
				)

		IF (
				SELECT COUNT(1)
				FROM (
					SELECT count(1) b
					FROM eRollTran ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wDate BETWEEN DATEADD(MONTH, - 12, @sNow) AND @sNow
					GROUP BY LEFT(wDAte, 7)
					) a
				) = 12
			INSERT INTO #resultTable
			VALUES (
				@pAgentCodeIn,
				'LOYALTY',
				125,
				'RED',
				'RED',
				N'忠誠-A+B數',
				'WHITE'
				)

		DECLARE @odd CHAR(1) = 'N',
			@even CHAR(1) = 'N'

		IF (
				SELECT COUNT(1)
				FROM (
					SELECT COUNT(CASE WHEN MONTH(ert.wDate) % 2 = 1 THEN 1 ELSE 0 END) b
					FROM eRollTran ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wDate BETWEEN DATEADD(MONTH, - 12, @sNow) AND @sNow
					GROUP BY LEFT(wDAte, 7)
					) a
				) = 6
			SET @odd = 'Y'

		IF (
				SELECT COUNT(1)
				FROM (
					SELECT COUNT(CASE WHEN MONTH(ert.wDate) % 2 = 0 THEN 1 ELSE 0 END) b
					FROM eRollTran ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wDate BETWEEN DATEADD(MONTH, - 12, @sNow) AND @sNow
					GROUP BY LEFT(wDAte, 7)
					) a
				) = 6
			SET @even = 'Y'

		IF (
				@odd = 'Y'
				AND @even = 'N'
				)
			OR (
				@odd = 'N'
				AND @even = 'Y'
				)
		BEGIN
			INSERT INTO #resultTable
			VALUES (
				@pAgentCodeIn,
				'MTHINTERVAL',
				125,
				'RED',
				'RED',
				N'隔月活躍',
				'WHITE'
				)
		END
	END
	ELSE IF @pFunctionCd = 'CRMDASH_AGENTIOU'
	BEGIN
		DECLARE @CreditBlackList CHAR(1) = 'N',
			@StopM CHAR(1) = 'N'
		DECLARE @sSIOUCMinDateDiff INT,
			@sIOUCMinDateDiff INT;
		DECLARE @sDayPassed INT = 0

		SELECT @CreditBlackList = ISNULL(wCreditBlackList, 'N'),
			@StopM = ISNULL(wStopM, 'N')
		FROM mAgentExt
		WHERE wAgentCodeIn = @pAgentCodeIn

		IF @CreditBlackList = 'Y'
			INSERT INTO #resultTable
			SELECT @pAgentCodeIn,
				'BADDEBT',
				100,
				'red',
				'blue',
				'BADDEBT',
				'white'

		IF @CreditBlackList = 'N'
			AND @StopM = 'Y'
			INSERT INTO #resultTable
			SELECT @pAgentCodeIn,
				'STOPM',
				100,
				'red',
				'blue',
				'BADDEBT',
				'white'

		INSERT INTO #resultTable
		SELECT wAgentCodeIn,
			ll.wLabel,
			ll.wSeq,
			ll.wColorA,
			ll.wColorB,
			ll.wTitle,
			ll.wTextColor
		FROM mAgentIdentity mai
		INNER JOIN @LabelList ll
			ON ll.wLabel = mai.wType
		WHERE wValue = 'Y'
			AND wAgentCodeIn = @pAgentCodeIn

		SELECT @sSIOUCMinDateDiff = ISNULL(MIN(DATEDIFF(DAY, esit.wCurDateTime, @sNow)), 9999)
		FROM dbo.eSpecialIOUTran AS esit
		WHERE RIGHT(esit.wTranType, 1) = 'R'
			AND esit.wLastSettleDate IS NOT NULL
			AND ISNULL(esit.wIsVoid, 'N') = 'N'
			AND esit.wReturnType = 'C'
			AND esit.wAgentCodeIn = @pAgentCodeIn

		SELECT @sIOUCMinDateDiff = ISNULL(MIN(DATEDIFF(DAY, eit.wCurDateTime, @sNow)), 9999)
		FROM dbo.eIOUTran AS eit
		WHERE RIGHT(eit.wTranType, 1) = 'R'
			AND eit.wLastSettleDate IS NOT NULL
			AND ISNULL(eit.wIsVoid, 'N') = 'N'
			AND eit.wReturnType = 'C'
			AND eit.wAgentCodeIn = @pAgentCodeIn

		--最後回數日期
		DECLARE @sMinDateDiff INT = CASE WHEN @sSIOUCMinDateDiff > @sIOUCMinDateDiff THEN @sIOUCMinDateDiff ELSE 
					@sSIOUCMinDateDiff END

		IF (
				@sMinDateDiff > 60
				AND @sDayPassed >= 60
				)
		BEGIN
			INSERT INTO #resultTable
			SELECT @pAgentCodeIn,
				'60NORETURN',
				100,
				'red',
				'blue',
				'60NORETURN',
				'white'
		END
	END
	ELSE IF @pFunctionCd = 'CRMDASH_AGENTCREDIT'
	BEGIN
		INSERT INTO #resultTable
		SELECT wAgentCodeIn,
			ll.wLabel,
			ll.wSeq,
			ll.wColorA,
			ll.wColorB,
			ll.wTitle,
			ll.wTextColor
		FROM mAgentIdentity mai
		INNER JOIN @LabelList ll
			ON ll.wLabel = mai.wType
		WHERE wValue = 'Y'
			AND wAgentCodeIn = @pAgentCodeIn

		DECLARE @sCreditExpire VARCHAR(1) = '';
		DECLARE @sExpiryDay INT;

		SELECT @sExpiryDay = CAST(wValue AS INT)
		FROM dbo.mSysTable
		WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY'
			AND wType = 'SYS';

		SELECT TOP 1 @sCreditExpire = CASE WHEN DATEDIFF(DAY, ISNULL(ec.wCreditExpiryDate, DATEADD(DAY, 
								@sExpiryDay, ec.wCurDateTime)), CONVERT(DATE, dbo.fnUTC8Now())) > 0 THEN 'Y' 
				ELSE 'N' END
		FROM dbo.eCreditTran ec
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = ec.wAgentCodeIn
		WHERE ec.wAgentCodeIn = @pAgentCodeIn
			AND ec.wStatus = 'O'
			AND ISNULL(ma.wIsDirectCreditAcc, 'N') = 'Y'
		ORDER BY wCurDateTime DESC;

		IF (@sCreditExpire = 'Y')
		BEGIN
			INSERT INTO #resultTable
			SELECT @pAgentCodeIn,
				'CREDITEXPIRE',
				'104',
				'#E51400',
				'#D61300',
				'CREDITEXPIRE',
				'White';
		END

		INSERT INTO #AgentSummaryCreditData
		EXEC [spq].[GetAgentSummaryCredit_UpLvl_V2] @pAgentCodeIn,
			'N'

		IF (
				SELECT (
						wRealOutstanding_CAP + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + 
						wRealOutstanding_F + wRealOutstanding_Y
						) -- wRealOutstanding_Sum 已簽
					/ CASE WHEN (
								wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + 
								wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow
								) = 0 THEN 1 ELSE (
								wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + 
								wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow
								) END -- wCredit_Sum 總信貸
				FROM #AgentSummaryCreditData
				) > 0.9
		BEGIN
			INSERT INTO #resultTable
			SELECT @pAgentCodeIn,
				'CREDITOVER',
				'130',
				'IndianRed',
				'IndianRed',
				'CREDITOVER',
				'White';
		END;

		WITH cteLastSeq
		AS (
			SELECT wAgentCodeIn,
				wSeq = MAX(wSeq)
			FROM eCreditControlContact
			WHERE wAgentCodeIn = @pAgentCodeIn
				OR ISNULL(@pAgentCodeIn, '') = ''
			GROUP BY wAgentCodeIn
			)
		SELECT ccc.wAgentCodeIn,
			ccc.RowID
		INTO #sLastContact
		FROM eCreditControlContact ccc
		INNER JOIN cteLastSeq cls
			ON ccc.wSeq = cls.wSeq

		INSERT INTO #resultTable
		SELECT ccc.wAgentCodeIn,
			'NORESPONSE',
			130,
			'IndianRed',
			'IndianRed',
			'NORESPONSE',
			'White'
		FROM eCreditControlContact ccc
		INNER JOIN #sLastContact lc
			ON ccc.RowID = lc.RowID
				AND ccc.wAgentCodeIn = lc.wAgentCodeIn
		WHERE ccc.wStatus = 'A'
			AND ISNULL(ccc.wSolution, '') = ''
	END
	ELSE IF @pFunctionCd = 'CRMDASH_AGENTMEETUP'
	BEGIN
		INSERT INTO #resultTable
		SELECT wAgentCodeIn,
			ll.wLabel,
			ll.wSeq,
			ll.wColorA,
			ll.wColorB,
			ll.wTitle,
			ll.wTextColor
		FROM mAgentIdentity mai
		INNER JOIN @LabelList ll
			ON ll.wLabel = mai.wType
		WHERE wValue = 'Y'
			AND wAgentCodeIn = @pAgentCodeIn
	END
	ELSE IF @pFunctionCd = 'CRMDASH_AGENTCREDIT'
	BEGIN
		INSERT INTO #resultTable
		SELECT wAgentCodeIn,
			ll.wLabel,
			ll.wSeq,
			ll.wColorA,
			ll.wColorB,
			ll.wTitle,
			ll.wTextColor
		FROM mAgentIdentity mai
		INNER JOIN @LabelList ll
			ON ll.wLabel = mai.wType
		WHERE wValue = 'Y'
			AND wAgentCodeIn = @pAgentCodeIn
	END

	--Convert Lang
	UPDATE rt
	SET rt.wTitle = mlp.wTitle
	FROM #resultTable rt
	INNER JOIN mLookup mlp
		ON rt.wLabel = mlp.wCode
	WHERE mlp.wType IN ('CCCONTACTLABEL', 'AGENTLABEL', 'AG_ID_DEVELOP')

	*/

	SELECT rt.wLabel ,
           ll.wSeq ,
           ll.wColorA ,
           ll.wColorB ,
           CASE WHEN rt.wLabel = 'MONTH_CHECKIN_CNT' THEN REPLACE(ll.wTitle, '{0}', @sInCnt) ELSE ll.wTitle END AS wTitle,
           ll.wTextColor
	FROM #resultTable rt
	INNER JOIN @LabelList ll
		ON ll.wLabel = rt.wLabel
		ORDER BY case when rt.wLabel = 'HIGHLY_VALUED' then 1
              when rt.wLabel = 'BOSS_SPECIAL' then 2
              when rt.wLabel = 'STAR' then 3
              when rt.wLabel = 'EXP_BOSS_SPECIAL' then 4
			  when rt.wLabel = 'CELEBRITY' then 5
			  WHEN rt.wLabel = 'BLACK_LIST' then 6            
			  WHEN rt.wLabel = 'SMALL_CREDIT' then 7
			  WHEN rt.wLabel = 'RELATED_USE' then 8
			  WHEN rt.wLabel = 'CHG_LINE_SUSPEND' then 9
			  WHEN rt.wLabel = 'DONT_CONTACT' then 10
			  WHEN rt.wLabel = 'CONTACT_FAIL' then 11
              else 12
         end asc

	IF OBJECT_ID('tempdb..#resultTable') IS NOT NULL
		DROP TABLE #resultTable

	IF object_id('tempdb..#AgentSummaryCreditData') IS NOT NULL
		DROP TABLE #AgentSummaryCreditData

	IF object_id('tempdb..#tmpDownLineAgent') IS NOT NULL
		DROP TABLE #tmpDownLineAgent

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran

	IF OBJECT_ID('tempdb..#sAllChipTran') IS NOT NULL
		DROP TABLE #sAllChipTran;

	IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
		DROP TABLE #sAllCreditTran;

     IF OBJECT_ID('tempdb..#sInCnt') IS NOT NULL
		DROP TABLE #sInCnt

     IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl

     IF OBJECT_ID('tempdb..#sRollTranCntLst') IS NOT NULL
		DROP TABLE #sRollTranCntLst
END











GO
