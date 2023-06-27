SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_CheckInDetail_Offline] (
    /*
    EXEC [spq].[GetAgentSummary_CheckInDetail] '1000010180'
	*/

    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    /*

	declare @Result TABLE  (
	   RowID				    BIGINT,
	   wAgentCodeIn		    VARCHAR(14),
	   wLastTranDt			    DATETIME2(7),
	   wLastTranAction_Title	    NVARCHAR(10),
	   wLastTranAction_TextColor VARCHAR(20),
	   wLastTranAction_BGColor   VARCHAR(20),
	   wLastCheckinDt		    DATETIME2(7),
	   wLastCheckinDays		    INT,
	   wLastCheckinAmtHKD	    NUMERIC(18, 4),
	   wLastCheckinWinLossHKD    NUMERIC(18, 4),
	   wLastCheckinRollingHKD    NUMERIC(18, 4),
	   wCRMCompTimes		    INT,
	   wCRMCompAmtHKD		    NUMERIC(18, 4),
	   wDWTimesLastYear		    INT,
	   wCheckinTimesLastYear	    INT,
	   wCheckinTimesAll		    INT,
	   wRollingHKDLastYear	    NUMERIC(22, 4),
	   wRollingHKDAll		    NUMERIC(22, 4),
	   wWinLossHKDLastYear	    NUMERIC(22, 4),
	   wWinLossHKDAll		    NUMERIC(22, 4),
	   wActivePeriodInDays	    INT,
	   wAvgCheckinStayInDays	    INT,
	   wAvgCheckinAmountHKD	    NUMERIC(22, 4),
	   wCheckinCnt			    INT,
	   wCheckinCntPerDay	    NUMERIC(22, 4),
	   wCheckInInfo		    NVARCHAR(100),
	   wNextCheckInDay		    INT,
	   wRollingHKDThisMonth	    NUMERIC(22, 4),
	   wRollingKeyHKDThisMonth   NUMERIC(22, 4),
	   wWinLossHKDThisMonth	    NUMERIC(22, 4)
    );
	
	   select * from @Result 
	   return;
	--*/

    CREATE TABLE #Result (
	   wAgentCodeIn		    VARCHAR(14),
	   wLastTranDt			    DATETIME2(7),
	   wLastTranAction_Title	    NVARCHAR(10),
	   wLastTranAction_TextColor VARCHAR(20),
	   wLastTranAction_BGColor   VARCHAR(20),
	   wLastCheckinDt		    DATETIME2(7),
	   wLastCheckinDays		    INT,
	   wLastCheckinAmtHKD	    NUMERIC(18, 4),
	   wLastCheckinWinLossHKD    NUMERIC(18, 4),
	   wLastCheckinRollingHKD    NUMERIC(18, 4),
	   wCRMCompTimes		    INT,
	   wCRMCompAmtHKD		    NUMERIC(18, 4),
	   wDWTimesLastYear		    INT,
	   wCheckinTimesLastYear	    INT,
	   wCheckinTimesAll		    INT,
	   wRollingHKDLastYear	    NUMERIC(22, 4),
	   wRollingHKDAll		    NUMERIC(22, 4),
	   wWinLossHKDLastYear	    NUMERIC(22, 4),
	   wWinLossHKDAll		    NUMERIC(22, 4),
	   wActivePeriodInDays	    INT,
	   wAvgCheckinStayInDays	    INT,
	   wAvgCheckinAmountHKD	    NUMERIC(22, 4),
	   wCheckinCnt			    INT,
	   wCheckinCntPerDay	    NUMERIC(22, 4),
	   wCheckInInfo		    NVARCHAR(100),
	   wNextCheckInDay		    INT,
	   wRollingHKDThisMonth	    NUMERIC(22, 4),
	   wRollingKeyHKDThisMonth   NUMERIC(22, 4),
	   wWinLossHKDThisMonth	    NUMERIC(22, 4)
    );

    DECLARE
	   @sLastTranDt			DATETIME2(7),
	   @sLastTranAction_Title	NVARCHAR(10),
	   @sLastTranAction_TextColor VARCHAR(20),
	   @sLastTranAction_BGColor	VARCHAR(20),
	   @sLastCheckinDt			DATETIME2(7),
	   @sLastCheckinDays		INT,
	   @sLastCheckinAmtHKD		NUMERIC(18, 4),
	   @sLastCheckinWinLossHKD	NUMERIC(18, 4),
	   @sLastCheckinRollingHKD	NUMERIC(18, 4),
	   @sCRMCompTimes			INT,
	   @sCRMCompAmtHKD			NUMERIC(18, 4),
	   @sDWTimesLastYear		INT,
	   @sCheckinTimesLastYear	INT,
	   @sCheckinTimesAll		INT,
	   @sRollingHKDLastYear		NUMERIC(22, 4),
	   @sRollingHKDAll			NUMERIC(22, 4),
	   @sWinLossHKDLastYear		NUMERIC(22, 4),
	   @sWinLossHKDAll			NUMERIC(22, 4),
	   @sActivePeriodInDays		INT,
	   @sAvgCheckinStayInDays	INT,
	   @sAvgCheckinAmountHKD		NUMERIC(22, 4),
	   @sCheckinCnt			INT,
	   @sCheckinCntPerDay		NUMERIC(22, 4),
	   @sCheckInInfo			NVARCHAR(100),
	   @sNextCheckInDay			INT,
	   @sRollingHKDThisMonth		NUMERIC(22, 4),
	   @sRollingKeyHKDThisMonth	NUMERIC(22, 4),
	   @sWinLossHKDThisMonth		NUMERIC(22, 4),
	   @sAgentTypeAP		VARCHAR(10) = '';

	DECLARE @sCurMth DATE = dbo.fnUTC8Now();
    DECLARE @sLastYear DATE = CAST(DATEADD(MONTH, -11, @sCurMth) AS DATE);
    DECLARE @sCurrentYearMonth VARCHAR(6) = FORMAT(@sCurMth, 'yyyyMM')

	-- Set All Settle Period
	;WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wPeriodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	)
	SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt INTO #sAllSettlePeriod FROM cteAllSettlePeriod;

	--==API 1.4 START==================================================================------------
	DECLARE
	   @sYear			  VARCHAR(4),
	   @sMonth		  VARCHAR(2),
	   @sStartYearMonth	  VARCHAR(6)

	SELECT
	   @sYear = LEFT(CAST(ma.wCreateDate AS VARCHAR(10)), 4),
	   @sMonth = SUBSTRING(CAST(ma.wCreateDate AS VARCHAR(10)), 6, 2)
    FROM RollsMary.dbo.mAgent AS ma
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    SET @sStartYearMonth = CONCAT(@sYear, @sMonth);
	
	CREATE TABLE #sYearMonth (wYearMonth VARCHAR(6));
    CREATE CLUSTERED INDEX idx_YearMonth
    ON #sYearMonth (wYearMonth);

	CREATE TABLE #sLast12Month (wYearMth VARCHAR(6));
    CREATE CLUSTERED INDEX idx_YearMth ON #sLast12Month (wYearMth);
	
	INSERT INTO #sYearMonth
    SELECT (msp.wYear + msp.wMonth)
    FROM #sAllSettlePeriod AS msp
    WHERE msp.wCompNo = 95
		AND (msp.wYear + msp.wMonth) >= @sStartYearMonth;

	

	INSERT INTO #sLast12Month
	SELECT (msp.wYear + msp.wMonth)
	FROM #sAllSettlePeriod AS msp
	WHERE msp.wCompNo = 95
			AND msp.wEndDate >= @sLastYear
			AND msp.wStartDate <= @sCurMth

    /*************Year Month for Agent*************/

    CREATE TABLE #sTmpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wShareLevel	    INT,
	   wYearMonth	    VARCHAR(6)
    );
    CREATE CLUSTERED INDEX idx_TmpLevelList
    ON #sTmpLevelList
    (
	   wAgentCodeIn,
	   wYearMonth
    );

    INSERT INTO #sTmpLevelList
    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn,
	   mal.wShareLevel,
	   sym.wYearMonth
    FROM RollsMary.dbo.mAgentLevel AS mal
    LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
    INNER JOIN #sYearMonth AS sym ON (	 mal.wEffectYearMth <= sym.wYearMonth
								 AND (   mal.wExpireYearMth = ''
									    OR mal.wExpireYearMth >= sym.wYearMonth
							   )
							  )
    WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn;
	--==API 1.4 END======================================================================---

    ;WITH cteEasyBetSessionID AS(
        	SELECT ett.wSessionID 
			FROM RollsMary.dbo.eTelebetTran ett
			WHERE ett.wAgentCodeIn = @pAgentCodeIn
	),
	cteAllWriteRollTran AS
    (
	   SELECT
		  vrt.RowID,
		  vrt.wTranNo,
		  vrt.wAgentCodeIn,
		  vrt.wRollingKey,
		  vrt.wRolling,
		  vrt.wCurrCode,
		  vrt.wInDateTime,
		  vrt.wOutDateTime,
		  vrt.wStatus,
		  vrt.wDate,
		  vrt.wPeriodCodeIn
	   FROM RollsMary_Offline.arch.vwRollTran vrt WITH (NOLOCK)
	   LEFT JOIN cteEasyBetSessionID cebs
			ON cebs.wSessionID = vrt.wTelbSessionID
       WHERE   vrt.wAgentCodeIn = @pAgentCodeIn
			AND cebs.wSessionID IS NULL
	   UNION ALL
	   SELECT
		  rt.RowID,
		  rt.wTranNo,
		  rt.wAgentCodeIn,
		  rt.wRollingKey,
		  rt.wRolling,
		  rt.wCurrCode,
		  rt.wInDateTime,
		  rt.wOutDateTime,
		  rt.wStatus,
		  rt.wDate,
		  rt.wPeriodCodeIn
	   FROM RollsMary_Offline.dbo.eRollTran rt WITH (NOLOCK)
	   LEFT JOIN cteEasyBetSessionID cebs
			ON cebs.wSessionID = rt.wTelbSessionID
        WHERE   rt.wAgentCodeIn = @pAgentCodeIn
			AND cebs.wSessionID IS NULL
    ),
	cteAllReadRollTran AS
    (
	   SELECT
		  vrt.RowID,
		  vrt.wTranNo,
		  vrt.wAgentCodeIn,
		  vrt.wRollingKey,
		  vrt.wRolling,
		  vrt.wCurrCode,
		  vrt.wInDateTime,
		  vrt.wOutDateTime,
		  vrt.wStatus,
		  vrt.wDate,
		  vrt.wPeriodCodeIn
	   FROM RollsMary.arch.vwRollTran vrt WITH (NOLOCK)
	   LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
	   LEFT JOIN cteEasyBetSessionID cebs
			ON cebs.wSessionID = vrt.wTelbSessionID
       WHERE   wrt.wTranNo IS NULL
			AND vrt.wAgentCodeIn = @pAgentCodeIn
			AND cebs.wSessionID IS NULL
	   UNION ALL
	   SELECT
		  rt.RowID,
		  rt.wTranNo,
		  rt.wAgentCodeIn,
		  rt.wRollingKey,
		  rt.wRolling,
		  rt.wCurrCode,
		  rt.wInDateTime,
		  rt.wOutDateTime,
		  rt.wStatus,
		  rt.wDate,
		  rt.wPeriodCodeIn
	   FROM RollsMary.dbo.eRollTran rt WITH (NOLOCK)
	   LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = rt.wTranNo
	   LEFT JOIN cteEasyBetSessionID cebs
			ON cebs.wSessionID = rt.wTelbSessionID
        WHERE   wrt.wTranNo IS NULL
			AND rt.wAgentCodeIn = @pAgentCodeIn
			AND cebs.wSessionID IS NULL
    ),
	cteAllRollTran AS
    (
	   SELECT
		  RowID,
		  wTranNo,
		  wAgentCodeIn,
		  wRollingKey,
		  wRolling,
		  wCurrCode,
		  wInDateTime,
		  wOutDateTime,
		  wStatus,
		  wDate,
		  wPeriodCodeIn
	   FROM cteAllWriteRollTran
	   UNION ALL
	   SELECT
		  RowID,
		  wTranNo,
		  wAgentCodeIn,
		  wRollingKey,
		  wRolling,
		  wCurrCode,
		  wInDateTime,
		  wOutDateTime,
		  wStatus,
		  wDate,
		  wPeriodCodeIn
	   FROM cteAllReadRollTran
    )
    SELECT rt.* INTO #sAllRollTran FROM cteAllRollTran rt WHERE rt.wAgentCodeIn = @pAgentCodeIn;

    CREATE TABLE #sLastTran (
	   wLastTranDt			    DATETIME2,
	   wLastTranAction_Title	    NVARCHAR(10),
	   wLastTranAction_TextColor VARCHAR(20),
	   wLastTranAction_BGColor   VARCHAR(20)
    );

    WITH cteAllExpTran AS (
		  SELECT wCurDateTime, wExpGroup, wRequestAgentCodeIn FROM RollsMary.dbo.eExpTran AS eet
		  UNION ALL
		  SELECT wCurDateTime, wExpGroup, wRequestAgentCodeIn FROM RollsMary.arch.vwExpTran AS vet
    ), 
    cteAllIOUTran AS (
	   SELECT wCurDateTime, wTranType, wAgentCodeIn FROM RollsMary.dbo.eIOUTran AS eit
	   UNION ALL
	   SELECT wCurDateTime, wTranType, wAgentCodeIn FROM RollsMary.arch.vwIOUTran AS vit
    ),
    cteAllSpecialIOUTran AS (
		SELECT RowID, wCurDateTime, wTranType, wAgentCodeIn FROM RollsMary.dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCurDateTime, wTranType, wAgentCodeIn FROM RollsMary.arch.vwSpecialIOUTran AS vsit
	),
	cteAllWriteChipTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsInternal, wPeriodCodeIn, wDate FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsInternal, wPeriodCodeIn, wDate  FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (nolock)
    ),
	cteAllReadChipTran AS (
		SELECT ect.RowID, ect.wAgentCodeIn, ect.wCurDateTime, ect.wIsInternal, ect.wPeriodCodeIn, ect.wDate FROM RollsMary.dbo.eChipTran AS ect WITH (nolock)
		LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
		WHERE wct.RowID IS NULL
		UNION ALL
		SELECT vct.RowID, vct.wAgentCodeIn, vct.wCurDateTime, vct.wIsInternal, vct.wPeriodCodeIn, vct.wDate FROM RollsMary.arch.vwChipTran AS vct WITH (nolock)
		LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = vct.RowID
		WHERE wct.RowID IS NULL
    ),
	cteAllChipTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsInternal, wPeriodCodeIn, wDate FROM cteAllWriteChipTran
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsInternal, wPeriodCodeIn, wDate  FROM cteAllReadChipTran
    ),
    cteAllWriteCustWinLossTran AS (
	   SELECT ecwlt.RowID, ecwlt.wRollTranNo, ecwlt.wRealStartTime FROM RollsMary_Offline.dbo.eCustWinLossTran AS ecwlt
	   UNION ALL
	   SELECT vcwlt.RowID, vcwlt.wRollTranNo, vcwlt.wRealStartTime FROM RollsMary_Offline.arch.vwCustWinLossTran AS vcwlt
    ),
    cteAllReadCustWinLossTran AS (
	   SELECT ecwlt.RowID, ecwlt.wRollTranNo, ecwlt.wRealStartTime FROM RollsMary.dbo.eCustWinLossTran AS ecwlt
	   LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = ecwlt.RowID
	   WHERE wcwlt.RowID IS NULL
	   UNION ALL
	   SELECT vcwlt.RowID, vcwlt.wRollTranNo, vcwlt.wRealStartTime FROM RollsMary.arch.vwCustWinLossTran AS vcwlt
	   LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = vcwlt.RowID
	   WHERE wcwlt.RowID IS NULL
    ),
    cteAllCustWinLossTran AS (
	   SELECT ecwlt.wRollTranNo, ecwlt.wRealStartTime FROM cteAllWriteCustWinLossTran AS ecwlt
	   UNION ALL
	   SELECT vcwlt.wRollTranNo, vcwlt.wRealStartTime FROM cteAllReadCustWinLossTran AS vcwlt
    )
    INSERT INTO #sLastTran (	 wLastTranDt,
						 wLastTranAction_Title,
						 wLastTranAction_TextColor,
						 wLastTranAction_BGColor
					  )
    (SELECT
	    MAX(cwt.wRealStartTime) AS wDate,
	    N'入場' AS wTitle,
	    '#FFFFFF' AS wText,
	    '#54b65c' AS wBG
	FROM #sAllRollTran AS ert WITH (NOLOCK)
	INNER JOIN cteAllCustWinLossTran cwt ON cwt.wRollTranNo = ert.wTranNo
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
	UNION
	SELECT
	    MAX(ect.wCurDateTime) AS wDate,
	    N'存/取款' AS wTitle,
	    '#FFFFFF' AS wText,
	    '#e5b855' AS wBG
	FROM cteAllChipTran AS ect
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
		 AND ect.wIsInternal = 'N'
	UNION
	SELECT
	    MAX(eet.wCurDateTime) AS wDate,
	    N'消費' AS wTitle,
	    '#FFFFFF' AS wText,
	    '#e565a3' AS wBG
	FROM cteAllExpTran AS eet
	WHERE eet.wExpGroup = 'CRM'
		 AND eet.wRequestAgentCodeIn = @pAgentCodeIn -- 以後要轉做實質做消費既Agent;
	UNION
	SELECT
	    MAX(eit.wCurDateTime) AS wDate,
	    N'出M' AS wTitle,
	    '#FFFFFF' AS wText,
	    '#50c1c9' AS wBG
	FROM cteAllIOUTran AS eit
	WHERE eit.wTranType IN ('IO', 'CIO', 'SO')
		 AND eit.wAgentCodeIn = @pAgentCodeIn
	UNION
	SELECT
	    MAX(esit.wCurDateTime) AS wDate,
	    N'出M' AS wTitle,
	    '#FFFFFF' AS wText,
	    '#50c1c9' AS wBG
	FROM cteAllSpecialIOUTran AS esit
	WHERE esit.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO')
		 AND esit.wAgentCodeIn = @pAgentCodeIn);

    SELECT
	   @sLastTranDt = slt.wLastTranDt,
	   @sLastTranAction_Title = slt.wLastTranAction_Title,
	   @sLastTranAction_TextColor = slt.wLastTranAction_TextColor,
	   @sLastTranAction_BGColor = slt.wLastTranAction_BGColor
    FROM #sLastTran AS slt
    WHERE slt.wLastTranDt = (SELECT MAX(stdt.wLastTranDt) AS mdt FROM #sLastTran AS stdt);

    SELECT * INTO #sCurrCodeLst FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

	;WITH cteAllWriteCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wWinLoss, wRealStartTime FROM RollsMary_Offline.dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRollTranNo, wWinLoss, wRealStartTime FROM RollsMary_Offline.arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	), cteAllReadCustWinLossTran AS (
		SELECT ecwlt.RowID, ecwlt.wRollTranNo, ecwlt.wWinLoss, ecwlt.wRealStartTime FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = ecwlt.RowID
		WHERE wcwlt.RowID IS NULL
		UNION ALL
		SELECT vcwlt.RowID, vcwlt.wRollTranNo, vcwlt.wWinLoss, vcwlt.wRealStartTime FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = vcwlt.RowID
		WHERE wcwlt.RowID IS NULL
	), cteAllCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wWinLoss, wRealStartTime FROM cteAllWriteCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRollTranNo, wWinLoss, wRealStartTime FROM cteAllReadCustWinLossTran AS vcwlt WITH (nolock)
	)
    SELECT
	   @sLastCheckinDt = MAX(ecwlt.wRealStartTime),
	   @sLastCheckinDays = DATEDIFF(DAY, ecwlt.wRealStartTime, dbo.fnUTC8Now()),
	   @sLastCheckinAmtHKD = ert.wRollingKey * ccl.wFxRate,
	   @sLastCheckinWinLossHKD = ISNULL(SUM(ecwlt.wWinLoss) * ccl.wFxRate, 0),
	   @sLastCheckinRollingHKD = ert.wRolling * ccl.wFxRate
    --FROM #sAllRollTran AS ert WITH (NOLOCK)
    --INNER JOIN cteAllCustWinLossTran AS ecwlt ON ecwlt.wRollTranNo = ert.wTranNo
    --INNER JOIN #sLastTran ON wLastTranAction_Title = N'入場'
				--	    AND wLastTranDt = ecwlt.wRealStartTime
	FROM #sLastTran slt
	INNER JOIN cteAllCustWinLossTran ecwlt ON wLastTranDt = ecwlt.wRealStartTime
	INNER JOIN #sAllRollTran ert WITH (NOLOCK) ON ecwlt.wRollTranNo = ert.wTranNo
    INNER JOIN #sCurrCodeLst ccl ON ccl.wCurrCode = ert.wCurrCode
	WHERE wLastTranAction_Title = N'入場'
    GROUP BY ecwlt.wRealStartTime,
		   ert.wRollingKey,
		   --ecwlt.wWinLoss,
		   ccl.wFxRate,
		   ert.wRolling;

    --DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@sLastYear)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1);

	SET @sTable = 'eChipTran';
	SET @sDateTime = @sLastYear;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT;	

	;WITH cteAllWriteChipTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsInternal, wPeriodCodeIn, wDate FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsInternal, wPeriodCodeIn, wDate  FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
    ), cteAllReadChipTran AS (
		SELECT ect.RowID, ect.wAgentCodeIn, ect.wCurDateTime, ect.wIsInternal, ect.wPeriodCodeIn, ect.wDate FROM RollsMary.dbo.eChipTran AS ect WITH (nolock)
		LEFT JOIN cteAllWriteChipTran AS wct ON  wct.RowID = ect.RowID
		WHERE wct.RowID IS NULL
		UNION ALL
		SELECT vct.RowID, vct.wAgentCodeIn, vct.wCurDateTime, vct.wIsInternal, vct.wPeriodCodeIn, vct.wDate  FROM RollsMary.arch.vwChipTran AS vct WITH (nolock) 
		LEFT JOIN cteAllWriteChipTran AS wct ON  wct.RowID = vct.RowID
		WHERE wct.RowID IS NULL
		AND @sUseArcheChipTran = 'Y'
    ), cteAllChipTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsInternal, wPeriodCodeIn, wDate FROM cteAllWriteChipTran
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsInternal, wPeriodCodeIn, wDate  FROM cteAllReadChipTran
    )
    SELECT @sDWTimesLastYear = COUNT(*)
    FROM cteAllChipTran AS ect
    INNER JOIN #sAllSettlePeriod AS msp ON msp.wPeriodCodeIn = ect.wPeriodCodeIn
    WHERE ect.wIsInternal = 'N'
		AND ect.wAgentCodeIn = @pAgentCodeIn
		AND ect.wDate >= @sLastYear;

    SELECT
	   @sCheckinTimesLastYear = SUM(CASE WHEN ert.wDate >= @sLastYear THEN 1 ELSE 0 END),
	   @sCheckinTimesAll = COUNT(DISTINCT ert.wTranNo)
    FROM #sAllRollTran AS ert WITH (NOLOCK)
    INNER JOIN #sAllSettlePeriod AS msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
    WHERE ert.wAgentCodeIn = @pAgentCodeIn;

    SELECT
	   @sRollingHKDThisMonth = SUM(CASE WHEN mabrd.wYearMth = @sCurrentYearMonth THEN (mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD) ELSE 0 END),
	   @sRollingKeyHKDThisMonth = SUM(CASE WHEN mabrd.wYearMth = @sCurrentYearMonth THEN (mabrd.wRollingKeyAPlayHKD + mabrd.wRollingKeyBPlayHKD) ELSE 0 END),
	   @sWinLossHKDThisMonth = SUM(CASE WHEN mabrd.wYearMth = @sCurrentYearMonth THEN (CASE WHEN mabrd.wAgentCodeIn = @pAgentCodeIn THEN (mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD) ELSE 0 END) ELSE 0 END)
    FROM RollsMary.dbo.mAgentBalRollingDay AS mabrd
	INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = mabrd.wAgentCodeIn
    WHERE mabrd.wAgentCodeIn = @pAgentCodeIn;

	 SELECT  @sRollingHKDLastYear = SUM(CASE WHEN sym.wYearMth IS NULL THEN 0 ELSE	mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD END),
             @sRollingHKDAll = SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD)
    FROM    RollsMary.dbo.mAgentBalRollingMonth AS mabrd
	INNER JOIN RollsMary.dbo.mAgentLevel mal
		ON mal.wAgentCodeIn = mabrd.wAgentCodeIn
	LEFT JOIN #sLast12Month sym
		ON sym.wYearMth = mabrd.wYearMth
	WHERE
		mal.wLvlAgentCodeIn = @pAgentCodeIn
		AND mabrd.wYearMth >= mal.wEffectYearMth
		AND (mabrd.wYearMth <= mal.wExpireYearMth OR mal.wExpireYearMth = '')

	-- winloss
	SELECT  
            @sWinLossHKDLastYear = SUM(CASE WHEN sym.wYearMth IS NULL THEN 0 ELSE mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD END) ,
            @sWinLossHKDAll = SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD)
    FROM    RollsMary.dbo.mAgentBalRollingDay AS mabrd
	LEFT JOIN #sLast12Month sym 
		ON sym.wYearMth = mabrd.wYearMth
    WHERE   mabrd.wAgentCodeIn = @pAgentCodeIn;

	SET @sWinLossHKDLastYear = @sWinLossHKDLastYear + 
			ISNULL((SELECT
				SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD
			FROM RollsMary.opt.eOPTranDtlSection rd
			WHERE 
				rd.wAgentCodeIn = @pAgentCodeIn
				AND rd.wDate >= @sLastYear), 0)

	SET @sWinLossHKDAll = @sWinLossHKDAll + 
		ISNULL((SELECT
			SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD
		FROM RollsMary.opt.eOPTranDtlSection rd
		WHERE 
			rd.wAgentCodeIn = @pAgentCodeIn), 0)

    DECLARE @sNow DATE = dbo.fnUTC8Now();
    DECLARE @sBase INT = 10000;
    DECLARE @checkInInfo NVARCHAR(100) = N'';
    DECLARE @nextCheckInDay INT;
    DECLARE @sLastOutDateTime2 DATETIME2;

    DECLARE @AgentInOutPeriod TABLE (
	   [wAgentCodeIn]  VARCHAR(14),
	   [wYear]	    VARCHAR(4),
	   [wMonth]	    VARCHAR(2),
	   [wInDateCount]  INT,
	   [wOutDateCount] INT,
	   [wInCount]	    INT,
	   [wOutCount]	    INT,
	   [wCutOffDate]   DATETIME2(7),
	   [wUpdBy]	    BIGINT,
	   [wUpdDt]	    DATETIME2(7)
    );

    --INSERT INTO @AgentInOutPeriod EXEC util.CalAgentInOutPeriod @pAgentCodeIn, 1000000000, @pErrCode, @pErrMsg;
    --INSERT INTO @AgentInOutPeriod
    --SELECT
    --maiop.wAgentCodeIn,
    --maiop.wYear,
    --maiop.wMonth,
    --maiop.wInDateCount,
    --maiop.wOutDateCount,
    --maiop.wInCount,
    --maiop.wOutCount,
    --maiop.wCutOffDate,
    --maiop.wUpdBy,
    --maiop.wUpdDt
    --FROM dbo.mAgentInOutPeriod AS maiop
    --WHERE maiop.wAgentCodeIn = @pAgentCodeIn AND maiop.wType = 'A';

    WITH cteYearMonth AS
    (
	   SELECT DISTINCT
		  msp.wYear + msp.wMonth AS wYearMth
	   FROM #sAllSettlePeriod AS msp
	   WHERE msp.wYear + msp.wMonth <= (FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
	   --AND msp.wYear + msp.wMonth > (FORMAT(DATEADD(MONTH, -12, dbo.fnUTC8Now()), 'yyyyMM'))
    ), cteWriteRollTran AS
    (
	   SELECT ert.wTranNo,
			ert.wAgentCodeIn,
			ert.wPeriodCodeIn
	   FROM RollsMary_Offline.dbo.eRollTran ert
    ), cteReadRollTran AS
    (
	   SELECT ert.wTranNo,
			ert.wAgentCodeIn,
			ert.wPeriodCodeIn
	   FROM RollsMary.dbo.eRollTran ert
	   LEFT JOIN cteWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
	   WHERE wrt.wTranNo IS NULL
    ), cteRollTran AS
    (
	   SELECT ert.wTranNo,
			ert.wAgentCodeIn,
			ert.wPeriodCodeIn
	   FROM cteWriteRollTran ert
	   UNION ALL
	   SELECT ert.wTranNo,
			ert.wAgentCodeIn,
			ert.wPeriodCodeIn
	   FROM cteReadRollTran ert       
    ), cteWriteCustCinLossTran AS 
    (
	   SELECT ecwlt.RowID, ecwlt.wRollTranNo,
			ecwlt.wRelateCustWLTranRID
	   FROM RollsMary_Offline.dbo.eCustWinLossTran ecwlt
    ), cteReadCustCinLossTran AS 
    (
	   SELECT ecwlt.RowID, ecwlt.wRollTranNo,
			ecwlt.wRelateCustWLTranRID
	   FROM RollsMary.dbo.eCustWinLossTran ecwlt
	   LEFT JOIN cteWriteCustCinLossTran wcwlt ON wcwlt.RowID = ecwlt.RowID
	   WHERE wcwlt.RowID IS NULL
    ), cteCustWinLossTran AS 
    (
	   SELECT ecwlt.RowID, ecwlt.wRollTranNo,
			ecwlt.wRelateCustWLTranRID
	   FROM cteWriteCustCinLossTran ecwlt
	   UNION ALL
	   SELECT ecwlt.RowID, ecwlt.wRollTranNo,
			ecwlt.wRelateCustWLTranRID
	   FROM cteReadCustCinLossTran ecwlt       
    ), cteInCnt AS
    (
	   SELECT
		  msp.wYear + msp.wMonth AS wYearMth,
		  COUNT(1) AS wInCnt
	   FROM #sAllSettlePeriod AS msp
	   INNER JOIN cteRollTran AS ert ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	   INNER JOIN cteCustWinLossTran AS ecwlt ON ert.wTranNo = ecwlt.wRollTranNo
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
					 FROM RollsMary.dbo.mAgent
					 WHERE wAgentCodeIn = @pAgentCodeIn
				  );

    IF @playerType = 'AGENT'
    BEGIN
	   -- 無入場紀錄
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 0
	   BEGIN
		  SET @checkInInfo = N'無入場紀錄';
	   END;
	   -- 12個月無入場(不活躍) OR 僅一次入場
	   IF (	SELECT ISNULL(SUM(wInCount), 0) AS wCnt
			FROM #sInCnt
			WHERE (wYearMth) > FORMAT(DATEADD(MONTH, -12, @sNow), 'yyyyMM')
		 ) = 0
	   BEGIN
		  SET @checkInInfo = N'12個月無入場';
	   END;
	   ELSE
	   -- 僅一次入場
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 1
	   BEGIN
		  SET @checkInInfo = N'僅一次入場';
	   END;
	   ELSE
	   -- 6個月無入場(不活躍)
	   IF (	SELECT ISNULL(SUM(wInCount), 0) AS wCnt
			FROM #sInCnt
			WHERE (wYearMth) > FORMAT(DATEADD(MONTH, -6, @sNow), 'yyyyMM')
		 ) = 0
	   BEGIN
		  SET @checkInInfo = N'6個月無入場';
	   END;
	   ELSE
	   -- 3個月無入場
	   IF (	SELECT ISNULL(SUM(wInCount), 0) AS wCnt
			FROM #sInCnt
			WHERE (wYearMth) > FORMAT(DATEADD(MONTH, -3, @sNow), 'yyyyMM')
		 ) = 0
	   BEGIN
		  SET @checkInInfo = N'3個月無入場';
	   END;
	   ELSE
	   -- 本月入場N次
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt WHERE (wYearMth) = FORMAT(@sNow, 'yyyyMM')) > 0
	   BEGIN
		  SET @checkInInfo = N'本月入場' + CAST((SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt WHERE (wYearMth) = FORMAT(@sNow, 'yyyyMM')) AS NVARCHAR(14)) + N'次';
	   END;
    END;
    ELSE IF @playerType = 'GAMBLERS'
    BEGIN

	   DECLARE
		  @tActivePeriodInDays NUMERIC = 0,
		  --@sAvgCheckinStayInDays NUMERIC = 0,
		  @sLastPeriodInDays   NUMERIC = 0,
		  @sLastStayInDays	   NUMERIC = 0,
		  @sLastOutDateTime	   DATETIME2,
		  @sLastInDateTime	   DATETIME2;

	   WITH cteAgentInOutPeriod AS
	   (
		  SELECT
			 maiop.wAgentCodeIn,
			 ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
			 ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
			 ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
			 ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
		  FROM RollsMary.dbo.mAgentInOutPeriod AS maiop
		  WHERE maiop.wAgentCodeIn = @pAgentCodeIn AND maiop.wType = 'A'
		  GROUP BY maiop.wAgentCodeIn
	   )
	   SELECT @tActivePeriodInDays = CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END
	   --@sAvgCheckinStayInDays = CASE WHEN iop.wInCount <> 0 THEN iop.wInDays / iop.wInCount ELSE 0 END
	   FROM cteAgentInOutPeriod iop;


	   -- 無入場紀錄
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 0
	   BEGIN
		  SET @checkInInfo = N'無入場紀錄';
	   END;
	   ELSE
	   -- 僅一次入場
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 1
	   BEGIN
		  SET @checkInInfo = N'僅一次入場';
	   END;
	   ELSE
	   -- 活躍於週期, 週期不活躍
	   BEGIN
		  IF EXISTS (	 SELECT 1
					 FROM #sAllRollTran AS ert
					 WHERE ert.wAgentCodeIn = @pAgentCodeIn
						  AND ert.wStatus = 'O'
						  AND ISNULL(ert.wOutDateTime, '') = ''
				  )
		  BEGIN
			 SELECT @sLastInDateTime = MIN(ert.wInDateTime)
			 FROM #sAllRollTran AS ert
			 WHERE ert.wAgentCodeIn = @pAgentCodeIn
				  AND ert.wStatus = 'O'
				  AND ISNULL(ert.wOutDateTime, '') = ''
			 GROUP BY ert.wAgentCodeIn;

			 SELECT @sLastOutDateTime = MAX(ert.wOutDateTime)
			 FROM #sAllRollTran AS ert
			 WHERE ert.wAgentCodeIn = @pAgentCodeIn
				  AND ert.wStatus = 'C'
				  AND ISNULL(ert.wOutDateTime, '') <> ''
				  AND @sLastInDateTime > ert.wOutDateTime
			 GROUP BY ert.wAgentCodeIn;

			 SELECT @sLastPeriodInDays = DATEDIFF(DAY, @sLastOutDateTime, @sLastInDateTime);
		  END;
		  ELSE
		  BEGIN
			 SELECT @sLastOutDateTime = MAX(ert.wOutDateTime)
			 FROM #sAllRollTran AS ert
			 WHERE ert.wAgentCodeIn = @pAgentCodeIn
				  AND ert.wStatus = 'C'
				  AND ISNULL(ert.wOutDateTime, '') <> ''
			 GROUP BY ert.wAgentCodeIn;

			 SELECT @sLastPeriodInDays = DATEDIFF(DAY, @sLastOutDateTime, @sNow);
		  END;

		  IF (@sLastPeriodInDays <= @tActivePeriodInDays)
		  BEGIN
			 SET @checkInInfo = N'活躍於週期';

		  END;
		  ELSE
		  BEGIN
			 SET @checkInInfo = N'週期不活躍';

		  END;

	   END;

    END;

    IF EXISTS (   SELECT 1
			   FROM #sAllRollTran AS ert
			   WHERE ert.wAgentCodeIn = @pAgentCodeIn
				    AND ert.wStatus = 'O'
				    AND ISNULL(ert.wOutDateTime, '') = ''
		    )
    BEGIN
	   SET @nextCheckInDay = 0;
    END;
    ELSE
    BEGIN
	   SELECT @sLastOutDateTime2 = MAX(ert.wOutDateTime)
	   FROM #sAllRollTran AS ert
	   WHERE ert.wAgentCodeIn = @pAgentCodeIn
		    AND ert.wStatus = 'C'
		    AND ISNULL(ert.wOutDateTime, '') <> ''
	   GROUP BY ert.wAgentCodeIn;
    END;
    WITH cteCurrCodeLst AS
    (
	   SELECT
		  fgcla.wCurrCode,
		  fgcla.wCName,
		  fgcla.wEName,
		  fgcla.wFxRate,
		  fgcla.wFxRateDivide,
		  fgcla.wFxRate_Mth,
		  fgcla.wFxRateDivide_Mth,
		  fgcla.wToCurrCode,
		  fgcla.wCurrCodeAvailable
	   FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
    ),
	    cteCapital AS
    (
	   SELECT
		  ert.wAgentCodeIn,
		  ISNULL(SUM(ert.wRollingKey * cteCurrCodeLst.wFxRate), 0) AS wCapital,
		  COUNT(1) AS wTotalRollCnt
	   FROM #sAllRollTran AS ert
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ert.wCurrCode
	   WHERE ert.wAgentCodeIn = @pAgentCodeIn
		    AND ert.wStatus = 'C'
	   GROUP BY ert.wAgentCodeIn
    ),
	    cteAgentInOutPeriod AS
    (
	   SELECT
		  maiop.wAgentCodeIn,
		  ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
		  ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
		  ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
		  ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
	   FROM RollsMary.dbo.mAgentInOutPeriod AS maiop
	   WHERE maiop.wAgentCodeIn = @pAgentCodeIn AND maiop.wType = 'A'
	   GROUP BY maiop.wAgentCodeIn
    )
    SELECT
	   @sActivePeriodInDays = CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END,
	   @sAvgCheckinStayInDays = CASE WHEN iop.wInCount <> 0 THEN iop.wInDays / iop.wInCount ELSE 0 END,
	   @sAvgCheckinAmountHKD = CASE WHEN iop.wInCount <> 0 THEN (cl.wCapital / cl.wTotalRollCnt) ELSE 0 END,
	   @sCheckinCnt = ISNULL(iop.wInCount, 0),
	   @sCheckinCntPerDay = CAST(ISNULL(iop.wInCount, 0) AS NUMERIC) / CAST(DATEDIFF(DAY, ma.wCreateDate, @sNow) AS NUMERIC),
	   @sNextCheckInDay = CASE
						  WHEN @nextCheckInDay IS NOT NULL THEN @nextCheckInDay
						  ELSE DATEDIFF(DAY, @sNow, DATEADD(DAY, (CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END), @sLastOutDateTime2))
					  END,
	   @sCheckInInfo = @checkInInfo,
	   @sAgentTypeAP = ma.wAgentType
    FROM RollsMary.dbo.mAgent AS ma
    LEFT JOIN cteCapital cl ON cl.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteAgentInOutPeriod iop ON iop.wAgentCodeIn = ma.wAgentCodeIn
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;


    INSERT INTO #Result (   wAgentCodeIn,
					   wLastTranDt,
					   wLastTranAction_Title,
					   wLastTranAction_TextColor,
					   wLastTranAction_BGColor,
					   wLastCheckinDt,
					   wLastCheckinDays,
					   wLastCheckinAmtHKD,
					   wLastCheckinWinLossHKD,
					   wLastCheckinRollingHKD,
					   wCRMCompTimes,
					   wCRMCompAmtHKD,
					   wDWTimesLastYear,
					   wCheckinTimesLastYear,
					   wCheckinTimesAll,
					   wRollingHKDLastYear,
					   wRollingHKDAll,
					   wWinLossHKDLastYear,
					   wWinLossHKDAll,
					   wActivePeriodInDays,
					   wAvgCheckinStayInDays,
					   wAvgCheckinAmountHKD,
					   wCheckinCnt,
					   wCheckinCntPerDay,
					   wCheckInInfo,
					   wNextCheckInDay,
					   wRollingHKDThisMonth,
					   wRollingKeyHKDThisMonth,
					   wWinLossHKDThisMonth
				    )
    SELECT
	   @pAgentCodeIn AS wAgentCodeIn,
	   @sLastTranDt AS wLastTranDt,
	   @sLastTranAction_Title AS wLastTranAction_Title,
	   @sLastTranAction_TextColor AS wLastTranAction_TextColor,
	   @sLastTranAction_BGColor AS wLastTranAction_BGColor,
	   @sLastCheckinDt AS wLastCheckinDt,
	   @sLastCheckinDays AS wLastCheckinDays,
	   @sLastCheckinAmtHKD AS wLastCheckinAmtHKD,
	   @sLastCheckinWinLossHKD AS wLastCheckinWinLossHKD,
	   @sLastCheckinRollingHKD AS wLastCheckinRollingHKD,
	   0 AS wCRMCompTimes,
	   0 AS wCRMCompAmtHKD,
	   @sDWTimesLastYear AS wDWTimesLastYear,
	   @sCheckinTimesLastYear AS wCheckinTimesLastYear,
	   @sCheckinTimesAll AS wCheckinTimesAll,
	   @sRollingHKDLastYear AS wRollingHKDLastYear,
	   @sRollingHKDAll AS wRollingHKDAll,
	   @sWinLossHKDLastYear AS wWinLossHKDLastYear,
	   @sWinLossHKDAll AS wWinLossHKDAll,
	   @sActivePeriodInDays AS wActivePeriodInDays,
	   @sAvgCheckinStayInDays AS wAvgCheckinStayInDays,
	   @sAvgCheckinAmountHKD AS wAvgCheckinAmountHKD,
	   @sCheckinCnt AS wCheckinCnt,
	   @sCheckinCntPerDay AS wCheckinCntPerDay,
	   @sCheckInInfo AS wCheckInInfo,
	   @sNextCheckInDay AS wNextCheckInDay,
	   @sRollingHKDThisMonth AS wRollingHKDThisMonth,
	   @sRollingKeyHKDThisMonth AS wRollingKeyHKDThisMonth,
	   @sWinLossHKDThisMonth AS wWinLossHKDThisMonth;

    SELECT ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS RowID, * FROM #Result AS r;

        IF OBJECT_ID('tempdb..#sCurrCodeLst') IS NOT NULL
	   DROP TABLE #sCurrCodeLst;

    IF OBJECT_ID('tempdb..#sLastTran') IS NOT NULL
	   DROP TABLE #sLastTran;

    IF OBJECT_ID('tempdb..#Result') IS NOT NULL
	   DROP TABLE #Result;

    IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
	   DROP TABLE #sAllRollTran;

	IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
		DROP TABLE #sYearMonth;

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList;

	IF OBJECT_ID('tempdb..#sLast12Month') IS NOT NULL
		DROP TABLE #sLast12Month;

	IF OBJECT_ID('tempdb..#sInCnt') IS NOT NULL
		DROP TABLE #sInCnt

	IF OBJECT_ID('tempdb..#sAllSettlePeriod') IS NOT NULL
		DROP TABLE #sAllSettlePeriod
END;








GO
