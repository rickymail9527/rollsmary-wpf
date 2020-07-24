SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCRMAgentCheckIn] @pAgentCodeIn VARCHAR(14)
/*
    EXEC [spq].[GetCRMAgentCheckIn] '1000010180'
*/
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
	   @pErrCode INT		  = 0,
	   @pErrMsg  NVARCHAR(200) = N'';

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


    DECLARE @RtnTable TABLE (
	   wAgentCodeIn		VARCHAR(14),
	   wActivePeriodInDays	INT,
	   wAvgCheckinStayInDays INT,
	   wAvgCheckinAmountHKD	NUMERIC(22, 4),
	   wCheckinCnt			INT,
	   wCheckInInfo		NVARCHAR(100),
	   wNextCheckInDay		INT
    );

    --INSERT INTO @AgentInOutPeriod EXEC util.CalAgentInOutPeriod @pAgentCodeIn, 1000000000, @pErrCode, @pErrMsg;
    INSERT INTO @AgentInOutPeriod
    SELECT
	   maiop.wAgentCodeIn,
	   maiop.wYear,
	   maiop.wMonth,
	   maiop.wInDateCount,
	   maiop.wOutDateCount,
	   maiop.wInCount,
	   maiop.wOutCount,
	   maiop.wCutOffDate,
	   maiop.wUpdBy,
	   maiop.wUpdDt
    FROM RollsMary.dbo.mAgentInOutPeriod AS maiop
    WHERE maiop.wAgentCodeIn = @pAgentCodeIn AND maiop.wType = 'A';

    WITH cteYearMonth AS
    (
	   SELECT DISTINCT
		  msp.wYear + msp.wMonth AS wYearMth
	   FROM RollsMary.dbo.mSettlePeriod AS msp
	   WHERE msp.wYear + msp.wMonth <= (FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
			 --AND msp.wYear + msp.wMonth > (FORMAT(DATEADD(MONTH, -12, dbo.fnUTC8Now()), 'yyyyMM'))
    ),
	    cteInCnt AS
    (
	   SELECT
		  msp.wYear + msp.wMonth AS wYearMth,
		  COUNT(1) AS wInCnt
	   FROM RollsMary.dbo.mSettlePeriod AS msp
	   INNER JOIN RollsMary.dbo.eRollTran AS ert ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	   INNER JOIN RollsMary.dbo.eCustWinLossTran AS ecwlt ON ert.wTranNo = ecwlt.wRollTranNo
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

	-- All RollTran
	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wRollingKey, wCurrCode, wInDateTime, wOutDateTime, wStatus from RollsMary.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRollingKey, wCurrCode, wInDateTime, wOutDateTime, wStatus from RollsMary.dbo.eRollTran WITH (nolock)
	)
	SELECT rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt
	Where rt.wAgentCodeIn = @pAgentCodeIn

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
		  SET @checkInInfo = N'本月入場' + CAST((SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt WHERE (wYearMth) = FORMAT(@sNow, 'yyyyMM')) AS NVARCHAR(14)) + '次';
	   END;
    END;
    ELSE IF @playerType = 'GAMBLERS'
    BEGIN

	   DECLARE
		  @sActivePeriodInDays	NUMERIC = 0,
		  @sAvgCheckinStayInDays NUMERIC = 0,
		  @sLastPeriodInDays	NUMERIC = 0,
		  @sLastStayInDays		NUMERIC = 0,
		  @sLastOutDateTime		DATETIME2,
		  @sLastInDateTime		DATETIME2;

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
	   SELECT
		  @sActivePeriodInDays = CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END,
		  @sAvgCheckinStayInDays = CASE WHEN iop.wInCount <> 0 THEN iop.wInDays / iop.wInCount ELSE 0 END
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

		  IF (@sLastPeriodInDays <= @sActivePeriodInDays)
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
		  ISNULL(SUM(ert.wRollingKey * cteCurrCodeLst.wFxRate), 0) AS wCapital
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
    INSERT INTO @RtnTable
    SELECT
	   ma.wAgentCodeIn AS wAgentCodeIn,
	   CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END AS wActivePeriodInDays,
	   CASE WHEN iop.wInCount <> 0 THEN iop.wInDays / iop.wInCount ELSE 0 END AS wAvgCheckinStayInDays,
	   CASE WHEN iop.wInCount <> 0 THEN (cl.wCapital / iop.wInCount) / @sBase ELSE 0 END AS wAvgCheckinAmountHKD,
	   ISNULL(iop.wInCount, 0) AS wCheckinCnt,
	   @checkInInfo wCheckInInfo,
	   CASE
		   WHEN @nextCheckInDay IS NOT NULL THEN @nextCheckInDay
		   ELSE DATEDIFF(DAY, @sNow, DATEADD(DAY, (CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END), @sLastOutDateTime2))
	   END wNextCheckInDay
    FROM RollsMary.dbo.mAgent AS ma
    LEFT JOIN cteCapital cl ON cl.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteAgentInOutPeriod iop ON iop.wAgentCodeIn = ma.wAgentCodeIn
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    SELECT * FROM @RtnTable;

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
     IF OBJECT_ID('tempdb..#sInCnt') IS NOT NULL
		DROP TABLE #sInCnt

END;
GO
