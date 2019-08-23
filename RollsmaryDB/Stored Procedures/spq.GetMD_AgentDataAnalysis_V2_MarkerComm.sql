SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_MarkerComm] (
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
    @pYearMth VARCHAR(6)	  = '201805',
    @pLineGrp NVARCHAR(10) = '',
    @pRole    VARCHAR(30)  = 'MEMBER', -- 身份
    @pTeamRID BIGINT	  = 0;
 exec [spq].[GetMD_AgentDataAnalysis_V2_MarkerComm] @pUsrRid,@pYearMth,@pLineGrp,@pRole,@pTeamRID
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
	   @sUseArch			  VARCHAR(1)  = 'Y',
	   @sIsCurrent			  VARCHAR(1)  = 'Y',
	   @sCnt				  INT,
	   @sDefaultMainCompNo	  INT	    = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001',
	   @sStartYearMth		  VARCHAR(14),
	   @sRole				  VARCHAR(30);


    DECLARE @sRtnTable TABLE (
	   wGroupType		    VARCHAR(30),
	   wFirstGroupCode	    VARCHAR(50),
	   wFirstGroupName	    NVARCHAR(50),
	   wSecondGroupCode	    VARCHAR(50),
	   wSecondGroupName	    NVARCHAR(50),
	   wSeqNo			    INT,
	   wGroupAgentCnt	    INT,
	   wGroupOtherCnt	    INT,
	   wGroupThirdCnt	    INT,
	   wGroupAmtHKD	    NUMERIC(18, 4), --今個月應收的佣金 灰色CHART
	   wGroupOtherAmtHKD    NUMERIC(18, 4),
	   wGroupThirdAmtHKD    NUMERIC(18, 4), --當月已回收佣金
	   wGroupAgentList	    VARCHAR(MAX),
	   wGroupOtherAgentList VARCHAR(MAX),
	   wGroupThirdAgentList VARCHAR(MAX),
	   wTotIOUAmt		    NUMERIC(18, 4), --Total IOU
	   wTotRTNAmt		    NUMERIC(18, 4), --Return IOU
	   wReturnCurMthAmt	    NUMERIC(18, 4), --當月已回M數
	   wReturnNonCurMthAmt  NUMERIC(18, 4), --非當月已回M數
	   wReturnCurMthComm    NUMERIC(18, 4), --當月出M已回M佣金
	   wReturnNonCurMthComm NUMERIC(18, 4) --非當月已回M佣金
    );
  --  SELECT * FROM @sRtnTable;RETURN;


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
	   wGroupThirdCnt	    INT,
	   wGroupAmtHKD	    NUMERIC(18, 4),
	   wGroupOtherAmtHKD    NUMERIC(18, 4),
	   wGroupThirdAmtHKD    NUMERIC(18, 4),
	   wGroupAgentList	    VARCHAR(MAX),
	   wGroupOtherAgentList VARCHAR(MAX),
	   wGroupThirdAgentList VARCHAR(MAX)
    );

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

    --SELECT * FROM #sSettlePeriod AS ssp;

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

    -- 回M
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
	    cteAllMarkerRtn AS
    (
	   SELECT DISTINCT
		  rtn.wYearMth,
		  rtn.wRtnYearMth,
		  rtn.wAgentCodeIn AS wAgentCodeIn,
		  SUM(rtn.wAmountHKD) AS wAmountHKD
	   FROM
	   (	  SELECT
			 stgll.wAgentCodeIn,
			 symism.wYearMth,
			 symism2.wYearMth AS wRtnYearMth,
			 SUM(eit.wAmount * iou.wFxRate) AS wAmountHKD
		  FROM cteAllIOU AS eit
		  INNER JOIN #sSettlePeriod AS symism2 ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism2.wStartDateTime
										  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism2.wEndDateTime
		  INNER JOIN cteAllIOU AS iou ON iou.wRefNo = eit.wRefNo
								   AND iou.wTranType IN ('IO', 'SO', 'CIO','PO')
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  INNER JOIN #sSettlePeriod AS symism ON ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) >= symism.wStartDateTime
										 AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < symism.wEndDateTime
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
			   --AND eit.wStatus = 'C'
			   AND iou.wRollSource IN ('IOU', 'CIOU', 'CIO')
		  GROUP BY stgll.wAgentCodeIn,
				 symism.wYearMth,
				 symism2.wYearMth
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 symism.wYearMth,
			 symism2.wYearMth AS wRtnYearMth,
			 SUM(eit.wAmount * iou.wFxRate) AS wAmountHKD
		  FROM cteAllSIOU AS eit
		  INNER JOIN #sSettlePeriod AS symism2 ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism2.wStartDateTime
										  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism2.wEndDateTime
		  INNER JOIN cteAllSIOU AS iou ON iou.wRefNo = eit.wRefNo
								    AND iou.wTranType IN ('IO', 'SO', 'CIO')
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  INNER JOIN #sSettlePeriod AS symism ON ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) >= symism.wStartDateTime
										 AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < symism.wEndDateTime
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR')
			   --AND eit.wStatus = 'C'
			   AND iou.wRollSource IN ('IOU', 'CIOU', 'CIO')
		  GROUP BY stgll.wAgentCodeIn,
				 symism.wYearMth,
				 symism2.wYearMth
	   ) AS rtn
	   GROUP BY rtn.wYearMth,
			  rtn.wRtnYearMth,
			  rtn.wAgentCodeIn
    )
    SELECT * INTO #sAllMarkerRtn FROM cteAllMarkerRtn;

    -- All Month Return
    WITH cteData AS
    (
	   SELECT
		  samr.wYearMth,
		  samr.wRtnYearMth,
		  samr.wAgentCodeIn,
		  SUM(samr.wAmountHKD) AS wAmountHKD
	   FROM #sAllMarkerRtn AS samr
	   --WHERE samr.wRtnYearMth = @sCurYearMth
	   GROUP BY samr.wYearMth,
			  samr.wRtnYearMth,
			  samr.wAgentCodeIn
    ),
	    cteTmpResult AS
    (
	   SELECT DISTINCT
		  staf.wLvlAgentCodeIn,
		  staf.wAgentCodeIn,
		  d.wYearMth,
		  d.wRtnYearMth,
		  d.wAmountHKD
	   FROM #sTmpAgentFollow AS staf
	   INNER JOIN cteData AS d ON d.wAgentCodeIn = staf.wAgentCodeIn
    )
    SELECT
	   r.wLvlAgentCodeIn,
	   r.wYearMth,
	   r.wRtnYearMth,
	   SUM(r.wAmountHKD) AS wAmountHKD
    INTO #sAllMthReturnIOU
    FROM cteTmpResult AS r
    GROUP BY r.wLvlAgentCodeIn,
		   r.wYearMth,
		   r.wRtnYearMth;

    WITH cteMthReturn AS
    (
	   SELECT
		  samri.wYearMth,
		  samri.wRtnYearMth,
		  SUM(samri.wAmountHKD) AS wAmountHKD,
		  SUM(samri.wAmountHKD) * MAX(IIF(ISNULL(ermcsu.wCommRate, 0) = 0, ISNULL(ermcs.wCommRate, 0), ISNULL(ermcsu.wCommRate, 0))) / 100 AS wCommAmt
	   FROM #sAllMthReturnIOU AS samri
	   LEFT JOIN dbo.eReturnMCommSet AS ermcs ON ermcs.wYearMth = samri.wYearMth
										AND ermcs.wStatus = 'A'
										AND ermcs.wRole = @sRole
	   LEFT JOIN dbo.eReturnMCommSet_Usr AS ermcsu ON ermcsu.wYearMth = samri.wYearMth
											AND ermcsu.wStatus = 'A'
											AND ermcsu.wUsrRid = @pUsrRid
	   GROUP BY samri.wYearMth,
			  samri.wRtnYearMth
    )
    SELECT
	   samri.wRtnYearMth AS wYearMth,
	   SUM(IIF(samri.wRtnYearMth = samri.wYearMth, samri.wAmountHKD, 0)) AS wReturnCurMthAmt,
	   SUM(IIF(samri.wRtnYearMth <> samri.wYearMth, samri.wAmountHKD, 0)) AS wReturnNonCurMthAmt,
	   SUM(IIF(samri.wRtnYearMth = samri.wYearMth, samri.wCommAmt, 0)) AS wReturnCurMthComm,
	   SUM(IIF(samri.wRtnYearMth <> samri.wYearMth, samri.wCommAmt, 0)) AS wReturnNonCurMthComm
    INTO #sMthReturnIOUResult
    FROM cteMthReturn AS samri
    GROUP BY samri.wRtnYearMth;

    -- Cur Month Return
    SELECT * INTO #sCurMthReturnIOU FROM #sAllMthReturnIOU AS scmri WHERE scmri.wRtnYearMth = @sCurYearMth;

    -- 出M
    WITH cteAllMarker AS
    (
	   SELECT DISTINCT
		  iou.wYearMth,
		  iou.wAgentCodeIn AS wAgentCodeIn,
		  SUM(iou.wAmountHKD) AS wAmountHKD
	   FROM
	   (	  SELECT
			 stgll.wAgentCodeIn,
			 symism.wYearMth,
			 SUM(eit.wAmount * eit.wFxRate) AS wAmountHKD
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  INNER JOIN #sSettlePeriod AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
										 AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   AND eit.wRollSource IN ('IOU', 'CIOU', 'CIO')
		  GROUP BY symism.wYearMth,
				 stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 symism.wYearMth,
			 SUM(eit.wAmount * eit.wFxRate) AS wAmountHKD
		  FROM arch.vwIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  INNER JOIN #sSettlePeriod AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
										 AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
		  WHERE @sUseArch = 'Y'
			   AND eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   AND eit.wRollSource IN ('IOU', 'CIOU', 'CIO')
		  GROUP BY symism.wYearMth,
				 stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 symism.wYearMth,
			 SUM(eit.wAmount * eit.wFxRate) AS wAmountHKD
		  FROM dbo.eSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  INNER JOIN #sSettlePeriod AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
										 AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
			   AND eit.wRollSource IN ('IOU', 'CIOU', 'CIO')
			   AND eit.wType <> 'Y'
		  GROUP BY symism.wYearMth,
				 stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 symism.wYearMth,
			 SUM(eit.wAmount * eit.wFxRate) AS wAmountHKD
		  FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  INNER JOIN #sSettlePeriod AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
										 AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
		  WHERE @sUseArch = 'Y'
			   AND eit.wTranType IN ('IO', 'SO', 'CIO')
			   AND eit.wRollSource IN ('IOU', 'CIOU', 'CIO')
			   AND eit.wType <> 'Y'
		  GROUP BY symism.wYearMth,
				 stgll.wAgentCodeIn
	   ) AS iou
	   GROUP BY iou.wYearMth,
			  iou.wAgentCodeIn
    )
    SELECT * INTO #sAllMarker FROM cteAllMarker;

    WITH cteIOUAndRTN AS
    (
	   SELECT sam.wYearMth, sam.wAgentCodeIn, ISNULL(sam.wAmountHKD, 0) AS wIOU, 0 AS wRtn FROM #sAllMarker AS sam
	   UNION ALL
	   SELECT samr.wYearMth, samr.wAgentCodeIn, 0 AS wIOU, ISNULL(samr.wAmountHKD, 0) AS wRtn FROM #sAllMarkerRtn AS samr
    ),
	    cteTempResult AS
    (
	   SELECT
		  ir.wYearMth,
		  ir.wAgentCodeIn,
		  SUM(ir.wIOU) AS wIOU,
		  SUM(ir.wRtn) AS wRtn
	   FROM cteIOUAndRTN AS ir
	   GROUP BY ir.wYearMth,
			  ir.wAgentCodeIn
    )
    SELECT DISTINCT
	   staf.wLvlAgentCodeIn,
	   staf.wAgentCodeIn,
	   tr.wYearMth,
	   tr.wIOU,
	   tr.wRtn
    INTO #sAllIOUAndRTN
    FROM #sTmpAgentFollow AS staf
    INNER JOIN cteTempResult AS tr ON tr.wAgentCodeIn = staf.wAgentCodeIn;

    --SELECT * FROM #sAllIOUAndRTN AS saiar WHERE saiar.wYearMth = '201801';

    --SELECT * INTO #sAllIOUAndRTN FROM cteIOUAndRTN;

    -- Perpare Data to return
    SELECT
	   d.wLvlAgentCodeIn,
	   d.wYearMth,
	   SUM(d.wIOU) AS wIOU,
	   SUM(d.wRtn) AS wRtn,
	   SUM(d.wCurMthRn) AS wCurMthRn
    INTO #sLvIOUAndRTN
    FROM
    (   SELECT
		  saiar.wLvlAgentCodeIn,
		  saiar.wYearMth,
		  SUM(ISNULL(saiar.wIOU, 0)) AS wIOU,
		  SUM(ISNULL(saiar.wRtn, 0)) AS wRtn,
		  0 AS wCurMthRn
	   FROM #sAllIOUAndRTN AS saiar
	   GROUP BY saiar.wLvlAgentCodeIn,
			  saiar.wYearMth
	   UNION ALL
	   SELECT
		  scmri.wLvlAgentCodeIn,
		  scmri.wYearMth,
		  0 AS wIOU,
		  0 AS wRTN,
		  scmri.wAmountHKD AS wCurMthRtn
	   FROM #sCurMthReturnIOU AS scmri
    ) AS d
    GROUP BY d.wLvlAgentCodeIn,
		   d.wYearMth;

    --SELECT * FROM #sLvIOUAndRTN AS sliar;

    /****************/
    /* Return value */
    /****************/

    INSERT INTO #sRtnTable (	 wGroupType,
						 wFirstGroupCode,
						 wFirstGroupName,
						 wSecondGroupCode,
						 wSecondGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupThirdCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupThirdAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList,
						 wGroupThirdAgentList
					  )
    SELECT
	   'RETURNMCOMM' AS wGroupType,
	   LEFT(stlsyym.wYearMth, 4) AS wFirstGroupCode,
	   LEFT(stlsyym.wYearMth, 4) + N'年' AS wFirstGroupName,
	   RIGHT(stlsyym.wYearMth, 2) AS wSecondGroupCode,
	   REPLACE(LTRIM(REPLACE(RIGHT(stlsyym.wYearMth, 2), '0', ' ')), ' ', '0') + N'月' AS wSecondGroupName,
	   stlsyym.RowNum AS wSeqNo,
	   ISNULL(COUNT(DISTINCT IIF(ISNULL(sliar.wIOU, 0) - ISNULL(sliar.wRtn, 0) <> 0, sliar.wLvlAgentCodeIn, NULL)), 0) AS wGroupAgentCnt,
	   ISNULL(COUNT(DISTINCT IIF(ISNULL(sliar.wRtn, 0) <> 0, sliar.wLvlAgentCodeIn, NULL)), 0) AS wGroupOtherCnt,
	   ISNULL(COUNT(DISTINCT IIF(ISNULL(sliar.wCurMthRn, 0) <> 0, sliar.wLvlAgentCodeIn, NULL)), 0) AS wGroupThirdCnt,
	   ISNULL(SUM(sliar.wIOU), 0) AS wGroupAmtHKD,
	   ISNULL(SUM(sliar.wRtn), 0) AS wGroupOtherAmtHKD,
	   ISNULL(SUM(sliar.wCurMthRn), 0) AS wGroupThirdAmtHKD,
	   ISNULL(STUFF((	SELECT DISTINCT
					    ',' + ccd.wLvlAgentCodeIn
					FROM #sLvIOUAndRTN ccd
					WHERE ccd.wYearMth = stlsyym.wYearMth
						 AND ISNULL(ccd.wIOU, 0) - ISNULL(ccd.wRtn, 0) <> 0
					FOR XML PATH('')
				 ), 1, 1, ''
				), ''
		    ) AS wGroupAgentList,
	   ISNULL(STUFF((	SELECT DISTINCT
					    ',' + ccd.wLvlAgentCodeIn
					FROM #sLvIOUAndRTN ccd
					WHERE ccd.wYearMth = stlsyym.wYearMth
						 AND ISNULL(ccd.wRtn, 0) <> 0
					FOR XML PATH('')
				 ), 1, 1, ''
				), ''
		    ) AS wGroupOtherAgentList,
	   ISNULL(STUFF((	SELECT DISTINCT
					    ',' + ccd.wLvlAgentCodeIn
					FROM #sLvIOUAndRTN ccd
					WHERE ccd.wYearMth = stlsyym.wYearMth
						 AND ISNULL(ccd.wCurMthRn, 0) <> 0
					FOR XML PATH('')
				 ), 1, 1, ''
				), ''
		    ) AS wGroupThirdAgentList
    FROM #sSettlePeriod AS stlsyym
    LEFT JOIN #sLvIOUAndRTN AS sliar ON sliar.wYearMth = stlsyym.wYearMth
    GROUP BY stlsyym.wYearMth,
		   stlsyym.RowNum;


    SELECT
	   r.wGroupType,
	   r.wFirstGroupCode,
	   r.wFirstGroupName,
	   r.wSecondGroupCode,
	   r.wSecondGroupName,
	   r.wSeqNo,
	   r.wGroupAgentCnt,
	   r.wGroupOtherCnt,
	   r.wGroupThirdCnt,
	   --r.wGroupAmtHKD,
	   --r.wGroupOtherAmtHKD,
	   CAST(r.wGroupAmtHKD * (IIF(ISNULL(ermcsu.wCommRate, 0) = 0, ISNULL(ermcs.wCommRate, 0), ISNULL(ermcsu.wCommRate, 0))) / 100 AS NUMERIC(18, 4)) AS wGroupAmtHKD,
	   CAST(r.wGroupOtherAmtHKD * (IIF(ISNULL(ermcsu.wCommRate, 0) = 0, ISNULL(ermcs.wCommRate, 0), ISNULL(ermcsu.wCommRate, 0))) / 100 AS NUMERIC(18, 4)) AS wGroupOtherAmtHKD,
	   CAST(r.wGroupThirdAmtHKD * (IIF(ISNULL(ermcsu.wCommRate, 0) = 0, ISNULL(ermcs.wCommRate, 0), ISNULL(ermcsu.wCommRate, 0)))  AS NUMERIC(18, 4)) AS wGroupThirdAmtHKD,
	   r.wGroupAgentList,
	   r.wGroupOtherAgentList,
	   r.wGroupThirdAgentList,
	   r.wGroupAmtHKD AS wTotIOUAmt,
	   r.wGroupOtherAmtHKD AS wTotRTNAmt,
	   CAST(ISNULL(smrir.wReturnCurMthAmt, 0) AS NUMERIC(18, 4)) AS wReturnCurMthAmt,
	   CAST(ISNULL(smrir.wReturnNonCurMthAmt, 0) AS NUMERIC(18, 4)) AS wReturnNonCurMthAmt,
	   CAST(ISNULL(smrir.wReturnCurMthComm, 0) AS NUMERIC(18, 4)) AS wReturnCurMthComm,
	   CAST(ISNULL(smrir.wReturnNonCurMthComm, 0) AS NUMERIC(18, 4)) AS wReturnNonCurMthComm
    FROM #sRtnTable AS r
    LEFT JOIN #sMthReturnIOUResult AS smrir ON smrir.wYearMth = (r.wFirstGroupCode + r.wSecondGroupCode)
    LEFT JOIN dbo.eReturnMCommSet AS ermcs ON ermcs.wYearMth = (r.wFirstGroupCode + r.wSecondGroupCode)
									 AND ermcs.wStatus = 'A'
									 AND ermcs.wRole = @sRole
    LEFT JOIN dbo.eReturnMCommSet_Usr AS ermcsu ON ermcsu.wYearMth = (r.wFirstGroupCode + r.wSecondGroupCode)
										 AND ermcsu.wStatus = 'A'
										 AND ermcsu.wUsrRid = @pUsrRid
    ORDER BY r.wSeqNo;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
	   DROP TABLE #sRtnTable;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;;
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
    IF OBJECT_ID('tempdb..#sCurMthReturnIOU') IS NOT NULL
	   DROP TABLE #sCurMthReturnIOU;
    IF OBJECT_ID('tempdb..#sAllMthReturnIOU') IS NOT NULL
	   DROP TABLE #sAllMthReturnIOU;
    IF OBJECT_ID('tempdb..#sMthReturnIOUResult') IS NOT NULL
	   DROP TABLE #sMthReturnIOUResult;
END;














GO
