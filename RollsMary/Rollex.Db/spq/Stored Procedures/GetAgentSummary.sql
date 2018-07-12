CREATE PROCEDURE [spq].[GetAgentSummary] (
	/*
		exec spq.GetAgentSummary '','aa1', '','','1000010180',''
	*/
	@pCageCodeIn VARCHAR(14),
	@pAgentCode AS NVARCHAR(20),
	@pAgentCName AS NVARCHAR(60),
	@pAgentEName AS NVARCHAR(80),
	@pAgentCodeIn VARCHAR(14),
	@pLocation NVARCHAR(50)
	)
AS
BEGIN
	SET NOCOUNT ON

	-- SHR_MODE ----------------------------------------------------------------
	DECLARE @sDefaultMainCompNo INT,
		@sLocationGrp VARCHAR(15), @sDefaultMainCageCodeIn VARCHAR(14)
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'

	SET @pAgentCode = ISNULL(@pAgentCode, '')
	SET @pAgentCName = ISNULL(@pAgentCName, '')
	SET @pAgentEName = ISNULL(@pAGentEName, '')


	IF ISNULL(@pAgentCodeIn, '') = ''
		AND (NOT ISNULL(@pAgentCode, '') = ''
		OR NOT ISNULL(@pAgentCName, '') = ''
		OR NOT ISNULL(@pAgentEName, '') = ''
		)
	BEGIN
		SELECT TOP 1 @pAgentCodeIn = wAgentCodeIn
		FROM mAgent
		WHERE wStatus IN ('A', 'I')
			AND (
				wAgentCode = @pAgentCode
				OR wAgentCode_Old = @pAgentCode
				OR wAgentCode_Src = @pAgentCode
				OR wCName = @pAgentCName
				OR wEName = @pAgentEName
				)
			AND wType NOT IN ('AUTH')
	END

	SET @sLocationGrp = (
			SELECT TOP 1 wLocationGrp
			FROM mCompany
			WHERE wLocation = @pLocation
			)
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp)
	Select @sDefaultMainCageCodeIn =  wCageCodeIn FROM mCage 
			WHERE wCompNo = @sDefaultMainCompNo AND wCageCode = '001'

	SELECT @sYearMth = wYear + wMonth
	FROM mSettlePeriod s
	INNER JOIN (
		SELECT wDate
		FROM eCompShift
		WHERE wCompNo = @sDefaultMainCompNo
			AND wCageCodeIn = @sDefaultMainCageCodeIn
			AND wComplete = 0
		) f
		ON f.wDate BETWEEN s.wStartDate AND s.wEndDate
			AND s.wCompNo = @sDefaultMainCompNo
			AND s.wCageCodeIn = @sDefaultMainCompNo


	--PRINT @sYearMth;
	--SELECT * FROM #sAgentCodeIn;
	--RETURN;
	----------------------------------------------------------------------------
	DECLARE @sIOUPenalty NUMERIC(18, 4),
		@sIOUPenaltyForeignHKD NUMERIC(18, 4)
	DECLARE @sIOUYPenalty NUMERIC(18, 4),
		@sIOUYPenaltyForeignHKD NUMERIC(18, 4)
	DECLARE @sIOUFPenalty NUMERIC(18, 4),
		@sIOUFPenaltyForeignHKD NUMERIC(18, 4)

	-- Remark: if location is macau, then need to include foreign Penalty (in HKD)
	IF @sSHRInterfaceOn = 'Y'

	BEGIN
		SELECT @sIOUPenalty = sum(CASE WHEN wMType = 'IOU'
						AND mc.wLocation = @pLocation THEN (isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0)
								) ELSE 0 END),
			@sIOUYPenalty = sum(CASE WHEN wMType = 'Y'
						AND mc.wLocation = @pLocation THEN (isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0)
								) ELSE 0 END),
			@sIOUFPenalty = sum(CASE WHEN wMType = 'F'
						AND mc.wLocation = @pLocation THEN (isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0)
								) ELSE 0 END),
			@sIOUPenaltyForeignHKD = sum(CASE WHEN wMType = 'IOU'
						AND mc.wLocation != @pLocation THEN (isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0)
								) ELSE 0 END),
			@sIOUYPenaltyForeignHKD = sum(CASE WHEN wMType = 'Y'
						AND mc.wLocation != @pLocation THEN (isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0)
								) ELSE 0 END),
			@sIOUFPenaltyForeignHKD = sum(CASE WHEN wMType = 'F'
						AND mc.wLocation != @pLocation THEN (isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0)
								) ELSE 0 END)
		FROM eIOUPenalty ip
		LEFT JOIN mCompany mc
			ON ip.wCompNo = mc.wCompNo
		LEFT JOIN mCage cg
			ON cg.wCageCodeIn = ip.wCageCodeIn
		WHERE ip.wActionType = ''
			AND ip.wDisable_Current != 1
			AND ip.wDisable_Permanent != 1
			AND ip.wStatus = 'O'
			AND ip.wAgentCodeIn = @pAgentCodeIn
			AND (
				@pLocation IN ('', 'macau')
				OR mc.wLocation = @pLocation
				)
	END

	DECLARE @sCountAuth INT
	DECLARE @sAgentCode NVARCHAR(20)

	SELECT @sAgentCode = wAgentCode
	FROM mAgent
	WHERE wAgentCodeIn = @pAgentCodeIn

	SELECT @sCountAuth = COUNT(*)
	FROM mAgent
	WHERE wAgentCode = @sAgentCode
		AND wType = 'AUTH'
		AND wStatus = 'A'

	--INSERT INTO @temp SELECT wAgentCodeIn FROM mAgentLevel WHERE wLvlAgentCodeIn = @pAgentCodeIn;
	-- For Agent customer type ratio -----------------------------------
	DECLARE @sRatioGambler NUMERIC(18, 4)
	DECLARE @sTableRatio TABLE (
		wRowID INT,
		wYearMth VARCHAR(6),
		wCntGambler INT,
		wCntAgent INT
		)

	INSERT INTO @sTableRatio
	EXEC spq.GetAgentSummaryCustRatio '',
		'',
		@pAgentCodeIn,
		0,
		'',
		@pLocation,
		@sYearMth

	SELECT
		--@sRatioGambler = SUM(wCntGambler) / SUM(wCntGambler + wCntAgent)
		@sRatioGambler = CAST(SUM(wCntGambler) AS NUMERIC(18, 4)) / CAST(SUM(wCntGambler + wCntAgent) AS 
			NUMERIC(18, 4))
	FROM @sTableRatio
	WHERE wCntGambler + wCntAgent > 0

	SET @sRatioGambler = ISNULL(@sRatioGambler * 100, 0)
		--------------------------------------------------------------------
		;

	WITH cteAgentBal
	AS (
		SELECT ab.wAgentCodeIn,
			wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
			wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)),
			wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1)),
            wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
		FROM mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
		INNER JOIN 
        	dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
		INNER JOIN
			dbo.mCage cg ON cg.wCageCodeIn = ab.wCageCodeIn
        INNER JOIN
        	(SELECT wAgentCodeIn, wUpLvlAgentCodeIn FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn) AS aFil ON ab.wAgentCodeIn = aFil.wAgentCodeIn OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
		GROUP BY ab.wAgentCodeIn
		)
	SELECT a.RowID,
		a.wCompNo,
		a.wCageCodeIn,
		a.wGroupNo,
		a.wAgentNo,
		--a.wAgentCode,
		(CASE WHEN a.wLineGrp = 'V' THEN a.wAgentCode_Old ELSE a.wAgentCode END) AS wAgentCode,
		a.wAgentCode_Src,
		a.wAgentCode_Old,
		--a.wAgentCode_Display,
		(CASE WHEN a.wLineGrp = 'V' THEN '('+a.wAgentCode_Old+')'+a.wAgentCode ELSE a.wAgentCode_Display END) AS wAgentCode_Display,
		a.wSubCode,
		a.wAgentCodeIn,
		a.wCName,
		a.wEName,
		a.wNickName,
		a.wSex,
		a.wBirthDate,
		a.wAddress,
		a.wTel,
		a.wTelSMS,
		a.wTelSMS_Roll,
		a.wIDType,
		a.wIDNo,
		a.wNationality,
		country.wCName + (CASE WHEN (a.wNationality = 'CHN') THEN ISNULL(lu.wTitle, '') ELSE '' END) AS wProvince,
		a.wCounty,
		a.wLang1,
		a.wLang2,
		a.wRemark,
		a.wWebPassword,
		a.wAgentLevel,
		a.wUpLvlAgentCodeIn,
		--a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wAllLevelAgentCodeIn, 
		--		a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, 
		a.wRelateAgentCodeIn,
		a.wAccountType,
		a.wCreateDate,
		a.wTerminateDate,
		a.wStatus,
		a.wType,
		a.wSort1,
		a.wSort2,
		a.wSort3,
		a.wShareJoinDate,
		a.wIsShareGrp,
		a.wShareLevel,
		a.wLineGrp,
		a.wUpdBy,
		a.wUpdDt,
		a.wPassptExpiry,
        wHasIVRPwd = CASE WHEN ISNULL(a.wIVRPwd, '') != '' THEN 'Y' ELSE 'N' END,
		--upLv.wAgentCode AS wUpLvAgentCode,
		(CASE WHEN upLv.wLineGrp = 'V' THEN upLv.wAgentCode_Old ELSE upLv.wAgentCode END) AS wUpLvAgentCode,
		upLv.wCName AS wUpLvAgentCName,
        wUpLvCreateDate = upLv.wCreateDate,
		aI.wAgentCode AS wIAgentCode,
		aI.wCName AS wIAgentCName,
		aI2.wAgentCode AS wI2AgentCode,
		aI2.wCName AS wI2AgentCName,
		ISNULL(@sCountAuth, 0) AS wCountAuth,
		c.wCName AS wCageCName,
		comp.wCName AS wCompCName,
		al.wCName AS wLang1CName,
		ac.wCardNo,
		country.wCName AS wCountryCName,
		lu.wTitle AS wProvinceName,
		a.wAgentType,--luAgentType.wTitle,
		wLevelType = luLevelType.wTitle,
		wAccountTypeName = luAccountType.wTitle + ISNULL(luAccountTypeName.wTitle, ''),
		ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
		ISNULL(ab.wHoldChipAmt, 0) AS wHoldChipAmt,
		ISNULL(ab.wCapitalAmt, 0) AS wCapitalAmt,
		wUpLvStoreCashChip = ISNULL(abUpLv.wStoreCashChip, 0),
		wUpLvHoldChipAmt = ISNULL(abUpLv.wHoldChipAmt, 0),
		wUpLvCapitalAmt = ISNULL(abUpLv.wCapitalAmt, 0),
   		wUpLvMthInterestAmt = ISNULL(abUpLv.wMthInterestAmt, 0),
		ISNULL(@sIOUPenalty, 0) + ISNULL(@sIOUPenaltyForeignHKD, 0) AS wIOUPenalty,
		ISNULL(@sIOUYPenalty, 0) + ISNULL(@sIOUYPenaltyForeignHKD, 0) AS wIOUYPenalty,
		ISNULL(@sIOUFPenalty, 0) + ISNULL(@sIOUFPenaltyForeignHKD, 0) AS wIOUFPenalty,
		(ISNULL(a.wIDExpireDate, a.wPassptExpiry)) AS wIDExpireDate,
		a.wIsDirectCreditAcc AS wIsDirectCreditAcc,
		a.wExpTerminate AS wExpTerminate,
		a.wExpAutoTransfer AS wExpAutoTransfer,
		(
			CASE WHEN ass.wMainResponseStaff IS NULL
					AND ass.wBdGroup IS NULL
					AND ass.wMarketResponseStaff IS NULL
					AND ass.wOverseaResponseStaff IS NULL THEN '' ELSE ISNULL(ass.wMainResponseStaff, '') + 
					' | ' + ISNULL(ass.wBdGroup, '') + ' | ' + ISNULL(ass.wMarketResponseStaff, '') + ' | ' + 
					ISNULL(ass.wOverseaResponseStaff, '') END
			) AS wFollowGroup,
		ISNULL(ass.wMainResponseStaff, '') AS wMainResponseStaff,
		ISNULL(ass.wBdGroup, '') AS wBdGroup,
		ISNULL(ass.wMarketResponseStaff, '') AS wMarketResponseStaff,
		ISNULL(ass.wOverseaResponseStaff, '') AS wOverseaResponseStaff,
		wRatioGambler = CAST(@sRatioGambler AS INT),
		wGrpTotAmt_Cash = ISNULL(ab.wStoreCashChip, 0),
		wMthInterestAmt = ISNULL(ab.wMthInterestAmt, 0),
		a.wShareGrp,
		wStopM = ISNULL(ae.wStopM, 'N'),
		wStopSettleTran = ISNULL(ae.wStopSettleTran, 'N'),
		wMarketLevelType = ISNULL(ae.wMarketLevelType, 'EMPTY'),
		ae.wIsPatron,
		ae.wIsExtGrp
	FROM (
		SELECT *
		FROM mAgent(NOLOCK)
		WHERE wAgentCodeIn = @pAgentCodeIn
		) AS a
	LEFT JOIN mAgent aI
		ON a.wIntroducerCodeIn = aI.wAgentCodeIn
	LEFT JOIN mAgent aI2
		ON a.wIntroducerCodeIn2 = aI2.wAgentCodeIn
	LEFT JOIN mAgent upLv
		ON a.wUpLvlAgentCodeIn = upLv.wAgentCodeIn
	LEFT JOIN mCage c
		ON a.wCageCodeIn = c.wCageCodeIn
	LEFT JOIN mCompany comp
		ON a.wCompNo = comp.wCompNo
	LEFT JOIN mAgentLang al
		ON a.wLang1 = al.wLangCode
	LEFT JOIN mAgentCard ac
		ON a.wAgentCodeIn = ac.wAgentCodeIn
			AND ac.wType = 30
			AND ac.wStatus = 'A'
	LEFT JOIN mCountry country
		ON a.wNationality = country.wCountryCode
	LEFT JOIN mLookUp lu
		ON a.wProvince = lu.wCode
			AND lu.wType = 'PROVI'
			AND lu.wActive = 'Y'
	LEFT JOIN mLookUp luAgentType
		ON a.wAgentType = luAgentType.wCode
			AND luAgentType.wType = 'AGENTTYPE'
			AND luAgentType.wActive = 'Y'
	LEFT JOIN mLookUp luLevelType
		ON a.wLevelType = luLevelType.wCode
			AND luLevelType.wType = 'AGENTLEVEL'
			AND luLevelType.wActive = 'Y'
	LEFT JOIN mLookUp luAccountType
		ON a.wAccountType = luAccountType.wCode
			AND luAccountType.wType = 'AGENT_ACCT_TYPE'
			AND luAccountType.wActive = 'Y'
	LEFT JOIN mLookUp luAccountTypeName
		ON a.wAccountType = luAccountTypeName.wCode
			AND luAccountTypeName.wType = 'ACCT_TYPE_AMT'
			AND luAccountTypeName.wActive = 'Y'
	LEFT JOIN cteAgentBal ab
		ON ab.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN cteAgentBal abUpLv ON abUpLv.wAgentCodeIn = a.wUpLvlAgentCodeIn

	LEFT JOIN mAgentAssistance ass
		ON ass.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN mAgentExt ae(NOLOCK)
		ON a.wAgentCodeIn = ae.wAgentCodeIn

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END
