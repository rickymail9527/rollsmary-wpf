SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgent]
    (
		/*
			版面: 信貸V2, 信貸V3			

			EXEC spq.GetCreditControlAgent '1000010180'
		*/
      @pAgentCodeIn VARCHAR(14)
    )
AS
    BEGIN
    SET NOCOUNT ON;

		
	/*
    DECLARE @sRtnLst TABLE
    (
		wAgentCodeIn			VARCHAR(14),
    	wAgentCName				NVARCHAR(50),
		wBossCName				NVARCHAR(30),
		wNationality			NVARCHAR(30),
		wBirthDate				DATE,
		wCreateDate				DATETIME2,
		wLang					NVARCHAR(30),
		wTel					NVARCHAR(30),
		wUpAgentCode			NVARCHAR(30),
		wShareDate				DATE,
		wCreditDate				DATE,
		wCreditExpiryDate		DATE,
		wRatioGambler			INT,
		wChipStoreAmt			NUMERIC(18,4),
		wHoldChipAmt			NUMERIC(18,4),
		wChipIAmt				NUMERIC(18,4),
		wComm					NUMERIC(18,4),
		wIsBlackList			CHAR(1),
		wIsBookmark				char(1),
		wBookmarkTeam			CHAR(1),
		wIsAttention			char(1),
		wAttentionTeam			CHAR(1),
		wIsGroup				char(1),
		wGroupTeam				CHAR(1),
		wMainResponseStaff		NVARCHAR(50),
		wBdGroup				NVARCHAR(50),
		wMarketResponseStaff	NVARCHAR(50),
		wOverseaResponseStaff	NVARCHAR(50)
	);
	SELECT * FROM @sRtnLst return
	--*/

    DECLARE 		
        @wShareDate DATE,
        @wChipStoreAmt NUMERIC(18, 4),
        @wHoldChipAmt NUMERIC(18, 4),
        @wChipIAmt NUMERIC(18, 4),
        @wComm NUMERIC(18, 4),
        @sMainCompNo INT,
        @sYearMth VARCHAR(6),
        @sLstSixYearMth VARCHAR(6),
        @sBossCName NVARCHAR(30),
        @sIsBlackList CHAR(1),
        @sIsBookmark CHAR(1),
		@sBookmarkTeam CHAR(1),
        @sIsAttention CHAR(1),
		@sAttentionTeam CHAR(1),
		@sIsGroup CHAR(1),
		@sGroupTeam CHAR(1),
		@sCreditExpiryDay INT,
		@sCreditDate DATE,
		@sCreditExpiryDate DATE;

    SELECT @sMainCompNo = dbo.fnGetMainCompNo(-1, '');
    SET @sYearMth = dbo.fnGetNowPeriodYearMonth(@sMainCompNo)

	SELECT @sCreditExpiryDay = CONVERT(INT, wValue)
	FROM dbo.mSysTable
	WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY'

    SELECT  
		wCurr AS wCurrCode,
        wToCurr AS wToCurrCode,
        wFxRate,
        'D' AS wRateType
    INTO #sCurrRate
    FROM dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now())
		
    SELECT @sLstSixYearMth = dbo.fnAddYearMth(@sYearMth, -6);


    SELECT 
		TOP 1
        @sBossCName = wCName
    FROM mAgent
    WHERE 
		wAuthIdentity = 'BOSS'
        AND wStatus != 'T'
		AND wUpLvlAgentCodeIn = @pAgentCodeIn

	-- AgentType Ratio

    DECLARE @sRatioGambler NUMERIC(18, 4);

	CREATE TABLE #sTableRatio (
	    wAgentCodeIn		VARCHAR(14),
		wAgentCount			INT,
		wGamblersCount		INT,
		wAgentCapital		NUMERIC(18, 4),
		wGamblersCapital	NUMERIC(18, 4),	 
		wYearMonth			VARCHAR(6)
	)
	
	INSERT INTO #sTableRatio (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wYearMonth)
	EXEC [spq].[GetAgentTypeRatio] @pAgentCodeIn

    SELECT
    	@sRatioGambler = SUM(wGamblersCount) / SUM(wGamblersCount + wAgentCount)
    FROM
    	#sTableRatio
    WHERE
    	wGamblersCount + wAgentCount > 0
	
    SET @sRatioGambler = ISNULL(@sRatioGambler * 100, 0)
	---------------------------

	;WITH cteAllCreditControlBookmark AS (
		SELECT 
			RowID, wType, wActive, wBookmarkTeam, wAgentCodeIn FROM dbo.eCreditControlBookmark AS ecb WITH (nolock)
		WHERE 
			wType = 'AGENT'
        AND wActive = 'A'
        AND wBookmarkTeam IN ('A','B','G')
        AND wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT RowID, wType, wActive, wBookmarkTeam, wAgentCodeIn FROM arch.vwCreditControlBookmark AS vcb WITH (nolock)
		WHERE 
			wType = 'AGENT'
        AND wActive = 'A'
        AND wBookmarkTeam IN ('A','B','G')
        AND wAgentCodeIn = @pAgentCodeIn
	)
	SELECT * INTO #sAllCreditControlBookmark
	FROM cteAllCreditControlBookmark bk WITH (nolock)

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wShareDate, wCreditExpiryDate, wCurDateTime, wStatus, wCreateDate, wUpdDt 
		FROM dbo.eCreditTran AS ect WITH (nolock) WHERE wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT RowID, wAgentCodeIn, wShareDate, wCreditExpiryDate, wCurDateTime, wStatus, wCreateDate, wUpdDt  
		FROM arch.vwCreditTran AS vct WITH (nolock) WHERE wAgentCodeIn = @pAgentCodeIn
	)
	SELECT * INTO #sAllCreditTran
	FROM cteAllCreditTran WITH (nolock)
	--------------------------------------------------------------------	
    SELECT 
		TOP 1
        @wShareDate = MAX(ec.wShareDate),
		@sCreditExpiryDate = ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, MAX(ec.wCurDateTime))))
    FROM #sAllCreditTran ec
    WHERE 
		wStatus = 'O'
	GROUP BY ec.wAgentCodeIn,
		ec.wCreditExpiryDate


	SELECT 
		TOP 1
        @sCreditDate = ec.wCreateDate
    FROM #sAllCreditTran ec
	ORDER BY ec.wUpdDt

	SELECT 
		TOP 1
		@sCreditExpiryDate = ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, ec.wCurDateTime)))
    FROM #sAllCreditTran ec
    WHERE 
		wStatus = 'O'
	ORDER BY ec.wUpdDt desc
	
    SELECT 
		@wChipStoreAmt = SUM(wStoreCashChip * er.wFxRate),
        @wHoldChipAmt = SUM(wHoldChipAmt * er.wFxRate)
    FROM dbo.mAgentBal mab
	INNER JOIN #sCurrRate er 
		ON mab.wCurrCode = er.wCurrCode
    WHERE 
		wAgentCodeIn = @pAgentCodeIn

	;WITH cteAllChipTran AS (
		SELECT RowID, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wCurrCode, wAgentCodeIn, wTranType, wStatus, wType FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wCurrCode, wAgentCodeIn, wTranType, wStatus, wType FROM arch.vwChipTran AS vct WITH (nolock) 
	)
    SELECT
		@wChipIAmt = SUM(ISNULL(wCashChip, 0) + ISNULL(wNNChip, 0) - ISNULL(wTotSetAmt_Cash, 0) - ISNULL(wTotSetAmt_NN, 0) * er.wFxRate)
    FROM cteAllChipTran ect
	INNER JOIN #sCurrRate er 
		ON ect.wCurrCode = er.wCurrCode
    WHERE 
		wAgentCodeIn = @pAgentCodeIn
        AND wTranType = 'CS'
        AND wStatus = 'O'
        AND wType = 'I'

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@sYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;
							
	;WITH cteAllSettleTranDtlSum_TryRun AS (
		SELECT RowID, wComm, wTranType, wSettleCurrCode, wAgentCodeIn, wSettleTranNo FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
	    WHERE
			wTranType = 'H_Paid'
        AND 
			wAgentCodeIn = @pAgentCodeIn
        AND 
			wSettleTranNo LIKE '%' + @sYearMth + '%'
		UNION ALL
		SELECT RowID, wComm, wTranType, wSettleCurrCode, wAgentCodeIn, wSettleTranNo FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) 
		WHERE 
			@sUseArcheSettleTran_TryRun = 'Y'
		AND
			wTranType = 'H_Paid'
        AND 
			wAgentCodeIn = @pAgentCodeIn
        AND 
			wSettleTranNo LIKE '%' + @sYearMth + '%'
	)
    SELECT 
		@wComm = SUM(ISNULL(wComm, 0) * er.wFxRate)
    FROM cteAllSettleTranDtlSum_TryRun sds
	INNER JOIN #sCurrRate er ON sds.wSettleCurrCode = er.wCurrCode
    GROUP BY wAgentCodeIn

	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sLstSixYearMth, '01'))
	SET @sTable = 'eSettleTran';
	SET @sDateTime = CONCAT(@sLstSixYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;
								
    ;WITH cteAllSettleTran AS (
	   SELECT wSettleTranNo, wAgentCodeIn, wYearMth FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT wSettleTranNo, wAgentCodeIn, wYearMth FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
    ), cteAllSettleTranDtlSum AS (
		SELECT RowID, wComm, wTranType, wSettleCurrCode, wAgentCodeIn, wSettleTranNo FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wComm, wTranType, wSettleCurrCode, wAgentCodeIn, wSettleTranNo FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
	)
    SELECT 
		@wComm = @wComm + SUM(ISNULL(wComm, 0) * er.wFxRate)
    FROM cteAllSettleTranDtlSum sds
	INNER JOIN #sCurrRate er 
		ON sds.wSettleCurrCode = er.wCurrCode
	INNER JOIN cteAllSettleTran sdt 
		ON sds.wSettleTranNo = sdt.wSettleTranNo  
		AND sdt.wAgentCodeIn = sds.wAgentCodeIn
    WHERE 
		wTranType = 'H_Paid'
		AND sdt.wAgentCodeIn = @pAgentCodeIn
		AND ( wYearMth <= @sYearMth AND wYearMth>= @sLstSixYearMth)
    GROUP BY sds.wAgentCodeIn


    SELECT 
		@sIsBlackList = ISNULL(wCreditBlackList, 'N')
    FROM dbo.mAgentExt
    WHERE 
		wAgentCodeIn = @pAgentCodeIn

    SELECT 
		@sIsBookmark = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
        @sBookmarkTeam = bk.wBookmarkTeam
    FROM #sAllCreditControlBookmark bk
    WHERE 
		bk.wType = 'AGENT'
        AND bk.wActive = 'A'
        AND bk.wBookmarkTeam = 'A'
        AND bk.wAgentCodeIn = @pAgentCodeIn

    SELECT  
		@sIsAttention = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
        @sAttentionTeam = bk.wBookmarkTeam
    FROM #sAllCreditControlBookmark bk
    WHERE 
		bk.wType = 'AGENT'
        AND bk.wActive = 'A'
        AND bk.wBookmarkTeam = 'B'
        AND bk.wAgentCodeIn = @pAgentCodeIn

	SELECT  
		@sIsGroup = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
        @sGroupTeam = bk.wBookmarkTeam
    FROM #sAllCreditControlBookmark bk
    WHERE 
		bk.wType = 'AGENT'
        AND bk.wActive = 'A'
        AND bk.wBookmarkTeam = 'G'
        AND bk.wAgentCodeIn = @pAgentCodeIn


	SELECT 
		ma.wAgentCodeIn, 
		ma.wCName AS wAgentCName,
		@sBossCName AS wBossCName,
        (CASE WHEN (ma.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
															     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE country.wCName END) AS wNationality,
        ma.wBirthDate AS wBirthDate,
		ma.wCreateDate,
        ml2.wTitle AS wLang,
        ma.wTel AS wTel,
        ma2.wAgentCode AS wUpAgentCode,
		@wShareDate AS wShareDate,
		@sCreditDate AS wCreditDate,
		@sCreditExpiryDate AS wCreditExpiryDate,
		CAST(@sRatioGambler AS INT) AS wRatioGambler,
        @wChipStoreAmt AS wChipStoreAmt,
        @wHoldChipAmt AS wHoldChipAmt,
        @wChipIAmt AS wChipIAmt,
        @wComm AS wComm,
        @sIsBlackList AS wIsBlackList,
        @sIsBookmark AS wIsBookmark,
		@sBookmarkTeam AS wBookmarkTeam,
        @sIsAttention AS wIsAttention,
		@sAttentionTeam AS wAttentionTeam,
		@sIsGroup AS wIsGroup,
		@sGroupTeam AS wGroupTeam,
		ISNULL(ass.wMainResponseStaff, '') AS wMainResponseStaff,
		ISNULL(ass.wBdGroup, '') AS wBdGroup,
		ISNULL(ass.wMarketResponseStaff, '') AS wMarketResponseStaff,
		ISNULL(ass.wOverseaResponseStaff, '') AS wOverseaResponseStaff
    FROM dbo.mAgent ma
	INNER JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN mCountryDtl cd_Pro 
		ON mae.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_City 
		ON mae.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_Coun 
		ON mae.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_Street 
		ON mae.wStreetCode = cd_Street.wCountryDtlCode
    LEFT JOIN dbo.mLookUp ml2 
		ON ma.wLang1 = ml2.wCode
			AND ml2.wType = 'ACCT_SPOKEN'
			AND ml2.wActive = 'Y'
    LEFT JOIN dbo.mAgent ma2 
		ON ma2.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	LEFT JOIN mAgentAssistance ass
		ON ass.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN mCountry country
		ON ma.wNationality = country.wCountryCode
    WHERE   
		ma.wAgentCodeIn = @pAgentCodeIn

	IF OBJECT_ID('tempdb..#sAllCreditControlBookmark') IS NOT NULL 
		DROP TABLE #sAllCreditControlBookmark
	IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
		DROP TABLE #sAllCreditTran;
END

GO
