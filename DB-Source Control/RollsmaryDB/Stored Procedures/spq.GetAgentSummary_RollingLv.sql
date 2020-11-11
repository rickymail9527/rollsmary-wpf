SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_RollingLv] (
    /*
		exec spq.GetAgentSummary_RollingLv '','aa1', '','','1000010180',''

		--2019-09-19 fixed unit test的bug
	*/
    @pCageCodeIn	VARCHAR(14),
    @pAgentCode AS	NVARCHAR(20),
    @pAgentCName AS NVARCHAR(60),
    @pAgentEName AS NVARCHAR(80),
    @pAgentCodeIn	VARCHAR(14),
    @pLocation		NVARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- For DBML
    /*
    DECLARE @sRtn TABLE (
	   wAgentCodeIn		  VARCHAR(14)	  NOT NULL,
	   wRollingToNextLv	  NUMERIC(18, 4) NOT NULL,
	   wRollingToKeepLv	  NUMERIC(22, 4) NOT NULL,
	   wRollingPercentToNextLv	  NUMERIC(18, 4) NOT NULL,
	   wRollingToPercentKeepLv	  NUMERIC(22, 4) NOT NULL,
	   wLastValidDateToNextLv DATE,
	   wLastValidDateToKeepLv DATE
    );

    SELECT * FROM @sRtn AS sr;
    RETURN;
    --*/	

    -- SHR_MODE ----------------------------------------------------------------
    DECLARE
	   @sDefaultMainCompNo	  INT,
	   @sLocationGrp		  VARCHAR(15),
	   @sDefaultMainCageCodeIn VARCHAR(14);
    DECLARE @sYearMth VARCHAR(6);
    DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N';

    SET @pAgentCode = ISNULL(@pAgentCode, '');
    SET @pAgentCName = ISNULL(@pAgentCName, '');
    SET @pAgentEName = ISNULL(@pAgentEName, '');


    IF ISNULL(@pAgentCodeIn, '') = ''
	  AND (	NOT ISNULL(@pAgentCode, '') = ''
			OR NOT ISNULL(@pAgentCName, '') = ''
			OR NOT ISNULL(@pAgentEName, '') = ''
		 )
    BEGIN
	   SELECT TOP 1
		  @pAgentCodeIn = wAgentCodeIn
	   FROM mAgent
	   WHERE wStatus IN ('A', 'I')
		    AND (	  wAgentCode = @pAgentCode
				  OR wAgentCode_Old = @pAgentCode
				  OR wAgentCode_Src = @pAgentCode
				  OR wCName = @pAgentCName
				  OR wEName = @pAgentEName
			   )
		    AND wType NOT IN ('AUTH');
    END;

    SET @sLocationGrp = (SELECT TOP 1 wLocationGrp FROM mCompany WHERE wLocation = @pLocation);
    SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp);
    SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM mCage WHERE wCompNo = @sDefaultMainCompNo AND wCageCode = '001';

    SELECT @sYearMth = wYear + wMonth
    FROM mSettlePeriod s
    INNER JOIN
	    (   SELECT wDate
		   FROM eCompShift
		   WHERE wCompNo = @sDefaultMainCompNo
			    AND wCageCodeIn = @sDefaultMainCageCodeIn
			    AND wComplete = 0
	    ) f ON f.wDate
			 BETWEEN s.wStartDate AND s.wEndDate
			 AND s.wCompNo = @sDefaultMainCompNo
			 AND s.wCageCodeIn = @sDefaultMainCompNo;

    /**************************************************Rolling Needed to Next Level******************************************************/
    DECLARE @sAccountTypeReq TABLE (
	   wAccountType VARCHAR(5),
	   wAmount	 NUMERIC(22, 4)
    );

    INSERT INTO @sAccountTypeReq (wAccountType, wAmount) SELECT wAccountType, wAmount FROM dbo.fnAccountTypeReq();

    DECLARE
	   @sTopAgentCodeIn	 VARCHAR(18),
	   @sLastValidDateToNextLv DATE,
	   @sLastValidDateToKeepLv DATE;

    SET @sLastValidDateToNextLv = CAST(DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, GETDATE()) + 1, 0)) AS DATE);

    SELECT @sLastValidDateToKeepLv = MAX(eaatt.wValidDate)
    FROM dbo.eAgentAccountTypeTran AS eaatt
    WHERE eaatt.wAgentCodeIn = @pAgentCodeIn;

    CREATE TABLE #sFilterSubAgent (wAgentCodeIn VARCHAR(14));

    CREATE TABLE #sFilterAgent (wAgentCodeIn VARCHAR(14));

    SELECT @sTopAgentCodeIn = wLvlAgentCodeIn
    FROM mAgentLevel al
    WHERE wExpireYearMth = ''
		AND al.wAgentLevel = 1
		AND wAgentCodeIn = @pAgentCodeIn;

    INSERT INTO #sFilterSubAgent (wAgentCodeIn)
    SELECT wAgentCodeIn
    FROM mAgentLevel al WITH (NOLOCK)
    WHERE al.wExpireYearMth = ''
		AND (   ISNULL(@sTopAgentCodeIn, '') = ''
			   OR al.wLvlAgentCodeIn = @sTopAgentCodeIn
		    )
    GROUP BY al.wAgentCodeIn;

    INSERT INTO #sFilterAgent (wAgentCodeIn)
    SELECT wLvlAgentCodeIn
    FROM mAgentLevel al WITH (NOLOCK)
    WHERE al.wExpireYearMth = ''
		AND wAgentCodeIn = @pAgentCodeIn
    GROUP BY al.wLvlAgentCodeIn;

    -- Exclude LineGrp
    SELECT wLineGrp
    INTO #sOtherLineGrp
    FROM mCompanyLineGrp cl
    WHERE cl.wLineGrp != ''
		AND cl.wExpireYearMth = ''
    GROUP BY cl.wLineGrp;

    -- Exclude ViewGrp (ZCD)
    SELECT 'ZCD' AS wViewGrp INTO #sOtherViewGrp;

    ;WITH cteAgentSoleRolling AS
    (
	   SELECT
		  rtd.wAgentCodeIn,
		  wRolling = ISNULL(SUM(rtd.wRollingClosedAPlayHKD - rtd.wRollingInstantSettledAPlayHKD), 0)
	   FROM dbo.mAgentBalRollingDay rtd WITH (NOLOCK)
	   INNER JOIN mAgent a WITH (NOLOCK) ON rtd.wAgentCodeIn = a.wAgentCodeIn
	   INNER JOIN #sFilterSubAgent filAgent ON filAgent.wAgentCodeIn = rtd.wAgentCodeIn
	   LEFT JOIN #sOtherLineGrp filLG ON a.wLineGrp = filLG.wLineGrp
	   LEFT JOIN #sOtherViewGrp vg ON a.wViewGrp = vg.wViewGrp
	   WHERE rtd.wYearMth = @sYearMth
		    AND filLG.wLineGrp IS NULL
		    AND vg.wViewGrp IS NULL
	   GROUP BY rtd.wAgentCodeIn
    ),
		cteAgentLineRolling AS
    (
	   SELECT
		  a.wAgentCodeIn,
		  wRolling = ISNULL(SUM(r.wRolling), 0)
	   FROM mAgent a WITH (NOLOCK)
	   INNER JOIN mAgentLevel al WITH (NOLOCK) ON a.wAgentCodeIn = al.wLvlAgentCodeIn
										 AND al.wExpireYearMth = ''
										 AND (	a.wShareLevel = al.wShareLevel
											    OR al.wGroupHasCapital = 0
											)
	   LEFT JOIN #sOtherLineGrp fil ON a.wLineGrp = fil.wLineGrp
	   LEFT JOIN #sOtherViewGrp vg ON a.wViewGrp = vg.wViewGrp
	   LEFT JOIN cteAgentSoleRolling r ON r.wAgentCodeIn = al.wAgentCodeIn
	   WHERE a.wAgentLevel >= 3
		    AND a.wType = 'AGENT'
		    AND fil.wLineGrp IS NULL
		    AND vg.wViewGrp IS NULL
		    AND (SELECT COUNT(*)FROM #sFilterAgent) = 0
		    OR a.wAgentCodeIn = @pAgentCodeIn
	   GROUP BY a.wAgentCodeIn
    )
    SELECT
		a.wAgentCodeIn,
	   (ISNULL(atr.wAmount, 0) - ISNULL(r.wRolling, 0)) AS wRollingToNextLv,
	   (ISNULL(atr2.wAmount, 0) - ISNULL(r.wRolling, 0)) AS wRollingToKeepLv,
	   (CASE WHEN (ISNULL(atr.wAmount, 0) - ISNULL(r.wRolling, 0)) <= 0 THEN 100
			WHEN ISNULL(atr.wAmount, 0.0000) = 0 THEN 0
			ELSE (ISNULL(r.wRolling, 0.0000) / (ISNULL(atr.wAmount, 0.0000)) * 100)
			END) AS wRollingPercentToNextLv,
	   (CASE WHEN (ISNULL(atr2.wAmount, 0) - ISNULL(r.wRolling, 0)) <= 0 THEN 100
			WHEN ISNULL(atr2.wAmount, 0.0000) = 0 THEN 0
			ELSE (ISNULL(r.wRolling, 0.0000) / (ISNULL(atr2.wAmount, 0.0000)) * 100)
			END) AS RollingPercentToKeepLv,
		@sLastValidDateToNextLv AS wLastValidDateToNextLv,
		@sLastValidDateToKeepLv AS wLastValidDateToKeepLv
    FROM cteAgentLineRolling r
    INNER JOIN mAgent a WITH (NOLOCK) ON r.wAgentCodeIn = a.wAgentCodeIn
    --LEFT JOIN @sAccountTypeReq atr ON a.wAccountType + 1 = atr.wAccountType
	LEFT JOIN @sAccountTypeReq atr ON a.wAccountType = CONVERT(VARCHAR(5),atr.wAccountType - 1) --因為 a.wAccountType有S01的等.+1會報錯，所以先這樣處理
    --LEFT JOIN @sAccountTypeReq atr2 ON a.wAccountType = atr.wAccountType
	LEFT JOIN @sAccountTypeReq atr2 ON a.wAccountType = atr2.wAccountType --發現原先join 條件是atr，應該是有問題，改為atr2
							    AND @sYearMth = FORMAT(@sLastValidDateToKeepLv, 'yyyyMM');

    

    /**************************************************END Rolling Needed to Next Level******************************************************/

    IF OBJECT_ID('tempdb..#sFilterAgent') IS NOT NULL
	   DROP TABLE #sFilterAgent;
    IF OBJECT_ID('tempdb..#sFilterSubAgent') IS NOT NULL
	   DROP TABLE #sFilterSubAgent;
    IF OBJECT_ID('tempdb..#sOtherLineGrp') IS NOT NULL
	   DROP TABLE #sOtherLineGrp;
    IF OBJECT_ID('tempdb..#sOtherViewGrp') IS NOT NULL
	   DROP TABLE #sOtherViewGrp;
END;
GO
