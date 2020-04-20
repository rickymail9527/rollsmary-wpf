SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCheckIn_tags] (
    /*
		SUN CRM 1.6 GetAgentCheckIn_tags

		EXEC [apiGet].[SUNCRM_GetAgentCheckIn_tags] '1000049681'
	*/

    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN

    --要睇DOC...分AP

    DECLARE @Result TABLE (
	   wTitle	    NVARCHAR(100),
	   wTextColor VARCHAR(20),
	   wBGColor   VARCHAR(20)
    );
	--SELECT * FROM @Result RETURN;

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

    DECLARE
	   @pErrCode INT		  = 0,
	   @pErrMsg  NVARCHAR(200) = N'';

    INSERT INTO @AgentInOutPeriod
    --EXEC util.CalAgentInOutPeriod @pAgentCodeIn, 1000000000, @pErrCode, @pErrMsg;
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
	   INNER JOIN dbo.PitTran AS pt ON ert.wTranNo = pt.RollTranNo
	   WHERE ert.wAgentCodeIn = @pAgentCodeIn
	--	    AND ISNULL(ecwlt.wRelateCustWLTranRID, 0) = 0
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

    DECLARE @sNow DATE = dbo.fnUTC8Now();

    DECLARE @playerType NVARCHAR(30);
    SET @playerType = (	 SELECT CASE WHEN ISNULL(wAgentType, '') = '' THEN 'GAMBLERS' ELSE wAgentType END AS wType
					 FROM RollsMary.dbo.mAgent
					 WHERE wAgentCodeIn = @pAgentCodeIn
				  );

	SELECT 
		RowID, wAgentCodeIn, wStatus , wInDateTime, wOutDateTime INTO #sAllRollTran
	FROM RollsMary.dbo.eRollTran rt WITH (nolock)
	WHERE rt.wAgentCodeIn = @pAgentCodeIn
	UNION ALL
	SELECT 
		RowID, wAgentCodeIn, wStatus , wInDateTime, wOutDateTime
	FROM RollsMary.arch.vwRollTran art WITH (nolock)
	WHERE art.wAgentCodeIn = @pAgentCodeIn

    IF @playerType = 'AGENT'
    BEGIN

	   -- 無入場紀錄
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 0
	   BEGIN
		  INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'無入場紀錄', '#FFFFFF', '#d75c5c');
	   END;
	   ELSE
	   -- 12個月無入場(不活躍) OR 僅一次入場
	   IF (	SELECT ISNULL(SUM(wInCount), 0) AS wCnt
			FROM #sInCnt
			WHERE (wYearMth) > FORMAT(DATEADD(MONTH, -12, @sNow), 'yyyyMM')
		 ) = 0
	   BEGIN
		  INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'12個月無入場(不活躍)', '#FFFFFF', '#d75c5c');
	   END;
	   ELSE
	   -- 僅一次入場
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 1
	   BEGIN
		  INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'僅一次入場', '#FFFFFF', '#e565a3');
	   END;
	   ELSE
	   -- 6個月無入場(不活躍)
	   IF (	SELECT ISNULL(SUM(wInCount), 0) AS wCnt
			FROM #sInCnt
			WHERE (wYearMth) > FORMAT(DATEADD(MONTH, -6, @sNow), 'yyyyMM')
		 ) = 0
	   BEGIN
		  INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'6個月無入場(不活躍)', '#FFFFFF', '#e565a3');
	   END;
	   ELSE
	   -- 3個月無入場
	   IF (	SELECT ISNULL(SUM(wInCount), 0) AS wCnt
			FROM #sInCnt
			WHERE (wYearMth) > FORMAT(DATEADD(MONTH, -3, @sNow), 'yyyyMM')
		 ) = 0
	   BEGIN
		  INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'3個月無入場', '#FFFFFF', '#e5b855');
	   END;
	   ELSE
	   -- 本月入場N次
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt WHERE (wYearMth) = FORMAT(@sNow, 'yyyyMM')) > 0
	   BEGIN
		  DECLARE @sCnt INT;
		  SELECT @sCnt = ISNULL(SUM(wInCount), 0)FROM #sInCnt WHERE (wYearMth) = FORMAT(@sNow, 'yyyyMM');
		  INSERT INTO @Result (	 wTitle,
							 wTextColor,
							 wBGColor
						  )
		  VALUES (
				   N'本月入場' + CAST(@sCnt AS VARCHAR(30)) + N'次', '#FFFFFF', '#54b65c'
			    );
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
		  INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'無入場紀錄', '#FFFFFF', '#d75c5c');
	   END;
	   ELSE
	   -- 僅一次入場
	   IF (SELECT ISNULL(SUM(wInCount), 0) AS wCnt FROM #sInCnt) = 1
	   BEGIN
		  INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'僅一次入場', '#FFFFFF', '#e565a3');
	   END;
	   ELSE
	   -- 活躍於週期, 週期不活躍
	   BEGIN
		  IF EXISTS (	 SELECT 1
					 FROM #sAllRollTran AS ert WITH (NOLOCK) 
					 WHERE ert.wAgentCodeIn = @pAgentCodeIn AND ert.wStatus = 'O' AND ISNULL(ert.wOutDateTime, '') = ''
				  )
		  BEGIN
			 DECLARE @sLastCutOffDay DATE = (SELECT MAX(aiop.wCutOffDate) FROM @AgentInOutPeriod AS aiop);
			 
			 SELECT @sLastInDateTime = MIN(ert.wInDateTime)
			 FROM #sAllRollTran AS ert WITH (NOLOCK) 
			 WHERE ert.wAgentCodeIn = @pAgentCodeIn AND ert.wStatus = 'O' AND ISNULL(ert.wOutDateTime, '') = ''
			 GROUP BY ert.wAgentCodeIn;

			 SELECT @sLastOutDateTime = MAX(ert.wOutDateTime)
			 FROM #sAllRollTran AS ert WITH (NOLOCK) 
			 WHERE ert.wAgentCodeIn = @pAgentCodeIn AND ert.wStatus = 'C' AND ISNULL(ert.wOutDateTime, '') <> '' AND @sLastCutOffDay > DATEADD(DAY, 1, ert.wOutDateTime)
			 GROUP BY ert.wAgentCodeIn;

			 SELECT @sLastPeriodInDays = DATEDIFF(DAY, @sLastOutDateTime, @sLastCutOffDay) - 1;

			 --SELECT @sLastPeriodInDays, @sLastOutDateTime, @sLastInDateTime, @sLastCutOffDay
		  END;
		  ELSE
		  BEGIN
			 SELECT @sLastOutDateTime = MAX(ert.wOutDateTime)
			 FROM #sAllRollTran AS ert WITH (NOLOCK) 
			 WHERE ert.wAgentCodeIn = @pAgentCodeIn AND ert.wStatus = 'C' AND ISNULL(ert.wOutDateTime, '') <> ''
			 GROUP BY ert.wAgentCodeIn;

			 SELECT @sLastPeriodInDays = DATEDIFF(DAY, @sLastOutDateTime, @sNow);
		  END;

		  IF (@sLastPeriodInDays <= @sActivePeriodInDays)
		  BEGIN
			 INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'活躍於週期', '#FFFFFF', '#54b65c');

		  END;
		  ELSE
		  BEGIN
			 INSERT INTO @Result (wTitle, wTextColor, wBGColor) VALUES (N'週期不活躍', '#FFFFFF', '#d75c5c');

		  END;

	   END;


    --SELECT @sLastInDateTime AS wLastInDateTime, @sLastOutDateTime AS LastOutDateTime

    END;

    SELECT * FROM @Result;

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
	DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sInCnt') IS NOT NULL
		DROP TABLE #sInCnt
END;

GO
