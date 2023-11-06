SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgent]
/*
	Description:
	************
	This SP is used to get Agent info for CreditControl without Boss info

	Remarks: 
	********
	Reference SP: [RollsMary].[spq].[GetCreditControlAgent] 

	Example Execution:
	******************
	EXEC [spq].[GetCreditControlAgent] '1000010180'
	EXEC [spq].[GetCreditControlAgent] '1600032133'

	*/
    @pAgentCodeIn VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;


	/*
	DECLARE @sResult TABLE
	(
		RowID					BIGINT, -- for getting photos
		AgentCodeIn				VARCHAR(14),
    	AgentNameDisplay		NVARCHAR(100),
		Region					NVARCHAR(100), -- 地區
		BirthDate				DATE, -- NULL
		CreateDate				DATETIME2,
		Lang					NVARCHAR(30),
		Tel						NVARCHAR(30),
		UpAgentCode				NVARCHAR(30), -- 上線
		ShareDate				DATE, -- 入股日期 -- NULL 
		CreditDate				DATE, -- NULL
		RatioGambler			INT, -- [ 場 ]玩 %
		RatioAgent				INT, -- [ 場 ] 代 %
		RatioGamblerCapital     INT, -- [ 本 ] 玩 %
		RatioAgentCapital       INT, -- [ 本 ] 代 %
		ChipStoreAmt			NUMERIC(18,4), -- 全球存結 -- NULL
		HoldChipAmt				NUMERIC(18,4), -- 凍結存款 -- NULL
		ChipIAmt				NUMERIC(18,4), -- 存單 -- NULL
		Comm					NUMERIC(18,4), -- 佣金  
		CapitalAmt				NUMERIC(18,4), -- 股本 (萬) -- NULL  added on 03/04/2020
		LabelTitle				NVARCHAR(50), -- 戶口級別 label
		BackgroundColor			VARCHAR(20), -- 戶口級別 label background
		FontColor				VARCHAR(20) -- 戶口級別 Font
		TeamNameDisplay			NVARCHAR(500) -- 跟進組別
		AgentFollowTel					VARCHAR(50) --跟進組別mouseover 跟進同事電話
		AgentFollowCName				NVARCHAR(30) --跟進組別mouseover 跟進同事名
		Remark					NVARCHAR(3000),
		IsDirectCreditAcc		CHAR(1)

	);

	*/

	DECLARE 		
		@sAgentCodeIn				VARCHAR(14) = @pAgentCodeIn,
		@sRatioGambler				NUMERIC(18, 4) = 0, 
		@sRatioGamblerCapital		NUMERIC(18, 4) = 0, 
		@wShareDate					DATE,
		@wChipStoreAmt				NUMERIC(18, 4),
		@wHoldChipAmt				NUMERIC(18, 4),
		@wChipIAmt					NUMERIC(18, 4),
		@wComm						NUMERIC(18, 4) = 0,
		@wCapitalAmt				NUMERIC(18, 4), -- added on 03/04/2020
		@sMainCompNo				INT,
		@sMthEndYearMth				VARCHAR(6),
		@sLstSixYearMthStart		VARCHAR(6),
		@sLstSixYearMthEnd			VARCHAR(6),
		@sCreditDate				DATE;
	

	SET @sMainCompNo = RollsMary.dbo.fnGetMainCompNo(-1, '');
    SET @sMthEndYearMth = RollsMary.dbo.fnGetNowPeriodYearMonth(@sMainCompNo)
	SET @sLstSixYearMthEnd = RollsMary.dbo.fnAddYearMth(@sMthEndYearMth, -6);
	SET @sLstSixYearMthStart = RollsMary.dbo.fnAddYearMth(@sMthEndYearMth, -1);


	-- temp tables
	CREATE TABLE #sCurrRate (
		wCurrCode	VARCHAR(3),
		wToCurrCode	VARCHAR(3),
		wFxRate		NUMERIC(12,6),
		wRateType	CHAR(1)
	);

	CREATE TABLE #sTableRatio (
	    wAgentCodeIn		VARCHAR(14),
		wAgentCount			INT,
		wGamblersCount		INT,
		wAgentCapital		NUMERIC(18, 4),
		wGamblersCapital	NUMERIC(18, 4),	 
		wYearMonth			VARCHAR(6)
	)

	CREATE TABLE #sAllCreditTran (
		RowID				BIGINT,
		wAgentCodeIn		VARCHAR(14),
		wShareDate			DATE, -- NULL
		wCreditExpiryDate	DATE, -- NULL
		wCurDateTime		DATETIME2(7),
		wCapitalAmt			NUMERIC(18,4), -- added on 03/04/2020
		wCurrCode			VARCHAR(3), -- added on 03/04/2020
		wStatus				CHAR(1),
		wCreateDate			DATE,
		wUpdDt				DATETIME2(7) -- NULL
	);

	-- added on 03/04/2020
	CREATE TABLE #sCurrRate_CreditAmt
	(
		CurrCode VARCHAR(3),
		FxRate DECIMAL(18,6),
		ToCurrCode VARCHAR(3)
	)


	-- insert into temp table and data preparation

	INSERT INTO #sCurrRate
	(
	    wCurrCode,
	    wToCurrCode,
	    wFxRate,
	    wRateType
	)
	SELECT  
		wCurr AS wCurrCode,
        wToCurr AS wToCurrCode,
        wFxRate,
        'D' AS wRateType
    FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', RollsMary.dbo.fnUTC8Now())

	-- added on 03/04/2020
	-- CapitalAmt 相關用既CurrList
	INSERT INTO #sCurrRate_CreditAmt
	(
	    CurrCode,
	    FxRate,
	    ToCurrCode
	)
	SELECT 
		wCurrCode AS CurrCode,
		wFxRate AS FxRate,
		wToCurrCode AS ToCurrCode
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')

	-- AgentType Ratio

	INSERT INTO #sTableRatio (
		wAgentCodeIn,
		wAgentCount,
		wGamblersCount,
		wAgentCapital,
		wGamblersCapital,
		wYearMonth
	)
	EXEC RollsMary.[spq].[GetAgentTypeRatio] @sAgentCodeIn

	SELECT
    	@sRatioGambler =  ISNULL((SUM(CAST(wGamblersCount AS NUMERIC(18,4))) / SUM( CAST(wGamblersCount AS NUMERIC(18,4)) + CAST(wAgentCount AS NUMERIC(18,4))) ) * 100, 0)
    FROM
    	#sTableRatio
    WHERE
    	wGamblersCount + wAgentCount > 0
	

	SELECT 
		@sRatioGamblerCapital =  ISNULL((SUM( wGamblersCapital) / SUM(wGamblersCapital + wAgentCapital) ) * 100 , 0)
	FROM
    	#sTableRatio
    WHERE
    	wAgentCapital + wGamblersCapital > 0


	---------------------------


	INSERT INTO #sAllCreditTran
	(
	    RowID,
	    wAgentCodeIn,
	    wShareDate,
	    wCreditExpiryDate,
	    wCurDateTime,
		wCapitalAmt, -- added on 03/04/2020
		wCurrCode, -- added on 03/04/2020
	    wStatus,
	    wCreateDate,
	    wUpdDt
	)
	SELECT 
		RowID,
		wAgentCodeIn,
		wShareDate,
		wCreditExpiryDate,
		wCurDateTime, 
		wCapitalAmt, -- added on 03/04/2020
		wCurrCode, -- added on 03/04/2020
		wStatus,
		wCreateDate,
		wUpdDt 
	FROM  RollsMary.dbo.eCreditTran AS ect WITH (nolock) WHERE wAgentCodeIn = @sAgentCodeIn

	--------------------------------------------------------------------	
	SELECT TOP (1)
        @wShareDate = MAX(ec.wShareDate)
    FROM #sAllCreditTran ec
    WHERE 
		wStatus = 'O'
	GROUP BY ec.wAgentCodeIn,
		ec.wCreditExpiryDate

	SELECT TOP (1)
        @sCreditDate = ec.wCreateDate
    FROM #sAllCreditTran ec
	ORDER BY ec.wUpdDt

	-- @wCapitalAmt 
	-- cal @wCapitalAmt from #sAllCreditTran 
	-- 參考 V4 list

	SELECT 
		@wCapitalAmt = SUM(ISNULL(sact.wCapitalAmt, 0) * 1/scrca.FxRate)
	FROM #sAllCreditTran sact
	INNER JOIN #sCurrRate_CreditAmt scrca 
			ON scrca.CurrCode = 'HKD'
			AND sact.wCurrCode = scrca.ToCurrCode
	WHERE sact.wStatus = 'O'
    
	--------------------------------------------------
	-- @wChipStoreAmt 
    -- @wHoldChipAmt 
	SELECT 
		@wChipStoreAmt = SUM(mab.wStoreCashChip * er.wFxRate),
        @wHoldChipAmt = SUM(mab.wHoldChipAmt * er.wFxRate)
    FROM RollsMary.dbo.mAgentBal mab
	INNER JOIN #sCurrRate er 
		ON mab.wCurrCode = er.wCurrCode
    WHERE 
		mab.wAgentCodeIn = @sAgentCodeIn
	GROUP BY
		mab.wAgentCodeIn

	-- cteAllChipTran
	;WITH cteAllChipTran AS (
		SELECT RowID, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wCurrCode, wAgentCodeIn, wTranType, wStatus, wType FROM  RollsMary.dbo.eChipTran AS ect WITH (nolock)
		WHERE 
			wAgentCodeIn = @sAgentCodeIn
			AND wTranType = 'CS'
			AND wStatus = 'O'
			AND wType = 'I'
	)
    SELECT
		@wChipIAmt = SUM(ISNULL(ect.wCashChip, 0) + ISNULL(ect.wNNChip, 0) - ISNULL(ect.wTotSetAmt_Cash, 0) - ISNULL(ect.wTotSetAmt_NN, 0) * er.wFxRate)
    FROM cteAllChipTran ect
	INNER JOIN #sCurrRate er 
		ON ect.wCurrCode = er.wCurrCode

	IF (SELECT COUNT(*) FROM Rollsmary.dbo.eSettleTran est WITH (nolock) WHERE est.wStatus <> 'X' AND est.wAgentCodeIn = @sAgentCodeIn AND est.wYearMth = @sMthEndYearMth) = 0
	BEGIN
		SELECT 
			@wComm = SUM(ISNULL(estdstr.wComm, 0) * er.wFxRate)
		FROM Rollsmary.dbo.eSettleTranDtlSum_TryRun estdstr WITH (nolock)
		INNER JOIN Rollsmary.dbo.eSettleTran_TryRun esttr WITH (nolock)
			ON esttr.wAgentCodeIn = estdstr.wAgentCodeIn
			AND esttr.wSettleTranNo = estdstr.wSettleTranNo
		INNER JOIN #sCurrRate er 
			ON estdstr.wSettleCurrCode = er.wCurrCode
		WHERE 
			esttr.wStatus <> 'X'
			AND esttr.wAgentCodeIn = @sAgentCodeIn
			AND estdstr.wTranType = 'H_Paid'
			AND esttr.wYearMth = @sMthEndYearMth
	END

	SELECT 
		@wComm = ISNULL(@wComm, 0) + SUM(ISNULL(estds.wComm, 0) * er.wFxRate)
	FROM Rollsmary.dbo.eSettleTranDtlSum estds WITH (nolock)
	INNER JOIN Rollsmary.dbo.eSettleTran est WITH (nolock)
		ON est.wAgentCodeIn = estds.wAgentCodeIn
		AND est.wSettleTranNo = estds.wSettleTranNo
	INNER JOIN #sCurrRate er 
		ON estds.wSettleCurrCode = er.wCurrCode
	WHERE 
		est.wStatus <> 'X'
		AND est.wStatus = 'O'
		AND est.wAgentCodeIn = @sAgentCodeIn
		AND estds.wTranType = 'H_Paid'
		AND ( est.wYearMth <= @sLstSixYearMthStart AND est.wYearMth>= @sLstSixYearMthEnd)
	

	-- result set select statement
	;WITH cteAgentFollow AS(
		-- UNION ALL 3 tables to get the Order of MD | VIP | CreditTeam
		SELECT 
			DISTINCT
			maf.wAgentCodeIn AS AgentCodeIn,
			maf.wTeamRid AS TeamRid,
			--ISNULL(mt.wName, N'') AS TeamNameDisplay,
			'MD' AS TeamType,
			mu.wCName AS AgentFollowCName,
			mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS AgentFollowTel,
			'MD' +' - '+ ISNULL(mt.wName, N'') + ' - ' + mu.wCName AS TeamNameDisplay
		FROM Rollsmary.dbo.mAgentFollow maf
		INNER JOIN  Rollsmary.dbo.mAgentFollowDtl mafd
			ON maf.RowID = mafd.wAgentFollowRid 
			AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
		INNER JOIN  Rollsmary.dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn		
		INNER JOIN Rollsmary.dbo.mDepartment md 
			ON md.RowID = maf.wDeptRid 
			AND md.wCode = 'DEVELOP'
		LEFT JOIN  Rollsmary.dbo.mTeam mt
			ON mt.RowID = maf.wTeamRid
			AND mt.wYearMth = ''
		LEFT JOIN  Rollsmary.dbo.mUsr mu
			ON mafd.wUsrRid = mu.RowID
		WHERE 
			maf.wAgentCodeIn = @sAgentCodeIn 
			AND maf.wYearMth = '' 
			AND maf.wStatus = 'A'

		UNION ALL 

		SELECT 
			DISTINCT
			maf.wAgentCodeIn AS AgentCodeIn,
			maf.wTeamRid AS TeamRid,
			'VIP' AS TeamType,
			mu.wCName AS AgentFollowCName,
			mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS AgentFollowTel,
			'VIP' +' - '+ ISNULL(mt.wName, N'') + ' - ' + mu.wCName AS TeamNameDisplay
		FROM Rollsmary.dbo.mAgentFollow maf
		INNER JOIN  Rollsmary.dbo.mAgentFollowDtl mafd
			ON maf.RowID = mafd.wAgentFollowRid 
			AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
		INNER JOIN  Rollsmary.dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn		
		INNER JOIN Rollsmary.dbo.mDepartment md 
			ON md.RowID = maf.wDeptRid 
			AND md.wCode = 'HOUSEKEEPER'
		LEFT JOIN  Rollsmary.dbo.mTeam mt
			ON mt.RowID = maf.wTeamRid
			AND mt.wYearMth = ''
		LEFT JOIN  Rollsmary.dbo.mUsr mu
			ON mafd.wUsrRid = mu.RowID
		WHERE 
			maf.wAgentCodeIn = @sAgentCodeIn 
			AND maf.wYearMth = '' 
			AND maf.wStatus = 'A'

		UNION ALL 
		
		SELECT 
			DISTINCT
			af.AgentCodeIn,
			ct.RowID AS TeamRid,
			N'信貸' AS TeamType,
			mu.wCName AS AgentFollowCName,
			mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS AgentFollowel,
			N'信貸' +' - '+ ct.TeamName + ' - ' + mu.wCName AS TeamNameDisplay
		FROM dbo.CreditTeam ct
		INNER JOIN dbo.CreditTeamMember ctm
			ON ctm.TeamRID = ct.RowID
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = ctm.UserRID
		INNER JOIN dbo.AgentFollowDtl afd
			ON afd.UsrRid = ctm.UserRID
			AND afd.YearMth = ''
			AND afd.[Status] = 'A'
			AND afd.IsMainInCharge = 'Y'
		INNER JOIN dbo.AgentFollow af
			ON afd.AgentFollowRid = af.OrgRID
		INNER JOIN RollsMary.dbo.mDepartment md
			ON md.wUserLineGrp = ''
			AND md.wCode = 'CENTRALCREDIT'
			AND af.DeptRid = md.RowID
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'
			AND ct.RecStatus = 'A'
			AND ctm.RecStatus = 'A'
			AND AgentCodeIn = @sAgentCodeIn

	),
	cteUsrSMSTel AS ( -- add on 22/10/2019 (電話no轉用eUsrSMSTel)
			SELECT 
			a.wAgentCodeIn,
			STRING_AGG(ISNULL(eusmst.wDialCode + CASE WHEN eusmst.wTel IS NULL THEN '' ELSE '-' END + eusmst.wTel, '' ),',') AS wTel
		FROM RollsMary.[dbo].[mAgent] a
		INNER JOIN RollsMary.dbo.eUsrSMSTel eusmst ON eusmst.wAgentCodeIn = a.wAgentCodeIn AND eusmst.wSMSGrp = 'TEL_GRP_TEL' ---電話no轉用eUsrSMSTel 22/8/2019
		WHERE
		a.wType = 'AGENT' 
		AND
		a.wStatus = 'A'
		AND a.wAgentCodeIn = @sAgentCodeIn
		GROUP BY a.wAgentCodeIn
	)
	SELECT 
		ma.RowID AS RowID,
		ma.wAgentCodeIn AS AgentCodeIn ,
		ISNULL(ma.wCName, N'') + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END AS AgentNameDisplay,
        (CASE WHEN (ma.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
															     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE ISNULL(country.wCName,N'') END) AS Region,
        ma.wBirthDate AS BirthDate, -- NULL
		ma.wCreateDate AS CreateDate,
        ISNULL(ml2.wTitle,'') AS Lang,
        ISNULL(eusmst.wTel, N'') AS Tel,
        ma2.wAgentCode AS UpAgentCode,
		@wShareDate AS ShareDate, -- NULL
		@sCreditDate AS CreditDate, -- NULL
		CEILING(@sRatioGambler) AS RatioGambler,
		CASE WHEN @sRatioGambler = 0 THEN 0 ELSE (100 - CEILING(@sRatioGambler))  END AS RatioAgent,
		CEILING(@sRatioGamblerCapital) AS RatioGamblerCapital,
		CASE WHEN @sRatioGamblerCapital = 0 THEN 0 ELSE (100 -CEILING(@sRatioGamblerCapital)) END AS RatioAgentCapital,
        @wChipStoreAmt AS ChipStoreAmt,
        @wHoldChipAmt AS HoldChipAmt,
        @wChipIAmt AS ChipIAmt,
        ISNULL(@wComm, 0) AS Comm,
		@wCapitalAmt AS CapitalAmt,
		ISNULL(al.LabelTitle, N'') AS LabelTitle,
		ISNULL(al.BackgroundColor, '') AS BackgroundColor,
		ISNULL(al.FontColor, '') AS FontColor,
		ISNULL(caf.TeamNameDisplay, '') AS TeamNameDisplay,
		ISNULL(caf.AgentFollowTel, '') AS AgentFollowTel,
		ISNULL(caf.AgentFollowCName, '') AS AgentFollowCName,
		ISNULL(cc.Remark, '') AS Remark,
		ISNULL(ma.wIsDirectCreditAcc, 'N') AS IsDirectCreditAcc	
    FROM RollsMary.dbo.mAgent ma
	INNER JOIN RollsMary.dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteAgentFollow caf
		ON caf.AgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mCountryDtl cd_Pro 
		ON mae.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl cd_City 
		ON mae.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl cd_Coun 
		ON mae.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl cd_Street 
		ON mae.wStreetCode = cd_Street.wCountryDtlCode
    LEFT JOIN RollsMary.dbo.mLookUp ml2 
		ON ma.wLang1 = ml2.wCode
		AND ml2.wType = 'ACCT_SPOKEN'
		AND ml2.wActive = 'Y'
    LEFT JOIN RollsMary.dbo.mAgent ma2 
		ON ma2.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCountry country
		ON ma.wNationality = country.wCountryCode
	-- new LEFT JOINs
	LEFT JOIN dbo.AgentLabel al 
		ON al.LabelCode LIKE 'ACCTYPE' + ma.wAccountType  
		AND al.RecStatus = 'A'
	LEFT JOIN cteUsrSMSTel eusmst 
		ON eusmst.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.CreditControl cc 
		ON cc.AgentCodeIn = @sAgentCodeIn
    WHERE   
		ma.wAgentCodeIn = @sAgentCodeIn

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL 
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sCurrRate_CreditAmt') IS NOT NULL 
		DROP TABLE #sCurrRate_CreditAmt
	IF OBJECT_ID('tempdb..#sTableRatio') IS NOT NULL 
		DROP TABLE #sTableRatio
	IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
		DROP TABLE #sAllCreditTran;

END

GO
