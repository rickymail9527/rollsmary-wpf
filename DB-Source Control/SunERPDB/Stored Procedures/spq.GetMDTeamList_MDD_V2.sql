SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetMDTeamList_MDD_V2] (
    --EXEC [spq].[GetMDTeamList_MDD_V2] 1000002252, 201510, '', 'LEADER', 1, 10000
    @pUsrRid	   BIGINT,
    @pYearMth	   VARCHAR(6),
    @pLineGrp	   NVARCHAR(10),
    @pRole	   VARCHAR(30), -- 身份
    @pPageNum AS  INT,
    @pPageSize AS INT
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    --DECLARE @sRtnTable AS TABLE (
    --wTeamRID				    BIGINT,
    --wName					    NVARCHAR(40),
    --wLocation				    VARCHAR(50),
    --wGroupID				    NVARCHAR(50),
    --wTotalAgentCnt			    INT,
    --wRollingOperate			    NUMERIC(22, 4) DEFAULT (0),
    --wRollingCNY			    NUMERIC(22, 4) DEFAULT (0),
    --wRollingOverSea			    NUMERIC(22, 4) DEFAULT (0),
    --wTotalRolling			    NUMERIC(22, 4) DEFAULT (0),
    --wRetentionRatio			    NUMERIC(22, 4) DEFAULT (0),
    --wMarkerRtnRatio			    NUMERIC(22, 4) DEFAULT (0),
    --wRollingRatio			    NUMERIC(22, 4) DEFAULT (0),
    --wActiveAppointingRatio	    NUMERIC(22, 4) DEFAULT (0),
    --wDinnerMeetingInCompleteRatio NUMERIC(22, 4) DEFAULT (0),
    --wAgentLossRatio			    NUMERIC(22, 4) DEFAULT (0),
    --wCreditUsageRatio		    NUMERIC(22, 4) DEFAULT (0),
    --wNonFollowBookingRatio	    NUMERIC(22, 4) DEFAULT (0),
    --wActiveAgentInfoCompleteRatio NUMERIC(22, 4) DEFAULT (0),
    --wOutstandingComm			   NUMERIC(22, 4) DEFAULT (0)
    --);
    ----dbml
    --SELECT * FROM @sRtnTable;
    --RETURN;

    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)  = 'Y',
	   @sDefaultMainCompNo	  INT	    = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sTeamRIDXML		  XML,
	   @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

    DECLARE
	   @sDinnerMeetingInCompleteAgentLstStr VARCHAR(MAX) = '',
	   @sDinnerMeetingCompleteAgentLstStr	VARCHAR(MAX) = '',
	   @sRecordCount					INT		   = 0,
	   @sLoopStart						INT		   = 1,
	   @sTmpTeamRID					BIGINT,
	   @sTmpIncompleteCnt				INT		   = 0,
	   @sTmpCompleteCnt					INT		   = 0;

    SET @pPageSize = 10000; --ISNULL(@pPageSize, 10000);
    SET @pPageNum = 1; --ISNULL(@pPageNum, 1);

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
    FROM RollsMary.dbo.fnGetMD_MthPeriod(@pYearMth);

    --返回的table
    --DECLARE @sUseArch VARCHAR(1);
    --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1),
			@sUseArcheSpecialIOUTran VARCHAR(1);			

	SET @sTable = 'eIOUTran';
	SET @sDateTime = @sCurMonthStartDateTime;
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	SET @sTable = 'PitTran';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	SET @sTable = 'eSpecialIOUTran';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSpecialIOUTran OUTPUT;

    CREATE TABLE #sRtnTable (
	   wTeamRID				   BIGINT,
	   wName					   NVARCHAR(40),
	   wLocation				   VARCHAR(50),
	   wGroupID				   NVARCHAR(50),
	   wTotalAgentCnt			   INT,
	   wRollingOperate			   NUMERIC(22, 4) DEFAULT (0),
	   wRollingCNY				   NUMERIC(22, 4) DEFAULT (0),
	   wRollingOverSea			   NUMERIC(22, 4) DEFAULT (0),
	   wTotalRolling			   NUMERIC(22, 4) DEFAULT (0),
	   wRetentionRatio			   NUMERIC(22, 4) DEFAULT (0),
	   wMarkerRtnRatio			   NUMERIC(22, 4) DEFAULT (0),
	   wRollingRatio			   NUMERIC(22, 4) DEFAULT (0),
	   wActiveAppointingRatio	   NUMERIC(22, 4) DEFAULT (0),
	   wDinnerMeetingInCompleteRatio NUMERIC(22, 4) DEFAULT (0),
	   wAgentLossRatio			   NUMERIC(22, 4) DEFAULT (0),
	   wCreditUsageRatio		   NUMERIC(22, 4) DEFAULT (0),
	   wNonFollowBookingRatio	   NUMERIC(22, 4) DEFAULT (0),
	   wActiveAgentInfoCompleteRatio NUMERIC(22, 4) DEFAULT (0),
	   wOutstandingComm			   NUMERIC(22, 4) DEFAULT (0)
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

    CREATE TABLE #sTmpAgentListFollow (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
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
	   wBookingCnt			 NUMERIC(18, 4),
	   wFollowBookingCnt	 NUMERIC(18, 4),
	   wTeamRID			 BIGINT,
	   wMasterCasinoCreditAmt NUMERIC(18, 4)
    );

    CREATE TABLE #sDinnerMeetingCnt (
	   wRefRID	BIGINT,
	   wComplete	NUMERIC(18, 4),
	   wInComplete NUMERIC(18, 4)
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );
    --Agent Lis
    ;

    CREATE TABLE #sTmpAgentList (wAgentCodeIn VARCHAR(14));
    --當前港幣的匯率
    ;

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
	   'LEADER' AS wRole,
	   etm.wTeamRID,
	   etm.wStatus,
	   etm.wYearMth,
	   etm.wUsrRID
    FROM RollsMary.dbo.eTeamMembers AS etm WITH (NOLOCK)
    WHERE ((	@sIsCurrent = 'Y'
			AND etm.wYearMth = ''
		 )
		 OR (   @sIsCurrent = 'N'
			   AND etm.wYearMth = @sCurYearMth
		 )
		)
		AND etm.wStatus = 'A'
		AND etm.wRole != 'MEMBER'
		AND etm.wUsrRID = @pUsrRid
    UNION ALL
    SELECT
	   vtm.RowID,
	   'LEADER' AS wRole,
	   vtm.wTeamRID,
	   vtm.wStatus,
	   vtm.wYearMth,
	   vtm.wUsrRID
    FROM RollsMary.arch.vwTeamMembers AS vtm WITH (NOLOCK)
    WHERE @sIsCurrent = 'N'
		AND vtm.wYearMth = @sCurYearMth
		AND vtm.wStatus = 'A'
		AND vtm.wRole != 'MEMBER'
		AND vtm.wUsrRID = @pUsrRid;

    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );
    --當前所有貨幣換成港幣的匯率
    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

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
    FROM RollsMary.dbo.mSettlePeriod sp WITH (NOLOCK)
    WHERE sp.wCompNo = @sDefaultMainCompNo
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		--AND (sp.wYear + sp.wMonth) <= @sCurYearMth
    ORDER BY sp.wYear + sp.wMonth DESC;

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
    FROM RollsMary.dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '');

    --SELECT * FROM #sTmpAgentFollow AS staf;

    INSERT INTO #sTmpAgentListFollow (	 wUsrRiD,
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

    INSERT INTO #sTmpAgentList (wAgentCodeIn) SELECT DISTINCT wAgentCodeIn FROM #sTmpGrpLevelList;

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
							   wBookingCnt,
							   wFollowBookingCnt,
							   wTeamRID,
							   wMasterCasinoCreditAmt
						    )
    SELECT
	   sa.wAgentCodeIn,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   '',
	   '',
	   0,
	   '',
	   '',
	   '',
	   0,
	   0,
	   0,
	   sa.wTeamRID,
	   0
    FROM #sTmpAgentListFollow sa
    GROUP BY sa.wAgentCodeIn,
		   sa.wTeamRID;

    ------------------------------------------------------------------------------------------------------------------------

    --批額	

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
	   FROM RollsMary.dbo.eCreditTran AS ect WITH (NOLOCK)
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
	   FROM RollsMary.arch.vwCreditTran AS vct WITH (NOLOCK)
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
	   --wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1))
	   -- + SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
	   wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
	   wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
	   wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
	   wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
	   wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
	   wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
    INTO #sAgentCredit
    FROM #sTmpAgentList a
    LEFT JOIN cteAllCreditTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
										 AND ct.RN = 1
    LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
    GROUP BY a.wAgentCodeIn;
    -- HAVING SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1))
    --+ SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)) > 0;


    --SELECT * FROM #sAgentCredit sac ORDER BY sac.wAgentCodeIn;

    WITH cteAgentCredit AS
    (
	   SELECT
		  sa.wLvlAgentCodeIn AS wAgentCodeIn,
		  wCreditAmt = SUM(rt.wCreditAmt), --信貸額
		  wCreditCapitalAmt = SUM(rt.wCreditCapitalAmt),
		  wCreditAmtYellow = SUM(rt.wCreditAmtYellow),
		  wCreditAmtForeign = SUM(rt.wCreditAmtForeign),
		  wCapitalAmt = SUM(rt.wCapitalAmt),
		  wMasterCasinoCreditAmt = SUM(rt.wMasterCasinoCreditAmt)
	   FROM #sTmpAgentFollow sa
	   LEFT JOIN #sAgentCredit rt ON sa.wAgentCodeIn = rt.wAgentCodeIn
	   GROUP BY sa.wLvlAgentCodeIn
    )
    UPDATE sa
    SET
	   sa.wCreditAmt = ac.wCreditAmt,			   --信貸額
	   sa.wCreditCapitalAmt = ac.wCreditCapitalAmt, --可簽額
	   sa.wCreditAmtYellow = ac.wCreditAmtYellow,   --營運額
	   sa.wCreditAmtForeign = ac.wCreditAmtForeign, --海外額
	   sa.wCapitalAmt = ac.wCapitalAmt,
	   sa.wMasterCasinoCreditAmt = ac.wMasterCasinoCreditAmt,
	   sa.wIsCredit = IIF(ac.wCreditAmt > 0 OR ac.wCreditCapitalAmt > 0 OR ac.wCapitalAmt > 0 OR ac.wMasterCasinoCreditAmt > 0,
					  'Y',
					  'N')
    FROM #sTmpAgentListAmt sa
    INNER JOIN cteAgentCredit ac ON sa.wAgentCodeIn = ac.wAgentCodeIn;

    -- 訂務
    WITH cteAllBooking AS
    (
	   SELECT
		  stalf.wAgentCodeIn,
		  IIF(eb.wReqUserRid = stalf.wUsrRiD, 'Y', 'N') AS wIsFollowReq
	   FROM CRM.dbo.eBooking AS eb
	   INNER JOIN #sTmpAgentListFollow AS stalf ON stalf.wAgentCodeIn = eb.wReqAgentCodeIn
	   WHERE eb.wBookingType IN ('SHOWTICKET', 'ROOM', 'HELI', 'AIRTICKET', 'FERRY', 'CHK_IN_SVC')
		    AND eb.wExpDt
		    BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
    ),
	    cteCnt AS
    (
	   SELECT
		  ab.wAgentCodeIn,
		  COUNT(1) AS wBookingCnt,
		  COUNT(IIF(ab.wIsFollowReq = 'Y', 1, NULL)) AS wIsFollowReqCnt
	   FROM cteAllBooking AS ab
	   GROUP BY ab.wAgentCodeIn
    )
    UPDATE stala
    SET
	   stala.wBookingCnt = c.wBookingCnt,
	   stala.wFollowBookingCnt = c.wIsFollowReqCnt
    FROM #sTmpAgentListAmt AS stala
    INNER JOIN cteCnt AS c ON c.wAgentCodeIn = stala.wAgentCodeIn;

    ------------------------------------------------------------------------------------------------------------------------


    --所有組別
    WITH cteAllTeam AS
    (
	   SELECT DISTINCT tal.wTeamRID FROM #sTmpAgentListFollow tal
    )
    INSERT INTO #sRtnTable (	 wTeamRID,
						 wName,
						 wLocation,
						 wGroupID,
						 wTotalAgentCnt,
						 wRollingOperate,
						 wRollingCNY,
						 wRollingOverSea,
						 wTotalRolling,
						 wRetentionRatio,
						 wMarkerRtnRatio,
						 wRollingRatio,
						 wActiveAppointingRatio
					  )
    SELECT
	   st.wTeamRID,
	   mt.wName,
	   mt.wLocation,
	   mt.wGroupID,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0
    FROM RollsMary.dbo.mTeam mt
    INNER JOIN cteAllTeam st ON (st.wTeamRID = mt.wOrgRID)
    WHERE ((	@sIsCurrent = 'Y'
			AND mt.wYearMth = ''
		 )
		 OR (   @sIsCurrent = 'N'
			   AND mt.wYearMth = @sCurYearMth
		 )
		);

    SELECT @sRecordCount = COUNT(DISTINCT srt.wTeamRID)FROM #sRtnTable AS srt;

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
    INNER JOIN RollsMary.dbo.mTeam AS mt ON mt.RowID = atl.wTeamRID
    INNER JOIN RollsMary.dbo.eRoleTarget AS ert ON atl.wRole = ert.wRole
								 AND ert.wGroupID = CASE WHEN mt.wGroupID NOT IN ('AGENT', 'PLAYER') THEN 'PLAYER' ELSE mt.wGroupID END
    WHERE ert.wYearMth = @pYearMth
		AND ert.wStatus = 'A';

    --SELECT * FROM #sRoleTarget AS srt;

    --所有轉碼,回頭率
    WITH cteRolling AS
    (
	   SELECT
		  tl.wAgentCodeIn,
		  0 AS wRollingOperate,																															--營運轉碼
		  ISNULL(SUM(CASE WHEN mabrd.wCurrCode = 'CNY' THEN mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD ELSE 0 END), 0) AS wRollingCNY,
																																					--人民幣轉碼
		  ISNULL(SUM(CASE WHEN c.wLocationGrp IS NOT NULL AND c.wLocationGrp NOT IN ('mac01') THEN mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD ELSE 0 END), 0) AS wRollingOverSea, --海外廳轉碼
		  ISNULL(SUM(mabrd.wForeignTranHKD), 0) AS wRollingForeign,																								-- 海外點轉碼
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD), 0) AS wRollingHKD																			-- 集團總轉碼
	   FROM RollsMary.dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpAgentList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   LEFT JOIN RollsMary.dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   WHERE mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wAgentCodeIn
	   UNION ALL
	   SELECT
		  tl.wAgentCodeIn,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingOperate,
																																							  --營運轉碼
		  ISNULL(SUM(CASE WHEN otds.wSettleCurrCode = 'CNY' THEN otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate ELSE 0 END), 0) AS wRollingCNY,								  --人民幣轉碼
		  ISNULL(SUM(CASE WHEN c.wLocationGrp IS NOT NULL AND c.wLocationGrp NOT IN ('mac01') THEN otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate ELSE 0 END), 0) AS wRollingOverSea, --海外廳轉碼
		  0 AS wRollingForeign,																																	  -- 海外點轉碼
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
	   FROM RollsMary.opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sTmpAgentList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   LEFT JOIN RollsMary.dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tl.wAgentCodeIn
    ),
	    cteRollingSum AS
    (
	   SELECT
		  cr.wAgentCodeIn,
		  ISNULL(SUM(cr.wRollingHKD), 0) AS wRollingHKD,		  --營運轉碼
		  ISNULL(SUM(cr.wRollingOperate), 0) AS wRollingOperate, --營運轉碼
		  ISNULL(SUM(cr.wRollingCNY), 0) AS wRollingCNY,		  --人民幣轉碼
		  ISNULL(SUM(cr.wRollingOverSea), 0) AS wRollingOverSea, --海外廳轉碼
		  ISNULL(SUM(cr.wRollingForeign), 0) AS wRollingForeign  --海外點轉碼						  
	   FROM cteRolling cr
	   GROUP BY cr.wAgentCodeIn
    ),
	    сtePositiveRollingCnt AS
    (
	   SELECT
		  af.wTeamRID,
		  COUNT(DISTINCT af.wLvlAgentCodeIn) AS wPositiveRollingCnt
	   FROM #sTmpAgentFollow af
	   INNER JOIN cteRollingSum cr ON af.wAgentCodeIn = cr.wAgentCodeIn
	   WHERE (   cr.wRollingHKD > 0
			   OR cr.wRollingForeign > 0
		    )
	   GROUP BY af.wTeamRID
    ),
	    сteAgentCnt AS
    (
	   SELECT af.wTeamRID, COUNT(DISTINCT af.wAgentCodeIn) AS wAgentCnt FROM #sTmpAgentListFollow af GROUP BY af.wTeamRID
    ),
	    cteTmpResult AS
    (
	   SELECT DISTINCT
		  tal.wTeamRID,
		  crs.wAgentCodeIn,
		  crs.wRollingHKD,
		  crs.wRollingOperate,
		  crs.wRollingCNY,
		  crs.wRollingOverSea,
		  crs.wRollingForeign
	   FROM #sTmpAgentListFollow tal
	   LEFT JOIN #sTmpGrpLevelList ll ON tal.wAgentCodeIn = ll.wLvlAgentCodeIn
	   LEFT JOIN cteRollingSum crs ON ll.wAgentCodeIn = crs.wAgentCodeIn
    ),
	    cteResult AS
    (
	   SELECT
		  tal.wTeamRID,
		  ISNULL(SUM(tal.wRollingOperate), 0) AS wRollingOperate,
		  ISNULL(SUM(tal.wRollingCNY), 0) AS wRollingCNY,
		  ISNULL(SUM(tal.wRollingOverSea), 0) AS wRollingOverSea,
		  ISNULL(SUM(tal.wRollingHKD), 0) AS wTotalRolling
	   FROM cteTmpResult tal
	   GROUP BY tal.wTeamRID
    )
    UPDATE rt
    SET
	   rt.wTotalAgentCnt = ISNULL(ac.wAgentCnt, 0),
	   rt.wRollingOperate = cr.wRollingOperate,
	   rt.wRollingCNY = cr.wRollingCNY,
	   rt.wRollingOverSea = cr.wRollingOverSea,
	   rt.wTotalRolling = cr.wTotalRolling,
	   rt.wRetentionRatio = CEILING(CASE WHEN ISNULL(ac.wAgentCnt, 0) = 0 THEN 0 ELSE CONVERT(DECIMAL, ISNULL(cprc.wPositiveRollingCnt, 0)) / ISNULL(ac.wAgentCnt, 0)END * 100)
    FROM #sRtnTable rt
    INNER JOIN cteResult cr ON (rt.wTeamRID = cr.wTeamRID)
    LEFT JOIN сtePositiveRollingCnt cprc ON (cprc.wTeamRID = rt.wTeamRID)
    LEFT JOIN сteAgentCnt ac ON (ac.wTeamRID = rt.wTeamRID);

    --收帳率

    WITH cteAllMarkerRtn AS
    (
	   SELECT
		  rtn.wAgentCodeIn,
		  SUM(rtn.wAmountHKD) AS wAmountHKD
	   FROM
	   (	  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM RollsMary.dbo.eIOUTran AS eit
		  INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM RollsMary.arch.vwIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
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
		  FROM RollsMary.dbo.eSpecialIOUTran AS eit
		  INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM RollsMary.arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArcheSpecialIOUTran = 'Y'
			   AND eit.wTranType IN ('IR', 'SR', 'CIR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn
	   ) AS rtn
	   GROUP BY rtn.wAgentCodeIn
    )
    SELECT * INTO #sAllMarkerRtn FROM cteAllMarkerRtn;

    WITH cteAllMarker AS
    (
	   SELECT
		  iou.wAgentCodeIn AS wAgentCodeIn,
		  SUM(iou.wAmountHKD) AS wAmountHKD,
		  iou.wRollSource
	   FROM
	   (	  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD,
			 eit.wRollSource
		  FROM RollsMary.dbo.eIOUTran AS eit
		  INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn,
				 eit.wRollSource
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD,
			 eit.wRollSource
		  FROM RollsMary.arch.vwIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArcheIOUTran = 'Y'
			   AND eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn,
				 eit.wRollSource
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD,
			 eit.wRollSource
		  FROM RollsMary.dbo.eSpecialIOUTran AS eit
		  INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn,
				 eit.wRollSource
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD,
			 eit.wRollSource
		  FROM RollsMary.arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE @sUseArcheSpecialIOUTran = 'Y'
			   AND eit.wTranType IN ('IO', 'SO', 'CIO')
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDateTime
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDateTime
		  GROUP BY stgll.wAgentCodeIn,
				 eit.wRollSource
	   ) AS iou
	   GROUP BY iou.wAgentCodeIn,
			  iou.wRollSource
    )
    SELECT * INTO #sAllMarker FROM cteAllMarker;

    WITH cteAllMarkerSum AS (
	   SELECT sam.wAgentCodeIn, SUM(sam.wAmountHKD) AS wAmountHKD FROM #sAllMarker AS sam GROUP BY sam.wAgentCodeIn
    ),
    cteIOUAndRTN AS
    (
	   SELECT DISTINCT
		  stal.wAgentCodeIn,
		  ISNULL(cam.wAmountHKD, 0) AS wIOU,
		  ISNULL(camr.wAmountHKD, 0) AS wRtn
	   FROM #sTmpAgentList AS stal
	   LEFT JOIN cteAllMarkerSum AS cam ON cam.wAgentCodeIn = stal.wAgentCodeIn
	   LEFT JOIN #sAllMarkerRtn AS camr ON camr.wAgentCodeIn = stal.wAgentCodeIn
    )
    SELECT
	   ir.wAgentCodeIn,
	   ISNULL(ir.wIOU, 0) AS wTtlIOU,
	   ISNULL(ir.wRtn, 0) AS wTtlRTN
    INTO #sIOUAndRTN
    FROM cteIOUAndRTN AS ir
    WHERE ISNULL(ir.wIOU, 0) != 0
		OR ISNULL(ir.wRtn, 0) != 0;

    WITH cteLeaderIOURtn AS
    (
	   SELECT DISTINCT
		  fa.wTeamRID,
		  ir.wAgentCodeIn,
		  ir.wTtlIOU AS wTtlIOU,
		  ir.wTtlRTN AS wTtlRTN
	   FROM #sTmpAgentListFollow fa
	   INNER JOIN #sTmpGrpLevelList gl ON fa.wAgentCodeIn = gl.wLvlAgentCodeIn
	   INNER JOIN #sIOUAndRTN ir ON gl.wAgentCodeIn = ir.wAgentCodeIn
    ),
	    cteLeaderIOURtnSum AS
    (
	   SELECT
		  ir.wTeamRID,
		  SUM(ir.wTtlIOU) AS wTtlIOU,
		  SUM(ir.wTtlRTN) AS wTtlRTN
	   FROM cteLeaderIOURtn ir
	   GROUP BY ir.wTeamRID
    ),
	    cteResult AS
    (
	   SELECT
		  ir.wTeamRID,
		  ISNULL(ir.wTtlIOU, 0) AS wTtlIOU,
		  ISNULL(ir.wTtlRTN, 0) AS wTtlRTN,
		  CASE
			  WHEN ISNULL(ir.wTtlIOU, 0) = 0
				  AND ISNULL(ir.wTtlRTN, 0) = 0 THEN 0
			  WHEN ISNULL(ir.wTtlIOU, 0) = 0
				  AND ISNULL(ir.wTtlRTN, 0) > 0 THEN 9.99
			  ELSE ISNULL(ir.wTtlRTN, 0) / ISNULL(ir.wTtlIOU, 0)
		  END * 100 AS wIOURtnRatio
	   FROM cteLeaderIOURtnSum ir
    )
    UPDATE rt
    SET rt.wMarkerRtnRatio = wIOURtnRatio
    FROM #sRtnTable rt
    INNER JOIN cteResult cp ON (cp.wTeamRID = rt.wTeamRID);


    --轉碼倍數
    WITH cteLeaderCredit AS
    (
	   SELECT DISTINCT
		  tl.wRole,
		  tl.wUsrRID,
		  tl.wTeamRID,
		  ac.wAgentCodeIn,
		  (ac.wCreditAmt + ac.wCreditCapitalAmt + ac.wCreditAmtYellow + ac.wCreditAmtForeign) AS wCreditAmt
	   FROM #sAllTeamLeader tl
	   INNER JOIN #sTmpAgentListFollow fa ON tl.wTeamRID = fa.wTeamRID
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
    )
    UPDATE rt
    SET rt.wRollingRatio = IIF(crr.wCreditAmt = 0, 0, rt.wTotalRolling / crr.wCreditAmt)
    FROM #sRtnTable rt
    INNER JOIN cteLeaderCreditSum crr ON (crr.wTeamRID = rt.wTeamRID);



    --有效預約
    WITH cteRollTran AS
    (
	   SELECT
		  rt.wAgentCodeIn,
		  rt.wTranNo
	   FROM RollsMary.dbo.eRollTran rt WITH (NOLOCK)
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   UNION ALL
	   SELECT
		  rt.wAgentCodeIn,
		  rt.wTranNo
	   FROM RollsMary.arch.vwRollTran rt WITH (NOLOCK)
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
    ),
	    cteMDContactNote AS
    (
	   SELECT emn.wRollTranNo FROM RollsMary.dbo.eMDContactNotes emn WHERE emn.wIsValid = 'Y'
	   UNION ALL
	   SELECT emn.wRollTranNo FROM RollsMary.arch.vwMDContactNotes emn WHERE emn.wIsValid = 'Y'
    ),
	    cteAgentValidCount AS
    (
	   SELECT
		  tal.wTeamRID,
		  COUNT(DISTINCT tal.wAgentCodeIn) AS wActiveAppointingRatio
	   FROM #sTmpAgentListFollow tal
	   INNER JOIN cteRollTran crt ON (crt.wAgentCodeIn = tal.wAgentCodeIn)
	   INNER JOIN cteMDContactNote cmn ON (cmn.wRollTranNo = crt.wTranNo)
	   GROUP BY tal.wTeamRID
    )
    UPDATE rt
    SET rt.wActiveAppointingRatio = IIF(rt.wTotalAgentCnt = 0,
								0,
								CAST(cavc.wActiveAppointingRatio AS NUMERIC(18, 4)) / CAST(rt.wTotalAgentCnt AS NUMERIC(18, 4))) * 100.0
    FROM #sRtnTable rt
    INNER JOIN cteAgentValidCount cavc ON (cavc.wTeamRID = rt.wTeamRID);

    -- 約見/飯局 /不達標 完成度
    --BEGIN
	   --INSERT INTO #sDinnerMeetingCnt
	   --EXEC spq.GetMD_AgentDataAnalysis_V2_Manage_Dinner_Count @pUsrRid = @pUsrRid, -- bigint
	   --@pYearMth = @pYearMth, -- varchar(6)
	   --@pLineGrp = @pLineGrp, -- nvarchar(10)
	   --@pRole = 'LEADER', -- varchar(30)
	   --@pTeamRID = 0, -- bigint
	   --@pGroupby = 'T';

	   --INSERT INTO #sDinnerMeetingCnt
	   --EXEC spq.GetMD_AgentDataAnalysis_V2_Manage_Meeting_Count @pUsrRid = @pUsrRid, -- bigint
	   --@pYearMth = @pYearMth, -- varchar(6)
	   --@pLineGrp = @pLineGrp, -- nvarchar(10)
	   --@pRole = 'LEADER', -- varchar(30)
	   --@pTeamRID = 0, -- bigint
	   --@pGroupby = 'T';

	   --WITH cteDinnerMeetingSum AS
	   --(
		  --SELECT
			 --sdmc.wRefRID,
			 --CAST(SUM(sdmc.wComplete) AS NUMERIC(18, 4)) AS wComplete,
			 --CAST(SUM(sdmc.wInComplete) AS NUMERIC(18, 4)) AS wInComplete
		  --FROM #sDinnerMeetingCnt AS sdmc
		  --GROUP BY sdmc.wRefRID
	   --),
		  -- ctePoint AS
	   --(
		  --SELECT
			 --cr.wTeamRID,
			 --MIN(ISNULL(opt.wPoint, 0)) AS wPoint,
			 --MAX(IIF(dms.wInComplete + dms.wComplete = 0, 0, dms.wInComplete / (dms.wInComplete + dms.wComplete))) * 100.0 AS wRatio
		  --FROM #sRtnTable AS cr
		  --LEFT JOIN cteDinnerMeetingSum AS dms ON dms.wRefRID = cr.wTeamRID
		  --LEFT JOIN #sRoleTarget AS opt ON opt.wGroupID = cr.wGroupID
				--					AND opt.wType LIKE '%KPI_DINMEETINCOMP_RATIO_%'
				--					AND IIF(dms.wInComplete + dms.wComplete = 0, 0, dms.wInComplete / (dms.wInComplete + dms.wComplete)) * 100 >= opt.wTarget
		  --GROUP BY cr.wTeamRID
	   --)
	   --UPDATE srt
	   --SET srt.wDinnerMeetingInCompleteRatio = p.wRatio --p.wPoint
	   --FROM #sRtnTable AS srt
	   --INNER JOIN ctePoint AS p ON p.wTeamRID = srt.wTeamRID;

    --END;

    -- 戶口自助訂務比例
    WITH cteData AS
    (
	   SELECT
		  stala.wTeamRID,
		  SUM(stala.wBookingCnt) AS wBookingCnt,
		  SUM(stala.wFollowBookingCnt) AS wFollowBookingCnt
	   FROM #sTmpAgentListAmt AS stala
	   GROUP BY stala.wTeamRID
    ),
	    ctePoint AS
    (
	   SELECT
		  cr.wTeamRID,
		  MIN(ISNULL(opt.wPoint, 0)) AS wPoint,
		  MAX(IIF(d.wBookingCnt = 0, 0, (d.wBookingCnt - d.wFollowBookingCnt) / d.wBookingCnt)) * 100.0 AS wRatio
	   FROM #sRtnTable AS cr
	   LEFT JOIN cteData AS d ON d.wTeamRID = cr.wTeamRID
	   LEFT JOIN #sRoleTarget AS opt ON opt.wGroupID = cr.wGroupID
								 AND cr.wGroupID = 'PLAYER'
								 AND opt.wType LIKE '%KPI_NONFOLLOWBKING_RATIO_%'
								 AND IIF(d.wBookingCnt = 0, 0, (d.wBookingCnt - d.wFollowBookingCnt) / d.wBookingCnt) * 100 >= opt.wTarget
	   GROUP BY cr.wTeamRID
    )
    UPDATE srt
    SET srt.wNonFollowBookingRatio = p.wRatio --p.wPoint
    FROM #sRtnTable AS srt
    INNER JOIN ctePoint AS p ON p.wTeamRID = srt.wTeamRID;

    -- 開工戶口資料完成度
    WITH cteRollTran AS
    (
	   SELECT
		  rt.wAgentCodeIn,
		  rt.wTranNo
	   FROM RollsMary.dbo.eRollTran rt WITH (NOLOCK)
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   UNION ALL
	   SELECT
		  rt.wAgentCodeIn,
		  rt.wTranNo
	   FROM RollsMary.arch.vwRollTran rt WITH (NOLOCK)
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
    ),
	    cteMDContactNote AS
    (
	   SELECT emn.wRollTranNo FROM RollsMary.dbo.eMDContactNotes emn WHERE emn.wIsValid = 'Y'
	   UNION ALL
	   SELECT emn.wRollTranNo FROM RollsMary.arch.vwMDContactNotes emn WHERE emn.wIsValid = 'Y'
    ),
	    cteValidResult AS
    (
	   SELECT DISTINCT
		  tal.wTeamRID,
		  tal.wAgentCodeIn,
		  ma.wNickName,
		  ma.wNationality,
		  mae.wProvinceCode
	   FROM #sTmpAgentListFollow tal
	   INNER JOIN cteRollTran crt ON (crt.wAgentCodeIn = tal.wAgentCodeIn)
	   INNER JOIN cteMDContactNote cmn ON (cmn.wRollTranNo = crt.wTranNo)
	   INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = crt.wAgentCodeIn
	   INNER JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
    ),
	    cteAgentValidCount AS
    (
	   SELECT
		  vr.wTeamRID,
		  CAST(ISNULL(COUNT(DISTINCT vr.wAgentCodeIn), 0) AS NUMERIC(18, 4)) AS wValidCnt,
		  CAST(ISNULL(COUNT(IIF(ISNULL(vr.wNickName, '') <> '' AND ISNULL(vr.wNationality, '') <> '' AND ISNULL(vr.wProvinceCode, '') <> '', NULL, 1)), 0) AS NUMERIC(18, 4)) AS wInCompleteInfoCnt
	   FROM cteValidResult AS vr
	   GROUP BY vr.wTeamRID
    ),
	    ctePoint AS
    (
	   SELECT
		  cr.wTeamRID,
		  MIN(ISNULL(opt.wPoint, 0)) AS wPoint,
		  MAX(IIF(cavc.wValidCnt = 0,
				0,
				cavc.wInCompleteInfoCnt / cavc.wValidCnt)
			) * 100.0 AS wRatio
	   FROM #sRtnTable AS cr
	   LEFT JOIN cteAgentValidCount AS cavc ON cavc.wTeamRID = cr.wTeamRID
	   LEFT JOIN #sRoleTarget AS opt ON opt.wGroupID = cr.wGroupID
								 AND opt.wType LIKE '%KPI_ACTAGINFOCOMP_RATIO_%'
								 AND IIF(cavc.wValidCnt = 0,
									    0,
									    cavc.wInCompleteInfoCnt / cavc.wValidCnt) * 100 >= opt.wTarget
	   GROUP BY cr.wTeamRID
    )
    UPDATE rt
    SET rt.wActiveAgentInfoCompleteRatio = p.wRatio --p.wPoint
    FROM #sRtnTable rt
    INNER JOIN ctePoint p ON (p.wTeamRID = rt.wTeamRID);

    ------------------------------------------------------------------------------------------------------------------------------------------------------

    -- 戶口批額使用率
    WITH cteMarker AS
    (
	   SELECT DISTINCT
		  stal.wTeamRID,
		  sam.wAmountHKD,
		  sam.wRollSource,
		  sam.wAgentCodeIn,
		  stgll.wLvlAgentCodeIn
	   FROM #sAllMarker AS sam
	   INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = sam.wAgentCodeIn
	   INNER JOIN #sTmpAgentListFollow AS stal ON stal.wAgentCodeIn = stgll.wLvlAgentCodeIn
	   WHERE (   sam.wRollSource IN ('CAPITAL', 'CAPITAL_M', 'MASTER', 'CREDIT')
			   AND stgll.wAgentCodeIn <> stgll.wLvlAgentCodeIn
		    )
		    OR (	 sam.wRollSource IN ('CAPITAL', 'MASTER', 'CREDIT')
				 AND stgll.wAgentCodeIn = stgll.wLvlAgentCodeIn
			  )
    ),
	    cteMarkerSum AS
    (
	   SELECT
		  cm.wTeamRID,
		  SUM(cm.wAmountHKD) AS wAmountHKD,
		  cm.wLvlAgentCodeIn
	   FROM cteMarker AS cm
	   GROUP BY cm.wTeamRID,
			  cm.wLvlAgentCodeIn
    ),
	    cteMarkerCnt AS
    (
	   SELECT
		  m.wTeamRID,
		  CAST(COUNT(DISTINCT m.wLvlAgentCodeIn) AS NUMERIC(18, 4)) AS wCnt
	   FROM cteMarkerSum AS m
	   WHERE m.wAmountHKD > 0
	   GROUP BY m.wTeamRID
    ),
	    cteCreditCnt AS
    (
	   SELECT
		  stal.wTeamRID,
		  CAST(COUNT(1) AS NUMERIC(18, 4)) AS wCnt
	   FROM #sTmpAgentListAmt AS stala
	   INNER JOIN #sTmpAgentListFollow AS stal ON stal.wAgentCodeIn = stala.wAgentCodeIn
	   WHERE stala.wCreditAmt > 0
		    OR stala.wCreditCapitalAmt > 0
		    OR stala.wCapitalAmt > 0
		    OR stala.wMasterCasinoCreditAmt > 0
	   GROUP BY stal.wTeamRID
    ),
	    ctePoint AS
    (
	   SELECT
		  cr.wTeamRID,
		  MIN(ISNULL(opt.wPoint, 0)) AS wPoint,
		  MAX(IIF(cc.wCnt = 0,
				0,
				mc.wCnt / cc.wCnt)
			) * 100.0 AS wRatio
	   FROM #sRtnTable AS cr
	   LEFT JOIN cteMarkerCnt mc ON mc.wTeamRID = cr.wTeamRID
	   LEFT JOIN cteCreditCnt cc ON cc.wTeamRID = cr.wTeamRID
	   LEFT JOIN #sRoleTarget AS opt ON opt.wGroupID = cr.wGroupID
								 AND cr.wGroupID = 'AGENT'
								 AND opt.wType LIKE '%KPI_CREDITUSAGE_RATIO_%'
								 AND IIF(cc.wCnt = 0,
									    0,
									    mc.wCnt / cc.wCnt) * 100 >= opt.wTarget
	   GROUP BY cr.wTeamRID
    )
    UPDATE rt SET rt.wCreditUsageRatio = p.wRatio --p.wPoint 
    FROM #sRtnTable rt INNER JOIN ctePoint p ON (p.wTeamRID = rt.wTeamRID);

    --戶口流失率,wAgentLossRatio
    BEGIN
	   WITH cteAllCustWinLossTran AS
	   (
		  SELECT
			 pt.RowID,
			 pt.RollTranNo AS wRollTranNo,
			 pt.CheckInDT AS wStartTime
		  FROM dbo.PitTran AS pt WITH (NOLOCK)
		  WHERE	 pt.CheckInDT 
		  BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime
		  UNION ALL
		  SELECT
			 vcwlt.RowID,
			 vcwlt.wRollTranNo,
			 vcwlt.wStartTime
		  FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
		  WHERE @sUseArcheCustWinLossTran = 'Y'
			   AND vcwlt.wStartTime
			   BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime
	   ),
		   cteAllRollTran AS
	   (
		  SELECT rt.wAgentCodeIn, rt.wTranNo FROM RollsMary.dbo.eRollTran rt
		  UNION ALL
		  SELECT vrt.wAgentCodeIn, vrt.wTranNo FROM RollsMary.arch.vwRollTran vrt WHERE @sUseArcheIOUTran = 'Y'
	   ),
		   cteAllCheckIn AS
	   (
		  SELECT
			 rt.wAgentCodeIn,
			 MAX(cwlt.wStartTime) AS wStartTime
		  FROM cteAllRollTran rt WITH (NOLOCK)
		  INNER JOIN cteAllCustWinLossTran cwlt WITH (NOLOCK) ON cwlt.wRollTranNo = rt.wTranNo
		  GROUP BY rt.wAgentCodeIn
	   ),
		   cteRollTranAgent AS
	   (
		  SELECT
			 tgll.wLvlAgentCodeIn,
			 ci.wStartTime AS wInDateTime --用eCustWinLossTran算入場記錄會好點
		  FROM cteAllCheckIn ci
		  INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = ci.wAgentCodeIn
		  INNER JOIN #sTmpAgentListAmt AS stala ON stala.wAgentCodeIn = tgll.wLvlAgentCodeIn
		  WHERE (	  ci.wStartTime
			   BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime
				  AND stala.wIsCredit = 'Y'
			   )
			   OR (	ci.wStartTime
			   BETWEEN DATEADD(DAY, -90, @sCurDateTime) AND @sCurDateTime
					AND stala.wIsCredit = 'N'
				 )
	   ),
		   cteData AS
	   (
		  SELECT
			 stalf.wTeamRID,
			 COUNT(DISTINCT stalf.wAgentCodeIn) AS wCnt
		  FROM #sTmpAgentListFollow stalf
		  LEFT JOIN cteRollTranAgent rta ON rta.wLvlAgentCodeIn = stalf.wAgentCodeIn
		  WHERE rta.wLvlAgentCodeIn IS NULL
		  GROUP BY stalf.wTeamRID
	   ),
		   ctePoint AS
	   (
		  SELECT
			 cr.wTeamRID,
			 MIN(ISNULL(opt.wPoint, 0)) AS wPoint,
			 MAX(IIF(CAST(cr.wTotalAgentCnt AS NUMERIC(18, 4)) = 0, 0, ISNULL(CAST(cd.wCnt AS NUMERIC(18, 4)), 0) / CAST(cr.wTotalAgentCnt AS NUMERIC(18, 4)))) * 100.0 AS wRatio
		  FROM #sRtnTable AS cr
		  LEFT JOIN cteData AS cd ON cd.wTeamRID = cr.wTeamRID
		  LEFT JOIN #sRoleTarget AS opt ON opt.wGroupID = cr.wGroupID
									AND opt.wType LIKE '%KPI_AGENTLOSS_RATIO_%'
									AND IIF(CAST(cr.wTotalAgentCnt AS NUMERIC(18, 4)) = 0, 0, ISNULL(CAST(cd.wCnt AS NUMERIC(18, 4)), 0) / CAST(cr.wTotalAgentCnt AS NUMERIC(18, 4))) * 100 >= opt.wTarget
		  GROUP BY cr.wTeamRID
	   )
	   UPDATE rt SET rt.wAgentLossRatio = p.wRatio --p.wPoint 
	   FROM #sRtnTable rt INNER JOIN ctePoint p ON (rt.wTeamRID = p.wTeamRID);

    END;

    -- 未回M佣
    WITH cteData AS
    (
	   SELECT
		  stgll.wAgentCodeIn,
		  symism.wYearMth,
		  SUM(CAST((iou.wOutstanding * iou.wFxRate) AS NUMERIC(18, 4))) AS wOutstandingHKD,
		  IIF(ISNULL(ermcsu.wCommRate, 0) = 0, ISNULL(ermcs.wCommRate, 0), ISNULL(ermcsu.wCommRate, 0)) AS wCommRate
	   FROM RollsMary.dbo.mAgentIOU AS iou
	   INNER JOIN #sTmpAgentList AS stgll ON stgll.wAgentCodeIn = iou.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS symism ON ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) >= symism.wStartDateTime
									  AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < symism.wEndDateTime
	   LEFT JOIN RollsMary.dbo.eReturnMCommSet AS ermcs ON ermcs.wYearMth = symism.wYearMth
										AND ermcs.wStatus = 'A'
										AND ermcs.wRole = 'LEADER'
	   LEFT JOIN RollsMary.dbo.eReturnMCommSet_Usr AS ermcsu ON ermcsu.wYearMth = symism.wYearMth
										  AND ermcsu.wStatus = 'A'
										  AND ermcsu.wUsrRid = @pUsrRid
	   WHERE iou.wRollSource IN ('IOU', 'CIOU', 'CIO') AND iou.wMType <> 'Y'
	   GROUP BY IIF(ISNULL(ermcsu.wCommRate, 0) = 0, ISNULL(ermcs.wCommRate, 0), ISNULL(ermcsu.wCommRate, 0)),
			  stgll.wAgentCodeIn,
			  symism.wYearMth
    ),
	    cteLvSum AS
    (
	   SELECT DISTINCT
		  staf.wLvlAgentCodeIn,
		  staf.wAgentCodeIn,
		  staf.wTeamRID,
		  d.wYearMth,
		  d.wOutstandingHKD,
		  d.wCommRate
	   FROM #sTmpAgentFollow AS staf
	   INNER JOIN cteData AS d ON d.wAgentCodeIn = staf.wAgentCodeIn
    ), cteResult AS (
	   SELECT
		  ls.wTeamRID,
		  SUM(ls.wOutstandingHKD * ls.wCommRate / 100) AS wOutstandingComm
	   FROM cteLvSum AS ls
	   GROUP BY ls.wTeamRID
    )
    UPDATE srt SET srt.wOutstandingComm = r.wOutstandingComm FROM #sRtnTable AS srt
    INNER JOIN cteResult AS r ON r.wTeamRID = srt.wTeamRID


    SELECT
	   wTeamRID,
	   wName,
	   wLocation,
	   wGroupID,
	   wTotalAgentCnt,
	   wRollingOperate,
	   wRollingCNY,
	   wRollingOverSea,
	   wTotalRolling,
	   wRetentionRatio,
	   wMarkerRtnRatio,
	   wRollingRatio,
	   wActiveAppointingRatio,
	   wDinnerMeetingInCompleteRatio,
	   wAgentLossRatio,
	   wCreditUsageRatio,
	   wNonFollowBookingRatio,
	   wActiveAgentInfoCompleteRatio,
	   wOutstandingComm
    FROM #sRtnTable;

    IF OBJECT_ID('tempdb..#sTmpAgentListFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentListFollow;

    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;

    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
	   DROP TABLE #sRtnTable;

    IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
	   DROP TABLE #sTmpAgentListAmt;

    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;

    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;

    IF OBJECT_ID('tempdb..#sAgentCredit') IS NOT NULL
	   DROP TABLE #sAgentCredit;
    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sAllTeamLeader') IS NOT NULL
	   DROP TABLE #sAllTeamLeader;
    IF OBJECT_ID('tempdb..#sIOUAndRTN') IS NOT NULL
	   DROP TABLE #sIOUAndRTN;
    IF OBJECT_ID('tempdb..#sAllMarker') IS NOT NULL
	   DROP TABLE #sAllMarker;
    IF OBJECT_ID('tempdb..#sAllMarkerRtn') IS NOT NULL
	   DROP TABLE #sAllMarkerRtn;
    IF OBJECT_ID('tempdb..#sDinnerMeetingCnt') IS NOT NULL
	   DROP TABLE #sDinnerMeetingCnt;
    IF OBJECT_ID('tempdb..#sRoleTarget') IS NOT NULL
	   DROP TABLE #sRoleTarget;
END;

















GO
