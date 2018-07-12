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
    	wAgentCName				NVARCHAR(30),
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
		
    SELECT @sLstSixYearMth = CONVERT(VARCHAR(6), DATEADD(MONTH, -6, CONVERT(DATETIME, LEFT(@sYearMth, 4) + '/' + RIGHT(@sYearMth, 2) + '/01')), 112)


    SELECT 
		TOP 1
        @sBossCName = wCName
    FROM mAgent
    WHERE 
		wAuthIdentity = 'BOSS'
        AND wStatus != 'T'
		AND wUpLvlAgentCodeIn = @pAgentCodeIn

    DECLARE @sRatioGambler NUMERIC(18, 4);
    DECLARE @sTableRatio TABLE
    (
        wRowID INT,
        wYearMth VARCHAR(6),
        wCntGambler INT,
        wCntAgent INT
    )

    INSERT INTO @sTableRatio
	EXEC spq.GetAgentSummaryCustRatio '', '', @pAgentCodeIn, 0, '', 'macau', @sYearMth

    SELECT
		@sRatioGambler = CAST(SUM(wCntGambler) AS NUMERIC(18, 4)) / CAST(SUM(wCntGambler + wCntAgent) AS NUMERIC(18, 4))
    FROM @sTableRatio
    WHERE 
		wCntGambler + wCntAgent > 0

    SET @sRatioGambler = ISNULL(@sRatioGambler * 100, 0)
	--------------------------------------------------------------------

	
    SELECT 
		TOP 1
        @wShareDate = MAX(ec.wShareDate),
		@sCreditExpiryDate = ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, MAX(ec.wCurDateTime))))
    FROM dbo.eCreditTran ec
    WHERE 
		wAgentCodeIn = @pAgentCodeIn
        AND wStatus = 'O'
	GROUP BY ec.wAgentCodeIn,
		ec.wCreditExpiryDate


	SELECT 
		TOP 1
        @sCreditDate = ec.wCreateDate
    FROM dbo.eCreditTran ec
    WHERE 
		wAgentCodeIn = @pAgentCodeIn
	ORDER BY ec.wUpdDt

	SELECT 
		TOP 1
		@sCreditExpiryDate = ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, ec.wCurDateTime)))
    FROM dbo.eCreditTran ec
    WHERE 
		wAgentCodeIn = @pAgentCodeIn
        AND wStatus = 'O'
	ORDER BY ec.wUpdDt desc
	
    SELECT 
		@wChipStoreAmt = SUM(wStoreCashChip * er.wFxRate),
        @wHoldChipAmt = SUM(wHoldChipAmt * er.wFxRate)
    FROM dbo.mAgentBal mab
	INNER JOIN #sCurrRate er 
		ON mab.wCurrCode = er.wCurrCode
    WHERE 
		wAgentCodeIn = @pAgentCodeIn

    SELECT
		@wChipIAmt = SUM(ISNULL(wCashChip, 0) + ISNULL(wNNChip, 0) - ISNULL(wTotSetAmt_Cash, 0) - ISNULL(wTotSetAmt_NN, 0) * er.wFxRate)
    FROM eChipTran ect
	INNER JOIN #sCurrRate er 
		ON ect.wCurrCode = er.wCurrCode
    WHERE 
		wAgentCodeIn = @pAgentCodeIn
        AND wTranType = 'CS'
        AND wStatus = 'O'
        AND wType = 'I'

    SELECT 
		@wComm = SUM(ISNULL(wComm, 0) * er.wFxRate)
    FROM dbo.eSettleTranDtlSum_TryRun sds
	INNER JOIN #sCurrRate er ON sds.wSettleCurrCode = er.wCurrCode
    WHERE   
		wTranType = 'H_Paid'
        AND wAgentCodeIn = @pAgentCodeIn
        AND wSettleTranNo LIKE '%' + @sYearMth + '%'
    GROUP BY wAgentCodeIn
		
    SELECT 
		@wComm = @wComm + SUM(ISNULL(wComm, 0) * er.wFxRate)
    FROM dbo.eSettleTranDtlSum sds
	INNER JOIN #sCurrRate er 
		ON sds.wSettleCurrCode = er.wCurrCode
	INNER JOIN eSettleTran sdt 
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
    FROM eCreditControlBookmark bk
    WHERE 
		bk.wType = 'AGENT'
        AND bk.wActive = 'A'
        AND bk.wBookmarkTeam = 'A'
        AND bk.wAgentCodeIn = @pAgentCodeIn

    SELECT  
		@sIsAttention = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
        @sAttentionTeam = bk.wBookmarkTeam
    FROM eCreditControlBookmark bk
    WHERE 
		bk.wType = 'AGENT'
        AND bk.wActive = 'A'
        AND bk.wBookmarkTeam = 'B'
        AND bk.wAgentCodeIn = @pAgentCodeIn

	SELECT  
		@sIsGroup = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
        @sGroupTeam = bk.wBookmarkTeam
    FROM eCreditControlBookmark bk
    WHERE 
		bk.wType = 'AGENT'
        AND bk.wActive = 'A'
        AND bk.wBookmarkTeam = 'G'
        AND bk.wAgentCodeIn = @pAgentCodeIn


	SELECT 
		ma.wAgentCodeIn, 
		ma.wCName AS wAgentCName,
		@sBossCName AS wBossCName,
        (CASE WHEN (ma.wNationality = 'CHN') THEN ml.wTitle ELSE country.wCName END) AS wNationality,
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
    LEFT JOIN dbo.mLookUp ml 
		ON ma.wProvince = ml.wCode
			AND ml.wType = 'PROVI'
			AND ml.wActive = 'Y'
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

END