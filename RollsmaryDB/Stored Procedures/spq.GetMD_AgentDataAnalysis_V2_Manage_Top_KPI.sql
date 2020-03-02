SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Manage_Top_KPI] (
    @pUsrRID AS  BIGINT,
    @pYearMth AS VARCHAR(6),
    @pTeamRID AS BIGINT
/*
	   EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_Top_KPI] 0, '201510'
	   EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_Top_KPI] 1000002691, '201704', 0
    */
)
AS
BEGIN
    SET NOCOUNT ON;

    /*For dbml*/
    DECLARE @sRtnTable TABLE (
	   wIOURtnRatio	   DECIMAL(18, 4),
	   wKPI_Total		   DECIMAL(18, 4),
	   wKPI_Target		   DECIMAL(18, 4),
	   wKPI_Desc		   NVARCHAR(30),
	   wMeeting_Complete   INT,
	   wMeeting_Incomplete INT,
	   wDinner_Complete	   INT,
	   wDinner_Incomplete  INT
    );
    -- SELECT * FROM @sRtnTable AS srt; RETURN;

    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)  = 'Y',
	   @sDefaultMainCompNo	  INT	    = 95,
	   @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

    CREATE TABLE #sTmpRtnTable (
	   wRole			   VARCHAR(30),
	   wUsrRID		   BIGINT,
	   wUsrName		   NVARCHAR(50),
	   wFollowCnt		   INT,
	   wRollingOperate	   DECIMAL(18, 4),
	   wRollingCNY		   DECIMAL(18, 4),
	   wRollingForeign	   DECIMAL(18, 4),
	   wRollingHKD_OS	   DECIMAL(18, 4),
	   wRollingHKD		   DECIMAL(18, 4),
	   wRollingCash	   DECIMAL(18, 4),
	   wRtnRatio		   DECIMAL(13, 4),
	   wCreditAmt		   DECIMAL(18, 4),
	   wRollingRatio	   DECIMAL(18, 4),
	   wTtlIOU		   DECIMAL(18, 4),
	   wTtlRTN		   DECIMAL(18, 4),
	   wIOURtnRatio	   DECIMAL(18, 4),
	   wBookingCnt		   INT,
	   wBookingRatio	   DECIMAL(18, 4),
	   -- KPI Point
	   wKPI_RollingOperate DECIMAL(18, 4),
	   wKPI_RollingCNY	   DECIMAL(18, 4),
	   wKPI_RollingForeign DECIMAL(18, 4),
	   wKPI_RollingHKD_OS  DECIMAL(18, 4),
	   wKPI_RollingHKD	   DECIMAL(18, 4),
	   wKPI_RollingCash	   DECIMAL(18, 4),
	   wKPI_RtnRatio	   DECIMAL(13, 4),
	   wKPI_RollingRatio   DECIMAL(18, 4),
	   wKPI_IOURtnRatio	   DECIMAL(18, 4),
	   wKPI_BookingRatio   DECIMAL(18, 4),
	   wKPI_Total		   DECIMAL(18, 4),
	   wNumOfCommission	   DECIMAL(18, 4) DEFAULT 0
    );

    CREATE TABLE #sMeetingResult (
	   [wGroupType]		 VARCHAR(30),
	   [wFirstGroupCode]	 VARCHAR(50),
	   [wFirstGroupName]	 NVARCHAR(50),
	   [wSecondGroupCode]	 VARCHAR(50),
	   [wSecondGroupName]	 NVARCHAR(50),
	   [wSeqNo]			 INT,
	   [wGroupAgentCnt]		 INT,
	   [wGroupOtherCnt]		 INT,
	   [wGroupAmtHKD]		 DECIMAL(18, 4),
	   [wGroupOtherAmtHKD]	 DECIMAL(18, 4),
	   [wGroupAgentList]	 VARCHAR(MAX),
	   [wGroupOtherAgentList] VARCHAR(MAX)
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
    )
    -- 跟進戶口
    ;

    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT,
	   wGroupID	 NVARCHAR(100)
    );
    -- 跟進戶口(轉碼數)
    ;

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
	   wTeamRID	    BIGINT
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

    --DECLARE @sUseArch VARCHAR(1);
    --SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01'));
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1),
			@sUseArcheSpecialIOUTran VARCHAR(1),
			@sUseArcheMDContactNotes VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	SET @sTable = 'eSpecialIOUTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSpecialIOUTran OUTPUT;

	SET @sTable = 'eMDContactNotes';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheMDContactNotes OUTPUT;
    --------------------------------------------------------------------------------------------------------------------------------------------

    --©Ò¦³²Õ­û
    CREATE TABLE #sAllTeamLeader (
	   RowID	  BIGINT,
	   wRole	  VARCHAR(30),
	   wTeamRID BIGINT,
	   wStatus  CHAR(1),
	   wYearMth VARCHAR(6),
	   wUsrRID  BIGINT
    );

    --Àò¨ú©Ò¦³²Õ­û
    INSERT INTO #sAllTeamLeader (	 RowID,
							 wRole,
							 wTeamRID,
							 wStatus,
							 wYearMth,
							 wUsrRID
						  )
    SELECT
	   etm.RowID,
	   IIF(ISNULL(@pTeamRID, 0) = 0, etm.wRole, 'LEADER') AS wRole,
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
		AND (   ISNULL(@pUsrRID, 0) = 0
			   OR etm.wUsrRID = @pUsrRID
		    )
    UNION ALL
    SELECT
	   vtm.RowID,
	   IIF(ISNULL(@pTeamRID, 0) = 0, vtm.wRole, 'LEADER') AS wRole,
	   vtm.wTeamRID,
	   vtm.wStatus,
	   vtm.wYearMth,
	   vtm.wUsrRID
    FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
    WHERE @sIsCurrent = 'N'
		AND vtm.wYearMth = @sCurYearMth
		AND vtm.wStatus = 'A'
		AND vtm.wRole != 'MEMBER'
		AND (   ISNULL(@pUsrRID, 0) = 0
			   OR vtm.wUsrRID = @pUsrRID
		    );

    --SELECT * FROM #sAllTeamLeader 

    --------------------------------------------------------------------------------------------------------------------------------------------
    --·í«e´ä¹ôªº¶×²v
    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );

    --·í«e©Ò¦³³f¹ô´«¦¨´ä¹ôªº¶×²v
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
    FROM dbo.fnGetMD_AgentFollow(@pUsrRID, @sCurYearMth, '', 'LEADER', @sIsCurrent, @pTeamRID);

    INSERT INTO #sTmpAgentList (	wUsrRiD,
							wRole,
							wAgentCodeIn,
							wTeamRID,
							wGroupID
						 )
    SELECT wUsrRiD, wRole, wAgentCodeIn, wTeamRID, wGroupID FROM #sTmpAgentFollow WHERE wIsFollow = 'Y';

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList (   wAgentCodeIn,
							   wLvlAgentCodeIn,
							   wUsrRiD,
							   wRole,
							   wTeamRID
						    )
    SELECT wAgentCodeIn, wLvlAgentCodeIn, wUsrRiD, wRole, wTeamRID FROM #sTmpAgentFollow;

    --SELECT * FROM #sTmpAgentList

    SELECT DISTINCT wAgentCodeIn INTO #sAgentList FROM #sTmpGrpLevelList

    --------------------------------------------------------------------------------------------------------------------------------------------

    --·~ÁZ
    ;
    WITH cteRolling AS
    (
	   SELECT
		  tl.wAgentCodeIn,
		  ISNULL(SUM(CASE WHEN mabrd.wCurrCode = 'CNY' THEN mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD ELSE 0 END), 0) AS wRollingCNY,
		  0 AS wRollingOperate,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD), 0) AS wRollingHKD,
		  ISNULL(SUM(CASE WHEN mc.wLocationGrp != 'mac01' THEN mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD ELSE 0 END), 0) AS wRollingHKD_OS,
		  ISNULL(SUM(mabrd.wForeignTranHKD), 0) AS wRollingForeign,
		  ISNULL(SUM(mabrd.wRollingAPlayTypeCHKD + mabrd.wRollingBPlayTypeCHKD), 0) AS wRollingCash	   
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sAgentList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN dbo.mCompany mc ON mc.wCompNo = mabrd.wCompNo
	   WHERE mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wAgentCodeIn
	   UNION ALL
	   SELECT
		  tl.wAgentCodeIn,
		  ISNULL(SUM(CASE WHEN otds.wSettleCurrCode = 'CNY' THEN otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate ELSE 0 END), 0) AS wRollingCNY,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingOperate,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
		  ISNULL(SUM(CASE WHEN mc.wLocationGrp != 'mac01' THEN otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate ELSE 0 END), 0) AS wRollingHKD_OS,
		  0 AS wRollingForeign,
		  0 AS wRollingCash
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sAgentList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   INNER JOIN dbo.mCompany mc ON mc.wCompNo = otds.wCompNo
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tl.wAgentCodeIn
    ),
	    cteRollingSum AS
    (
	   SELECT
		  cr.wAgentCodeIn,
		  SUM(cr.wRollingCNY) AS wRollingCNY,
		  SUM(cr.wRollingOperate) AS wRollingOperate,
		  SUM(cr.wRollingHKD) AS wRollingHKD,
		  SUM(cr.wRollingHKD_OS) AS wRollingHKD_OS,
		  SUM(cr.wRollingForeign) AS wRollingForeign,
		  SUM(cr.wRollingCash) AS wRollingCash
	   FROM cteRolling cr
	   GROUP BY cr.wAgentCodeIn
    )
    SELECT DISTINCT
	   ag.wAgentCodeIn,
	   rs.wRollingCNY,
	   rs.wRollingOperate,
	   rs.wRollingHKD,
	   rs.wRollingHKD_OS,
	   rs.wRollingForeign,
	   rs.wRollingCash
    INTO #sAgentRolling
    FROM #sAgentList ag
    LEFT JOIN cteRollingSum rs ON ag.wAgentCodeIn = rs.wAgentCodeIn
    WHERE rs.wRollingCNY != 0
		OR rs.wRollingOperate != 0
		OR rs.wRollingHKD != 0
		OR rs.wRollingHKD_OS != 0
		OR rs.wRollingForeign != 0
		OR rs.wRollingCash != 0

    --SELECT * FROM #sAgentRolling
    --------------------------------------------------------------------------------------------------------------------------------------------
    --§åÃB	

    ;
    WITH cteAllCreditTranSource AS
    (
	   SELECT
		  ect.RowID,
		  ect.wAgentCodeIn,
		  ect.wCreditAmt,
		  ect.wCreditCapitalAmt,
		  ect.wCreditAmtYellow,
		  ect.wCreditAmtForeign,
		  ect.wStatus,
		  ect.wCurrCode,
		  ect.wCreateDate,
		  ect.wUpdDt,
		  ect.wCapitalAmt,
		  ect.wMasterCasinoCreditAmt
	   FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	   WHERE ect.wCreateDate < @sCurMonthEndDate
	   UNION ALL
	   SELECT
		  vct.RowID,
		  vct.wAgentCodeIn,
		  vct.wCreditAmt,
		  vct.wCreditCapitalAmt,
		  vct.wCreditAmtYellow,
		  vct.wCreditAmtForeign,
		  vct.wStatus,
		  vct.wCurrCode,
		  vct.wCreateDate,
		  vct.wUpdDt,
		  vct.wCapitalAmt,
		  vct.wMasterCasinoCreditAmt
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
	   WHERE vct.wCreateDate < @sCurMonthEndDate
    ),
	    cteAllCreditTran AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, ect.wCurrCode ORDER BY ect.wCreateDate DESC, ect.wUpdDt DESC) RN,
		  ect.RowID,
		  ect.wAgentCodeIn,
		  ect.wCreditAmt,
		  ect.wCreditCapitalAmt,
		  ect.wCreditAmtYellow,
		  ect.wCreditAmtForeign,
		  ect.wStatus,
		  ect.wCurrCode,
		  ect.wCapitalAmt,
		  ect.wMasterCasinoCreditAmt
	   FROM cteAllCreditTranSource ect
    )
    SELECT
	   a.wAgentCodeIn,
	   wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1))
				 + SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
    INTO #sAgentCredit
    FROM #sAgentList a
    LEFT JOIN cteAllCreditTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
										 AND ct.RN = 1
    LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
    GROUP BY a.wAgentCodeIn
    HAVING SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1))
		 + SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)) > 0

    --SELECT * FROM #sAgentCredit

    --------------------------------------------------------------------------------------------------------------------------------------------
    --¦^M¤ñ²v
    ;
    WITH cteAllMarkerRtn AS
    (
	   SELECT
		  rtn.wAgentCodeIn,
		  SUM(rtn.wAmountHKD) AS wAmountHKD
	   FROM
	   (	  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM dbo.eIOUTran AS eit
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM arch.vwIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArcheIOUTran = 'Y'
			   AND eit.wTranType IN ('IR', 'SR', 'CIR','PR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM dbo.eSpecialIOUTran AS eit
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArcheSpecialIOUTran = 'Y'
			   AND eit.wTranType IN ('IR', 'SR', 'CIR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
	   ) AS rtn
	   GROUP BY rtn.wAgentCodeIn
    ),
	    cteAllMarker AS
    (
	   SELECT
		  iou.wAgentCodeIn AS wAgentCodeIn,
		  SUM(iou.wAmountHKD) AS wAmountHKD
	   FROM
	   (	  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM dbo.eIOUTran AS eit
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM arch.vwIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArcheIOUTran = 'Y'
			   AND eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM dbo.eSpecialIOUTran AS eit
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArcheSpecialIOUTran = 'Y'
			   AND eit.wTranType IN ('IO', 'SO', 'CIO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
	   ) AS iou
	   GROUP BY iou.wAgentCodeIn
    ),
	    cteIOUAndRTN AS
    (
	   SELECT DISTINCT
		  stal.wAgentCodeIn,
		  ISNULL(cam.wAmountHKD, 0) AS wIOU,
		  ISNULL(camr.wAmountHKD, 0) AS wRtn
	   FROM #sAgentList AS stal
	   LEFT JOIN cteAllMarker AS cam ON cam.wAgentCodeIn = stal.wAgentCodeIn
	   LEFT JOIN cteAllMarkerRtn AS camr ON camr.wAgentCodeIn = stal.wAgentCodeIn
    )
    SELECT
	   ir.wAgentCodeIn,
	   ISNULL(ir.wIOU, 0) AS wTtlIOU,
	   ISNULL(ir.wRtn, 0) AS wTtlRTN
    INTO #sIOUAndRTN
    FROM cteIOUAndRTN AS ir
    WHERE ISNULL(ir.wIOU, 0) != 0
		OR ISNULL(ir.wRtn, 0) != 0

    --SELECT SUM(wTtlRTN) FROM #sIOUAndRTN;
    --------------------------------------------------------------------------------------------------------------------------------------------
    --¦³®Ä¹w¬ù¤ñ¨Ò

    ;
    WITH cteAllRollTran AS
    (
	   SELECT
		  ert.wTranNo,
		  ert.wAgentCodeIn
	   FROM dbo.eRollTran ert WITH (NOLOCK)
	   INNER JOIN #sTmpAgentList sfa ON ert.wAgentCodeIn = sfa.wAgentCodeIn
	   WHERE SUBSTRING(ert.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   UNION ALL
	   SELECT
		  vert.wTranNo,
		  vert.wAgentCodeIn
	   FROM arch.vwRollTran vert WITH (NOLOCK)
	   INNER JOIN #sTmpAgentList sfa ON vert.wAgentCodeIn = sfa.wAgentCodeIn
	   WHERE @sUseArcheIOUTran = 'Y'
		    AND SUBSTRING(vert.wPeriodCodeIn, 4, 6) = @sCurYearMth
    ),
	    cteAllMDContactNotes AS
    (
	   SELECT emcn.wRollTranNo, emcn.wIsValid FROM dbo.eMDContactNotes AS emcn
	   UNION ALL
	   SELECT vmcn.wRollTranNo, vmcn.wIsValid FROM arch.vwMDContactNotes AS vmcn WHERE @sUseArcheMDContactNotes = 'Y'
    ),
	    cteBookingAgent AS
    (
	   SELECT
		  stgll.wUsrRiD,
		  COUNT(DISTINCT stgll.wAgentCodeIn) AS wCnt
	   FROM #sTmpAgentList AS stgll
	   INNER JOIN cteAllRollTran AS cart ON cart.wAgentCodeIn = stgll.wAgentCodeIn
	   INNER JOIN cteAllMDContactNotes AS camdcn ON camdcn.wRollTranNo = cart.wTranNo
	   WHERE camdcn.wIsValid = 'Y'
	   GROUP BY stgll.wUsrRiD,
			  stgll.wTeamRID
    )
    SELECT * INTO #sTmpAgentListBooking FROM cteBookingAgent
    --------------------------------------------------------------------------------------------------------------------------------------------

    ;
    WITH cteFollowCnt AS
    (
	   SELECT
		  tl.wUsrRID,
		  COUNT(DISTINCT fa.wAgentCodeIn) AS wFollowCnt
	   FROM #sAllTeamLeader tl
	   LEFT JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   GROUP BY tl.wUsrRID
    ),
	    cteRollingAgent AS
    (
	   SELECT DISTINCT
		  tl.wUsrRID AS wUsrRID,
		  fa.wAgentCodeIn AS wAgentCodeIn
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
								   AND fa.wTeamRID = gl.wTeamRID
	   INNER JOIN #sAgentRolling ar ON gl.wAgentCodeIn = ar.wAgentCodeIn
	   WHERE ar.wRollingCNY != 0
		    OR ar.wRollingOperate != 0
		    OR ar.wRollingHKD != 0
		    OR ar.wRollingHKD_OS != 0
		    OR ar.wRollingForeign != 0
    ),
	    cteRollingAgentCnt AS
    (
	   SELECT cteRollingAgent.wUsrRID, COUNT(1) wRollingCnt FROM cteRollingAgent GROUP BY cteRollingAgent.wUsrRID
    ),
	    cteLeaderRolling AS
    (
	   SELECT DISTINCT
		  tl.wRole,
		  tl.wUsrRID,
		  ar.wAgentCodeIn,
		  ar.wRollingOperate AS wRollingOperate,
		  ar.wRollingCNY AS wRollingCNY,
		  ar.wRollingForeign AS wRollingForeign,
		  ar.wRollingHKD_OS AS wRollingHKD_OS,
		  ar.wRollingHKD AS wRollingHKD,
		  ar.wRollingCash AS wRollingCash
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
								   AND fa.wTeamRID = gl.wTeamRID
	   INNER JOIN #sAgentRolling ar ON gl.wAgentCodeIn = ar.wAgentCodeIn
    ),
	    cteLeaderRollingSum AS
    (
	   SELECT
		  lr.wRole,
		  lr.wUsrRID,
		  SUM(lr.wRollingOperate) AS wRollingOperate,
		  SUM(lr.wRollingCNY) AS wRollingCNY,
		  SUM(lr.wRollingForeign) AS wRollingForeign,
		  SUM(lr.wRollingHKD_OS) AS wRollingHKD_OS,
		  SUM(lr.wRollingHKD) AS wRollingHKD,
		  SUM(lr.wRollingCash) AS wRollingCash
	   FROM cteLeaderRolling lr
	   GROUP BY lr.wRole,
			  lr.wUsrRID
    ),
	    cteLeaderCredit AS
    (
	   SELECT DISTINCT
		  tl.wRole,
		  tl.wUsrRID,
		  ac.wAgentCodeIn,
		  ac.wCreditAmt AS wCreditAmt
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
								   AND fa.wTeamRID = gl.wTeamRID
	   INNER JOIN #sAgentCredit ac ON gl.wAgentCodeIn = ac.wAgentCodeIn
    ),
	    cteLeaderCreditSum AS
    (
	   SELECT lc.wRole, lc.wUsrRID, SUM(lc.wCreditAmt) AS wCreditAmt FROM cteLeaderCredit lc GROUP BY lc.wRole, lc.wUsrRID
    ),
	    cteLeaderIOURtn AS
    (
	   SELECT DISTINCT
		  tl.wRole,
		  tl.wUsrRID,
		  ir.wAgentCodeIn,
		  ir.wTtlIOU AS wTtlIOU,
		  ir.wTtlRTN AS wTtlRTN
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
								   AND fa.wTeamRID = gl.wTeamRID
	   INNER JOIN #sIOUAndRTN ir ON gl.wAgentCodeIn = ir.wAgentCodeIn
    ),
	    cteLeaderIOURtnSum AS
    (
	   SELECT
		  ir.wRole,
		  ir.wUsrRID,
		  SUM(ir.wTtlIOU) AS wTtlIOU,
		  SUM(ir.wTtlRTN) AS wTtlRTN
	   FROM cteLeaderIOURtn ir
	   GROUP BY ir.wRole,
			  ir.wUsrRID
    )
    INSERT INTO #sTmpRtnTable (   wRole,
						    wUsrRID,
						    wUsrName,
						    wFollowCnt,
						    wRollingOperate,
						    wRollingCNY,
						    wRollingForeign,
						    wRollingHKD_OS,
						    wRollingHKD,
						    wRollingCash,
						    wRtnRatio,
						    wCreditAmt,
						    wRollingRatio,
						    wTtlIOU,
						    wTtlRTN,
						    wIOURtnRatio,
						    wBookingCnt,
						    wBookingRatio,
						    wKPI_RollingOperate,
						    wKPI_RollingCNY,
						    wKPI_RollingForeign,
						    wKPI_RollingHKD_OS,
						    wKPI_RollingHKD,
						    wKPI_RollingCash,
						    wKPI_RtnRatio,
						    wKPI_RollingRatio,
						    wKPI_IOURtnRatio,
						    wKPI_BookingRatio,
						    wKPI_Total
						)
    SELECT
	   al.wRole,
	   al.wUsrRID,
	   ISNULL(mu.wCName, ''),
	   ISNULL(fc.wFollowCnt, 0) AS wFollowCnt,
	   ISNULL(lr.wRollingOperate, 0) AS wRollingOperate,
	   ISNULL(lr.wRollingCNY, 0) AS wRollingCNY,
	   ISNULL(lr.wRollingForeign, 0) AS wRollingForeign,
	   ISNULL(lr.wRollingHKD_OS, 0) AS wRollingHKD_OS,
	   ISNULL(lr.wRollingHKD, 0) AS wRollingHKD,
	   ISNULL(lr.wRollingCash, 0) AS wRollingCash,
	   CASE WHEN ISNULL(rc.wRollingCnt, 0) = 0 THEN 0 ELSE CEILING(rc.wRollingCnt / CONVERT(NUMERIC, fc.wFollowCnt) * 100)END AS wRtnRatio,
	   ISNULL(cs.wCreditAmt, 0) AS wCreditAmt,
	   CASE WHEN ISNULL(cs.wCreditAmt, 0) = 0 THEN 0 ELSE ISNULL(lr.wRollingHKD, 0) / ISNULL(cs.wCreditAmt, 0)END AS wRollingRatio,
	   ISNULL(ir.wTtlIOU, 0) AS wTtlIOU,
	   ISNULL(ir.wTtlRTN, 0) AS wTtlRTN,
	   CASE
		   WHEN ISNULL(ir.wTtlIOU, 0) = 0
			   AND ISNULL(ir.wTtlRTN, 0) = 0 THEN 0
		   WHEN ISNULL(ir.wTtlIOU, 0) = 0
			   AND ISNULL(ir.wTtlRTN, 0) > 0 THEN 9.99
		   ELSE ISNULL(ir.wTtlRTN, 0) / ISNULL(ir.wTtlIOU, 0)
	   END * 100 AS wIOURtnRatio,
	   ISNULL(fab.wCnt, 0) AS wBookingCnt,
	   CASE WHEN ISNULL(fab.wCnt, 0) = 0 THEN 0 ELSE ISNULL(fab.wCnt, 0) / ISNULL(fc.wFollowCnt, 0)END AS wBookingRatio,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0
    FROM #sAllTeamLeader al
    LEFT JOIN cteLeaderRollingSum lr ON al.wUsrRID = lr.wUsrRID
    LEFT JOIN cteFollowCnt fc ON al.wUsrRID = fc.wUsrRID
    LEFT JOIN cteRollingAgentCnt rc ON al.wUsrRID = rc.wUsrRID
    LEFT JOIN cteLeaderCreditSum cs ON al.wUsrRID = cs.wUsrRID
    LEFT JOIN cteLeaderIOURtnSum ir ON al.wUsrRID = ir.wUsrRID
    LEFT JOIN #sTmpAgentListBooking fab ON al.wUsrRID = fab.wUsrRiD
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = al.wUsrRID;


    -- Role Target
    SELECT DISTINCT
	   atl.wUsrRID,
	   ert.wRole,
	   ert.wType,
	   ert.wTarget,
	   ert.wPoint,
	   ert.wGroupID
    INTO #sRoleTarget
    FROM #sAllTeamLeader AS atl
    INNER JOIN dbo.mTeam AS mt ON mt.RowID = atl.wTeamRID
    INNER JOIN dbo.eRoleTarget AS ert ON atl.wRole = ert.wRole
								 AND ert.wGroupID = CASE WHEN mt.wGroupID NOT IN ('AGENT', 'PLAYER') THEN 'PLAYER' ELSE mt.wGroupID END
    WHERE ert.wYearMth = @pYearMth
		AND ert.wStatus = 'A';

    -- All Ratio for calculate KPI
    SELECT
	   strt.wUsrRID,
	   strt.wRole,
	   crt.wGroupID,
	   wRollingOperate_Ratio = MAX(CASE crt.wType WHEN 'OPERATE_ROLLING_RATIO_TARGET' THEN (strt.wRollingOperate / crt.wTarget) * 100 ELSE 0 END),
	   wRollingCNY_Ratio = MAX(CASE crt.wType WHEN 'CNY_ROLLING_RATIO_TARGET' THEN (strt.wRollingCNY / crt.wTarget) * 100 ELSE 0 END),
	   wRollingForeign_Ratio = MAX(CASE crt.wType WHEN 'FOREIGN_ROLLING_RATIO_TARGET' THEN (strt.wRollingForeign / crt.wTarget) * 100 ELSE 0 END),
	   wRollingHKD_OS_Ratio = MAX(CASE crt.wType WHEN 'OVERSEA_ROLLING_RATIO_TARGET' THEN (strt.wRollingHKD_OS / crt.wTarget) * 100 ELSE 0 END),
	   wRollingHKD_Ratio = IIF(crt.wGroupID = 'AGENT', 0, MAX(CASE crt.wType WHEN 'GROUP_TTL_ROLLING_RATIO_TARGET' THEN (strt.wRollingHKD / crt.wTarget) * 100 ELSE 0 END)),
	   wRollingCash_Ratio = IIF(crt.wGroupID = 'PLAYER', 0, MAX(CASE crt.wType WHEN 'CASH_ROLLING_RATIO_TARGET' THEN (strt.wRollingCash / crt.wTarget) * 100 ELSE 0 END)),
	   strt.wRtnRatio,
	   wRollingRatio = IIF(crt.wGroupID = 'PLAYER', 0, strt.wRollingRatio),
	   strt.wIOURtnRatio,
	   strt.wBookingRatio
    INTO #sAllRatio
    FROM #sTmpRtnTable AS strt
    INNER JOIN #sRoleTarget AS crt ON crt.wUsrRID = strt.wUsrRID
							   AND crt.wRole = strt.wRole
    GROUP BY strt.wUsrRID,
		   strt.wRole,
		   crt.wGroupID,
		   strt.wRtnRatio,
		   strt.wRollingRatio,
		   strt.wIOURtnRatio,
		   strt.wBookingRatio;

    --SELECT * FROM #sAllRatio;

    -- KPI_OPERATE_ROLLING_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_OPERATE_ROLLING_RATIO_T%'
								 AND cr.wRollingOperate_Ratio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_RollingOperate = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_CNY_ROLLING_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_CNY_ROLLING_RATIO_T%'
								 AND cr.wRollingCNY_Ratio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_RollingCNY = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_FOREIGN_ROLLING_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_FOREIGN_ROLLING_RATIO_T%'
								 AND cr.wRollingForeign_Ratio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_RollingForeign = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_OVERSEA_ROLLING_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_OVERSEA_ROLLING_RATIO_T%'
								 AND cr.wRollingHKD_OS_Ratio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_RollingHKD_OS = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_GROUP_TTL_ROLLING_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_GROUP_TTL_ROLLING_RATIO_T%'
								 AND cr.wRollingHKD_Ratio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_RollingHKD = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_CASH_ROLLING_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_CASH_ROLLING_RATIO_T%'
								 AND cr.wRollingCash_Ratio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_RollingCash = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_RETENTION_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_RETENTION_RATIO_T%'
								 AND cr.wRtnRatio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_RtnRatio = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_MARKER_RTN_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_MARKER_RTN_RATIO_T%'
								 AND cr.wIOURtnRatio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_IOURtnRatio = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_CREDIT_ROLLING_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_CREDIT_ROLLING_RATIO_T%'
								 AND cr.wRollingRatio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_RollingRatio = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    -- KPI_BOOKING_AGENT_RATIO_T
    WITH ctePoint AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  MAX(ISNULL(opt.wPoint, 0)) AS wPoint
	   FROM #sAllRatio AS cr
	   LEFT JOIN #sRoleTarget AS opt ON cr.wRole = opt.wRole
								 AND opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_BOOKING_AGENT_RATIO_T%'
								 AND cr.wBookingRatio >= opt.wTarget
	   GROUP BY cr.wUsrRID,
			  cr.wRole
    )
    UPDATE strt
    SET strt.wKPI_BookingRatio = cr.wPoint
    FROM #sTmpRtnTable AS strt
    INNER JOIN ctePoint AS cr ON cr.wUsrRID = strt.wUsrRID
						   AND cr.wRole = strt.wRole;

    WITH cteRatio AS
    (
	   SELECT
		  cr.wUsrRID,
		  cr.wRole,
		  rt.wGroupID,
		  (MAX(ISNULL(CASE rt.wType WHEN 'OPERATE_ROLLING_RATIO' THEN rt.wTarget END, 0))) AS wOptRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'BOOKING_AGENT_RATIO' THEN rt.wTarget END, 0))) AS wBokRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'CASH_ROLLING_RATIO' THEN rt.wTarget END, 0))) AS wCashRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'CNY_ROLLING_RATIO' THEN rt.wTarget END, 0))) AS wCnyRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'CREDIT_ROLLING_RATIO' THEN rt.wTarget END, 0))) AS wCrcRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'FOREIGN_ROLLING_RATIO' THEN rt.wTarget END, 0))) AS wFrgRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'GROUP_TTL_ROLLING_RATIO' THEN rt.wTarget END, 0))) AS wGrpRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'MARKER_RTN_RATIO' THEN rt.wTarget END, 0))) AS wIouRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'OVERSEA_ROLLING_RATIO' THEN rt.wTarget END, 0))) AS wOsrRatio,
		  (MAX(ISNULL(CASE rt.wType WHEN 'RETENTION_RATIO' THEN rt.wTarget END, 0))) AS wRtnRatio
	   FROM #sTmpRtnTable AS cr
	   INNER JOIN #sAllRatio AS sar ON sar.wUsrRID = cr.wUsrRID
								AND sar.wRole = cr.wRole
	   LEFT JOIN #sRoleTarget AS rt ON cr.wRole = rt.wRole
								AND rt.wGroupID = sar.wGroupID
	   GROUP BY cr.wUsrRID,
			  cr.wRole,
			  rt.wGroupID
    )
    SELECT * INTO #sKPIItemRatio FROM cteRatio;

    --SELECT * FROM #sKPIItemRatio AS skir;

    UPDATE
	   strt
    SET
	   strt.wKPI_Total = (CASE cr.wGroupID
						  WHEN 'PLAYER' THEN
	   ((strt.wKPI_RollingOperate * cr.wOptRatio + strt.wKPI_RollingCNY * cr.wCnyRatio + strt.wKPI_RollingForeign * cr.wFrgRatio + strt.wKPI_RollingHKD_OS * cr.wOsrRatio + strt.wKPI_RollingHKD * cr.wGrpRatio + strt.wKPI_RtnRatio
		* cr.wRtnRatio
	    ) / 100 + (strt.wKPI_IOURtnRatio + strt.wKPI_BookingRatio)
	   )
						  WHEN 'AGENT' THEN
	   ((strt.wKPI_RollingOperate * cr.wOptRatio + strt.wKPI_RollingCNY * cr.wCnyRatio + strt.wKPI_RollingForeign * cr.wFrgRatio + strt.wKPI_RollingHKD_OS * cr.wOsrRatio + strt.wKPI_RollingCash * cr.wCashRatio
		+ strt.wKPI_RtnRatio * cr.wRtnRatio + strt.wKPI_IOURtnRatio * cr.wIouRatio
	    ) / 100 + (strt.wKPI_RollingRatio + strt.wKPI_BookingRatio)
	   )
						  ELSE 0
					  END
					 )
    FROM #sTmpRtnTable AS strt
    INNER JOIN #sKPIItemRatio AS cr ON cr.wUsrRID = strt.wUsrRID
							    AND cr.wRole = strt.wRole;

    ---- Meeting
    --INSERT INTO #sMeetingResult
    --EXEC spq.GetMD_AgentDataAnalysis_V2_Manage_Meeting @pUsrRid = @pUsrRID, -- bigint
    --@pYearMth = @pYearMth, -- varchar(6)
    --@pLineGrp = N'', -- nvarchar(10)
    --@pRole = 'LEADER',
    --@pTeamRID = @pTeamRID; -- varchar(30)

    ---- Dinner
    --INSERT INTO #sMeetingResult
    --EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_Dinner] @pUsrRid = @pUsrRID, -- bigint
    --@pYearMth = @pYearMth, -- varchar(6)
    --@pLineGrp = N'', -- nvarchar(10)
    --@pRole = 'LEADER', -- varchar(30)
    --@pTeamRID = @pTeamRID;


    WITH cteMeetingCnt AS
    (
	   SELECT
		  smr.wSecondGroupCode,
		  SUM(smr.wGroupAgentCnt) AS wCnt
	   FROM #sMeetingResult AS smr
	   WHERE smr.wGroupType = 'Dating'
	   GROUP BY smr.wSecondGroupCode
    ),
	    cteDinnerCnt AS
    (
	   SELECT
		  smr.wSecondGroupCode,
		  SUM(smr.wGroupAgentCnt) AS wCnt
	   FROM #sMeetingResult AS smr
	   WHERE smr.wGroupType = 'Dinner'
	   GROUP BY smr.wSecondGroupCode
    )
    SELECT
	   MAX(strt.wIOURtnRatio) AS wIOURtnRatio,
	   MAX(strt.wKPI_Total) AS wKPI_Total,
	   100.0 AS wKPI_Target,
	   IIF(MAX(strt.wKPI_Total) >= 100.0, N'高於標準', N'低於標準') AS wKPI_Desc,
	   ISNULL(MAX(CASE mc.wSecondGroupCode WHEN 'Y' THEN mc.wCnt ELSE 0 END), 0) AS wMeeting_Complete,
	   ISNULL(MAX(CASE mc.wSecondGroupCode WHEN 'N' THEN mc.wCnt ELSE 0 END), 0) AS wMeeting_Incomplete,
	   ISNULL(MAX(CASE dc.wSecondGroupCode WHEN 'Y' THEN dc.wCnt ELSE 0 END), 0) AS wDinner_Complete,
	   ISNULL(MAX(CASE dc.wSecondGroupCode WHEN 'N' THEN dc.wCnt ELSE 0 END), 0) AS wDinner_Incomplete
    FROM #sTmpRtnTable AS strt
    LEFT JOIN cteMeetingCnt AS mc ON 1 = 1
    LEFT JOIN cteDinnerCnt AS dc ON 1 = 1;
    --------------------------------------------------------------------------------------------------------------------------------------------


    IF OBJECT_ID('tempdb..#sAllTeamLeader') IS NOT NULL
	   DROP TABLE #sAllTeamLeader;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;

    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;

    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;

    IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
	   DROP TABLE #sAgentList;

    IF OBJECT_ID('tempdb..#sAgentRolling') IS NOT NULL
	   DROP TABLE #sAgentRolling;

    IF OBJECT_ID('tempdb..#sAgentCredit') IS NOT NULL
	   DROP TABLE #sAgentCredit;

    IF OBJECT_ID('tempdb..#sIOUAndRTN') IS NOT NULL
	   DROP TABLE #sIOUAndRTN;

    IF OBJECT_ID('tempdb..#sTmpAgentListBooking') IS NOT NULL
	   DROP TABLE #sTmpAgentListBooking;

    IF OBJECT_ID('tempdb..#sTmpRtnTable') IS NOT NULL
	   DROP TABLE #sTmpRtnTable;

    IF OBJECT_ID('tempdb..#sAllRatio') IS NOT NULL
	   DROP TABLE #sAllRatio;

    IF OBJECT_ID('tempdb..#sRoleTarget') IS NOT NULL
	   DROP TABLE #sRoleTarget;

    IF OBJECT_ID('tempdb..#sKPIItemRatio') IS NOT NULL
	   DROP TABLE #sKPIItemRatio;

    IF OBJECT_ID('tempdb..#sMeetingResult') IS NOT NULL
	   DROP TABLE #sMeetingResult;

    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
END;








GO
