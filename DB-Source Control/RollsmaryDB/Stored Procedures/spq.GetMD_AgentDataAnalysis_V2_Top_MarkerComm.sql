SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Top_MarkerComm] (
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
    @pRole    VARCHAR(30), -- 身份
    @pTeamRID BIGINT
)
AS

/*
DECLARE
    @pUsrRid  BIGINT	  = 21000000010003,
    @pYearMth VARCHAR(6)	  = '201801',
    @pLineGrp NVARCHAR(10) = '',
    @pRole    VARCHAR(30)  = 'MEMBER', -- 身份
    @pTeamRID BIGINT	  = 0;

	exec [spq].[GetMD_AgentDataAnalysis_V2_Top_MarkerComm] @pUsrRid,@pYearMth,@pLineGrp,@pRole,@pTeamRID
	*/
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthEndDate	  DATE,
	   @sUseArch			  VARCHAR(1)	 = 'Y',
	   @sIsCurrent			  VARCHAR(1)	 = 'Y',
	   @sCnt				  INT,
	   @sDefaultMainCompNo	  INT		 = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14)	 = '9500000001',
	   @sStartYearMth		  VARCHAR(14),
	   @sRole				  VARCHAR(30),
	   @sOutstandingComm	  NUMERIC(18, 4),
	   @sCurYearMthReturnComm  NUMERIC(18, 4);


    --DECLARE @sRtnTable TABLE (
	   --wOutstandingComm		NUMERIC(18, 4),
	   --wCurYearMthReturnComm NUMERIC(18, 4)
    --);
    --SELECT * FROM @sRtnTable;
    --RETURN;

    --獲取當前月份	
    --本月的開始時間和結束時間
    SELECT
	   @sCurYearMth = wCurYearMth,
	   @sCurDateTime = wCurDateTime,
	   @sCurMonthStartDate = wCurMonthStartDate,
	   @sCurMonthEndDate = wCurMonthEndDate,
	   @sCurMonthStartDateTime = wCurMonthStartDateTime,
	   @sCurMonthEndDateTime = wCurMonthEndDateTime,
	   @sIsCurrent = wIsCurrent
    FROM dbo.fnGetMD_MthPeriod(@pYearMth);

    SET @sStartYearMth = FORMAT(DATEADD(YEAR, -6, DATEFROMPARTS(LEFT(@sCurYearMth, 4), 1, 1)), 'yyyyMM');

    --SELECT @sStartYearMth;

    --返回的table
    CREATE TABLE #sRtnTable (
	   wGroupType		    VARCHAR(30),
	   wFirstGroupCode	    VARCHAR(50),
	   wFirstGroupName	    NVARCHAR(50),
	   wSecondGroupCode	    VARCHAR(50),
	   wSecondGroupName	    NVARCHAR(50),
	   wSeqNo			    INT, --用于排序 
	   wGroupAgentCnt	    INT,
	   wGroupOtherCnt	    INT,
	   wGroupAmtHKD	    NUMERIC(18, 4),
	   wGroupOtherAmtHKD    NUMERIC(18, 4),
	   wGroupAgentList	    VARCHAR(MAX),
	   wGroupOtherAgentList VARCHAR(MAX)
    );

    --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow (
	   [wTeamRID]		 BIGINT,
	   [wGroupID]		 NVARCHAR(100),
	   [wUsrRiD]		 BIGINT,
	   [wRole]		 VARCHAR(30),
	   [wLvlAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	 VARCHAR(14),
	   [wIsFollow]		 VARCHAR(1)
    );

    -- 跟進戶口
    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

    --當前港幣的匯率
    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );

    --當前整年的時間
    CREATE TABLE #sSettlePeriod (
	   RowNum		   INT IDENTITY(0, 1) NOT NULL,
	   wYearMth	   VARCHAR(6),
	   wYear		   VARCHAR(4),
	   wMonth		   VARCHAR(2),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2(7),
	   wEndDateTime   DATETIME2(7)
    );

    INSERT INTO #sSettlePeriod (	wYearMth,
							wYear,
							wMonth,
							wStartDate,
							wEndDate,
							wStartDateTime,
							wEndDateTime
						 )
    SELECT
	   sp.wYear + sp.wMonth,
	   sp.wYear,
	   sp.wMonth,
	   wStartDate = sp.wStartDate,
	   wEndDate = sp.wEndDate,
	   wStartDateTime = sp.wStartDateTime,
	   wEndDateTime = sp.wEndDateTime
    FROM dbo.mSettlePeriod sp WITH (NOLOCK)
    WHERE sp.wCompNo = @sDefaultMainCompNo
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		--AND (sp.wYear + sp.wMonth) <= @sCurYearMth
    ORDER BY sp.wYear + sp.wMonth DESC;

    --當前所有貨幣換成港幣的匯率
    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

    --------------------------------------------------------------------------------------------------------------------------------------------

    INSERT INTO #sTmpAgentFollow (	  wTeamRID,
							  wGroupID,
							  wUsrRiD,
							  wRole,
							  wLvlAgentCodeIn,
							  wAgentCodeIn,
							  wIsFollow
						   )
    SELECT
	   wTeamRID,
	   wGroupID,
	   wUsrRiD,
	   wRole,
	   wLvlAgentCodeIn,
	   wAgentCodeIn,
	   wIsFollow
    FROM dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, @pTeamRID);

    INSERT INTO #sTmpAgentList (	wUsrRiD,
							wRole,
							wAgentCodeIn,
							wTeamRID
						 )
    SELECT wUsrRiD, wRole, wAgentCodeIn, wTeamRID FROM #sTmpAgentFollow WHERE wIsFollow = 'Y';

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList (   wAgentCodeIn,
							   wLvlAgentCodeIn,
							   wUsrRiD,
							   wRole
						    )
    SELECT wAgentCodeIn, wLvlAgentCodeIn, wUsrRiD, wRole FROM #sTmpAgentFollow;

    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniLevelAgentLst FROM #sTmpGrpLevelList AS stgll;

    -- All Team Leader
    SELECT
	   etm.wTeamRID,
	   etm.wUsrRID,
	   etm.wYearMth,
	   etm.wRole,
	   mt.wName AS wTeamName,
	   mt.wDeptRID,
	   mt.wGroupID,
	   mt.wSunPeopleID,
	   mt.wLocation
    INTO #sAllTeamLeader
    FROM dbo.eTeamMembers AS etm
    INNER JOIN dbo.mTeam AS mt ON mt.wOrgRID = etm.wTeamRID
    WHERE etm.wStatus = 'A'
		AND (   etm.wYearMth = @sCurYearMth
			   AND @sIsCurrent = 'N'
			   OR etm.wYearMth = ''
				 AND @sIsCurrent = 'Y'
		    )
		AND mt.wStatus = 'A'
		AND (   mt.wYearMth = @sCurYearMth
			   AND @sIsCurrent = 'N'
			   OR mt.wYearMth = ''
				 AND @sIsCurrent = 'Y'
		    )
		AND etm.wUsrRID = @pUsrRid
		AND (   etm.wTeamRID = @pTeamRID
			   OR ISNULL(@pTeamRID, 0) = 0
		    );

    SELECT TOP 1 @sRole = satl.wRole FROM #sAllTeamLeader AS satl;

    IF ISNULL(@sRole, '') = ''
	   SET @sRole = 'LEADER';

    PRINT @sRole;

    -- Total oustanding IOU Comm
    WITH cteData AS
    (
	   SELECT
		  symism.wYearMth,
		  SUM(CAST((iou.wOutstanding * iou.wFxRate) AS NUMERIC(18, 4))) AS wOutstandingHKD,
		  ISNULL(ermcs.wCommRate, 0) AS wCommRate
	   FROM dbo.mAgentIOU AS iou
	   INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = iou.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS symism ON ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) >= symism.wStartDateTime
									  AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < symism.wEndDateTime
	   LEFT JOIN dbo.eReturnMCommSet AS ermcs ON ermcs.wYearMth = symism.wYearMth
										AND ermcs.wStatus = 'A'
										AND ermcs.wRole = @sRole
	   WHERE iou.wRollSource IN ('IOU', 'CIOU', 'CIO') AND iou.wMType <> 'Y'
	   GROUP BY ISNULL(ermcs.wCommRate, 0),
			  symism.wYearMth
    )
    SELECT @sOutstandingComm = SUM(wOutstandingHKD * cteData.wCommRate / 100)FROM cteData;

    -- Current YearMth Return IOU Comm
    WITH cteAllIOU AS
    (
	   SELECT * FROM dbo.eIOUTran AS eit WITH (NOLOCK) 
	   UNION ALL
	   SELECT * FROM arch.vwIOUTran AS vit WITH (NOLOCK) 
    ),
	    cteAllSIOU AS
    (
	   SELECT * FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK) WHERE esit.wType <> 'Y' 
	   UNION ALL
	   SELECT * FROM arch.vwSpecialIOUTran AS vsit WITH (NOLOCK) WHERE vsit.wType <> 'Y'
    ),
	    cteData AS
    (
	   SELECT
		  SUM(ISNULL(rtn.wAmount, 0) * iou.wFxRate) AS wRTNAmtHKD,
		  symism2.wYearMth
	   FROM cteAllIOU AS rtn
	   INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = rtn.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS symism ON ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime) >= symism.wStartDateTime
									  AND ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime) < symism.wEndDateTime
									  AND symism.wYearMth = @sCurYearMth
	   INNER JOIN cteAllIOU AS iou ON iou.wRefNo = rtn.wRefNo
							    AND iou.wTranType IN ('IO', 'SO', 'CIO','PO')
	   INNER JOIN #sSettlePeriod AS symism2 ON ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) >= symism2.wStartDateTime
									   AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < symism2.wEndDateTime
	   WHERE rtn.wTranType IN ('IR', 'SR', 'CIR','PR')
		    AND iou.wRollSource IN ('IOU', 'CIOU', 'CIO')
	   GROUP BY symism2.wYearMth
	   UNION ALL
	   SELECT
		  SUM(ISNULL(rtn.wAmount, 0) * iou.wFxRate) AS wRTNAmtHKD,
		  symism2.wYearMth
	   FROM cteAllSIOU AS rtn
	   INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = rtn.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS symism ON ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime) >= symism.wStartDateTime
									  AND ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime) < symism.wEndDateTime
									  AND symism.wYearMth = @sCurYearMth
	   INNER JOIN cteAllSIOU AS iou ON iou.wRefNo = rtn.wRefNo
								AND iou.wTranType IN ('IO', 'SO', 'CIO')
	   INNER JOIN #sSettlePeriod AS symism2 ON ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) >= symism2.wStartDateTime
									   AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < symism2.wEndDateTime
	   WHERE rtn.wTranType IN ('IR', 'SR', 'CIR')
		    AND iou.wRollSource IN ('IOU', 'CIOU', 'CIO')
	   GROUP BY symism2.wYearMth
    ),
	    cteTmpResult AS
    (
	   SELECT
		  CAST(SUM(d.wRTNAmtHKD) AS NUMERIC(18, 4)) AS wRTNAmtHKD,
		  d.wYearMth AS wYearMth,
		  ISNULL(ermcs.wCommRate, 0) AS wCommRate
	   FROM cteData AS d
	   LEFT JOIN dbo.eReturnMCommSet AS ermcs ON ermcs.wYearMth = d.wYearMth
										AND ermcs.wStatus = 'A'
										AND ermcs.wRole = @sRole
	   GROUP BY ISNULL(ermcs.wCommRate, 0),
			  d.wYearMth
    )
    SELECT @sCurYearMthReturnComm = SUM(r.wRTNAmtHKD * r.wCommRate / 100)FROM cteTmpResult AS r;


    -- Return Result
    SELECT wCurYearMthReturnComm = @sCurYearMthReturnComm, wOutstandingComm = @sOutstandingComm;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
	   DROP TABLE #sRtnTable;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;
    IF OBJECT_ID('tempdb..#sTmpLastSixYrsYearMth') IS NOT NULL
	   DROP TABLE #sTmpLastSixYrsYearMth;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
	   DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sUniLevelAgentLst') IS NOT NULL
	   DROP TABLE #sUniLevelAgentLst;
    IF OBJECT_ID('tempdb..#sAllAgentLst') IS NOT NULL
	   DROP TABLE #sAllAgentLst;
    IF OBJECT_ID('tempdb..#sAllIOUAndRTN') IS NOT NULL
	   DROP TABLE #sAllIOUAndRTN;
    IF OBJECT_ID('tempdb..#sAllMarker') IS NOT NULL
	   DROP TABLE #sAllMarker;
    IF OBJECT_ID('tempdb..#sAllMarkerRtn') IS NOT NULL
	   DROP TABLE #sAllMarkerRtn;
    IF OBJECT_ID('tempdb..#sLvIOUAndRTN') IS NOT NULL
	   DROP TABLE #sLvIOUAndRTN;
    IF OBJECT_ID('tempdb..#sAllTeamLeader') IS NOT NULL
	   DROP TABLE #sAllTeamLeader;
END;



GO
