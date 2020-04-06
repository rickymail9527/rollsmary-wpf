SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Marker]
    /*
	   EXEC [spq].[GetMD_AgentDataAnalysis_V2_Marker] 1000002989, 201803, '', 'LEADER', 0
    */
    @pUsrRid BIGINT ,
    @pYearMth VARCHAR(6) ,
    @pLineGrp NVARCHAR(10) ,
    @pRole VARCHAR(30) , -- 身份
    @pTeamRID BIGINT --組別
AS

--DECLARE @pUsrRid BIGINT = 1000002989,
--    @pYearMth VARCHAR(6) = '201803',
--    @pLineGrp NVARCHAR(10) = '',
--    @pRole VARCHAR(30) = 'LEADER', -- 身份
--    @pTeamRID BIGINT = 0--組別

BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    ----返回table
    --DECLARE  @sRtnTable AS TABLE (
    --	wTabType VARCHAR(30),
    --	wGroupType VARCHAR(30),
    --	wGroupCode VARCHAR(50),
    --	wGroupName NVARCHAR(20),
    --	wSeqNo   INT,--用于排序 
    --	wGroupAgentCnt INT,
    --	wGroupOtherCnt INT,
    --	wGroupAmtHKD NUMERIC(18,4),
    --	wGroupOtherAmtHKD NUMERIC(18,4),
    --	wGroupAgentList VARCHAR(MAX) ,
    --          wGroupOtherAgentList VARCHAR(MAX)
    --)
    --SELECT *  FROM @sRtnTable;
    --RETURN;

    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)	= 'Y',
	   @sTeamList			  VARCHAR(1000),
	   @sDefaultMainCompNo	  INT		= 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14)	= '9500000001',
	   @sTable VARCHAR(50),
	   @sDateTime VARCHAR(20),
	   @sUseArcheIOUTran VARCHAR(1);

    SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

    --獲取當前月份	
    --本月的開始時間和結束時間
    SELECT
	   @sCurYearMth = wCurYearMth,
	   @sCurDateTime = wCurDateTime,
	   @sCurMonthStartDate = wCurMonthStartDate,
	   @sCurMonthStartDateTime = wCurMonthStartDateTime,
	   @sCurMonthEndDate = wCurMonthEndDate,
	   @sCurMonthEndDateTime = wCurMonthEndDateTime,
	   @sIsCurrent = wIsCurrent
    FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

    --返回的table
    ;
    CREATE TABLE #sRtnTable (
	   wTabType		    VARCHAR(30),
	   wGroupType		    VARCHAR(30),
	   wGroupCode		    VARCHAR(50),
	   wGroupName		    NVARCHAR(20),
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
    ;
    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );

    --跟進戶口的下線
    ;
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

    --當前港幣的匯率
    ;
    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );

    --當前整年的時間
    CREATE TABLE #sSettlePeriod (
	   wYear		   VARCHAR(4),
	   wMonth		   VARCHAR(2),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2(7),
	   wEndDateTime   DATETIME2(7)
    );

    -- 跟進戶口(轉碼數)
    ;
    CREATE TABLE #sTmpAgentListAmt (
	   wAgentCodeIn		 VARCHAR(14),
	   wRollingHKD			 NUMERIC(18, 4), --轉碼數，包括下線
	   wCreditAmt			 NUMERIC(18, 4), --批額戶口
	   wCreditCapitalAmt	 NUMERIC(18, 4), --U可簽額
	   wCreditAmtYellow		 NUMERIC(18, 4), --營運
	   wCreditAmtForeign	 NUMERIC(18, 4), --海外
	   wRollingRatio		 NUMERIC(18, 4), --轉碼倍數
	   wLineGroup			 NVARCHAR(10),	  --線組
	   wIsOverdue			 VARCHAR(1),	  --是否過期
	   wDayPassed			 INT,		  --過期天數
	   wIsPlaceIn			 VARCHAR(1),	  --Y表示已入場，N表示未入場
	   wIsCredit			 VARCHAR(1),	  --Y表示批額戶口，N表示不是批額戶口
	   wIsContact			 VARCHAR(1),	  --Y表示已經接觸,N表示沒接觸過
	   wCapitalAmt			 NUMERIC(18, 4),
	   wMasterCasinoCreditAmt NUMERIC(18, 4)
    );

    INSERT INTO #sSettlePeriod (	wYear,
							wMonth,
							wStartDate,
							wEndDate,
							wStartDateTime,
							wEndDateTime
						 )
    --SELECT
    --sp.wYear,
    --sp.wMonth,
    --wStartDate = DATEADD(DAY, 1, DATEADD(MONTH, -1, CAST(sp.wYear + sp.wMonth + '25' AS DATE))),
    --wEndDate = CAST(sp.wYear + sp.wMonth + '25' AS DATE),
    --wStartDateTime = MIN(ecs.wStartDateTime),
    --wEndDateTime = MAX(ecs.wEndDateTime)
    --FROM dbo.mSettlePeriod sp WITH (NOLOCK)
    --LEFT JOIN dbo.eCompShift AS ecs ON ecs.wCompNo = sp.wCompNo
    --				   AND ecs.wCageCodeIn = sp.wCageCodeIn
    --				   AND ecs.wDate
    --				   BETWEEN DATEADD(DAY, 1, DATEADD(MONTH, -1, CAST(sp.wYear + sp.wMonth + '25' AS DATE))) AND CAST(sp.wYear + sp.wMonth + '25' AS DATE)
    --WHERE sp.wCompNo = @sDefaultMainCompNo
    --  AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
    --  AND sp.wYear = LEFT(@sCurYearMth, 4)
    --GROUP BY 
    -- sp.wYear,
    -- sp.wMonth;
    SELECT
	   sp.wYear,
	   sp.wMonth,
	   sp.wStartDate,
	   sp.wEndDate,
	   sp.wStartDateTime,
	   sp.wEndDateTime
    FROM dbo.mSettlePeriod sp WITH (NOLOCK)
    WHERE sp.wCompNo = @sDefaultMainCompNo
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND sp.wYear = LEFT(@sCurYearMth, 4);

    --當前所有貨幣換成港幣的匯率


    ;
    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

    --SELECT * FROM #sSettlePeriod AS ssp;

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
    FROM dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, @sTeamList);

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

    INSERT INTO #sTmpAgentListAmt (   wAgentCodeIn,
							   wRollingHKD,
							   wCreditAmt,
							   wCreditCapitalAmt,
							   wCreditAmtYellow,
							   wCreditAmtForeign,
							   wRollingRatio,
							   wLineGroup,
							   wIsOverdue,
							   wDayPassed,
							   wIsPlaceIn,
							   wIsCredit,
							   wIsContact,
							   wCapitalAmt,
							   wMasterCasinoCreditAmt
						    )
    SELECT sa.wAgentCodeIn, 0, 0, 0, 0, 0, 0, '', '', 0, '', '', '', 0, 0 FROM #sTmpAgentList sa GROUP BY sa.wAgentCodeIn;

    --批額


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
		  ect.wCapitalAmt,
		  ect.wUpdDt,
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
		  vct.wCapitalAmt,
		  vct.wUpdDt,
		  vct.wMasterCasinoCreditAmt
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
	   WHERE vct.wCreateDate < @sCurMonthEndDate
    ),
	    cteAllCreditTran AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, wCurrCode ORDER BY ect.wCreateDate DESC, ect.wUpdDt DESC) RN,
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
    ),
	    cteAgentCredit AS
    (    --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
	   SELECT
		  a.wAgentCodeIn,
		  wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
	   FROM #sTmpAgentListAmt a
	   LEFT JOIN cteAllCreditTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
											AND RN = 1
	   LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
	   GROUP BY a.wAgentCodeIn
    ),
	    cteCreditRtn AS
    (
	   SELECT
		  wAgentCodeIn,
		  wType,
		  wAmount
	   FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN([wCreditAmt], [wCreditCapitalAmt], [wCreditAmtYellow], [wCreditAmtForeign], [wCapitalAmt], [wMasterCasinoCreditAmt]))pv
    ),
	    cteAgentSum AS
    (
	   SELECT
		  rt.wAgentCodeIn,
		  wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),			 --信貸額
		  wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END), --可簽額
		  wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),	 --營運額
		  wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END), --海外額	
		  wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END),			 --股本
		  wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt' THEN rt.wAmount ELSE 0 END)
	   FROM cteCreditRtn rt
	   GROUP BY rt.wAgentCodeIn
    )
    UPDATE sa
    SET
	   sa.wCreditAmt = rt.wCreditAmt,			   --信貸額
	   sa.wCreditCapitalAmt = rt.wCreditCapitalAmt, --可簽額
	   sa.wCreditAmtYellow = rt.wCreditAmtYellow,   --營運額
	   sa.wCreditAmtForeign = rt.wCreditAmtForeign, --海外額	
	   sa.wIsCredit = IIF(
					  rt.wCreditAmt > 0 OR rt.wCreditCapitalAmt > 0 OR rt.wCapitalAmt > 0 OR rt.wMasterCasinoCreditAmt > 0,
					  'Y',
					  'N'),
	   sa.wCapitalAmt = rt.wCapitalAmt,
	   sa.wMasterCasinoCreditAmt = rt.wMasterCasinoCreditAmt
    FROM #sTmpAgentListAmt sa
    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

    --接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 


    ;
    WITH ctemAgentIOU AS
    (
	   SELECT
		  tala.wAgentCodeIn,
		  (CASE
			   WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sCurMonthEndDate
				   AND iou.wCheckOutDateTime IS NOT NULL THEN 'Y'
			   ELSE 'N'
		   END
		  ) AS wIsOverdue,
		  (DATEDIFF(DAY, iou.wCurDateTime, @sCurMonthEndDate) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
	   FROM #sTmpAgentListAmt tala
	   INNER JOIN dbo.eIOUTran iou WITH (NOLOCK) ON tala.wAgentCodeIn = iou.wAgentCodeIn
										   AND iou.wTranType IN ('SO', 'IO', 'CIO','PO')
										   AND (	 iou.wLastSettleDate > @sCurMonthEndDate
												 OR iou.wStatus = 'O'
											  )
										   AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < @sCurMonthEndDate
	   UNION ALL
	   SELECT
		  tala.wAgentCodeIn,
		  (CASE
			   WHEN DATEADD(DAY, aiou.wCreditDay - 1, ISNULL(aiou.wCheckOutDateTime, aiou.wCurDateTime)) < @sCurMonthEndDate
				   AND aiou.wCheckOutDateTime IS NOT NULL THEN 'Y'
			   ELSE 'N'
		   END
		  ) AS wIsOverdue,
		  (DATEDIFF(DAY, aiou.wCurDateTime, @sCurMonthEndDate) - ISNULL(aiou.wCreditDay, 0) + 1) AS wDayPassed
	   FROM #sTmpAgentListAmt tala
	   INNER JOIN arch.vwIOUTran aiou WITH (NOLOCK) ON @sUseArcheIOUTran = 'Y'
											 AND tala.wAgentCodeIn = aiou.wAgentCodeIn
											 AND aiou.wTranType IN ('SO', 'IO', 'CIO','PO')
											 AND (   aiou.wLastSettleDate > @sCurMonthEndDate
												    OR aiou.wStatus = 'O'
												)
											 AND ISNULL(aiou.wCheckOutDateTime, aiou.wCurDateTime) < @sCurMonthEndDate
	   UNION ALL
	   SELECT
		  tala.wAgentCodeIn,
		  (CASE
			   WHEN DATEADD(DAY, iousp.wCreditDay - 1, ISNULL(iousp.wCheckOutDateTime, iousp.wCurDateTime)) < @sCurMonthEndDate
				   AND iousp.wCheckOutDateTime IS NOT NULL THEN 'Y'
			   ELSE 'N'
		   END
		  ) AS wIsOverdue,
		  (DATEDIFF(DAY, ISNULL(iousp.wCheckOutDateTime, iousp.wCurDateTime), @sCurMonthEndDate) - ISNULL(iousp.wCreditDay, 0) + 1) AS wDayPassed
	   FROM #sTmpAgentListAmt tala
	   INNER JOIN dbo.eSpecialIOUTran iousp WITH (NOLOCK) ON tala.wAgentCodeIn = iousp.wAgentCodeIn
												  AND iousp.wTranType IN ('SO', 'IO', 'CIO')
												  AND (	iousp.wLastSettleDate > @sCurMonthEndDate
														OR iousp.wStatus = 'O'
													 )
												  AND ISNULL(iousp.wCheckOutDateTime, @sCurMonthEndDate) < @sCurMonthEndDate
	   UNION ALL
	   SELECT
		  tala.wAgentCodeIn,
		  (CASE
			   WHEN DATEADD(DAY, aiousp.wCreditDay - 1, ISNULL(aiousp.wCheckOutDateTime, aiousp.wCurDateTime)) < @sCurMonthEndDate
				   AND aiousp.wCheckOutDateTime IS NOT NULL THEN 'Y'
			   ELSE 'N'
		   END
		  ) AS wIsOverdue,
		  (DATEDIFF(DAY, ISNULL(aiousp.wCheckOutDateTime, aiousp.wCurDateTime), @sCurMonthEndDate) - ISNULL(aiousp.wCreditDay, 0) + 1) AS wDayPassed
	   FROM #sTmpAgentListAmt tala
	   INNER JOIN arch.vwSpecialIOUTran aiousp WITH (NOLOCK) ON tala.wAgentCodeIn = aiousp.wAgentCodeIn
													AND aiousp.wTranType IN ('SO', 'IO', 'CIO')
													AND (   aiousp.wLastSettleDate > @sCurMonthEndDate
														   OR aiousp.wStatus = 'O'
													    )
													AND ISNULL(aiousp.wCheckOutDateTime, @sCurMonthEndDate) < @sCurMonthEndDate
    ),
	    cteAgentIOUGroup AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY iou.wAgentCodeIn ORDER BY iou.wDayPassed DESC) RN,
		  iou.wAgentCodeIn,
		  iou.wIsOverdue,
		  iou.wDayPassed
	   FROM ctemAgentIOU iou
    )
    UPDATE tala
    SET
	   tala.wIsOverdue = ISNULL(ai.wIsOverdue, ''),
	   tala.wDayPassed = ISNULL(ai.wDayPassed, 0)
    FROM #sTmpAgentListAmt tala
    LEFT JOIN cteAgentIOUGroup ai ON ai.wAgentCodeIn = tala.wAgentCodeIn
							  AND RN = 1;

    WITH cteData AS
    (
	   SELECT
		  tl.wLvlAgentCodeIn,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn
	   UNION ALL
	   SELECT
		  tl.wLvlAgentCodeIn,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   WHERE mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn
    ),
	    cteAgentData AS
    (
	   SELECT cd.wLvlAgentCodeIn, ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD FROM cteData cd GROUP BY cd.wLvlAgentCodeIn
    )
    UPDATE
	   tala
    SET
	   tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0),
	   tala.wRollingRatio = IIF(
						   ISNULL(wCreditAmt + wCreditCapitalAmt + wCapitalAmt + wMasterCasinoCreditAmt, 0) = 0,
						   0,
						   ISNULL(ad.wRollingHKD, 0) / (wCreditAmt + wCreditCapitalAmt + wCapitalAmt + wMasterCasinoCreditAmt))
    FROM #sTmpAgentListAmt tala
    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn

    /****************/
    /* Return value */
    /****************/
    ;

    --借貸-->批額戶口


    ;
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT 'Marker', 'Credit', 'Credit_NoCredit', N'無批額', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'Credit', 'Credit_YesCredit_YesUse', N'有批額,已使用', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'Credit', 'Credit_YesCredit_NoUse', N'有批額,未使用', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'Overdue', 'Overdue_YesOverdue', N'已過期', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'Overdue', 'Overdue_NoOverdue', N'未過期', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'DayPass', 'DayPass_NoOverdue', N'無過期', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'DayPass', 'DayPass_MoreOne_LessThirty', N'1-30天', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'DayPass', 'DayPass_MoreThirtyOne_LessSixty', N'31-60天', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'DayPass', 'DayPass_MoreSixtyOne_LessHundred', N'61-100天', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'DayPass', 'DayPass_MoreHundred', N'100天+', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'RollingRatio', 'RollingRatio_MoreZero_LessThree', N'0-3倍', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'RollingRatio', 'RollingRatio_MoreThree_LessSix', N'3-6倍', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'RollingRatio', 'RollingRatio_MoreSix_LessTen', N'6-10倍', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'RollingRatio', 'RollingRatio_MoreTen', N'10倍+', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'NewCreditAgentUsage', 'NewCreditAgent_NotUsed', N'新批額-未用', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Marker', 'NewCreditAgentUsage', 'NewCreditAgent_Used', N'新批額-已用', 0, 0, 0, 0, '', '';

    --借貸-->批額戶口
    --UNION ALL
    --借貸-->過期額
    --UNION ALL
    --借貸-->最長過期天期
    --UNION ALL
    --借貸-->本月批額轉碼倍數
    WITH cteData AS
    (
	   SELECT
		  CASE
			  WHEN (	 tala.wIsCredit = 'Y'
					 AND ISNULL(tala.wIsOverdue, '') = ''
				  ) THEN 'Credit_YesCredit_NoUse'
			  WHEN tala.wIsCredit = 'Y' THEN 'Credit_YesCredit_YesUse'
			  WHEN tala.wIsCredit = 'N' THEN 'Credit_NoCredit'
		  END AS wGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   UNION ALL
	   SELECT
		  CASE WHEN tala.wIsOverdue = 'Y' THEN 'Overdue_YesOverdue' ELSE 'Overdue_NoOverdue' END AS wGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wIsCredit = 'Y'
	   UNION ALL
	   SELECT
		  CASE
			  WHEN tala.wIsOverdue = 'N' THEN 'DayPass_NoOverdue'
			  WHEN tala.wDayPassed > 100 THEN 'DayPass_MoreHundred'
			  WHEN tala.wDayPassed >= 61 THEN 'DayPass_MoreSixtyOne_LessHundred'
			  WHEN tala.wDayPassed >= 31 THEN 'DayPass_MoreThirtyOne_LessSixty'
			  WHEN tala.wDayPassed >= 1 THEN 'DayPass_MoreOne_LessThirty'
		  END AS wGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wIsCredit = 'Y'
	   UNION ALL
	   SELECT
		  CASE
			  WHEN tala.wRollingRatio > 10 THEN 'RollingRatio_MoreTen'
			  WHEN tala.wRollingRatio > 6 THEN 'RollingRatio_MoreSix_LessTen'
			  WHEN tala.wRollingRatio > 3 THEN 'RollingRatio_MoreThree_LessSix'
			  ELSE 'RollingRatio_MoreZero_LessThree'
		  END AS wGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wIsCredit = 'Y'
    ),
	    cteResult AS
    (
	   SELECT
		  cd.wGroupCode,
		  COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt,
		  STUFF((SELECT ',' + ccd.wAgentCodeIn FROM cteData ccd WHERE ccd.wGroupCode = cd.wGroupCode FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
	   FROM cteData cd
	   GROUP BY cd.wGroupCode
    )
    UPDATE rt
    SET
	   rt.wGroupAgentCnt = cr.wGroupAgentCnt,
	   rt.wGroupAgentList = cr.wGroupAgentList
    FROM #sRtnTable rt
    INNER JOIN cteResult cr ON (rt.wGroupCode = cr.wGroupCode);

    --借貸-->新增批額戶口 (Each Month)
    WITH cteAllCreditTranSource AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign,
		  ect.wCapitalAmt,
		  ect.wMasterCasinoCreditAmt,
		  ect.wCreateDate,
		  wCurrCode,
		  wUpdDt
	   FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign,
		  vct.wCapitalAmt,
		  vct.wMasterCasinoCreditAmt,
		  vct.wCreateDate,
		  wCurrCode,
		  wUpdDt
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
    ),
    cteAllCreditTran AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, wCurrCode, sp.wYear, wMonth ORDER BY ect.wCreateDate DESC, ect.wUpdDt DESC) RN,
		  ect.RowID,
		  ect.wAgentCodeIn,
		  ect.wCurDateTime,
		  ect.wCreditAmt,
		  ect.wCreditCapitalAmt,
		  ect.wCreditAmtYellow,
		  ect.wCreditAmtForeign,
		  ect.wCapitalAmt,
		  ect.wMasterCasinoCreditAmt,
		  ect.wCreateDate,
		  ect.wCurrCode,
		  sp.wYear,
		  sp.wMonth
	   FROM cteAllCreditTranSource ect
	   LEFT JOIN #sSettlePeriod sp ON 1 = 1
	   WHERE ect.wCreateDate < sp.wStartDateTime
    ),
	    cteLastCreditTran AS
    (    --獲取每個月之前最後一次信貸的時間

	   SELECT
		  tala.wAgentCodeIn,
		  ct.wYear,
		  ct.wMonth,
		  wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = tala.wAgentCodeIn AND ct.RN = 1	   
	   LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
	   GROUP BY ct.wYear,
			  ct.wMonth,
			  tala.wAgentCodeIn
    ),
	    cteLastCreditTranAmt AS
    (    --獲取每個月之前最後一次額度
	   SELECT
		  cct.wYear,
		  cct.wMonth,
		  cct.wAgentCodeIn,
		  (ISNULL(cct.wCreditAmt, 0) + ISNULL(cct.wCreditCapitalAmt, 0) + ISNULL(cct.wCapitalAmt, 0) + ISNULL(cct.wMasterCasinoCreditAmt, 0)) AS wLastCreditAmt
	   FROM cteLastCreditTran cct
	   --INNER JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = cct.wAgentCodeIn
    )
    SELECT * INTO #sLastCreditTranAmt FROM cteLastCreditTranAmt;

    WITH cteAllCreditTranSource AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign,
		  ect.wCapitalAmt,
		  ect.wMasterCasinoCreditAmt,
		  ect.wCreateDate,
		  wCurrCode,
		  wUpdDt
	   FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign,
		  vct.wCapitalAmt,
		  vct.wMasterCasinoCreditAmt,
		  vct.wCreateDate,
		  wCurrCode,
		  wUpdDt
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
    ),
    cteAllCreditTran AS (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, wCurrCode, sp.wYear, wMonth ORDER BY ect.wCreateDate, ect.wUpdDt) RN,
		  ect.RowID,
		  ect.wAgentCodeIn,
		  ect.wCurDateTime,
		  ect.wCreditAmt,
		  ect.wCreditCapitalAmt,
		  ect.wCreditAmtYellow,
		  ect.wCreditAmtForeign,
		  ect.wCapitalAmt,
		  ect.wMasterCasinoCreditAmt,
		  ect.wCreateDate,
		  ect.wCurrCode,
		  sp.wYear,
		  sp.wMonth
	   FROM cteAllCreditTranSource ect
	   LEFT JOIN #sSettlePeriod sp ON 1 = 1
	   WHERE (ect.wCreateDate
		    BETWEEN sp.wStartDateTime AND sp.wEndDateTime
		    )
		    AND (	  ect.wCreditAmt > 0
				  OR ect.wCreditCapitalAmt > 0
				  OR ect.wCapitalAmt > 0
				  OR ect.wMasterCasinoCreditAmt > 0
			   )
    ),
	    cteCurCreditTran AS
    (    --獲取每個月最開始的信貸時間
	   SELECT
		  tala.wAgentCodeIn,
		  ct.wYear,
		  ct.wMonth,
		  wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = tala.wAgentCodeIn AND ct.RN = 1	   
	   LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
	   GROUP BY ct.wYear,
			  ct.wMonth,
			  tala.wAgentCodeIn
    ),
	    cteCurCreditTranAmt AS
    (    --獲取每個月最開始的信貸金額
	   SELECT
		  cct.wYear,
		  cct.wMonth,
		  cct.wAgentCodeIn,
		  (ISNULL(cct.wCreditAmt, 0) + ISNULL(cct.wCreditCapitalAmt, 0) + ISNULL(cct.wCapitalAmt, 0) + ISNULL(cct.wMasterCasinoCreditAmt, 0)) AS wCurCreditAmt
	   FROM cteCurCreditTran cct
	   WHERE (ISNULL(cct.wCreditAmt, 0) + ISNULL(cct.wCreditCapitalAmt, 0) + ISNULL(cct.wCapitalAmt, 0) + ISNULL(cct.wMasterCasinoCreditAmt, 0)) > 0
    )
    SELECT * INTO #sCurCreditTranAmt FROM cteCurCreditTranAmt;

    --SELECT * FROM #sTmpAgentListAmt AS stala WHERE wIsCredit = 'Y' ORDER BY stala.wAgentCodeIn;
    --SELECT * FROM #sTmpAgentListAmt AS stala WHERE wIsCredit = 'Y' AND ISNULL(stala.wIsOverdue, '') = '' ORDER BY stala.wAgentCodeIn;
    --SELECT * FROM #sTmpAgentListAmt AS stala WHERE wIsCredit = 'Y' AND ISNULL(stala.wIsOverdue, '') <> '' ORDER BY stala.wAgentCodeIn;

    --SELECT d.wAgentCodeIn, d.wType FROM (
    --SELECT DISTINCT slcta.wAgentCodeIn, 'L' AS wType FROM #sLastCreditTranAmt AS slcta 
    --WHERE slcta.wMonth = '03' AND slcta.wLastCreditAmt > 0
    --UNION
    --SELECT DISTINCT sccta.wAgentCodeIn, 'C' AS wType FROM #sCurCreditTranAmt AS sccta WHERE sccta.wMonth = '03' AND sccta.wCurCreditAmt > 0
    --) AS d
    --ORDER BY d.wAgentCodeIn;

    --SELECT * FROM #sCurCreditTranAmt;

    WITH cteAgentCnt AS
    ( --如果這個月之前的信貸額為0,這個月又有信貸，即為新增。   如果這個月之前一直有信貸額，這個這個月也算有信貸額
	   SELECT DISTINCT
		  sp.wYear,
		  sp.wMonth,
		  IIF(
			 ISNULL(lcta.wLastCreditAmt, 0) > 0 OR (ISNULL(lcta.wLastCreditAmt, 0) = 0 AND ISNULL(ccta.wCurCreditAmt, 0) > 0),
			 1,
			 0) AS wTotalAgentCnt,
		  IIF(
			 ISNULL(lcta.wLastCreditAmt, 0) > 0 OR (ISNULL(lcta.wLastCreditAmt, 0) = 0 AND ISNULL(ccta.wCurCreditAmt, 0) > 0),
			 tala.wAgentCodeIn,
			 '') AS wTotalAgentCodeIn,
		  IIF(
			 ISNULL(lcta.wLastCreditAmt, 0) = 0 AND ISNULL(ccta.wCurCreditAmt, 0) > 0,
			 1,
			 0) AS wNewAgentCnt,
		  IIF(
			 ISNULL(lcta.wLastCreditAmt, 0) = 0 AND ISNULL(ccta.wCurCreditAmt, 0) > 0,
			 tala.wAgentCodeIn,
			 '') AS wNewAgentCodeIn
	   FROM #sSettlePeriod sp
	   LEFT JOIN #sTmpAgentListAmt tala ON 1 = 1
	   LEFT JOIN #sLastCreditTranAmt lcta ON lcta.wAgentCodeIn = tala.wAgentCodeIn
									 AND lcta.wYear = sp.wYear
									 AND lcta.wMonth = sp.wMonth
	   LEFT JOIN #sCurCreditTranAmt ccta ON ccta.wAgentCodeIn = tala.wAgentCodeIn
									AND ccta.wYear = sp.wYear
									AND ccta.wMonth = sp.wMonth
    ),
	    cteResult AS
    (
	   SELECT
		  cac.wYear,
		  cac.wMonth,
		  ISNULL(SUM(cac.wTotalAgentCnt), 0) AS wTotalAgentCnt,
		  ISNULL(SUM(cac.wNewAgentCnt), 0) AS wNewAgentCnt,
		  STUFF((	  SELECT ',' + ccac.wTotalAgentCodeIn
				  FROM cteAgentCnt ccac
				  WHERE ccac.wYear = cac.wYear
					   AND ccac.wMonth = cac.wMonth
					   AND ccac.wTotalAgentCodeIn != ''
				  FOR XML PATH('')
			   ), 1, 1, ''
			  ) AS wTotalAgentCodeIn,
		  ISNULL(STUFF((   SELECT ',' + ccac.wNewAgentCodeIn
					    FROM cteAgentCnt ccac
					    WHERE ccac.wYear = cac.wYear
							AND ccac.wMonth = cac.wMonth
							AND ccac.wNewAgentCodeIn != ''
					    FOR XML PATH('')
					), 1, 1, ''
				    ), ''
			   ) AS wNewAgentCodeIn
	   FROM cteAgentCnt cac
	   GROUP BY cac.wYear,
			  cac.wMonth
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Marker',
	   'NewCreditAgentCnt',
	   CONCAT('NewCreditAgentCnt', ct.wMonth),
	   CONCAT(CAST(ct.wMonth AS INT), N'月'),
	   ct.wMonth,
	   ct.wNewAgentCnt,
	   ct.wTotalAgentCnt,
	   0,
	   0,
	   ct.wNewAgentCodeIn,
	   ct.wTotalAgentCodeIn
    FROM cteResult ct
    ORDER BY ct.wYear,
		   ct.wMonth;

    --借貸-->新批額使用狀況
    WITH cteAllCreditTran AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign,
		  ect.wCapitalAmt,
		  ect.wMasterCasinoCreditAmt
	   FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign,
		  vct.wCapitalAmt,
		  vct.wMasterCasinoCreditAmt
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
    ),
	    cteLastCreditTran AS
    (    --獲取當月之前最後一次信貸的時間
	   SELECT
		  ct.wAgentCodeIn,
		  MAX(ct.wCurDateTime) AS wMaxCurDateTime
	   FROM cteAllCreditTran ct
	   INNER JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
	   WHERE ct.wCurDateTime < @sCurMonthStartDate
	   GROUP BY ct.wAgentCodeIn
    ),
	    cteLastCreditTranAmt AS
    (    --獲取當月之前最後一次額度
	   SELECT
		  lct.wAgentCodeIn,
		  (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)) AS wLastCreditAmt
	   FROM cteLastCreditTran lct
	   INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = lct.wAgentCodeIn
	   WHERE ct.wCurDateTime = lct.wMaxCurDateTime
    )
    SELECT * INTO #sLastCreditTranAmt2 FROM cteLastCreditTranAmt;

    WITH cteAllCreditTran AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign,
		  ect.wCapitalAmt,
		  ect.wMasterCasinoCreditAmt
	   FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign,
		  vct.wCapitalAmt,
		  vct.wMasterCasinoCreditAmt
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
    ),
	    cteCurCreditTran AS
    (    --獲取當月最開始的信貸時間
	   SELECT
		  ct.wAgentCodeIn,
		  MIN(ct.wCurDateTime) AS wMinCurDateTime
	   FROM cteAllCreditTran ct
	   INNER JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
	   WHERE (ct.wCurDateTime
		    BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate
		    )
		    AND (	  ct.wCreditAmt > 0
				  OR ct.wCreditCapitalAmt > 0
				  OR ct.wCapitalAmt > 0
				  OR ct.wMasterCasinoCreditAmt > 0
			   )
	   GROUP BY ct.wAgentCodeIn
    ),
	    cteCurCreditTranAmt AS
    (    --獲取每個月最開始的信貸金額
	   SELECT
		  cct.wAgentCodeIn,
		  (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)) AS wCurCreditAmt
	   FROM cteCurCreditTran cct
	   INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = cct.wAgentCodeIn
	   WHERE ct.wCurDateTime = cct.wMinCurDateTime
    )
    SELECT * INTO #sCurCreditTranAmt2 FROM cteCurCreditTranAmt;

    WITH cteData AS
    ( --如果這個月之前的信貸額為0,這個月又有信貸，即為新增。   如果這個月之前一直有信貸額，這個這個月也算有信貸額
	   SELECT DISTINCT
		  CASE WHEN ISNULL(tala.wIsOverdue, '') = '' THEN 'NewCreditAgent_NotUsed' WHEN tala.wIsCredit = 'Y' THEN 'NewCreditAgent_Used' END AS wGroupCode,
		  tala.wAgentCodeIn,
		  ccta.wCurCreditAmt
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sLastCreditTranAmt2 lcta ON lcta.wAgentCodeIn = tala.wAgentCodeIn
	   LEFT JOIN #sCurCreditTranAmt2 ccta ON ccta.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsCredit = 'Y'
		    AND ISNULL(lcta.wLastCreditAmt, 0) = 0
		    AND ISNULL(ccta.wCurCreditAmt, 0) > 0
    ),
	    cteResult AS
    (
	   SELECT
		  cd.wGroupCode,
		  COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt,
		  SUM(wCurCreditAmt) AS wCurCreditAmt,
		  STUFF((SELECT ',' + ccd.wAgentCodeIn FROM cteData ccd WHERE ccd.wGroupCode = cd.wGroupCode FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
	   FROM cteData cd
	   GROUP BY cd.wGroupCode
    )
    UPDATE rt
    SET
	   rt.wGroupAgentCnt = cr.wGroupAgentCnt,
	   rt.wGroupAgentList = cr.wGroupAgentList,
	   rt.wGroupAmtHKD = cr.wCurCreditAmt
    FROM #sRtnTable rt
    INNER JOIN cteResult cr ON (rt.wGroupCode = cr.wGroupCode);

    SELECT
	   wTabType,
	   wGroupType,
	   wGroupCode,
	   wGroupName,
	   wSeqNo,
	   wGroupAgentCnt,
	   wGroupOtherCnt,
	   wGroupAmtHKD,
	   wGroupOtherAmtHKD,
	   wGroupAgentList,
	   wGroupOtherAgentList
    FROM #sRtnTable;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
	   DROP TABLE #sRtnTable;
    IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
	   DROP TABLE #sTmpAgentListAmt;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
	   DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sCurCreditTranAmt') IS NOT NULL
	   DROP TABLE #sCurCreditTranAmt;
    IF OBJECT_ID('tempdb..#sLastCreditTranAmt') IS NOT NULL
	   DROP TABLE #sLastCreditTranAmt;
    IF OBJECT_ID('tempdb..#sCurCreditTranAmt2') IS NOT NULL
	   DROP TABLE #sCurCreditTranAmt2;
    IF OBJECT_ID('tempdb..#sLastCreditTranAmt2') IS NOT NULL
	   DROP TABLE #sLastCreditTranAmt2;
END;



GO
