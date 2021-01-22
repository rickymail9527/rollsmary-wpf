----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSCustWinLoss] (
/*場面開場, 離場SMS*/
	/*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
	@pRowID AS BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;
	--SET FMTONLY OFF;
	/*
	DECLARE @sRtn TABLE(
	RowID bigint,
		wAgentCode NVARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wAgentName NVARCHAR(30),
		wAgentWrittenLang VARCHAR(50),
		wUpAgentCode_Display NVARCHAR(30),
		wUpAgentName NVARCHAR(30),
		wAgentStaffName NVARCHAR(50),
		wCustName NVARCHAR(30),
		wRollCount INT,
		wBPlayRefNo varchar(15),
		wBPlayAgentPortionStr NVARCHAR(300),
		wThisMthRolling NUMERIC(22, 4),
		wCredit NUMERIC(18, 4),
		wOutStanding NUMERIC(18, 4),
		wIsShare VARCHAR(1),
		wIsHighDeposit VARCHAR(1),
		wIsShareMth VARCHAR(1),
		wAccountType VARCHAR(15),
		wAgentType NVARCHAR(50),
		wLevelType NVARCHAR(15),
		wAppliedBy NVARCHAR(50),
		wIsCageFirst VARCHAR(1),
		wIsGrpFirst VARCHAR(1),
		wThisMonthCageCount INT,
		wThisMonthGrpCount INT,
		wCapital NUMERIC(18, 4),
		wCapitalRemark NVARCHAR(200),
		wLeaveRemark NVARCHAR(200),
		wCurrCode varchar(3),
		wCustWinLoss NUMERIC(18,4),
		wStatus VARCHAR(5),
		wOperateType VARCHAR(5),
		wUpdDt datetime2(7),
		wStartTime DATETIME2(7),
		wEndTime DATETIME2(7),
        wRealEndTime DATETIME2(7),
		wWinLoss NUMERIC(18, 4),
		wRolling NUMERIC(18, 4),
		wDailyClientCount INT,
		wDailyTtlClientCount INT,
		wTtlAgentCount INT,
		wVIPCount INT,
		wVVIPCount INT,
		wShareCount INT,
		wOtherCount INT,
		wDaysAfterLastCheckIn INT,
		-- ADD 'INTERNAL' For WCF, IF "[INTERNAL]" exist, this is internal sms using Staff API Flow (but now this must be Internal SMS
		wCompStaffTel VARCHAR(500),
		wUpdByCName NVARCHAR(30),
		wUsrID VARCHAR(15),
		wCompCName NVARCHAR(30),
		wCompEName NVARCHAR(40),
		wCageCName NVARCHAR(30),
		wCageEName NVARCHAR(40),
		wPlayType VARCHAR(10),
        wShowType	VARCHAR(10),
        wCapitalIOU		NUMERIC(18, 4),
        wBPlayDtlRowID		BIGINT,
		wPotentialSMS CHAR(1),
		wIsShareGame char(1),
		wIsGambleTableUp char(1),
		wGambleTableUpAmt numeric(18,4),
		wSMSRemark nvarchar(200),
		wShowSMSRemark char(1),
		wDaysAfterAgentCreated INT,
		wLikeRemark NVARCHAR(200),
		wCustAgentType NVARCHAR(30),
		wCustRemark NVARCHAR(200)
	)
	SELECT * FROM @sRtn sr 
	return;
	--*/
	DECLARE @sCustWinLossBatchNo VARCHAR(14),
		@sRollTranNo varchar(14),
		@sRollTranRID bigint,
		@sAgentCodeIn varchar(14),
		@sAgentCode NVARCHAR(20),
		@sAgentCode_Display NVARCHAR(30),
		@sAgentLevel INT,
		@sAgentName NVARCHAR(30),
		@sUpAgentCode_Display NVARCHAR(30) = '',
		@sUpAgentName NVARCHAR(30) = '',
		@sAgentStaffName NVARCHAR(50),
		@sCustName NVARCHAR(30),
		@sRollCount INT,
		@sThisMthRolling NUMERIC(22, 4) = 0,
		@sCredit NUMERIC(18, 4) = 0,
		@sOutStanding NUMERIC(18, 4) = 0,
		@sIsShare VARCHAR(1) = 'N',
		@sIsHighDeposit VARCHAR(1) = 'N',
		@sIsShareMth VARCHAR(1) = 'N',
		@sAccountType VARCHAR(15),
		@sAgentType NVARCHAR(50),
		@sAppliedBy NVARCHAR(50),
		@sLevelType NVARCHAR(15),
		@sIsCageFirst VARCHAR(1),
		@sIsGrpFirst VARCHAR(1),
		@sCapital NUMERIC(18, 4),
		@sStartTime DATETIME2(7),
		@sEndTime DATETIME2(7),
		@sDate DATETIME,
		@sStatus VARCHAR(5),
		@sOperateType VARCHAR(5) = '',
		@sWinLoss NUMERIC(18, 4),
		@sRolling NUMERIC(18, 4),
		@sDailyClientCount INT,
		@sDailyTtlClientCount INT,
		@sVVIPCount INT,
		@sVIPCount INT,
		@sShareCount INT,
		@sOtherCount INT,
		@sThisMonthCageCount INT = 0,
		@sThisMonthGrpCount INT = 0,
		@sCompNo INT,
		@sCageCodeIn varchar(14),
		@sLocationGrp varchar(15),
		@sTtlAgentCount INT,
		@sDaysAfterLastCheckIn INT,
		@sYearMth varchar(6),
		@sCompStaffTel VARCHAR(500),
		@sAgentLineGrp nvarchar(10),
		@sAgentHasOverSea INT,
		@sCashCapital NUMERIC(18, 4),
		@sMarketingTel VARCHAR(4000),
		@sOverseaTeamTel VARCHAR(4000),
		@sDevelopmentTel VARCHAR(4000),
		@sUpdtBy BIGINT,
		@sUpdCName NVARCHAR(30),
		@sUsrID VARCHAR(15),
		@sCurrCode varchar(3),
		@sBPlayRefNo varchar(15) = '',
		@sBPlayRowID AS BIGINT,
		@sBPlayDtlRowID AS BIGINT,
		@sAgentPortionStr NVARCHAR(300) = '',
		@sAgentWrittenLang VARCHAR(50) = '',
		@sCompCName NVARCHAR(30),
		@sCompEName NVARCHAR(40),
		@sCageCName NVARCHAR(30),
		@sCageEName NVARCHAR(40),
		@sPlayType				VARCHAR(10),
		@sCapitalRemark nvarchar(200),
		@sLeaveRemark nvarchar(200),
        @sShowType	VARCHAR(10),
        @sCapitalIOU		NUMERIC(18, 4),
		@sRelateCustWLTranRID bigint,
		@sPotentialSMS char(1),
		@sIsShareGame char(1),
		@sIsGambleTableUp char(1),
		@sGambleTableUpAmt numeric(18,4),
		@sSMSRemark nvarchar(200),
		@sShowSMSRemark char(1),
		@sDaysAfterAgentCreated INT,
		@sLikeRemark NVARCHAR(200),
		@sCustAgentType NVARCHAR(30),
		@sCustRemark NVARCHAR(200)
	-- 各部門電話
	--SELECT @sMarketingTel = wValue FROM mSysTable WHERE wItemCode='STAFF_CASHROLLSMS';
	-- Temp Use    
	--SET @sMarketingTel = '+853-63007733,+853-62310033,+853-62243222,+853-62801988,+853-62339821,+853-62255222,+853-66368800,+853-66183800';
	--SET @sMarketingTel = '+853-63356338';
	SELECT @sMarketingTel = wValue
	FROM mSysTable WITH (NOLOCK)
	WHERE wItemCode = 'MARKETING_STAFF_SMS';

	SELECT @sOverseaTeamTel = wValue
	FROM mSysTable WITH (NOLOCK)
	WHERE wItemCode = 'OVERSEA_STAFF_SMS';

	--SET @sOverseaTeamTel = '+853-63002080,+853-63369933,+853-63382200,+853-63182299,+853-63006600,+853-63802266,+853-63383366,+853-66199366,+853-63216600,+853-63982299,+853-66169933,+853-63822266,+853-62528686,+853-62782299,+853-63101199,+853-63837711,+853-66935566,+853-62219922,+853-62271100,+853-66199066';
	SET @sDevelopmentTel = '';

	CREATE TABLE #TempList (
		wAgentCode NVARCHAR(20),
		wGroupNo NVARCHAR(15),
		wAgentNo NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wAgentEName NVARCHAR(30),
		wIsShareGrp NVARCHAR(20),
		wSmsSingleRoom VARCHAR(1),
		wLineGrp nvarchar(10),
		wAgentCodeIn varchar(14),
		wGroupType VARCHAR(2),
		wAgentLevel INT,
		wAgentCode_Display NVARCHAR(30),
		wRollSMSUnderAgent char(1),
		wWrittenLang NVARCHAR(20),
		wCurrCode varchar(3),
		wLocationGrp varchar(15),
		wLocationCName NVARCHAR(30),
		wLocationEName NVARCHAR(30),
		wIOUType VARCHAR(10),
		wType VARCHAR(10),
		wIOUPenalty NUMERIC(18, 4),
		wIOULocalOutstandingSole NUMERIC(18, 4),
		wIOULocalOutstandingSoleLine NUMERIC(18, 4),
		wIOULocalOutstandingAgent NUMERIC(18, 4),
		wIOUGlobalOutstandingHKDSole NUMERIC(18, 4),
		wIOUMacauOutstandingHKDSole NUMERIC(18, 4),
		wIOUMacauOutstandingHKDSoleLine NUMERIC(18, 4),
		wIOUMacauOutstandingHKDAgent NUMERIC(18, 4),
		wIOUForeignOutstandingHKDSole NUMERIC(18, 4),
		wIOUForeignOutstandingHKDSoleLine NUMERIC(18, 4),
		wIOUForeignOutstandingHKDAgent NUMERIC(18, 4),
		wIOULocalOutstanding NUMERIC(18, 4),
		wIOUGlobalOutstandingHKD NUMERIC(18, 4),
		wIOUMacauOutstandingHKD NUMERIC(18, 4),
		wIOUForeignOutstandingHKD NUMERIC(18, 4),
		wIOULocalOutstandingCashSole NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDSole NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDSoleLine NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDAgent NUMERIC(18, 4),
		wIOULocalOutstandingCash NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKD NUMERIC(18, 4),
		wSIOULocalOutstandingYellowSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDSoleLine NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDAgent NUMERIC(18, 4),
		wSIOULocalOutstandingYellow NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKD NUMERIC(18, 4),
		wSIOULocalOutstandingForeignSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDSoleLine NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDAgent NUMERIC(18, 4),
		wSIOULocalOutstandingForeign NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKD NUMERIC(18, 4),
		wFreezeAmtSole NUMERIC(18, 4),
		wFreezeGlobalAmtSole NUMERIC(18, 4),
		wFreezeAmtHKDSole NUMERIC(18, 4),
		wFreezeGlobalAmtHKDSole NUMERIC(18, 4),
		wFreezeAmt NUMERIC(18, 4),
		wFreezeGlobalAmt NUMERIC(18, 4),
		wFreezeAmtHKD NUMERIC(18, 4),
		wFreezeGlobalAmtHKD NUMERIC(18, 4),
		wFreezeAmtAgent NUMERIC(18, 4),
		wFreezeGlobalAmtAgent NUMERIC(18, 4),
		wFreezeAmtHKDAgent NUMERIC(18, 4),
		wFreezeGlobalAmtHKDAgent NUMERIC(18, 4),
		wFreezeAmtSoleLine NUMERIC(18, 4),
		wFreezeGlobalAmtSoleLine NUMERIC(18, 4),
		wFreezeAmtHKDSoleLine NUMERIC(18, 4),
		wFreezeGlobalAmtHKDSoleLine NUMERIC(18, 4),
		wIOULocalOutstandingSoleStr NVARCHAR(500),
		wIOULocalOutstandingAgentStr NVARCHAR(500),
		wIOULocalOutstandingStr NVARCHAR(500),
		wBPlayRefNo varchar(15),
		wBPlayAgentPortionStr NVARCHAR(300),
		wBPlayCompAgentPortionStr NVARCHAR(300),
		wBPlayIsSecretPlay CHAR(1),
		wRemark NVARCHAR(500),
		wBPlayRatio numeric(18,4)
		)

	CREATE TABLE #sBPlayShareTelList (
		rowID BIGINT,
		wBPlayTranRID BIGINT,
		wAgentCName NVARCHAR(50),
		wType VARCHAR(5), -- A-Agent, U-Upper Agent, S is Share (佔成)
		wAgentCodeIn varchar(14),
		wShareCName NVARCHAR(50),
		wTelSMS NVARCHAR(1000),
		wIsSMSShowAllRatio VARCHAR(1),
		wIsSMSShowAgent VARCHAR(1),
		wIsManagement VARCHAR(1),
		wAgentPortionStr NVARCHAR(100),
		wBPlayAgent NVARCHAR(100),
		wCustomerCName NVARCHAR(30)
		)

	-----------------------------
	SELECT @sRollTranNo = cwt.wRollTranNo,
		@sCustName = mc.wCustCName,
		@sStartTime = cwt.wRealStartTime,
		@sEndTime = cwt.wRealEndTime,
		@sStatus = cwt.wStatus,
		@sRolling = cwt.wRollingAmt,
		@sCompNo = cwt.wCompNo,
		@sCompCName = c.wCName,
		@sCompEName = c.wEName,
		@sCageCodeIn = cg.wCageCodeIn,
		@sCageCName = cg.wCName,
		@sCageEName = cg.wEName,
		@sCustWinLossBatchNo = cwt.wBatchNo,
		@sOperateType = ISNULL(cwt.wOperateType, ''),
		@sCompStaffTel = c.wSmsStaff,
		@sLocationGrp = c.wLocationGrp,
		@sUpdtBy = cwt.wUpdBy,
		@sCurrCode = cwt.wCurrCode,
	  	@sPlayType	= cwt.wPlayType,
		@sCapitalRemark = cwt.wCapitalRemark,
		@sLeaveRemark = cwt.wLeaveRemark,
		@sRelateCustWLTranRID = (CASE WHEN ISNULL(cwt.wRelateCustWLTranRID, 0)= 0 THEN cwt.RowID ELSE cwt.wRelateCustWLTranRID END),
		@sPotentialSMS = cwt.wPotentialSMS,
		@sIsShareGame = cwt.wIsShareGame,
		@sIsGambleTableUp = cwt.wIsGambleTableUp,
		@sGambleTableUpAmt = cwt.wGambleTableUpAmt,
		@sCustAgentType = cwt.wAgentType,
		@sLikeRemark = cwt.wLikeRemark,
		@sCustRemark = cwt.wCustRemark,
		@sSMSRemark = cwt.wSMSRemark,
		@sShowSMSRemark = cwt.wShowSMSRemark
	FROM eCustWinLossTran cwt WITH (NOLOCK)
	LEFT JOIN mCompany c WITH (NOLOCK)
		ON cwt.wCompNo = c.wCompNo
	LEFT JOIn mCage cg WITH (NOLOCK)
		ON cwt.wCageCodeIn = cg.wCageCodeIn
	LEFT JOIN mCustomer mc
		ON mc.RowID = cwt.wCustomerRid
	WHERE cwt.RowID = @pRowID

	-- GET BPlayRefNo And Get 佔成數
	SELECT TOP 1 @sRollTranRID = ert.RowID , @sBPlayRefNo = ISNULL(ert.wRefNoBPlay, '')
	FROM dbo.eRollTran ert 
	WHERE ert.wTranNo = @sRollTranNo

	--PRINT @sBPlayRefNo
	IF (@sBPlayRefNo != '')
	BEGIN
		SELECT @sBPlayRowID = RowID
		FROM dbo.eBPlayTran ebt WITH (NOLOCK)
		WHERE ebt.wRefNo = @sBPlayRefNo

		SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID, - 1)
		FROM dbo.eBPlayTranDtl ebtd WITH (NOLOCK)
		WHERE ebtd.wBPlayTranRID = @sBPlayRowID
			AND (
				ebtd.wStatusPlace != '1'
				AND ebtd.wStatusPlace != '9'
				)
		ORDER BY ebtd.wSeqNo DESC

		IF (@sBPlayDtlRowID != - 1)
		BEGIN
			INSERT INTO #sBPlayShareTelList
			EXEC spq.GetSMSBPlayShareTelLst @sBPlayDtlRowID;

			SELECT @sAgentPortionStr = wAgentPortionStr
			FROM #sBPlayShareTelList WITH (NOLOCK)
			WHERE rowID = - 1
		END
	END

	-- 要加埋轉更前的上下數
	SELECT @sWinLoss = SUM(wWinLoss)
	FROM eCustWinLossTran cwt WITH (NOLOCK)
	WHERE wRollTranNo = @sRollTranNo
	AND (RowID = @sRelateCustWLTranRID OR wRelateCustWLTranRID = @sRelateCustWLTranRID)

	-- If need this customer winloss
	-- wBatchNo = @sCustWinLossBatchNo
	SELECT @sDate = wDate
	FROM ePlaceShift WITH (NOLOCK)
	WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn
		AND wComplete = 0

	SELECT @sYearMth = wYear + wMonth
	FROM mSettlePeriod WITH (NOLOCK)
	WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn
		AND (CONVERT(DATE, @sStartTime) BETWEEN wStartDateTime AND wEndDateTime)

	-- 在場戶口人數
	SELECT @sTtlAgentCount = COUNT(DISTINCT wAgentCodeIn)
	FROM eRollTran rt WITH (NOLOCK)
	WHERE rt.wCompNo = @sCompNo AND rt.wCageCodeIn = @sCageCodeIn
		AND NOT (
			rt.wStatus = 'C'
			AND rt.wStatus_Place = 'C'
			)
		AND ISNULL(rt.wShowType, '') IN ('', 'BX')

	-- 集團首次, 本館首次, 本金, 轉碼
	SELECT @sAgentCodeIn = r.wAgentCodeIn,
		@sAgentStaffName = r.wAgentStaffName,
		@sIsCageFirst = r.wIsCageFirst,
		@sIsGrpFirst = r.wIsGrpFirst,
		@sCapital = r.wRollingKey,
		@sRolling = CASE WHEN @sRolling <> 0 THEN @sRolling ELSE r.wRolling * ISNULL(ccp.wFxRate,1) END,
        @sShowType = ISNULL(r.wShowType, '')
	FROM eRollTran r WITH (NOLOCK)
	LEFT JOIN mChipCurrencyPeriod ccp
	ON r.wCurrCode = ccp.wToCurrCode AND r.wChipCode = ccp.wChipCode
	WHERE r.RowID = @sRollTranRID

	--AND 
	--	ISNULL(wShowType,'') in ('','BX')
	-- 戶口的LineGrp & 現金加彩 (for 巿場部)
	SELECT @sAgentLineGrp = wLineGrp
	FROM mAgent WITH (NOLOCK)
	WHERE wAgentCodeIn = @sAgentCodeIn

	SELECT 
    	@sCashCapital = SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END),
        @sCapitalIOU = SUM(CASE WHEN rtdr.wRollTypeCode != 'C' THEN rtdr.wRollRatio ELSE 0 END)
	FROM eROllTranDtl rtd WITH (NOLOCK)
	INNER JOIN eRollTranDtlRatio rtdr WITH (NOLOCK)
		ON rtd.RowID = rtdr.wReferRID
	WHERE rtd.wTranNo = @sRollTranNo
		AND rtd.wSetType = 'KEY'

	-- 戶口距上次入場天數
	IF @sIsGrpFirst != 'Y'
	BEGIN
		SELECT TOP 1 @sDaysAfterLastCheckIn = DATEDIFF(DAY, rt.wInDateTime, @sStartTime)
		FROM eRollTran rt WITH (NOLOCK)
		WHERE rt.wAgentCodeIn = @sAgentCodeIn
			AND rt.RowID != @sRollTranRID
			AND wInDateTime <= @sStartTime
		--AND 
		--	ISNULL(rt.wShowType,'') in ('','BX')
		ORDER BY wInDateTime DESC
	END

	-- 本月轉碼場數, 本月轉碼數
	SELECT @sRollCount = COUNT(DISTINCT wTranNo),
		@sThisMthRolling = SUM(wRolling * wFxRate)
	FROM eRollTran WITH (NOLOCK)
	WHERE wAgentCodeIn = @sAgentCodeIn
		AND wPeriodCodeIn LIKE '%' + @sYearMth + '%'

	-- 本月轉碼場數, 本月轉碼數
	SELECT @sThisMonthCageCount = SUM(CASE WHEN wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn THEN 1 ELSE 0 END),
		@sThisMonthGrpCount = COUNT(*)
	FROM eRollTran WITH (NOLOCK)
	WHERE wAgentCodeIn = @sAgentCodeIn
		AND wPeriodCodeIn LIKE '%' + @sYearMth + '%'

	--AND 
	--	ISNULL(wShowType,'') in ('','BX')
	SELECT @sDailyClientCount = SUM(CASE WHEN cwt.wStatus = 'O'
					AND cwt.wCompNo = @sCompNo AND cwt.wCageCodeIn = @sCageCodeIn THEN 1 ELSE 0 END),
		@sDailyTtlClientCount = SUM(CASE WHEN cwt.wCompNo = @sCompNo AND cwt.wCageCodeIn = @sCageCodeIn THEN 1 ELSE 0 END)
	FROM eCustWinLossTran cwt WITH (NOLOCK)
	WHERE cwt.wDate = @sDate
		--VIP,VVIP 股東人數
		;

	WITH cteAgent
	AS (
		SELECT DISTINCT wAgentCodeIn
		FROM eRollTran rt WITH (NOLOCK)
		WHERE rt.wCompNo = @sCompNo AND rt.wCageCodeIn = @sCageCodeIn
			AND NOT (
				rt.wStatus = 'C'
				AND rt.wStatus_Place = 'C'
				)
			--AND 
			--	ISNULL(rt.wShowType,'') in ('','BX')
		),
	cteAgentCredit
	AS (
		SELECT wShareCount = SUM(CASE WHEN ISNULL(wCapitalAmt, 0) > 0 THEN 1 ELSE 0 END)
		FROM vwAgentCredit ac WITH (NOLOCK)
		INNER JOIN cteAgent a
			ON ac.wAgentCodeIn = a.wAgentCodeIn
		WHERE wStatus = 'O'
		)
	SELECT @sVIPCount = SUM(CASE WHEN wAccountType = 'VIP' THEN 1 ELSE 0 END),
		@sVVIPCount = SUM(CASE WHEN wAccountType = 'VVIP' THEN 1 ELSE 0 END),
		@sShareCount = (
			SELECT wShareCount
			FROM cteAgentCredit
			)
	FROM cteAgent ca
	INNER JOIN mAgent ma
		ON ca.wAgentCodeIn = ma.wAgentCodeIn
			--其他人數
			;

	WITH cteAgent
	AS (
		SELECT DISTINCT wAgentCodeIn
		FROM eRollTran rt WITH (NOLOCK)
		WHERE rt.wCompNo = @sCompNo AND rt.wCageCodeIn = @sCageCodeIn
			AND NOT (
				rt.wStatus = 'C'
				AND rt.wStatus_Place = 'C'
				)
			--AND 
			--	ISNULL(rt.wShowType,'') in ('','BX')
		),
	cteAgentNotCredit
	AS (
		SELECT a.wAgentCodeIn
		FROM cteAgent a
		LEFT JOIN vwAgentCredit ac WITH (NOLOCK)
			ON ac.wAgentCodeIn = a.wAgentCodeIn
				AND ac.wStatus = 'O'
				AND ISNULL(ac.wCapitalAmt, 0) > 0
		WHERE ac.wAgentCodeIn IS NULL
		)
	SELECT @sOtherCount = COUNT(*)
	FROM cteAgentNotCredit ca
	LEFT JOIN mAgent ma
		ON ca.wAgentCodeIn = ma.wAgentCodeIn
			AND (
				ma.wAccountType = 'VIP'
				OR ma.wAccountType = 'VVIP'
				)
	WHERE ma.wAgentCodeIn IS NULL

	SELECT @sAgentCode = wAgentCode,
		@sAgentCode_Display = ma.wAgentCode_Display,
		@sAgentName = wCName,
		@sAgentWrittenLang = wWrittenLang,
		@sAccountType = wAccountType,
		@sAgentType = ISNULL(ma.wAgentType, ''), --ISNULL(ml.wTitle, ''),
		@sLevelType = ISNULL(mla.wTitle, ''),
		@sAppliedBy = ISNULL(mlb.wTitle, ''),
		@sDaysAfterAgentCreated = DATEDIFF(DAY, ma.wCreateDate, dbo.fnUTC8Now())
	FROM mAgent ma WITH (NOLOCK)
	--LEFT JOIN mLookup ml
	--	ON ma.wAgentType = ml.wCode
	--		AND ml.wType = 'ACCT_AGENTTYPE'
	LEFT JOIN mLookup mla
		ON ma.wLevelType = mla.wCode
			AND mla.wType = 'AGENTLEVEL'
	LEFT JOIN mLookUp mlb
		ON ma.wAppliedBy = mlb.wCode
			AND mlb.wType = 'ACCT_APPLIEDBY'
	WHERE wAgentCodeIn = @sAgentCodeIn

	--SELECT @sCredit = ISNULL(wCreditAmt, 0) + ISNULL(wCreditCapitalAmt, 0),
	--	@sIsShare = CASE WHEN ISNULL(wCapitalAmt, 0) > 0 THEN 'Y' ELSE 'N' END,
	--	@sIsHighDeposit = CASE WHEN ISNULL(wStoreCashChip, 0) + ISNULL(wMthInterestAmt, 0) >= 10000000 THEN 'Y' ELSE 'N' END,
	--	@sIsShareMth = CASE WHEN ISNULL(wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END
	--FROM vwAgentCredit WITH (NOLOCK)
	--WHERE wAgentCodeIn = @sAgentCodeIn
	--	AND wStatus = 'O'

	SELECT @sCredit = 0,
		@sIsShare = CASE WHEN (SUM(ISNULL(wCapitalAmt, 0)) > 0 OR SUM(ISNULL(wForeignCapitalAmt, 0)) > 0) THEN 'Y' ELSE 'N' END,
		@sIsHighDeposit = CASE WHEN SUM(ISNULL(wStoreCashChip, 0)) + SUM(ISNULL(wMthInterestAmt, 0)) >= 10000000 THEN 'Y' ELSE 'N' END,
		@sIsShareMth = CASE WHEN SUM(ISNULL(wMthInterestAmt, 0)) > 0 THEN 'Y' ELSE 'N' END
	FROM vwAgentCredit WITH (NOLOCK)
	WHERE wAgentCodeIn = @sAgentCodeIn
		AND wStatus = 'O'
	GROUP BY wAgentCodeIn

	-- 海外經驗, @sLocationGrp != 'mac01' 澳門入場唔理會
	SELECT @sAgentHasOverSea = COUNT(*)
	FROM eRollTran rt WITH (NOLOCK)
	INNER JOIN mCompany c
		ON c.wLocationGrp != 'mac01'
	WHERE rt.wAgentCodeIn = @sAgentCodeIn
		AND @sLocationGrp != 'mac01'

	--AND 
	--	ISNULL(rt.wShowType,'') in ('','BX')
	SELECT @sAgentHasOverSea = @sAgentHasOverSea + COUNT(*)
	FROM eForeignTran ft WITH (NOLOCK)
	WHERE ft.wAgentCodeIn = @sAgentCodeIn

	-- 加巿場部的電話 A,E,X,Z線, 現金轉碼 > 100
	IF (
			@sAgentLineGrp = 'A'
			OR @sAgentLineGrp = 'X'
			OR @sAgentLineGrp = 'Z'
			OR @sAgentLineGrp = 'E'
			)
		AND @sCashCapital >= 1000000
	BEGIN
		SET @sCompStaffTel = CASE WHEN ISNULL(@sCompStaffTel, '') = '' THEN @sMarketingTel ELSE @sCompStaffTel + ',' + @sMarketingTel END
	END

	-- 加業務發展部電話 VIP / VVIP
	IF @sAccountType IN ('3', '4', '5', '6', '7')
		OR @sIsShare = 'Y'
	BEGIN
		SET @sCompStaffTel = CASE WHEN ISNULL(@sCompStaffTel, '') = '' THEN @sDevelopmentTel ELSE @sCompStaffTel + ',' + @sDevelopmentTel END
	END

	-- 加海外部電話 海外ROlling/ 海外團
	IF @sAgentHasOverSea > 0
	BEGIN
		SET @sCompStaffTel = CASE WHEN ISNULL(@sCompStaffTel, '') = '' THEN @sOverseaTeamTel ELSE @sCompStaffTel + ',' + @sOverseaTeamTel END
	END

	INSERT INTO #TempList
	EXEC spq.GetSMSLineIOUOutstanding @sCompNo,
		'',
		'',
		@sAgentCodeIn,
		@sCurrCode,
		'',
		'';

	-- EXEC spqGetAgentCommDrink 0, '201302', '1000010180', '', 'Y', 'Y', 'Y', '', '';
	SELECT @sAgentLevel = ISNULL(wAgentLevel, 1)
	FROM #TempList
	WHERE wAgentCodeIn = @sAgentCodeIn
		AND wGroupType = 'UP'

	IF (@sAgentLevel != 1)
	BEGIN
		SELECT TOP 1 @sUpAgentCode_Display = wAgentCode_Display,
			@sUpAgentName = wAgentCName
		FROM #TempList
		WHERE wAgentLevel = @sAgentLevel - 1
			AND wGroupType = 'UP'
	END

	SELECT @sOutStanding = wIOUGlobalOutstandingHKD + wIOUGlobalOutstandingCashHKD + wSIOUGlobalOutstandingYellowHKD + wSIOUGlobalOutstandingForeignHKD - wFreezeAmtHKD
	FROM #TempList
	WHERE wAgentCodeIn = @sAgentCodeIn
		AND wGroupType = 'UP'

	SELECT @sUpdCName = wCName,
		@sUsrID = wUsrId
	FROM mUsr
	WHERE RowID = @sUpdtBy;

	---- default value "GAMBLERS" if @sAgentType is empty
	--SELECT @sAgentType = CASE WHEN @sAgentType = '' THEN 'GAMBLERS'
	--						  ELSE @sAgentType
	--					 END
	--FROM dbo.mLookUp AS mlu
	--WHERE mlu.wType = 'ACCT_AGENTTYPE'
	--	  AND mlu.wCode = 'GAMBLERS';

	WITH cteOverShiftFilter
	AS (
		SELECT 
			RowID, wDate
		FROM eCustWinLossTran
		WHERE (RowID = @sRelateCustWLTranRID OR wRelateCustWLTranRID = @sRelateCustWLTranRID)
		AND wRollTranNo = @sRollTranNo
		)
        
	SELECT RowID = cwt.RowID,
		wAgentCode = @sAgentCode,
		wAgentCode_Display = @sAgentCode_Display,
		wAgentName = @sAgentName,
		wAgentWrittenLang = @sAgentWrittenLang,
		wUpAgentCode_Display = @sUpAgentCode_Display,
		wUpAgentName = @sUpAgentName,
		wAgentStaffName = @sAgentStaffName,
		wCustName = @sCustName,
		wRollCount = @sRollCount,
		wBPlayRefNo = @sBPlayRefNo,
		wBPlayAgentPortionStr = @sAgentPortionStr,
		wThisMthRolling = @sThisMthRolling,
		wCredit = @sCredit,
		wOutStanding = @sOutStanding,
		wIsShare = @sIsShare,
		wIsHighDeposit = @sIsHighDeposit,
		wIsShareMth = @sIsShareMth,
		wAccountType = @sAccountType,
		wAgentType = @sAgentType,
		wLevelType = @sLevelType,
		wAppliedBy = @sAppliedBy,
		wIsCageFirst = @sIsCageFirst,
		wIsGrpFirst = @sIsGrpFirst,
		wThisMonthCageCount = @sThisMonthCageCount,
		wThisMonthGrpCount = @sThisMonthGrpCount,
		wCapital = @sCapital,
		wCapitalRemark = @sCapitalRemark,
		wLeaveRemark = @sLeaveRemark,
		wCurrCode = @sCurrCode,
		wCustWinLoss = wWinLoss,
		wStatus = @sStatus,
		wOperateType = @sOperateType,
		wUpdDt = wUpdDt,
		wStartTime = @sStartTime,
		wEndTime = @sEndTime,
        cwt.wRealEndTime,
		wWinLoss = @sWinLoss,
		wRolling = @sRolling,
		wDailyClientCount = @sDailyClientCount,
		wDailyTtlClientCount = @sDailyTtlClientCount,
		wTtlAgentCount = @sTtlAgentCount,
		wVIPCount = @sVIPCount,
		wVVIPCount = @sVVIPCount,
		wShareCount = @sShareCount,
		wOtherCount = @sOtherCount,
		wDaysAfterLastCheckIn = ISNULL(@sDaysAfterLastCheckIn, 0),
		-- ADD 'INTERNAL' For WCF, IF "[INTERNAL]" exist, this is internal sms using Staff API Flow (but now this must be Internal SMS
		wCompStaffTel = @sCompStaffTel + '[INTERNAL]',
		wUpdByCName = ISNULL(@sUsrID,'') + ' '  + ISNULL(@sUpdCName,''),
		wUsrID = @sUsrID,
		wCompCName = @sCompCName,
		wCompEName = @sCompEName,
		wCageCName = @sCageCName,
		wCageEName = @sCageEName,
		wPlayType  = @sPlayType,
        wShowType = @sShowType,
        wCapitalIOU = ISNULL(@sCapitalIOU, 0),
		wBPlayDtlRowID = ISNULL(@sBPlayDtlRowID, 0),
		wPotentialSMS = @sPotentialSMS,
		wIsShareGame = @sIsShareGame,
		wIsGambleTableUp = @sIsGambleTableUp,
		wGambleTableUpAmt = @sGambleTableUpAmt,
		wSMSRemark = @sSMSRemark,
		wShowSMSRemark = @sShowSMSRemark,
		wDaysAfterAgentCreated = @sDaysAfterAgentCreated,
		wCustAgentType = ISNULL(@sCustAgentType, ''),
		wLikeRemark = ISNULL(@sLikeRemark, ''),
		wCustRemark = ISNULL(@sCustRemark, '')
	FROM eCustWinLossTran cwt WITH (NOLOCK)
	INNER JOIN cteOverShiftFilter fil
		ON cwt.RowID = fil.RowID
	ORDER BY fil.wDate

	IF OBJECT_ID('tempdb..#TempList') IS NOT NULL
		DROP TABLE #TempList
	IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
		DROP TABLE #sBPlayShareTelList
		
END