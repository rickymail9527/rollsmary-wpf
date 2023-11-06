SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--select wType, * from mAgent where wAgentCode_Old like N'%16666%'

CREATE PROCEDURE  [apiGet].[Finance_GetAgentMarkerSummary]
(	
	/*
		Finance App
		3.1 Get Agent Marker Summary  戶口貸款
	*/
	-- exec [apiGet].[Finance_GetAgentMarkerSummary] '10000000015857'
	-- exec [apiGet].[Finance_GetAgentMarkerSummary] '9500020250'
	-- exec [apiGet].[Finance_GetAgentMarkerSummary] '1000010180'
	@pAgentCodeIn varchar(14),
	@pAppType VARCHAR(20)=''
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN
    SET NOCOUNT ON;

    --FOR DBML

    declare  @sRtnLst as TABLE
    (
		wTotalMarkerinHKD		NUMERIC(18,4) default 0,
       	wAgentCodeIn			VARCHAR(14),						-- 戶口
    	wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
    	wCurrCode				VARCHAR(3),							-- 貨幣
    	wCreditTotal			NUMERIC(18,4) default 0,			-- 總批額([批+U可簽]+營運+海外+股本+月息+娛樂場額+個人)
    	wCredit					NUMERIC(18,4) default 0,			-- 批額([批+U可簽])
    	wCreditCapital			NUMERIC(18,4) default 0,			-- U可簽額
    	wCapital				NUMERIC(18,4) default 0,			-- 股本
    	wCapitalF				NUMERIC(18,4) default 0,			-- 海外股本
    	wMthInterest			NUMERIC(18,4) default 0,			-- 月息
    	wMasterCasinoCredit		NUMERIC(18,4) default 0,			-- 娛樂場
    	wCreditC				NUMERIC(18,4) default 0,			-- 個人借貸	
    	wCreditO				NUMERIC(18,4) default 0,			-- 營運借貸			
    	wCreditF				NUMERIC(18,4) default 0,			-- 海外借貸		
        wIOU					NUMERIC(18,4) default 0,			-- IOU(自己)
    	wIOUDnLvl				NUMERIC(18,4) default 0,			-- 下線IOU(不包括自己)
    	wIOUOverdue				NUMERIC(18,4) default 0,			-- 過期IOU(自己)
    	wIOUOverdueDnLvl		NUMERIC(18,4) default 0,			-- 下線過期IOU(不包括自己)
        wIOUPenalty				NUMERIC(18,4) default 0,			-- 罰息(自己)
    	wIOUPenaltyDnLvl		NUMERIC(18,4) default 0,			-- 下線罰息(不包括自己)
    	wFreezeAmtTotal			NUMERIC(18,4) default 0,			-- 凍結貸款(自己+下線)
    	wFreezeAmt				NUMERIC(18,4) default 0,			-- 凍結貸款(自己)
    	wFreezeAmtUnderLine		NUMERIC(18,4) default 0,			-- 凍結貸款(下線不包括自己)
    	wFreezePenaltyTotal		NUMERIC(18,4) default 0,			--凍結罰息(自己+下線)
    	wFreezePenalty			NUMERIC(18,4) default 0,			--凍結罰息(自己)
    	wFreezePenaltyUnderLine	NUMERIC(18,4) default 0				--凍結罰息(下線)
    );
    --select * from @sRtnLst
  --  return


    DECLARE @sAgentCodeIn VARCHAR(14);

    CREATE TABLE #sCurrLst (
	   wAgentCodeIn VARCHAR(14),
	   wCurrCode	 VARCHAR(3)
    );

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    --------------------------------------------------------------------------------------------------------------------------------
    --匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	
	CREATE TABLE #tmpCurrRate_Chip
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	

	---------------------------------------------------------------------------------------------------------------------
	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')
	INSERT INTO #tmpCurrRate_Chip        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')
	
	---------------------------------------------------------------------------------------------------
	-- AppType Handle
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)

	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@pAppType = 'MACAU' OR mc.wLocation <> 'macau' OR @pAppType = '') 
		AND (@pAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau' OR @pAppType = '')

	---------------------------------------------------------------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6);
    DECLARE @sCutOffDate DATETIME;
    DECLARE
	   @pYear	 VARCHAR(4),
	   @pMonth VARCHAR(2);

    -- Check Agent Exists
    IF NOT EXISTS (SELECT ma.wAgentCodeIn FROM dbo.mAgent ma WITH (NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn)
    BEGIN
	   SELECT * FROM @sRtnLst;
	   RETURN;
    END;

    -- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn;

    -- Get Current Date of Shift
    SET @sCutOffDate = CONVERT(DATE, GETDATE());

    INSERT INTO #sCurrLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('AUD'), ('KRW'), ('PHP'), ('USD');

    UPDATE #sCurrLst SET wAgentCodeIn = @sAgentCodeIn;

    SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
    SET @pYear = CONVERT(VARCHAR(4), YEAR(@sCutOffDate));
    SET @pMonth = RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
    --######Testing purpose
    --SET @sYearMth = '201405';
    --set @pYear = '2014'
    --set @pMonth = '05'

    DECLARE
	   @sAgentCode NVARCHAR(20),
	   @sType		VARCHAR(10);
    SELECT @sAgentCode = ma.wAgentCode, @sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn;
    IF (@sType != 'AGENT')
    BEGIN
	   SELECT @sAgentCodeIn = ma.wAgentCodeIn
	   FROM dbo.mAgent ma
	   WHERE ma.wAgentCode = @sAgentCode
		    AND ma.wType = 'AGENT'
		    AND ma.wStatus = 'A';
    END;

    --Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
    -- dbo.fnGetLevelListWithFilter 有performance issue? 轉用直get agentlevel 睇睇咩情況
    --SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')
    SELECT *
    INTO #subAgentCodeIn
    FROM dbo.mAgentLevel
    WHERE wLvlAgentCodeIn = @sAgentCodeIn
		AND ((   wExpireYearMth >= @sYearMth
			    AND wEffectYearMth <= @sYearMth
			)
			OR ISNULL(wExpireYearMth, '') = ''
		    );

    --------------------------------------------------------------------------------------------------------------------------------
       SELECT
	   IOU.wAgentCodeIn,
	   IOU.wCurrCode,
	   IOU.wIOU,
	   IOU.wIOUOverdue
    INTO #sIOU
    FROM
    (   SELECT
		  e.wAgentCodeIn AS wAgentCodeIn,
		  e.wCurrCode AS wCurrCode,
		  ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0) AS wIOU,
		  (CASE
			   WHEN DATEADD(d, e.wCreditDay - 1, CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) < @sCutOffDate THEN ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0)
			   ELSE 0
		   END
		  ) AS wIOUOverdue
	   FROM dbo.eIOUTran e WITH (NOLOCK)
	   INNER JOIN @sCompList scl ON scl.wCompNo = e.wCompNo
	   INNER JOIN #subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
	   WHERE e.wTranType IN ('SO', 'IO', 'CIO', 'PO')
		    --AND
		    --	e.wStatus = 'O'
		    AND CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		    AND ((   e.wStatus = 'O'
				   OR CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate
			    )
			   )
	   --and isnull(e.wBadDebt, 'N') = 'N'
	   -- Special IOU
	   UNION ALL
	   SELECT
		  e.wAgentCodeIn AS wAgentCodeIn,
		  e.wCurrCode AS wCurrCode,
		  ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0) AS wIOU,
		  (CASE
			   WHEN DATEADD(d, e.wCreditDay - 1, CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) < @sCutOffDate THEN ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0)
			   ELSE 0
		   END
		  ) AS wIOUOverdue
	   FROM dbo.eSpecialIOUTran e WITH (NOLOCK)
	   INNER JOIN @sCompList scl ON scl.wCompNo = e.wCompNo
	   INNER JOIN #subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
	   WHERE e.wTranType IN ('SO', 'IO', 'CIO', 'PO')
		    --e.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
		    AND e.wType IN ('Y', 'F')
		    --AND
		    --	wCheckOutDateTime IS NOT NULL
		    --AND
		    --	e.wStatus = 'O'
		    AND CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		    AND ((   e.wStatus = 'O'
				   OR CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate
			    )
			   )
    ) AS IOU;


    SELECT
	   ioup.wAgentCodeIn,
	   ioup.wCurrCode,
	   ioup.wCurPenalty,
	   ioup.wTotSettleAmt
    INTO #sIOUPenalty
    FROM dbo.eIOUPenalty ioup WITH (NOLOCK)
	INNER JOIN @sCompList scl ON scl.wCompNo = ioup.wCompNo
    INNER JOIN #subAgentCodeIn al ON ioup.wAgentCodeIn = al.wAgentCodeIn
    WHERE ioup.wDisable_Current = 0
		AND ioup.wDisable_Permanent = 0
		AND ioup.wStatus = 'O'
		AND ioup.wDisable_Current = 0
		AND ioup.wDisable_Permanent = 0
		AND ioup.wActionType = ''
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	SELECT
		rn.wAgentCodeIn,
		rn.wCurrCode,
		SUM(rn.wIOU) AS wIOU,
		SUM(rn.wIOUOverdue) AS wIOUOverdue
	INTO #sIOUList
	FROM #sIOU AS rn
	WHERE rn.wAgentCodeIn = @sAgentCodeIn
	GROUP BY rn.wAgentCodeIn,
			rn.wCurrCode
    
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU Under (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	;WITH cteIOUDnLvl AS
    (
	   SELECT
		  rn.wAgentCodeIn,
		  rn.wCurrCode,
		  SUM(rn.wIOU) AS wIOU,
		  SUM(rn.wIOUOverdue) AS wIOUOverdue
	   FROM #sIOU AS rn
	   WHERE rn.wAgentCodeIn <> @sAgentCodeIn
	   GROUP BY rn.wAgentCodeIn,
			  rn.wCurrCode
    )
	SELECT
		@sAgentCodeIn AS wAgentCodeIn,
		cteIOUDnLvl.wCurrCode,
		SUM(cteIOUDnLvl.wIOU) AS wIOU,
		SUM(cteIOUDnLvl.wIOUOverdue) AS wIOUOverdue
	INTO #sIOUDnLvlHdr
	FROM cteIOUDnLvl
	GROUP BY cteIOUDnLvl.wCurrCode
	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sTotalMarkerinHKD NUMERIC(18,4)
	--SELECT @sTotalMarkerinHKD =  SUM((ISNULL(i.wIOU, 0) + ISNULL(id.wIOU, 0)) * (1 / curr.wFxRate))
	--FROM #sCurrLst cl
	--	LEFT JOIN #sIOUList AS i ON cl.wAgentCodeIn = i.wAgentCodeIn AND cl.wCurrCode = i.wCurrCode
	--	LEFT JOIN #sIOUDnLvlHdr AS id ON cl.wAgentCodeIn = id.wAgentCodeIn AND cl.wCurrCode = id.wCurrCode
	--	Left JOIN #tmpCurrRate curr ON curr.wToCurrCode = cl.wCurrCode

	SELECT @sTotalMarkerinHKD = SUM((mai.wAmount - mai.wFreezeAmt - mai.wTotSetAmt) * (1 / curr.wFxRate))
	FROM RollsMary.dbo.mAgentIOU mai
	INNER JOIN #subAgentCodeIn saci
		ON saci.wAgentCodeIn = mai.wAgentCodeIn
	INNER JOIN @sCompList scl
		ON scl.wCompNo = mai.wCompNo
	Inner JOIN #tmpCurrRate curr 
		ON mai.wCurrCode = curr.wToCurrCode
	--------------------------------------------------------------------------------------------------------------------------------
	SELECT
		ct.wAgentCodeIn,
		ct.wCurrCode,
		ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) AS wCredit, --批額(批+U可簽)			
		ISNULL(ct.wCreditCapitalAmt, 0) AS wCreditCapital,				  --批額(U可簽額)
		ISNULL(ct.wCapitalAmt, 0) AS wCapital,						  --批額(股本)
		ISNULL(ct.wForeignCapitalAmt, 0) AS wCapitalF,				  --批額(海外)
		ISNULL(ct.wMthInterestAmt, 0) AS wMthInterest,				  --批額(月息)
		ISNULL(ct.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCredit,		  --批額(娛樂場額)
		ISNULL(ct.wCashLoanAmt, 0) AS wCreditC,						  --批額(個人)
		ISNULL(ct.wCreditAmtYellow, 0) AS wCreditO,					  --批額(營運)
		ISNULL(ct.wCreditAmtForeign, 0) AS wCreditF					  --海外股本
	INTO #sCredit
	FROM dbo.eCreditTran ct
	INNER JOIN @sCompList scl ON scl.wCompNo = ct.wCompNo
	WHERE ct.wAgentCodeIn = @sAgentCodeIn
		AND ct.wStatus = 'O'
	--------------------------------------------------------------------------------------------------------------------------------
	SELECT
		ioup.wAgentCodeIn,
		ioup.wCurrCode,
		SUM(ISNULL(ioup.wCurPenalty, 0) - ISNULL(ioup.wTotSettleAmt, 0)) AS wIOUPenalty
	INTO #sIOUPenaltyGrp
	FROM #sIOUPenalty AS ioup
	WHERE ioup.wAgentCodeIn = @sAgentCodeIn
	--AND 
	--	wMType = 'IOU'
	GROUP BY ioup.wAgentCodeIn,
			ioup.wCurrCode
	--------------------------------------------------------------------------------------------------------------------------------

	;WITH cteIOUPenaltyDnLvl AS
    (
	   SELECT
		  ioup.wAgentCodeIn,
		  ioup.wCurrCode,
		  SUM(ISNULL(ioup.wCurPenalty, 0) - ISNULL(ioup.wTotSettleAmt, 0)) AS wIOUPenalty
	   FROM #sIOUPenalty AS ioup
	   WHERE ioup.wAgentCodeIn <> @sAgentCodeIn
	   --AND 
	   --	wMType = 'IOU'
	   GROUP BY ioup.wAgentCodeIn,
			  ioup.wCurrCode
    )
	SELECT
		@sAgentCodeIn AS wAgentCodeIn,
		cteIOUPenaltyDnLvl.wCurrCode,
		SUM(cteIOUPenaltyDnLvl.wIOUPenalty) AS wIOUPenalty
	INTO #sIOUPenaltyDnLvlHdr
	FROM cteIOUPenaltyDnLvl
	GROUP BY cteIOUPenaltyDnLvl.wCurrCode
	--------------------------------------------------------------------------------------------------------------------------------
	SELECT
		wAgentCodeIn = @sAgentCodeIn,
		cap.wCurrCode,
		wFreezeAmtTotal = SUM(CASE WHEN cap.wType = 'F' THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
		wFreezeAmt = SUM(CASE WHEN cap.wType = 'F' AND cap.wAgentCodeIn = @sAgentCodeIn THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
		wFreezeAmtUnderLine = SUM(CASE WHEN cap.wType = 'F' AND cap.wAgentCodeIn <> @sAgentCodeIn THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END)
	INTO #sFreezeIOU
	FROM dbo.eCapitalTran cap WITH (NOLOCK)
	INNER JOIN @sCompList scl ON scl.wCompNo = cap.wCompNo
	INNER JOIN dbo.mSettlePeriod p WITH (NOLOCK) ON p.wPeriodCodeIn = cap.wPeriodCodeIn
	INNER JOIN #subAgentCodeIn al ON cap.wAgentCodeIn = al.wAgentCodeIn
	WHERE p.wYear + p.wMonth <= @sYearMth
	--and cap.wAgentCodeIn =@sAgentCodeIn
	GROUP BY cap.wCurrCode
	--------------------------------------------------------------------------------------------------------------------------------
	SELECT
		wAgentCodeIn = @pAgentCodeIn,
		wCurrCode = eipadt.wCurrCode,
		wFreezePenalty = SUM(IIF(eipadt.wAgentCodeIn = @pAgentCodeIn, eipadt.wAmount, 0)),
		wFreezePenaltyUnderLine = SUM(IIF(eipadt.wAgentCodeIn = @pAgentCodeIn, 0, eipadt.wAmount)),
		wFreezePenaltyTotal = SUM(IIF(eipadt.wAgentCodeIn = @pAgentCodeIn, eipadt.wAmount, 0)) + SUM(IIF(eipadt.wAgentCodeIn = @pAgentCodeIn, 0, eipadt.wAmount))
	INTO #sFreezePenalty
	FROM dbo.eIOUPenaltyAgentDtlTran AS eipadt
	INNER JOIN #subAgentCodeIn AS saci ON saci.wAgentCodeIn = eipadt.wAgentCodeIn
	GROUP BY eipadt.wCurrCode
    --------------------------------------------------------------------------------------------------------------------------------
   
	INSERT INTO @sRtnLst
	(
	    wTotalMarkerinHKD,
	    wAgentCodeIn,
	    wCurrCode_TT,
	    wCurrCode,
	    wCreditTotal,
	    wCredit,
	    wCreditCapital,
	    wCapital,
	    wCapitalF,
	    wMthInterest,
	    wMasterCasinoCredit,
	    wCreditC,
	    wCreditO,
	    wCreditF,
	    wIOU,
	    wIOUDnLvl,
	    wIOUOverdue,
	    wIOUOverdueDnLvl,
	    wIOUPenalty,
	    wIOUPenaltyDnLvl,
	    wFreezeAmtTotal,
	    wFreezeAmt,
	    wFreezeAmtUnderLine,
	    wFreezePenaltyTotal,
	    wFreezePenalty,
	    wFreezePenaltyUnderLine
	)
   SELECT
	   @sTotalMarkerinHKD AS wTotalMarkerinHKD,
	   ISNULL(i.wAgentCodeIn, @sAgentCodeIn) AS wAgentCodeIn,
	   'TT_CURRENCY' AS wCurrCode_TT,
	   cl.wCurrCode,
	   ISNULL(c.wCredit + c.wCapital + c.wCapitalF + c.wMthInterest + c.wMasterCasinoCredit + c.wCreditC + c.wCreditO, 0) AS wCreditTotal,
	   ISNULL(c.wCredit, 0) AS wCredit,
	   ISNULL(c.wCreditCapital, 0) AS wCreditCapital,
	   ISNULL(c.wCapital, 0) + ISNULL(c.wCapitalF, 0) AS wCapital,
	   ISNULL(c.wCapitalF, 0) AS wCapitalF,
	   ISNULL(c.wMthInterest, 0) AS wMthInterest,
	   ISNULL(c.wMasterCasinoCredit, 0) AS wMasterCasinoCredit,
	   ISNULL(c.wCreditC, 0) AS wCreditC,
	   ISNULL(c.wCreditO, 0) AS wCreditO,
	   ISNULL(c.wCreditF, 0) AS wCreditF,
	   ISNULL(i.wIOU, 0) AS wIOU,
	   ISNULL(id.wIOU, 0) AS wIOUDnLvl,
	   ISNULL(i.wIOUOverdue, 0) AS wIOUOverdue,
	   ISNULL(id.wIOUOverdue, 0) AS wIOUOverdueDnLvl,
	   ISNULL(ip.wIOUPenalty, 0) AS wIOUPenalty,
	   ISNULL(ipd.wIOUPenalty, 0) AS wIOUPenaltyDnLvl,
	   ISNULL(freeze.wFreezeAmtTotal, 0) AS wFreezeAmtTotal,
	   ISNULL(freeze.wFreezeAmt, 0) AS wFreezeAmt,
	   ISNULL(freeze.wFreezeAmtUnderLine, 0) AS wFreezeAmtUnderLine,
	   ISNULL(freezepenalty.wFreezePenaltyTotal, 0) AS wFreezePenaltyTotal,
	   ISNULL(freezepenalty.wFreezePenalty, 0) AS wFreezePenalty,
	   ISNULL(freezepenalty.wFreezePenaltyUnderLine, 0) AS wFreezePenaltyUnderLine
    FROM #sCurrLst cl
    LEFT JOIN #sCredit AS c ON c.wCurrCode = cl.wCurrCode
						  AND c.wAgentCodeIn = cl.wAgentCodeIn
    LEFT JOIN #sIOUList AS i ON cl.wAgentCodeIn = i.wAgentCodeIn
					    AND cl.wCurrCode = i.wCurrCode
    LEFT JOIN #sIOUDnLvlHdr AS id ON cl.wAgentCodeIn = id.wAgentCodeIn
							   AND cl.wCurrCode = id.wCurrCode
    LEFT JOIN #sIOUPenaltyGrp AS ip ON cl.wAgentCodeIn = ip.wAgentCodeIn
							  AND cl.wCurrCode = ip.wCurrCode
    LEFT JOIN #sIOUPenaltyDnLvlHdr AS ipd ON cl.wAgentCodeIn = ipd.wAgentCodeIn
									 AND cl.wCurrCode = ipd.wCurrCode
    LEFT JOIN #sFreezeIOU AS freeze ON cl.wAgentCodeIn = freeze.wAgentCodeIn
								AND cl.wCurrCode = freeze.wCurrCode
    LEFT JOIN #sFreezePenalty AS freezepenalty ON freezepenalty.wAgentCodeIn = cl.wAgentCodeIn
										 AND freezepenalty.wCurrCode = cl.wCurrCode

	-------------------------------------------------------------------------------
	-- Handle MACAU Data to HKD only
	IF (@pAppType = 'MACAU')
	BEGIN
		UPDATE stdl
		SET stdl.wCurrCode = 'HKD', 
			stdl.wCreditTotal = stdl.wCreditTotal * tcrc.wFxRate, 
			stdl.wCredit = stdl.wCredit * tcrc.wFxRate, 
			stdl.wCreditCapital = stdl.wCreditCapital * tcrc.wFxRate, 
			stdl.wCapital = stdl.wCapital * tcrc.wFxRate, 
			stdl.wCapitalF = stdl.wCapitalF * tcrc.wFxRate, 
			stdl.wMthInterest = stdl.wMthInterest * tcrc.wFxRate, 
			stdl.wMasterCasinoCredit = stdl.wMasterCasinoCredit * tcrc.wFxRate, 
			stdl.wCreditC = stdl.wCreditC * tcrc.wFxRate, 
			stdl.wCreditO = stdl.wCreditO * tcrc.wFxRate, 
			stdl.wCreditF = stdl.wCreditF * tcrc.wFxRate, 
			stdl.wIOU = stdl.wIOU * (1 / tcr.wFxRate), 
			stdl.wIOUDnLvl = stdl.wIOUDnLvl * (1 / tcr.wFxRate), 
			stdl.wIOUOverdue = stdl.wIOUOverdue * (1 / tcr.wFxRate), 
			stdl.wIOUOverdueDnLvl = stdl.wIOUOverdueDnLvl * (1 / tcr.wFxRate), 
			stdl.wIOUPenalty = stdl.wIOUPenalty * (1 / tcr.wFxRate), 
			stdl.wIOUPenaltyDnLvl = stdl.wIOUPenaltyDnLvl * (1 / tcr.wFxRate), 
			stdl.wFreezeAmtTotal = stdl.wFreezeAmtTotal * (1 / tcr.wFxRate), 
			stdl.wFreezeAmt = stdl.wFreezeAmt * (1 / tcr.wFxRate), 
			stdl.wFreezeAmtUnderLine = stdl.wFreezeAmtUnderLine * (1 / tcr.wFxRate), 
			stdl.wFreezePenaltyTotal = stdl.wFreezePenaltyTotal * (1 / tcr.wFxRate), 
			stdl.wFreezePenalty = stdl.wFreezePenalty * (1 / tcr.wFxRate), 
			stdl.wFreezePenaltyUnderLine = stdl.wFreezePenaltyUnderLine * (1 / tcr.wFxRate)
		--SELECT * 
		FROM @sRtnLst stdl
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wToCurrCode = stdl.wCurrCode
		INNER JOIN #tmpCurrRate_Chip tcrc
			ON tcrc.wCurrCode = stdl.wCurrCode
		WHERE stdl.wCurrCode <> 'HKD'
	END

	-------------------------------------------------------------------------------

	SELECT srl.wTotalMarkerinHKD,
           srl.wAgentCodeIn,
           srl.wCurrCode_TT,
           srl.wCurrCode,
           SUM(srl.wCreditTotal) AS wCreditTotal,
           SUM(srl.wCredit) AS wCredit,
           SUM(srl.wCreditCapital) AS wCreditCapital,
           SUM(srl.wCapital) AS wCapital,
           SUM(srl.wCapitalF) AS wCapitalF,
           SUM(srl.wMthInterest) AS wMthInterest,
           SUM(srl.wMasterCasinoCredit) AS wMasterCasinoCredit,
           SUM(srl.wCreditC) AS wCreditC,
           SUM(srl.wCreditO) AS wCreditO,
           SUM(srl.wCreditF) AS wCreditF,
           SUM(srl.wIOU) AS wIOU,
           SUM(srl.wIOUDnLvl) AS wIOUDnLvl,
           SUM(srl.wIOUOverdue) AS wIOUOverdue,
           SUM(srl.wIOUOverdueDnLvl) AS wIOUOverdueDnLvl,
           SUM(srl.wIOUPenalty) AS wIOUPenalty,
           SUM(srl.wIOUPenaltyDnLvl) AS wIOUPenaltyDnLvl,
           SUM(srl.wFreezeAmtTotal) AS wFreezeAmtTotal,
           SUM(srl.wFreezeAmt) AS wFreezeAmt,
           SUM(srl.wFreezeAmtUnderLine) AS wFreezeAmtUnderLine,
           SUM(srl.wFreezePenaltyTotal) AS wFreezePenaltyTotal,
           SUM(srl.wFreezePenalty) AS wFreezePenalty,
           SUM(srl.wFreezePenaltyUnderLine) AS wFreezePenaltyUnderLine
	FROM @sRtnLst srl	
	GROUP BY srl.wTotalMarkerinHKD,
           srl.wAgentCodeIn,
           srl.wCurrCode_TT,
           srl.wCurrCode
		   
    IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
	   DROP TABLE #sCurrLst;
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	   DROP TABLE #tmpCurrRate;
	IF OBJECT_ID('tempdb..#tmpCurrRate_Chip') IS NOT NULL
	   DROP TABLE #tmpCurrRate_Chip;
    IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
	   DROP TABLE #subAgentCodeIn;
    IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
	   DROP TABLE #sIOU;
    IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
	   DROP TABLE #sIOUPenalty;
    IF OBJECT_ID('tempdb..#sIOUList') IS NOT NULL
	   DROP TABLE #sIOUList;
    IF OBJECT_ID('tempdb..#sIOUDnLvlHdr') IS NOT NULL
	   DROP TABLE #sIOUDnLvlHdr;
    IF OBJECT_ID('tempdb..#sCredit') IS NOT NULL
	   DROP TABLE #sCredit;
    IF OBJECT_ID('tempdb..#sIOUPenaltyGrp') IS NOT NULL
	   DROP TABLE #sIOUPenaltyGrp;
    IF OBJECT_ID('tempdb..#sIOUPenaltyDnLvlHdr') IS NOT NULL
	   DROP TABLE #sIOUPenaltyDnLvlHdr;
    IF OBJECT_ID('tempdb..#sFreezeIOU') IS NOT NULL
	   DROP TABLE #sFreezeIOU;
    IF OBJECT_ID('tempdb..#sFreezePenalty') IS NOT NULL
	   DROP TABLE #sFreezePenalty;
END;






GO
