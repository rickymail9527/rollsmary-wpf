SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
    exec [spq].[GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio] 10000000010060,'201510','','LEADER',''
    exec [spq].[GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio] 1000002691,'201704','','LEADER',0
*/
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio] (
    /*
		版面:市場系統-->管理層-收帳率
	*/
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
    @pRole    VARCHAR(10), -- 身份
    @pTeamRID BIGINT	  --組別
)
AS
BEGIN
    SET NOCOUNT ON;

    --返回的table
    DECLARE @sRtnTable AS TABLE (
	   wTeamRID			   BIGINT,
	   wYearMth			   VARCHAR(6),
	   wTtlIOU			   DECIMAL(18, 4),
	   wTtlRTN			   DECIMAL(18, 4),
	   wIOUAgentCnt		   INT,
	   wRtnAgentCnt		   INT,
	   wTtlRealOutStanding_OD   DECIMAL(18, 4),
	   wTtlRealOutStanding_NOOD DECIMAL(18, 4),
	   wODAgentCnt			   INT,
	   wNOODAgentCnt		   INT,
	   wTarget			   DECIMAL(18, 4)
    );
    --SELECT *  FROM @sRtnTable;
    --RETURN;


    DECLARE
	   @sCurYearMth		   VARCHAR(6),
	   @sCurDateTime		   DATETIME2(7),
	   @sCurMonthStartDateTime  DATETIME2(7),
	   @sCurMonthEndDateTime	   DATETIME2(7),
	   @sCurMonthStartDate	   DATE,
	   @sCurMonthEndDate	   DATE,
	   @sIsCurrent			   VARCHAR(1)	  = 'Y',
	   @sTeamMemberCnt		   INT,
	   @sTotalAgentCnt		   INT,
	   @sTotalRollingHKD	   NUMERIC(18, 4),
	   @sDefaultMainCompNo	   INT		  = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn  VARCHAR(14)	  = '9500000001',
	   @sCurYearMthBeforeSixMth VARCHAR(6),
	   @sCurYearMthFm		   DATETIME2,
	   @sCurYearMthTo		   DATETIME2,
	   @sTeamList			   VARCHAR(1000),
	   @sGroupID			   NVARCHAR(100); --AGENT / PLAYER

    --DECLARE @sUseArch VARCHAR(1) = dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01'));
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1),
			@sUseArcheSpecialIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	SET @sTable = 'eSpecialIOUTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSpecialIOUTran OUTPUT;
						
    SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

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

    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );
    -- 跟進戶口(轉碼數)
    ;

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

    --Àò¨ú·í«e¤ë¥÷	
    --¥»¤ëªº¶}©l®É¶¡©Mµ²§ô®É¶¡
    SELECT
	    @sCurYearMth = wCurYearMth,
	    @sCurDateTime = wCurDateTime,
	    @sCurMonthStartDate = wCurMonthStartDate,
	    @sCurMonthStartDateTime = wCurMonthStartDateTime,
	    @sCurMonthEndDate = wCurMonthEndDate,
	    @sCurMonthEndDateTime = wCurMonthEndDateTime,
	    @sIsCurrent = wIsCurrent
    FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

    SET @sCurYearMthBeforeSixMth = FORMAT(DATEADD(MONTH, -6, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');
    SET @sCurYearMthFm = DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1);
    SET @sCurYearMthTo = DATEADD(DAY, -1, DATEADD(MONTH, 1, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)));

    SELECT
	   sp.wYear + sp.wMonth AS wYearMth,
	   --sp.wPeriodCodeIn,
	   wStartDate = sp.wStartDate,
	   wEndDate = sp.wEndDate,
	   wStartDateTime = sp.wStartDateTime,
	   wEndDateTime = sp.wEndDateTime
    INTO #sYearMthInSixMth
    FROM dbo.mSettlePeriod sp WITH (NOLOCK)
    WHERE sp.wCompNo = @sDefaultMainCompNo
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND (   sp.wYear + sp.wMonth > @sCurYearMthBeforeSixMth
			   AND sp.wYear + sp.wMonth <= @sCurYearMth
		    );

    --SELECT * FROM #sYearMthInSixMth AS symism;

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
    FROM dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, '', 'LEADER', @sIsCurrent, @sTeamList);

    -- Get Team Target
    SELECT
	   etm.wTeamRID,
	   etm.wYearMth,
	   etm.wRole,
	   ert.wType,
	   ert.wTarget
    INTO #sTeamTarget
    FROM dbo.eTeamMembers AS etm
    INNER JOIN dbo.mTeam AS mt ON mt.RowID = etm.wTeamRID
    INNER JOIN dbo.eRoleTarget AS ert ON ert.wRole = etm.wRole
								 AND ert.wYearMth = etm.wYearMth
								 AND ert.wStatus = 'A'
								 AND ert.wGroupID = mt.wGroupID
    WHERE etm.wUsrRID = @pUsrRid
		AND etm.wYearMth = @pYearMth
		AND etm.wStatus = 'A'
		AND ert.wType = 'MARKER_RTN_RATIO_TARGET';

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

    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniAgentLst FROM #sTmpAgentList AS stgll;
    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniLevelAgentLst FROM #sTmpGrpLevelList AS stgll;

    --SELECT * FROM #sUniLevelAgentLst AS sulal;


    --Top
    BEGIN

	   WITH cteData AS
	   (
		  SELECT DISTINCT
			 symism.wYearMth,
			 sulal.wAgentCodeIn,
			 wTtlCredit = (wCreditAmt + wCapitalAmt + wMthInterestAmt + wCreditCapitalAmt + wCashLoanAmt + wMasterCasinoCreditAmt + wCreditAmtYellow + wCreditAmtForeign + wPokerCreditAmt),
			 wTtlRealOutStanding = (wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH
							    + wRealOutstanding_Y + wRealOutstanding_F + wRealOutstanding_POKER
							   ),
			 wTtlRealOutStanding_OD = (wRealOutstanding_CAP_OD + wRealOutstanding_MTH_OD + wRealOutstanding_MASTER_OD + wRealOutstanding_CREDIT_OD + wRealOutstanding_IOU_OD
								  + wRealOutstanding_CIO_OD + wOutstanding_CH_OD + wRealOutstanding_Y_OD + wRealOutstanding_F_OD + wRealOutstanding_POKER_OD
								 )
		  FROM dbo.mAgentCredit mac
		  INNER JOIN #sUniLevelAgentLst AS sulal ON sulal.wAgentCodeIn = mac.wAgentCodeIn
		  INNER JOIN #sYearMthInSixMth AS symism ON mac.wDate = FORMAT(symism.wEndDateTime, 'yyyy-MM-dd')
	   )
	   SELECT * INTO #sAllCreditData FROM cteData;

	   WITH cteResult AS
	   (
		  SELECT DISTINCT
			 sulal.wLvlAgentCodeIn,
			 sulal.wAgentCodeIn,
			 cam.wYearMth,
			 (ISNULL(cam.wTtlCredit, 0)) AS wTtlCredit,
			 (ISNULL(cam.wTtlRealOutStanding, 0)) AS wTtlRealOutStanding,
			 (ISNULL(cam.wTtlRealOutStanding_OD, 0)) AS wTtlRealOutStanding_OD,
			 (ISNULL(cam.wTtlRealOutStanding, 0)) - (ISNULL(cam.wTtlRealOutStanding_OD, 0)) AS wTtlRealOutStanding_NOOD
		  FROM #sTmpGrpLevelList AS sulal
		  LEFT JOIN #sAllCreditData AS cam ON cam.wAgentCodeIn = sulal.wAgentCodeIn
	   --GROUP BY sulal.wLvlAgentCodeIn,
	   -- symism.wYearMth
	   )
	   SELECT * INTO #sAllLvlCredit FROM cteResult;

	   WITH cteAgentFollowCnt AS
	   (
		  SELECT
			 r.wLvlAgentCodeIn,
			 r.wYearMth,
			 SUM(ISNULL(r.wTtlRealOutStanding_OD, 0)) AS wTtlRealOutStanding_OD,
			 SUM(ISNULL(r.wTtlRealOutStanding_NOOD, 0)) AS wTtlRealOutStanding_NOOD
		  FROM #sAllLvlCredit AS r
		  GROUP BY r.wLvlAgentCodeIn,
				 r.wYearMth
	   )
	   SELECT * INTO #sCreditFollowCnt FROM cteAgentFollowCnt WHERE ISNULL(cteAgentFollowCnt.wYearMth, '') <> '';

	   SELECT DISTINCT
		  stal.wTeamRID,
		  r.wYearMth,
		  SUM(ISNULL(r.wTtlRealOutStanding_OD, 0)) AS wTtlRealOutStanding_OD,
		  SUM(ISNULL(r.wTtlRealOutStanding_NOOD, 0)) AS wTtlRealOutStanding_NOOD,
		  ISNULL((   SELECT COUNT(DISTINCT afc.wLvlAgentCodeIn)
				   FROM #sCreditFollowCnt AS afc
				   WHERE afc.wTtlRealOutStanding_OD > 0
					    AND afc.wYearMth = r.wYearMth
				   GROUP BY afc.wYearMth
			    ), 0
			   ) AS wODAgentCnt,
		  ISNULL((   SELECT COUNT(DISTINCT afc.wLvlAgentCodeIn)
				   FROM #sCreditFollowCnt AS afc
				   WHERE afc.wTtlRealOutStanding_NOOD > 0
					    AND afc.wYearMth = r.wYearMth
				   GROUP BY afc.wYearMth
			    ), 0
			   ) AS wNOODAgentCnt
	   INTO #sOutStanding
	   FROM #sTmpAgentList AS stal
	   INNER JOIN #sAllLvlCredit AS r ON r.wLvlAgentCodeIn = stal.wAgentCodeIn
	   GROUP BY stal.wTeamRID,
			  r.wYearMth;

	   --SELECT * FROM #sOutStanding AS sos;

	   -- KPI 收帳率
	   WITH cteAllMarkerRtn AS
	   (
		  SELECT DISTINCT
			 rtn.wYearMth,
			 rtn.wAgentCodeIn AS wAgentCodeIn,
			 SUM(rtn.wAmountHKD) AS wAmountHKD
		  FROM
		  (	 SELECT
				stgll.wAgentCodeIn,
				symism.wYearMth,
				SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM dbo.eIOUTran AS eit
			 INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 INNER JOIN #sYearMthInSixMth AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
											   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
				  --AND eit.wStatus = 'C'
			 GROUP BY symism.wYearMth,
					stgll.wAgentCodeIn
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				symism.wYearMth,
				SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM arch.vwIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 INNER JOIN #sYearMthInSixMth AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
											   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
			 WHERE @sUseArcheIOUTran = 'Y'
				  --AND eit.wStatus = 'C'
				  AND eit.wTranType IN ('IR', 'SR', 'CIR','PR')
			 GROUP BY symism.wYearMth,
					stgll.wAgentCodeIn
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				symism.wYearMth,
				SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM dbo.eSpecialIOUTran AS eit
			 INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 INNER JOIN #sYearMthInSixMth AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
											   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR')
				  --AND eit.wStatus = 'C'
			 GROUP BY symism.wYearMth,
					stgll.wAgentCodeIn
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				symism.wYearMth,
				SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 INNER JOIN #sYearMthInSixMth AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
											   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
			 WHERE @sUseArcheSpecialIOUTran = 'Y'
				  --AND eit.wStatus = 'C'
				  AND eit.wTranType IN ('IR', 'SR', 'CIR')
			 GROUP BY symism.wYearMth,
					stgll.wAgentCodeIn
		  ) AS rtn
		  GROUP BY rtn.wYearMth,
				 rtn.wAgentCodeIn
	   )
	   SELECT * INTO #sAllMarkerRtn FROM cteAllMarkerRtn;

	   WITH cteAllMarker AS
	   (
		  SELECT DISTINCT
			 iou.wYearMth,
			 iou.wAgentCodeIn AS wAgentCodeIn,
			 SUM(iou.wAmountHKD) AS wAmountHKD
		  FROM
		  (	 SELECT
				stgll.wAgentCodeIn,
				symism.wYearMth,
				SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM dbo.eIOUTran AS eit
			 INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 INNER JOIN #sYearMthInSixMth AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
											   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
			 WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			 GROUP BY symism.wYearMth,
					stgll.wAgentCodeIn
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				symism.wYearMth,
				SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM arch.vwIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 INNER JOIN #sYearMthInSixMth AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
											   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
			 WHERE @sUseArcheIOUTran = 'Y'
				  AND eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			 GROUP BY symism.wYearMth,
					stgll.wAgentCodeIn
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				symism.wYearMth,
				SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM dbo.eSpecialIOUTran AS eit
			 INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 INNER JOIN #sYearMthInSixMth AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
											   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
			 WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
			 GROUP BY symism.wYearMth,
					stgll.wAgentCodeIn
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				symism.wYearMth,
				SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 INNER JOIN #sYearMthInSixMth AS symism ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= symism.wStartDateTime
											   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < symism.wEndDateTime
			 WHERE @sUseArcheSpecialIOUTran = 'Y'
				  AND eit.wTranType IN ('IO', 'SO', 'CIO')
			 GROUP BY symism.wYearMth,
					stgll.wAgentCodeIn
		  ) AS iou
		  GROUP BY iou.wYearMth,
				 iou.wAgentCodeIn
	   )
	   SELECT * INTO #sAllMarker FROM cteAllMarker;

	   WITH cteIOUAndRTN AS
	   (
		  SELECT DISTINCT
			 stal.wLvlAgentCodeIn,
			 stal.wAgentCodeIn,
			 symism.wYearMth,
			 stal.wTeamRID,
			 ISNULL(cam.wAmountHKD, 0) AS wIOU,
			 ISNULL(camr.wAmountHKD, 0) AS wRtn
		  FROM #sTmpAgentFollow AS stal
		  JOIN #sYearMthInSixMth AS symism ON 1 = 1
		  LEFT JOIN #sAllMarker AS cam ON cam.wAgentCodeIn = stal.wAgentCodeIn
								    AND cam.wYearMth = symism.wYearMth
		  LEFT JOIN #sAllMarkerRtn AS camr ON camr.wAgentCodeIn = stal.wAgentCodeIn
									   AND camr.wYearMth = symism.wYearMth
	   )
	   SELECT * INTO #sAllIOUAndRTN FROM cteIOUAndRTN;

	   WITH cteAgentFollowCnt AS
	   (
		  SELECT DISTINCT
			 r.wLvlAgentCodeIn,
			 r.wYearMth,
			 SUM(ISNULL(r.wIOU, 0)) AS wIOU,
			 SUM(ISNULL(r.wRtn, 0)) AS wRtn
		  FROM #sAllIOUAndRTN AS r
		  GROUP BY r.wLvlAgentCodeIn,
				 r.wYearMth
	   )
	   SELECT * INTO #sAgentFollowCnt FROM cteAgentFollowCnt;

	   SELECT DISTINCT
		  ir.wTeamRID,
		  ir.wYearMth,
		  SUM(ISNULL(ir.wIOU, 0)) AS wTtlIOU,
		  SUM(ISNULL(ir.wRtn, 0)) AS wTtlRTN,
		  (	 SELECT COUNT(DISTINCT afc.wLvlAgentCodeIn)
			 FROM #sAgentFollowCnt AS afc
			 WHERE afc.wIOU > 0
				  AND afc.wYearMth = ir.wYearMth
			 GROUP BY afc.wYearMth
		  ) AS wIOUAgentCnt,
		  (	 SELECT COUNT(DISTINCT afc.wLvlAgentCodeIn)
			 FROM #sAgentFollowCnt AS afc
			 WHERE afc.wRtn > 0
				  AND afc.wYearMth = ir.wYearMth
			 GROUP BY afc.wYearMth
		  ) AS wRtnAgentCnt
	   INTO #sIOUAndRTN
	   FROM #sAllIOUAndRTN AS ir
	   GROUP BY ir.wTeamRID,
			  ir.wYearMth;

    END;

    WITH cteRtn AS
    (
	   SELECT DISTINCT
		  ISNULL(siar.wTeamRID, sos.wTeamRID) AS wTeamRID,
		  ISNULL(siar.wYearMth, sos.wYearMth) AS wYearMth,
		  ISNULL(siar.wTtlIOU, 0) AS wTtlIOU,
		  ISNULL(siar.wTtlRTN, 0) AS wTtlRTN,
		  ISNULL(siar.wIOUAgentCnt, 0) AS wIOUAgentCnt,
		  ISNULL(siar.wRtnAgentCnt, 0) AS wRtnAgentCnt,
		  ISNULL(sos.wTtlRealOutStanding_OD, 0) AS wTtlRealOutStanding_OD,
		  ISNULL(sos.wTtlRealOutStanding_NOOD, 0) AS wTtlRealOutStanding_NOOD,
		  ISNULL(sos.wODAgentCnt, 0) AS wODAgentCnt,
		  ISNULL(sos.wNOODAgentCnt, 0) AS wNOODAgentCnt
	   FROM #sIOUAndRTN AS siar
	   FULL JOIN #sOutStanding AS sos ON sos.wTeamRID = siar.wTeamRID
								  AND sos.wYearMth = siar.wYearMth
	   WHERE ISNULL(siar.wYearMth, sos.wYearMth) IS NOT NULL
    )
    SELECT DISTINCT
	   cteRtn.wTeamRID,
	   cteRtn.wYearMth,
	   cteRtn.wTtlIOU,
	   cteRtn.wTtlRTN,
	   cteRtn.wIOUAgentCnt,
	   cteRtn.wRtnAgentCnt,
	   cteRtn.wTtlRealOutStanding_OD,
	   cteRtn.wTtlRealOutStanding_NOOD,
	   cteRtn.wODAgentCnt,
	   cteRtn.wNOODAgentCnt,
	   stt.wTarget
    FROM cteRtn
    LEFT JOIN #sTeamTarget AS stt ON stt.wTeamRID = cteRtn.wTeamRID
    ORDER BY wTeamRID,
		   wYearMth;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
	   DROP TABLE #sTmpAgentListAmt;
    IF OBJECT_ID('tempdb..#sUniAgentLst') IS NOT NULL
	   DROP TABLE #sUniAgentLst;
    IF OBJECT_ID('tempdb..#sUniLevelAgentLst') IS NOT NULL
	   DROP TABLE #sUniLevelAgentLst;
    IF OBJECT_ID('tempdb..#sYearMthInSixMth') IS NOT NULL
	   DROP TABLE #sYearMthInSixMth;
    IF OBJECT_ID('tempdb..#sOutStanding') IS NOT NULL
	   DROP TABLE #sOutStanding;
    IF OBJECT_ID('tempdb..#sIOUAndRTN') IS NOT NULL
	   DROP TABLE #sIOUAndRTN;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sAllMarker') IS NOT NULL
	   DROP TABLE #sAllMarker;
    IF OBJECT_ID('tempdb..#sAllMarkerRtn') IS NOT NULL
	   DROP TABLE #sAllMarkerRtn;
    IF OBJECT_ID('tempdb..#sAllIOUAndRTN') IS NOT NULL
	   DROP TABLE #sAllIOUAndRTN;
    IF OBJECT_ID('tempdb..#sAgentFollowCnt') IS NOT NULL
	   DROP TABLE #sAgentFollowCnt;
    IF OBJECT_ID('tempdb..#sAllCreditData') IS NOT NULL
	   DROP TABLE #sAllCreditData;
    IF OBJECT_ID('tempdb..#sAllLvlCredit') IS NOT NULL
	   DROP TABLE #sAllLvlCredit;
    IF OBJECT_ID('tempdb..#sCreditFollowCnt') IS NOT NULL
	   DROP TABLE #sCreditFollowCnt;
    IF OBJECT_ID('tempdb..#sTeamTarget') IS NOT NULL
	   DROP TABLE #sTeamTarget;
END;


























GO
