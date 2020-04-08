SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDKPI_ByTeam] (@pYearMth AS VARCHAR(6)
/*
	   EXEC [spq].[GetRptMDKPI_ByTeam] '201510'
    */
)
AS
BEGIN
    SET NOCOUNT ON;

    /*For dbml*/
    /*
    DECLARE @sRtnTable TABLE (
	   wRole		    VARCHAR(30),
	   wUsrRID	    BIGINT,
	   wTeamRID	    BIGINT,
	   wGroupID	    NVARCHAR(30),
	   wUsrName	    NVARCHAR(50),
	   wTeamName	    NVARCHAR(50),
	   wFollowCnt	    INT,
	   wRollingOperate numeric(18, 4),
	   wRollingCNY	    numeric(18, 4),
	   wRollingForeign numeric(18, 4),
	   wRollingHKD_OS  numeric(18, 4),
	   wRollingHKD	    numeric(18, 4),
	   wRollingCash    numeric(18, 4),
	   wRtnRatio	    numeric(13, 4),
	   wCreditAmt	    numeric(18, 4),
	   wRollingRatio   numeric(18, 4),
	   wTtlIOU	    numeric(18, 4),
	   wTtlRTN	    numeric(18, 4),
	   wIOURtnRatio    numeric(18, 4),
	   wBookingCnt	    INT,
	   wBookingRatio   numeric(18, 4),
	   wRtnRollingIOU  NUMERIC(18, 4)
    );
    SELECT * FROM @sRtnTable AS srt;
    RETURN;
	--*/

    CREATE TABLE #tmpRtnTable (
	   wRole		    VARCHAR(30),
	   wUsrRID	    BIGINT,
	   wTeamRID	    BIGINT,
	   wGroupID	    NVARCHAR(30),
	   wUsrName	    NVARCHAR(50),
	   wTeamName	    NVARCHAR(50),
	   wFollowCnt	    INT,
	   wRollingOperate NUMERIC(18, 4),
	   wRollingCNY	    NUMERIC(18, 4),
	   wRollingForeign NUMERIC(18, 4),
	   wRollingHKD_OS  NUMERIC(18, 4),
	   wRollingHKD	    NUMERIC(18, 4),
	   wRollingCash    NUMERIC(18, 4),
	   wRtnRatio	    NUMERIC(13, 4),
	   wCreditAmt	    NUMERIC(18, 4),
	   wRollingRatio   NUMERIC(18, 4),
	   wTtlIOU	    NUMERIC(18, 4),
	   wTtlRTN	    NUMERIC(18, 4),
	   wIOURtnRatio    NUMERIC(18, 4),
	   wBookingCnt	    INT,
	   wBookingRatio   NUMERIC(18, 4),
	   wRtnRollingIOU  NUMERIC(18, 4)
    );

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

    --DECLARE @sUseArch VARCHAR(1);
    --SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01'));
	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUTran VARCHAR(1),
				@sUseArchSpecialIOUTran VARCHAR(1),
				@sUseArchForeignTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchIOUTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSpecialIOUTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)

		SET @sTable = 'eForeignTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchForeignTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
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
    FROM dbo.fnGetMD_AgentFollow(0, @sCurYearMth, '', 'LEADER', @sIsCurrent, '');

    --SELECT * FROM #sTmpAgentFollow AS staf;

    INSERT INTO #sTmpAgentList (	wUsrRiD,
							wRole,
							wAgentCodeIn,
							wTeamRID
						 )
    SELECT wUsrRiD, wRole, wAgentCodeIn, wTeamRID FROM #sTmpAgentFollow WHERE wIsFollow = 'Y';

    --SELECT * FROM #sTmpAgentList AS stal;

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList (   wAgentCodeIn,
							   wLvlAgentCodeIn,
							   wUsrRiD,
							   wRole
						    )
    SELECT wAgentCodeIn, wLvlAgentCodeIn, wUsrRiD, wRole FROM #sTmpAgentFollow;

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

  --  SELECT cr.wAgentCodeIn,
		-- ISNULL(SUM(cr.wRollingCNY), 0),
		-- ISNULL(SUM(cr.wRollingOperate), 0),
		-- ISNULL(SUM(cr.wRollingHKD), 0),
		-- ISNULL(SUM(cr.wRollingHKD_OS), 0),
		-- ISNULL(SUM(cr.wRollingForeign), 0),
		-- ISNULL(SUM(cr.wRollingCash), 0)						  
		--FROM #sAgentRolling cr GROUP BY cr.wAgentCodeIn ORDER BY wAgentCodeIn;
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
		 + SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)) > 0;

    --SELECT * FROM #sAgentCredit
    --WITH cteTest AS (
	   --    	SELECT DISTINCT stal.wAgentCodeIn FROM #sTmpAgentFollow AS stal WHERE stal.wTeamRID = 10000000010000
    --)
    --SELECT sac.wAgentCodeIn, sac.wCreditAmt FROM cteTest INNER JOIN #sAgentCredit AS sac ON sac.wAgentCodeIn = cteTest.wAgentCodeIn ORDER BY sac.wAgentCodeIn;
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
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM arch.vwIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArchIOUTran = 'Y'
			   AND eit.wTranType IN ('IR', 'SR', 'CIR','PR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM dbo.eSpecialIOUTran AS eit
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArchSpecialIOUTran = 'Y'
			   AND eit.wTranType IN ('IR', 'SR', 'CIR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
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
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM arch.vwIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArchIOUTran = 'Y'
			   AND eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM dbo.eSpecialIOUTran AS eit
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArchSpecialIOUTran = 'Y'
			   AND eit.wTranType IN ('IO', 'SO', 'CIO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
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

    --SELECT * FROM #sIOUAndRTN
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
	   WHERE @sUseArchRollTran = 'Y'
		    AND SUBSTRING(vert.wPeriodCodeIn, 4, 6) = @sCurYearMth
    ),
	    cteAllMDContactNotes AS
    (
	   SELECT emcn.wRollTranNo, emcn.wIsValid FROM dbo.eMDContactNotes AS emcn
	   UNION ALL
	   SELECT vmcn.wRollTranNo, vmcn.wIsValid FROM arch.vwMDContactNotes AS vmcn WHERE @sUseArchRollTran = 'Y'
    ),
	    cteBookingAgent AS
    (
	   SELECT
		  stgll.wUsrRiD,
		  stgll.wTeamRID,
		  COUNT(DISTINCT stgll.wAgentCodeIn) AS wCnt
	   FROM #sTmpAgentList AS stgll
	   INNER JOIN cteAllRollTran AS cart ON cart.wAgentCodeIn = stgll.wAgentCodeIn
	   INNER JOIN cteAllMDContactNotes AS camdcn ON camdcn.wRollTranNo = cart.wTranNo
	   WHERE camdcn.wIsValid = 'Y'
	   GROUP BY stgll.wUsrRiD,
			  stgll.wTeamRID,
			  stgll.wTeamRID
    )
    SELECT * INTO #sTmpAgentListBooking FROM cteBookingAgent;
    --------------------------------------------------------------------------------------------------------------------------------------------

    -- 己回M轉碼數

    WITH cteAllIOU AS
    (
	   SELECT DISTINCT
		  stgll.wAgentCodeIn,
		  eit.wRefNo
	   FROM dbo.eIOUTran AS eit
	   INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
	   WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
		    AND eit.wLastSettleDate >= @sCurMonthStartDate
		    AND eit.wLastSettleDate < @sCurMonthEndDate
		    AND eit.wStatus = 'C'
	   UNION ALL
	   SELECT DISTINCT
		  stgll.wAgentCodeIn,
		  eit.wRefNo
	   FROM arch.vwIOUTran AS eit WITH (NOLOCK)
	   INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
	   WHERE @sUseArchIOUTran = 'Y'
		    AND eit.wTranType IN ('IO', 'SO', 'CIO','PO')
		    AND eit.wLastSettleDate >= @sCurMonthStartDate
		    AND eit.wLastSettleDate < @sCurMonthEndDate
		    AND eit.wStatus = 'C'
    ),
    cteAllSIOU AS (
	   SELECT
		  stgll.wAgentCodeIn,
		  eit.wOperateRefNo,
		  eit.wForeignTourNo
	   FROM dbo.eSpecialIOUTran AS eit
	   INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
	   WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
		    AND eit.wLastSettleDate >= @sCurMonthStartDate
		    AND eit.wLastSettleDate < @sCurMonthEndDate
		    AND eit.wStatus = 'C'
	   UNION ALL
	   SELECT
		  stgll.wAgentCodeIn,
		  eit.wOperateRefNo,
		  eit.wForeignTourNo
	   FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
	   INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
	   WHERE @sUseArchSpecialIOUTran = 'Y'
		    AND eit.wTranType IN ('IO', 'SO', 'CIO')
		    AND eit.wLastSettleDate >= @sCurMonthStartDate
		    AND eit.wLastSettleDate < @sCurMonthEndDate
		    AND eit.wStatus = 'C'
    ),
    cteRollTran AS (
	   SELECT
		  sal.wAgentCodeIn,
		  ISNULL(SUM(ertd.wRollingHKD), 0) AS wRollingHKD
	   FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
	   INNER JOIN #sAgentList AS sal ON sal.wAgentCodeIn = ertd.wAgentCodeIn
	   INNER JOIN dbo.eRollTranDtlIOU AS ertdi ON ertd.RowID = ertdi.wReferRID
	   INNER JOIN cteAllIOU AS cai ON cai.wRefNo = ertdi.wIOURefNo
	   GROUP BY sal.wAgentCodeIn
	   UNION ALL
	   SELECT DISTINCT
		  vrtd.wAgentCodeIn,
		  ISNULL(SUM(vrtd.wRollingHKD), 0)
	   FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK)
	   INNER JOIN #sAgentList AS sal ON sal.wAgentCodeIn = vrtd.wAgentCodeIn
	   INNER JOIN dbo.eRollTranDtlIOU AS ertdi ON vrtd.RowID = ertdi.wReferRID
	   INNER JOIN cteAllIOU AS cai ON cai.wRefNo = ertdi.wIOURefNo
	   WHERE @sUseArchRollTran = 'Y'
	   GROUP BY vrtd.wAgentCodeIn
    ),
    cteAllForeignTran AS (
	   SELECT DISTINCT
		  sal.wAgentCodeIn,
		  eftd.RowID,
		  (eftd.wRolling * ISNULL(mcp.wFxRateDivide, eftd.wCapitalFxRateDiv)) AS wRollingHKD
	   FROM dbo.eForeignTran AS eft WITH (NOLOCK)
	   INNER JOIN dbo.eForeignTranDtl AS eftd WITH (NOLOCK) ON eftd.wForeignTranRID = eft.RowID
	   INNER JOIN #sAgentList AS sal ON sal.wAgentCodeIn = eft.wAgentCodeIn
	   INNER JOIN cteAllSIOU AS cas ON cas.wForeignTourNo = eft.wForeignTourNo
	   --INNER JOIN #sTmpCurrRate AS stcr ON stcr.wCurrCode = eftd.wCustCurrCode
	   LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
	   UNION ALL
	   SELECT DISTINCT
		  sal.wAgentCodeIn,
		  eftd.RowID,
		  (eftd.wRolling * ISNULL(mcp.wFxRateDivide, eftd.wCapitalFxRateDiv)) AS wRollingHKD
	   FROM arch.vwForeignTran AS eft WITH (NOLOCK)
	   INNER JOIN dbo.eForeignTranDtl AS eftd WITH (NOLOCK) ON eftd.wForeignTranRID = eft.RowID
	   INNER JOIN #sAgentList AS sal ON sal.wAgentCodeIn = eft.wAgentCodeIn
	   INNER JOIN cteAllSIOU AS cas ON cas.wForeignTourNo = eft.wForeignTourNo
	   --INNER JOIN #sTmpCurrRate AS stcr ON stcr.wCurrCode = eftd.wCustCurrCode
	   LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
	   WHERE @sUseArchForeignTran = 'Y'
    ),
    cteForeignTran AS (
	   SELECT
		  caft.wAgentCodeIn,
		  SUM(caft.wRollingHKD) AS wRollingHKD
	   FROM cteAllForeignTran AS caft
	   GROUP BY caft.wAgentCodeIn
    ),
    cteAllTran AS (
	   SELECT 
		  crt.wAgentCodeIn,
		  crt.wRollingHKD 
	   FROM cteRollTran AS crt
	   UNION ALL
	   SELECT 
		  cft.wAgentCodeIn,
		  cft.wRollingHKD 
	   FROM cteForeignTran AS cft
	   UNION ALL
	   SELECT 
		  sal.wAgentCodeIn, 
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD 
	   FROM opt.eOPTranDtlSection AS otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = otds.wAgentCodeIn
	   INNER JOIN cteAllSIOU AS cas ON cas.wOperateRefNo = otds.wRefNo
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
	   GROUP BY sal.wAgentCodeIn
    ),
    cteAllTranSum AS (
	   SELECT cat.wAgentCodeIn, SUM(cat.wRollingHKD) AS wRollingHKD FROM cteAllTran AS cat GROUP BY cat.wAgentCodeIn
    )
    SELECT DISTINCT
	   sal.wAgentCodeIn,
	   ats.wRollingHKD
    INTO #sRollingIOU
    FROM #sAgentList AS sal
    LEFT JOIN cteAllTranSum AS ats ON ats.wAgentCodeIn = sal.wAgentCodeIn
    WHERE ats.wRollingHKD <> 0;

    --SELECT * FROM #sRollingIOU AS sri ORDER BY sri.wAgentCodeIn;

    --------------------------------------------------------------------------------------------------------------------------------------------

    WITH cteFollowCnt AS
    (
	   SELECT
		  tl.wUsrRID,
		  tl.wTeamRID,
		  COUNT(DISTINCT fa.wAgentCodeIn) AS wFollowCnt
	   FROM #sAllTeamLeader tl
	   LEFT JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   GROUP BY tl.wUsrRID,
			  tl.wTeamRID
    ),
	    cteRollingAgent AS
    (
	   SELECT DISTINCT
		  tl.wUsrRID AS wUsrRID,
		  tl.wTeamRID,
		  fa.wAgentCodeIn AS wAgentCodeIn
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
	   INNER JOIN #sAgentRolling ar ON gl.wAgentCodeIn = ar.wAgentCodeIn
	   WHERE ar.wRollingCNY != 0
		    OR ar.wRollingOperate != 0
		    OR ar.wRollingHKD != 0
		    OR ar.wRollingHKD_OS != 0
		    OR ar.wRollingForeign != 0
    ),
	    cteRollingAgentCnt AS
    (
	   SELECT ra.wUsrRID, ra.wTeamRID, COUNT(1) wRollingCnt FROM cteRollingAgent ra GROUP BY ra.wUsrRID, ra.wTeamRID
    ),
	    cteLeaderRolling AS
    (
	   SELECT DISTINCT
		  tl.wRole,
		  tl.wUsrRID,
		  tl.wTeamRID,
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
	   INNER JOIN #sAgentRolling ar ON gl.wAgentCodeIn = ar.wAgentCodeIn
    ),
	    cteLeaderRollingSum AS
    (
	   SELECT
		  lr.wRole,
		  lr.wUsrRID,
		  lr.wTeamRID,
		  SUM(lr.wRollingOperate) AS wRollingOperate,
		  SUM(lr.wRollingCNY) AS wRollingCNY,
		  SUM(lr.wRollingForeign) AS wRollingForeign,
		  SUM(lr.wRollingHKD_OS) AS wRollingHKD_OS,
		  SUM(lr.wRollingHKD) AS wRollingHKD,
		  SUM(lr.wRollingCash) AS wRollingCash
	   FROM cteLeaderRolling lr
	   GROUP BY lr.wRole,
			  lr.wUsrRID,
			  lr.wTeamRID
    ),
	    cteLeaderCredit AS
    (
	   SELECT DISTINCT
		  tl.wRole,
		  tl.wUsrRID,
		  tl.wTeamRID,
		  ac.wAgentCodeIn,
		  ac.wCreditAmt AS wCreditAmt
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
	   INNER JOIN #sAgentCredit ac ON gl.wAgentCodeIn = ac.wAgentCodeIn
    ),
	    cteLeaderCreditSum AS
    (
	   SELECT
		  lc.wRole,
		  lc.wUsrRID,
		  lc.wTeamRID,
		  SUM(lc.wCreditAmt) AS wCreditAmt
	   FROM cteLeaderCredit lc
	   GROUP BY lc.wRole,
			  lc.wUsrRID,
			  lc.wTeamRID
    ),
	    cteLeaderIOURtn AS
    (
	   SELECT DISTINCT
		  tl.wRole,
		  tl.wUsrRID,
		  tl.wTeamRID,
		  ir.wAgentCodeIn,
		  ir.wTtlIOU AS wTtlIOU,
		  ir.wTtlRTN AS wTtlRTN
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
	   INNER JOIN #sIOUAndRTN ir ON gl.wAgentCodeIn = ir.wAgentCodeIn
    ),
	    cteLeaderIOURtnSum AS
    (
	   SELECT
		  ir.wRole,
		  ir.wUsrRID,
		  ir.wTeamRID,
		  SUM(ir.wTtlIOU) AS wTtlIOU,
		  SUM(ir.wTtlRTN) AS wTtlRTN
	   FROM cteLeaderIOURtn ir
	   GROUP BY ir.wRole,
			  ir.wUsrRID,
			  ir.wTeamRID
    ),
	   cteLeaderFullRtn AS
    (
	   SELECT DISTINCT
		  tl.wRole,
		  tl.wUsrRID,
		  tl.wTeamRID,
		  ir.wAgentCodeIn,
		  ir.wRollingHKD
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentList fa ON tl.wTeamRID = fa.wTeamRID
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
	   INNER JOIN #sRollingIOU AS ir ON gl.wAgentCodeIn = ir.wAgentCodeIn
    ),
	    cteLeaderFullRtnSum AS
    (
	   SELECT
		  ir.wRole,
		  ir.wUsrRID,
		  ir.wTeamRID,
		  SUM(ir.wRollingHKD) AS wRtnRollingIOU
	   FROM cteLeaderFullRtn ir
	   GROUP BY ir.wRole,
			  ir.wUsrRID,
			  ir.wTeamRID
    )
    INSERT INTO #tmpRtnTable (   wRole,
						   wUsrRID,
						   wTeamRID,
						   wGroupID,
						   wUsrName,
						   wTeamName,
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
						   wRtnRollingIOU
					    )
    SELECT
	   al.wRole,
	   al.wUsrRID,
	   al.wTeamRID,
	   mt.wGroupID,
	   mu.wCName AS wUsrName,
	   mt.wName AS wTeamName,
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
	   ISNULL(fr.wRtnRollingIOU, 0) AS wRtnRollingIOU
    FROM #sAllTeamLeader al
    LEFT JOIN cteLeaderRollingSum lr ON al.wUsrRID = lr.wUsrRID
								AND al.wTeamRID = lr.wTeamRID
    LEFT JOIN cteFollowCnt fc ON al.wUsrRID = fc.wUsrRID
						   AND al.wTeamRID = fc.wTeamRID
    LEFT JOIN cteRollingAgentCnt rc ON al.wUsrRID = rc.wUsrRID
							    AND al.wTeamRID = rc.wTeamRID
    LEFT JOIN cteLeaderCreditSum cs ON al.wUsrRID = cs.wUsrRID
							    AND al.wTeamRID = cs.wTeamRID
    LEFT JOIN cteLeaderIOURtnSum ir ON al.wUsrRID = ir.wUsrRID
							    AND al.wTeamRID = ir.wTeamRID
    LEFT JOIN cteLeaderFullRtnSum fr ON al.wUsrRID = fr.wUsrRID
							    AND al.wTeamRID = fr.wTeamRID
    LEFT JOIN #sTmpAgentListBooking fab ON al.wUsrRID = fab.wUsrRiD
								   AND al.wTeamRID = fab.wTeamRID
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = al.wUsrRID
    LEFT JOIN dbo.mTeam AS mt ON mt.RowID = al.wTeamRID
    WHERE mt.wGroupID IN ('AGENT', 'PLAYER');


    SELECT * FROM #tmpRtnTable;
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

    IF OBJECT_ID('tempdb..#sRollingIOU') IS NOT NULL
	   DROP TABLE #sRollingIOU;
	   
    IF OBJECT_ID('tempdb..#tmpRtnTable') IS NOT NULL
	   DROP TABLE #tmpRtnTable;

    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
END;










GO
