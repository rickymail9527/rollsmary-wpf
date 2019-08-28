SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptReturnMComm] (
    @pYearMth VARCHAR(6)	  = '',
    @pLineGrp NVARCHAR(10) = '',
    @pRole    VARCHAR(30)  = ''
)
AS

/*
DECLARE
    @pYearMth VARCHAR(6)	  = '201802',
    @pLineGrp NVARCHAR(10) = '',
    @pRole    VARCHAR(30)  = ''; -- 身份

	exec [spq].[GetRptReturnMComm] @pYearMth,@pLineGrp,@pRole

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


    DECLARE @sRtnTable TABLE (
	   wTeamName		  NVARCHAR(40),
	   wRole			  VARCHAR(30),
	   wUsrCName		  NVARCHAR(30),
	   wCompCName		  NVARCHAR(30),
	   wAgentCode_Display NVARCHAR(30),
	   wAgentCName		  NVARCHAR(50),
	   wCustCName		  NVARCHAR(30),
	   wRefNo			  VARCHAR(50),
	   wCheckOutDateTime  DATETIME2(7),
	   wYearMth		  VARCHAR(6),
	   wIOUType		  VARCHAR(50),
	   wRollSource		  VARCHAR(15),
	   wIOUAmt		  DECIMAL(18, 4),
	   wOutstandingAmt	  DECIMAL(18, 4),
	   wRtnAmt		  DECIMAL(18, 4),
	   wRtnComm		  DECIMAL(18, 4)
    );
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

    --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow (
	   wTeamRID	    BIGINT,
	   wGroupID	    NVARCHAR(100),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
	   wLvlAgentCodeIn VARCHAR(14),
	   wAgentCodeIn    VARCHAR(14),
	   wIsFollow	    VARCHAR(1)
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
    FROM dbo.fnGetMD_AgentFollow(0, @sCurYearMth, @pLineGrp, 'LEADER', @sIsCurrent, 0);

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
    CREATE TABLE #sAllTeamLeader (
	   RowID	  BIGINT,
	   wRole	  VARCHAR(30),
	   wTeamRID BIGINT,
	   wStatus  CHAR(1),
	   wYearMth VARCHAR(6),
	   wUsrRID  BIGINT
    );

    INSERT INTO #sAllTeamLeader (	 RowID,
							 wRole,
							 wTeamRID,
							 wStatus,
							 wYearMth,
							 wUsrRID
						  )
    SELECT
	   etm.RowID,
	   etm.wRole,
	   etm.wTeamRID,
	   etm.wStatus,
	   etm.wYearMth,
	   etm.wUsrRID
    FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
    WHERE ((	@sIsCurrent = 'Y'
			AND etm.wYearMth = ''
		 )
		 OR (   @sIsCurrent = 'N'
			   AND etm.wYearMth = @sCurYearMth
		 )
		)
		AND etm.wStatus = 'A'
		AND etm.wRole != 'MEMBER'
    UNION ALL
    SELECT
	   vtm.RowID,
	   vtm.wRole,
	   vtm.wTeamRID,
	   vtm.wStatus,
	   vtm.wYearMth,
	   vtm.wUsrRID
    FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
    WHERE @sIsCurrent = 'N'
		AND vtm.wYearMth = @sCurYearMth
		AND vtm.wStatus = 'A'
		AND vtm.wRole != 'MEMBER';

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
		  rtn.wCompNo,
		  rtn.wCageCodeIn,
		  iou.wAgentCodeIn,
		  iou.wCustomerRid,
		  iou.wRefNo,
		  iou.wAmount AS wIOUAmt,
		  iou.wAmount - iou.wTotSetAmt AS wOutstandingAmt,
		  rtn.wAmount AS wRtnAmt,
		  iou.wFxRate,
		  iou.wIOUType,
		  iou.wRollSource,
		  symism2.wYearMth,
		  ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS wCheckOutDateTime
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
		    AND rtn.wAmount <> 0
	   UNION ALL
	   SELECT
		  rtn.wCompNo,
		  rtn.wCageCodeIn,
		  iou.wAgentCodeIn,
		  iou.wCustomerRid,
		  iou.wRefNo,
		  iou.wAmount AS wIOUAmt,
		  iou.wAmount - iou.wTotSetAmt AS wOutstandingAmt,
		  rtn.wAmount AS wRtnAmt,
		  iou.wFxRate,
		  iou.wType AS wIOUType,
		  iou.wRollSource,
		  symism2.wYearMth,
		  ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS wCheckOutDateTime
	   FROM cteAllSIOU AS rtn
	   INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = rtn.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS symism ON ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime) >= symism.wStartDateTime
									  AND ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime) < symism.wEndDateTime
									  AND symism.wYearMth = @sCurYearMth
	   INNER JOIN cteAllSIOU AS iou ON iou.wRefNo = rtn.wRefNo
								AND iou.wTranType IN ('IO', 'SO', 'CIO','PO')
	   INNER JOIN #sSettlePeriod AS symism2 ON ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) >= symism2.wStartDateTime
									   AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < symism2.wEndDateTime
	   WHERE rtn.wTranType IN ('IR', 'SR', 'CIR','PR')
		    AND iou.wRollSource IN ('IOU', 'CIOU', 'CIO')
		    AND rtn.wAmount <> 0
    ),
	    cteTmpResult AS
    (
	   SELECT DISTINCT
		  d.wCompNo,
		  d.wCageCodeIn,
		  d.wAgentCodeIn,
		  d.wCustomerRid,
		  d.wRefNo,
		  d.wIOUAmt,
		  d.wOutstandingAmt,
		  d.wRtnAmt,
		  d.wFxRate,
		  d.wIOUType,
		  d.wRollSource,
		  d.wYearMth,
		  d.wCheckOutDateTime
	   FROM cteData AS d
    )
    SELECT
	   r.wCompNo,
	   r.wCageCodeIn,
	   r.wAgentCodeIn,
	   r.wCustomerRid,
	   r.wRefNo,
	   r.wIOUAmt,
	   r.wOutstandingAmt,
	   SUM(r.wRtnAmt) AS wRtnAmt,
	   r.wFxRate,
	   r.wIOUType,
	   r.wRollSource,
	   r.wYearMth,
	   r.wCheckOutDateTime
    INTO #sAllRtnIOU
    FROM cteTmpResult AS r
    GROUP BY r.wCompNo,
		   r.wCageCodeIn,
		   r.wAgentCodeIn,
		   r.wCustomerRid,
		   r.wRefNo,
		   r.wIOUAmt,
		   r.wOutstandingAmt,
		   r.wFxRate,
		   r.wIOUType,
		   r.wRollSource,
		   r.wYearMth,
		   r.wCheckOutDateTime;

    WITH cteData AS
    (
	   SELECT DISTINCT
		  satl.wRole,
		  satl.wTeamRID,
		  satl.wUsrRID,
		  sari.*
	   FROM #sAllTeamLeader AS satl
	   INNER JOIN #sTmpAgentFollow AS staf ON staf.wTeamRID = satl.wTeamRID
	   INNER JOIN #sAllRtnIOU AS sari ON sari.wAgentCodeIn = staf.wAgentCodeIn
	   WHERE satl.wRole <> 'MANAGEMENT'
		    AND (	  satl.wRole = @pRole
				  OR ISNULL(@pRole, '') = ''
			   )
	   UNION ALL
	   SELECT DISTINCT
		  staf.wRole,
		  staf.wTeamRID,
		  staf.wUsrRiD,
		  sari.*
	   FROM #sTmpAgentFollow AS staf
	   INNER JOIN #sAllRtnIOU AS sari ON sari.wAgentCodeIn = staf.wAgentCodeIn
	   WHERE (   staf.wRole = @pRole
			   OR ISNULL(@pRole, '') = ''
		    )
    )
    SELECT
	   mt.wName AS wTeamName,
	   d.wRole,
	   mu.wCName AS wUsrCName,
	   cage.wCName AS wCompCName,
	   ma.wAgentCode_Display,
	   ma.wCName AS wAgentCName,
	   mc.wCustCName AS wCustCName,
	   d.wRefNo,
	   d.wCheckOutDateTime,
	   d.wYearMth,
	   d.wIOUType,
	   d.wRollSource,
	   CAST(d.wIOUAmt * d.wFxRate AS NUMERIC(18, 4)) AS wIOUAmt,
	   CAST(d.wOutstandingAmt * d.wFxRate AS NUMERIC(18, 4)) AS wOutstandingAmt,
	   CAST(d.wRtnAmt * d.wFxRate AS NUMERIC(18, 4)) AS wRtnAmt,
	   CAST(d.wRtnAmt * d.wFxRate * (IIF(ISNULL(ermcsu.wCommRate, 0) = 0, ISNULL(ermcs.wCommRate, 0), ISNULL(ermcsu.wCommRate, 0))) / 100 AS NUMERIC(18, 4)) AS wRtnComm
    FROM cteData AS d
    LEFT JOIN dbo.mTeam AS mt ON mt.RowId = d.wTeamRID
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = d.wUsrRID
    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = d.wAgentCodeIn
    LEFT JOIN dbo.mCustomer AS mc ON mc.RowID = d.wCustomerRid
    LEFT JOIN dbo.mCage AS cage ON cage.wCageCodeIn = d.wCageCodeIn
							AND cage.wCompNo = d.wCompNo
    LEFT JOIN dbo.eReturnMCommSet AS ermcs ON ermcs.wYearMth = d.wYearMth
									 AND ermcs.wStatus = 'A'
									 AND ermcs.wRole = d.wRole
    LEFT JOIN dbo.eReturnMCommSet_Usr AS ermcsu ON ermcsu.wYearMth = d.wYearMth
									   AND ermcsu.wStatus = 'A'
									   AND ermcsu.wUsrRid = d.wUsrRID
    WHERE d.wRtnAmt * d.wFxRate > 0;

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
    IF OBJECT_ID('tempdb..#sAllRtnIOU') IS NOT NULL
	   DROP TABLE #sAllRtnIOU;
END;




GO
