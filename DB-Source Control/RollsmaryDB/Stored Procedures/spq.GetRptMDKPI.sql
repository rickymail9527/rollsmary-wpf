SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDKPI] (
    /*
		版面:市場系統-->MEMBER KPI REPORT

		EXEC [spq].[GetRptMDKPI] 0, '201803', '', 'MEMBER', 0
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
	   wUsrRid					 BIGINT,
	   wTeamRID					 BIGINT,
	   wUsrName					 NVARCHAR(50),	  --組員
	   wTeamName					 NVARCHAR(50),	  --小組
	   wKPI_FINAL_TOTAL				 NUMERIC(18, 4), --結算總分
	   wKPI_AREA					 NUMERIC(18, 4), --地區分數
	   wKPI_PRODUCT				 NUMERIC(18, 4), --產品分數
	   wKPI_ONDUTY					 NUMERIC(18, 4), --比例分數
	   wKPI_INPLACE				 NUMERIC(18, 4), --入場天數分數
	   wKPI_BOOKING_AGENT_RATIO		 NUMERIC(18, 4), --預約分數
	   wKPI_TOTAL					 NUMERIC(18, 4), --工作總分
	   wKPI_NEW_MARKER_AGENT			 NUMERIC(18, 4), --新批額分
	   wNEW_MARKER_AGENT_CNT			 INT,		  --新批額人數
	   wKPI_ROLLIG_RATIO			 NUMERIC(18, 4), --轉碼倍數分
	   wROLLIG_RATIO				 NUMERIC(18, 4), --轉碼倍數
	   wKPI_MARKER_RTN_RATIO			 NUMERIC(18, 4), --收帳率分數
	   wMARKER_RTN_RATIO			 NUMERIC(18, 4), --收帳率
	   wKPI_BOUNS					 NUMERIC(18, 4), --BONUS(+/-)總分
	   wTotalAgent					 INT,		  --總戶口數
	   wActiveAgent				 INT,		  --有開工戶口數
	   wActiveNoBookingAgent			 INT,		  --開工未有效預約數
	   wCreditNoContactAgent			 INT,		  --批額未接觸戶口數
	   wStarNoContactAgent			 INT,		  --星級未接觸戶口數
	   wDinnerMeetingInCompleteRatio	 NUMERIC(22, 4) DEFAULT (0),
	   wAgentLossRatio				 NUMERIC(22, 4) DEFAULT (0),
	   wCreditUsageRatio			 NUMERIC(22, 4) DEFAULT (0),
	   wNonFollowBookingRatio		 NUMERIC(22, 4) DEFAULT (0),
	   wActiveAgentInfoCompleteRatio	 NUMERIC(22, 4) DEFAULT (0),
	   wKPIDinnerMeetingInCompleteRatio NUMERIC(22, 4) DEFAULT (0),
	   wKPIAgentLossRatio			 NUMERIC(22, 4) DEFAULT (0),
	   wKPICreditUsageRatio			 NUMERIC(22, 4) DEFAULT (0),
	   wKPINonFollowBookingRatio		 NUMERIC(22, 4) DEFAULT (0),
	   wKPIActiveAgentInfoCompleteRatio NUMERIC(22, 4) DEFAULT (0)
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
	   @sGroupID			   NVARCHAR(100); --AGENT / PLAYER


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


    -- 跟進戶口
    CREATE TABLE #sTmpAgentListAmt (
	   wUsrRid			 BIGINT,
	   wTeamRID			 BIGINT,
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
	   wIsStar			 VARCHAR(1),
	   wBookingCnt			 NUMERIC(18, 4),
	   wFollowBookingCnt	 NUMERIC(18, 4),
	   wMasterCasinoCreditAmt NUMERIC(18, 4)
    );

    --當前港幣的匯率
    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );

    CREATE TABLE #sDinnerMeetingCnt (
	   wRefRID	BIGINT,
	   wComplete	NUMERIC(18, 4),
	   wInComplete NUMERIC(18, 4)
    );

    --Team Target
    CREATE TABLE #sTeamTarget (
	   RowID		 BIGINT,
	   wDeptRid	 BIGINT,
	   wDeptCode	 VARCHAR(30),
	   wUserLineGrp NVARCHAR(10),
	   wDeptName	 NVARCHAR(50),
	   wCurDateTime DATETIME2(7),
	   wTeamRid	 BIGINT,
	   wTeamName	 NVARCHAR(40),
	   wYearMth	 VARCHAR(6),
	   wType		 VARCHAR(50),
	   wTarget	 DECIMAL(18, 4),
	   wPoint		 INT,
	   wStatus	 CHAR(1),
	   wUpdBy		 BIGINT,
	   wUpdByCName	 NVARCHAR(30),
	   wUpdDt		 DATETIME2(7)
    );

    CREATE TABLE #sRtnTableTmp (
	   wUsrRid					 BIGINT,
	   wTeamRID					 BIGINT,
	   wUsrName					 NVARCHAR(50),	  --組員
	   wTeamName					 NVARCHAR(50),	  --小組
	   wGroupID					 NVARCHAR(50),
	   wKPI_FINAL_TOTAL				 NUMERIC(18, 4), --結算總分
	   wKPI_AREA					 NUMERIC(18, 4), --地區分數
	   wKPI_PRODUCT				 NUMERIC(18, 4), --產品分數
	   wKPI_ONDUTY					 NUMERIC(18, 4), --比例分數
	   wKPI_INPLACE				 NUMERIC(18, 4), --入場天數分數
	   wKPI_BOOKING_AGENT_RATIO		 NUMERIC(18, 4), --預約分數
	   wKPI_TOTAL					 NUMERIC(18, 4), --工作總分
	   wKPI_NEW_MARKER_AGENT			 NUMERIC(18, 4), --新批額分
	   wNEW_MARKER_AGENT_CNT			 INT,		  --新批額人數
	   wKPI_ROLLIG_RATIO			 NUMERIC(18, 4), --轉碼倍數分
	   wROLLIG_RATIO				 NUMERIC(18, 4), --轉碼倍數
	   wKPI_MARKER_RTN_RATIO			 NUMERIC(18, 4), --收帳率分數
	   wMARKER_RTN_RATIO			 NUMERIC(18, 4), --收帳率
	   wKPI_BOUNS					 NUMERIC(18, 4), --BONUS(+/-)總分
	   wTotalAgent					 INT,		  --總戶口數
	   wActiveAgent				 INT,		  --有開工戶口數
	   wActiveNoBookingAgent			 INT,		  --開工未有效預約數
	   wCreditNoContactAgent			 INT,		  --批額未接觸戶口數
	   wStarNoContactAgent			 INT,		  --星級未接觸戶口數
	   wDinnerMeetingInCompleteRatio	 NUMERIC(22, 4) DEFAULT (0),
	   wAgentLossRatio				 NUMERIC(22, 4) DEFAULT (0),
	   wCreditUsageRatio			 NUMERIC(22, 4) DEFAULT (0),
	   wNonFollowBookingRatio		 NUMERIC(22, 4) DEFAULT (0),
	   wActiveAgentInfoCompleteRatio	 NUMERIC(22, 4) DEFAULT (0),
	   wKPIDinnerMeetingInCompleteRatio NUMERIC(22, 4) DEFAULT (0),
	   wKPIAgentLossRatio			 NUMERIC(22, 4) DEFAULT (0),
	   wKPICreditUsageRatio			 NUMERIC(22, 4) DEFAULT (0),
	   wKPINonFollowBookingRatio		 NUMERIC(22, 4) DEFAULT (0),
	   wKPIActiveAgentInfoCompleteRatio NUMERIC(22, 4) DEFAULT (0)
    );

    -- For 天數
    CREATE TABLE #sTmpInDay (
	   wAgentCodeIn   VARCHAR(14),
	   wMaxCnt	   INT,
	   wMinMeetTarget INT,
	   cd1		   INT,
	   cd2		   INT,
	   cd3		   INT,
	   cd4		   INT,
	   cd5		   INT,
	   cd6		   INT,
	   cd7		   INT,
	   cd8		   INT,
	   cd9		   INT,
	   cd10		   INT,
	   cd11		   INT,
	   cd12		   INT,
	   cd13		   INT,
	   cd14		   INT,
	   cd15		   INT,
	   cd16		   INT,
	   cd17		   INT,
	   cd18		   INT,
	   cd19		   INT,
	   cd20		   INT,
	   cd21		   INT,
	   cd22		   INT,
	   cd23		   INT,
	   cd24		   INT,
	   cd25		   INT,
	   cd26		   INT,
	   cd27		   INT,
	   cd28		   INT,
	   cd29		   INT,
	   cd30		   INT,
	   cd31		   INT
    );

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
    FROM dbo.fnGetMD_MthPeriod(@pYearMth);

    --當前所有貨幣換成港幣的匯率
    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

    --獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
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


    --總戶口數
    SELECT @sTotalAgentCnt = ISNULL(COUNT(DISTINCT tal.wAgentCodeIn), 0)FROM #sTmpAgentList tal;

    INSERT INTO #sTmpAgentListAmt (   wUsrRid,
							   wTeamRID,
							   wAgentCodeIn,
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
							   wIsStar,
							   wBookingCnt,
							   wFollowBookingCnt,
							   wMasterCasinoCreditAmt
						    )
    SELECT
	   sa.wUsrRiD,
	   sa.wTeamRID,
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
	   CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'Y' ELSE 'N' END,
	   0,
	   0,
	   0
    FROM #sTmpAgentList sa
    INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = sa.wAgentCodeIn
	LEFT JOIN dbo.mAgentIdentity mi ON mi.wAgentCodeIn = sa.wAgentCodeIn AND mi.wType = 'STAR'
    GROUP BY sa.wUsrRiD,
		   sa.wTeamRID,
		   sa.wAgentCodeIn,
		   CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'Y' ELSE 'N' END;

    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniAgentLst FROM #sTmpAgentList AS stgll;
    SELECT DISTINCT stgll.wAgentCodeIn, stgll.wLvlAgentCodeIn INTO #sUniLevelAgentLst FROM #sTmpGrpLevelList AS stgll;
    SELECT DISTINCT stgll.wAgentCodeIn INTO #sAgentList FROM #sTmpGrpLevelList AS stgll;

    --入場和借貸才需要判斷是否有批額(wIsCredit = 'Y'表示有批額,否則表示無批額)

    BEGIN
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
	   ),
		   cteAgentCredit AS
	   (	   --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
		  SELECT
			 a.wAgentCodeIn,
			 wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
		  FROM #sUniAgentLst a
		  LEFT JOIN cteAllCreditTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
											    AND ct.RN = 1
		  LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
		  GROUP BY a.wAgentCodeIn
	   ),
		   cteCreditRtn AS
	   (
		  SELECT
			 pv.wAgentCodeIn,
			 pv.wType,
			 pv.wAmount
		  FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN(wCreditAmt, wCreditCapitalAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt, wMasterCasinoCreditAmt))pv
	   ),
		   cteAgentSum AS
	   (
		  SELECT
			 rt.wAgentCodeIn,
			 wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),			--信貸額
			 wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END), --可簽額
			 wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),	--營運額
			 wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END), --海外額	
			 wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END),			--股本
			 wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt' THEN rt.wAmount ELSE 0 END)
		  FROM cteCreditRtn rt
		  GROUP BY rt.wAgentCodeIn
	   )
	   UPDATE sa
	   SET
		  sa.wCreditAmt = rt.wCreditAmt,			  --信貸額
		  sa.wCreditCapitalAmt = rt.wCreditCapitalAmt, --可簽額
		  sa.wCreditAmtYellow = rt.wCreditAmtYellow,	  --營運額
		  sa.wCreditAmtForeign = rt.wCreditAmtForeign, --海外額	
		  sa.wIsCredit = IIF(rt.wCreditAmt > 0 OR rt.wCreditCapitalAmt > 0 OR rt.wCapitalAmt > 0 OR rt.wMasterCasinoCreditAmt > 0,
						 'Y',
						 'N'),
		  sa.wCapitalAmt = rt.wCapitalAmt,
		  sa.wMasterCasinoCreditAmt = rt.wMasterCasinoCreditAmt
	   FROM #sTmpAgentListAmt sa
	   LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

    --SELECT * FROM #sTmpAgentListAmt;
    END;

    --接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 

    BEGIN
	   --判斷是否過期
	   --;WITH ctemAgentIOU AS (
	   --	SELECT tala.wAgentCodeIn,
	   --		   (CASE WHEN DATEADD(DAY, ai.wCreditDay - 1, ISNULL(ai.wCheckOutDateTime,ai.wCurDateTime)) < @sCurDateTime AND ai.wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END) AS wIsOverdue,
	   --		   (CASE WHEN ai.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(ai.wCheckOutDateTime, ai.wCurDateTime), @sCurDateTime) - ISNULL(ai.wCreditDay, 0) + 1
	   --					   ELSE DATEDIFF(DAY, ai.wCurDateTime, @sCurDateTime) - ISNULL(ai.wCreditDay, 0) + 1 END) AS wDayPassed
	   --	FROM #sTmpAgentListAmt tala
	   --	LEFT JOIN dbo.mAgentIOU ai WITH(NOLOCK) ON ai.wAgentCodeIn = tala.wAgentCodeIn
	   --)

	   ;
	   
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchAgentContact VARCHAR(1),
				@sUseArchSpecialIOUTran VARCHAR(1),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1),
				@sUseArchRollTran2 VARCHAR(1);

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchAgentContact OUTPUT;	--varchar(1)

		SET @sTable = 'eSpecialIOUTran';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran2 OUTPUT;	--varchar(1)
-------------------------------------------------------------------------------------------------------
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
											  AND (	iou.wLastSettleDate > @sCurMonthEndDate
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
		  INNER JOIN arch.vwIOUTran aiou WITH (NOLOCK) ON 
		  --dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01')) = 'Y'
												 @sUseArchRollTran2 = 'Y'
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
													 AND (   iousp.wLastSettleDate > @sCurMonthEndDate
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
													    AND (	  aiousp.wLastSettleDate > @sCurMonthEndDate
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
								 AND ai.RN = 1;

    --SELECT * FROM #sTmpAgentListAmt
    END

    --轉碼數和轉碼倍數   轉碼倍數 = 轉碼數/批額數
    ;
    WITH cteData AS
    (
	   SELECT
		  tl.wLvlAgentCodeIn,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sUniLevelAgentLst tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn
	   UNION ALL
	   SELECT
		  tl.wLvlAgentCodeIn,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sUniLevelAgentLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   WHERE mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn
    ),
	    cteAgentData AS
    (
	   SELECT cd.wLvlAgentCodeIn, ISNULL(SUM(cd.wRollingHKD), 0) AS wRollingHKD FROM cteData cd GROUP BY cd.wLvlAgentCodeIn
    )
    UPDATE
	   tala
    SET
	   tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0),
	   tala.wRollingRatio = IIF(ISNULL(tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCapitalAmt + tala.wMasterCasinoCreditAmt, 0) = 0,
						   0,
						   ISNULL(ad.wRollingHKD, 0) / (tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCapitalAmt + tala.wMasterCasinoCreditAmt))
    FROM #sTmpAgentListAmt tala
    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn;

    -- 訂務
    WITH cteAllBooking AS
    (
	   SELECT
		  stalf.wAgentCodeIn,
		  IIF(eb.wReqUserRid = stalf.wUsrRiD, 'Y', 'N') AS wIsFollowReq
	   FROM CRM.dbo.eBooking AS eb
	   INNER JOIN #sTmpAgentList AS stalf ON stalf.wAgentCodeIn = eb.wReqAgentCodeIn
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

    --判斷Agent是否入場










    ;
    WITH cteHaveRollTranAgent AS
    (
	   SELECT tgll.wLvlAgentCodeIn
	   FROM dbo.eRollTran rt WITH (NOLOCK)
	   INNER JOIN #sUniLevelAgentLst tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tgll.wLvlAgentCodeIn
	   UNION ALL
	   SELECT tgll.wLvlAgentCodeIn
	   FROM arch.vwRollTran rt WITH (NOLOCK)
	   INNER JOIN #sUniLevelAgentLst tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tgll.wLvlAgentCodeIn
    )
    UPDATE tala
    SET tala.wIsPlaceIn = IIF(hrta.wLvlAgentCodeIn IS NULL, 'N', 'Y')
    FROM #sTmpAgentListAmt tala
    LEFT JOIN cteHaveRollTranAgent hrta ON hrta.wLvlAgentCodeIn = tala.wAgentCodeIn;

    --SELECT * FROM #sTmpAgentListAmt


    --Top和接觸才需要判斷是否 聯絡（接觸） 過,wIsContact = 'Y'表示有接觸過，否則沒接觸過
    BEGIN
	   --判斷Agent是否接觸過

	   --DECLARE @sUseArch VARCHAR(1);
	   --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
	   WITH cteAgentContactCurrentMonth AS
	   (
		  SELECT ac.wAgentCodeIn
		  FROM dbo.eAgentContact ac
		  INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
		  WHERE ac.wContactDateTime
			   BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			   AND ac.wStatus = 'A'
		  GROUP BY ac.wAgentCodeIn
		  UNION ALL
		  SELECT ac.wAgentCodeIn
		  FROM arch.vwAgentContact ac
		  INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
		  WHERE @sUseArchAgentContact = 'Y'
			   AND ac.wContactDateTime
			   BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			   AND ac.wStatus = 'A'
		  GROUP BY ac.wAgentCodeIn
	   )
	   UPDATE tala
	   SET tala.wIsContact = IIF(accm.wAgentCodeIn IS NULL, 'N', 'Y')
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN cteAgentContactCurrentMonth accm ON accm.wAgentCodeIn = tala.wAgentCodeIn;
    END;

    WITH cteActiveAgentCnt AS
    (
	   SELECT
		  stala.wUsrRid,
		  stala.wTeamRID,
		  COUNT(DISTINCT stala.wAgentCodeIn) AS wCnt
	   FROM #sTmpAgentListAmt AS stala
	   WHERE stala.wRollingHKD > 0
	   GROUP BY stala.wUsrRid,
			  stala.wTeamRID
    ),
	    cteActiveNoBookingAgentCnt AS
    (
	   SELECT
		  stala.wUsrRid,
		  stala.wTeamRID,
		  COUNT(DISTINCT stala.wAgentCodeIn) AS wCnt
	   FROM #sTmpAgentListAmt AS stala
	   WHERE stala.wRollingHKD > 0
		    AND stala.wIsContact <> 'Y'
	   GROUP BY stala.wUsrRid,
			  stala.wTeamRID
    ),
	    cteCreditNoContactAgentCnt AS
    (
	   SELECT
		  stala.wUsrRid,
		  stala.wTeamRID,
		  COUNT(DISTINCT stala.wAgentCodeIn) AS wCnt
	   FROM #sTmpAgentListAmt AS stala
	   WHERE stala.wIsCredit = 'Y'
		    AND stala.wIsContact <> 'Y'
	   GROUP BY stala.wUsrRid,
			  stala.wTeamRID
    ),
	    cteStarNoContactCnt AS
    (
	   SELECT
		  stala.wUsrRid,
		  stala.wTeamRID,
		  COUNT(DISTINCT stala.wAgentCodeIn) AS wCnt
	   FROM #sTmpAgentListAmt AS stala
	   WHERE stala.wIsStar = 'Y'
		    AND stala.wIsContact <> 'Y'
	   GROUP BY stala.wUsrRid,
			  stala.wTeamRID
    )
    INSERT INTO #sRtnTableTmp (   wUsrRid,
						    wTeamRID,
						    wUsrName,
						    wTeamName,
						    wGroupID,
						    wKPI_FINAL_TOTAL,
						    wKPI_AREA,
						    wKPI_PRODUCT,
						    wKPI_ONDUTY,
						    wKPI_INPLACE,
						    wKPI_BOOKING_AGENT_RATIO,
						    wKPI_TOTAL,
						    wKPI_NEW_MARKER_AGENT,
						    wNEW_MARKER_AGENT_CNT,
						    wKPI_ROLLIG_RATIO,
						    wROLLIG_RATIO,
						    wKPI_MARKER_RTN_RATIO,
						    wMARKER_RTN_RATIO,
						    wKPI_BOUNS,
						    wTotalAgent,
						    wActiveAgent,
						    wActiveNoBookingAgent,
						    wCreditNoContactAgent,
						    wStarNoContactAgent
						)
    SELECT
	   tal.wUsrRiD,
	   tal.wTeamRID,
	   mu.wCName,
	   mt.wName,
	   mt.wGroupID,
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
	   0,
	   0,
	   0,
	   0,
	   ISNULL(COUNT(DISTINCT tal.wAgentCodeIn), 0),
	   MAX(ISNULL(active.wCnt, 0)),
	   MAX(ISNULL(anob.wCnt, 0)),
	   MAX(ISNULL(cnoc.wCnt, 0)),
	   MAX(ISNULL(star.wCnt, 0))
    FROM #sTmpAgentList tal
    LEFT JOIN dbo.mUsr AS mu ON tal.wUsrRiD = mu.RowID
    LEFT JOIN cteActiveAgentCnt AS active ON active.wTeamRID = tal.wTeamRID
									AND active.wUsrRid = tal.wUsrRiD
    LEFT JOIN cteActiveNoBookingAgentCnt AS anob ON anob.wTeamRID = tal.wTeamRID
										  AND anob.wUsrRid = tal.wUsrRiD
    LEFT JOIN cteCreditNoContactAgentCnt AS cnoc ON cnoc.wTeamRID = tal.wTeamRID
										  AND cnoc.wUsrRid = tal.wUsrRiD
    LEFT JOIN cteStarNoContactCnt AS star ON star.wTeamRID = tal.wTeamRID
									AND star.wUsrRid = tal.wUsrRiD
    LEFT JOIN dbo.mTeam AS mt ON mt.RowID = tal.wTeamRID
    GROUP BY tal.wUsrRiD,
		   tal.wTeamRID,
		   mt.wGroupID,
		   mu.wCName,
		   mt.wName;

    -- Get Target
    INSERT INTO #sTeamTarget
    EXEC spq.GetTeamTargetSet @pTeamName = N'', -- nvarchar(30)
    @pDeptRid = 0, -- bigint
    @pDeptCode = '', -- varchar(20)
    @pLineGrp = @pLineGrp, -- nvarchar(10)
    @pTeamRid = 0, --@pTeamRID, -- bigint
    @pYearMth = @pYearMth; -- varchar(6)

    --SELECT * FROM #sTeamTarget AS stt;

    --業績(Achieve)
    BEGIN
	   CREATE TABLE #sTmpAchieve (
		  wUsrRid				 BIGINT,
		  wTeamRID			 BIGINT,
		  wTotalRollingOperate	 NUMERIC(18, 4) NOT NULL,
		  wTotalRollingCNY		 NUMERIC(18, 4) NOT NULL,
		  wTotalRollingTel		 NUMERIC(18, 4) NOT NULL,
		  wTotalRollingOperateCnt INT			 NOT NULL,
		  wTotalRollingCNYCnt	 INT			 NOT NULL,
		  wTotalRollingTelCnt	 INT			 NOT NULL,
		  wArea_Macau			 NUMERIC(18, 4) NOT NULL,
		  wArea_Korea			 NUMERIC(18, 4) NOT NULL,
		  wArea_Philippines		 NUMERIC(18, 4) NOT NULL,
		  wArea_Vietnam		 NUMERIC(18, 4) NOT NULL,
		  wArea_Australia		 NUMERIC(18, 4) NOT NULL,
		  wArea_Cambodia		 NUMERIC(18, 4) NOT NULL,
		  wArea_Foreign		 NUMERIC(18, 4) NOT NULL,
		  wArea_MacauCnt		 INT			 NOT NULL,
		  wArea_KoreaCnt		 INT			 NOT NULL,
		  wArea_PhilippinesCnt	 INT			 NOT NULL,
		  wArea_VietnamCnt		 INT			 NOT NULL,
		  wArea_AustraliaCnt	 INT			 NOT NULL,
		  wArea_CambodiaCnt		 INT			 NOT NULL,
		  wArea_ForeignCnt		 INT			 NOT NULL
	   );

	   INSERT INTO #sTmpAchieve (	  wUsrRid,
							  wTeamRID,
							  wTotalRollingOperate,
							  wTotalRollingCNY,
							  wTotalRollingTel,
							  wTotalRollingOperateCnt,
							  wTotalRollingCNYCnt,
							  wTotalRollingTelCnt,
							  wArea_Macau,
							  wArea_Korea,
							  wArea_Philippines,
							  wArea_Vietnam,
							  wArea_Australia,
							  wArea_Cambodia,
							  wArea_Foreign,
							  wArea_MacauCnt,
							  wArea_KoreaCnt,
							  wArea_PhilippinesCnt,
							  wArea_VietnamCnt,
							  wArea_AustraliaCnt,
							  wArea_CambodiaCnt,
							  wArea_ForeignCnt
						   )
	   SELECT DISTINCT
		  stal.wUsrRiD,
		  stal.wTeamRID,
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
	   FROM #sTmpAgentList AS stal;

	   --SELECT * FROM #sTmpGrpLevelList AS stgll ORDER BY stgll.wUsrRiD;

	   --Top-->營運轉碼       (所有跟進戶口營運轉碼（HKD）)
	   WITH cteData AS
	   (
		  SELECT
			 tl.wUsrRiD,
			 tl.wTeamRID,
			 ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) AS wAgentCnt,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wAmt
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
			   AND otds.wRolling > 0
		  GROUP BY tl.wUsrRiD,
				 tl.wTeamRID
	   )
	   UPDATE sta
	   SET
		  sta.wTotalRollingOperate = d.wAmt,
		  sta.wTotalRollingOperateCnt = d.wAgentCnt
	   FROM #sTmpAchieve AS sta
	   INNER JOIN cteData AS d ON d.wTeamRID = sta.wTeamRID
							AND d.wUsrRiD = sta.wUsrRid;

	   --Top-->人民幣轉碼        (所有跟進戶口CNY轉碼（CNY）)
	   WITH cteData AS
	   (
		  SELECT
			 tl.wUsrRiD,
			 tl.wTeamRID,
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
			   AND otds.wSettleCurrCode = 'CNY'
		  GROUP BY tl.wLvlAgentCodeIn,
				 tl.wUsrRiD,
				 tl.wTeamRID
		  UNION ALL
		  SELECT
			 tl.wUsrRiD,
			 tl.wTeamRID,
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE mabrd.wYearMth = @sCurYearMth
			   AND mabrd.wCurrCode = 'CNY'
		  GROUP BY tl.wLvlAgentCodeIn,
				 tl.wUsrRiD,
				 tl.wTeamRID
	   ),
		   cteAgentData AS
	   (
		  SELECT
			 cd.wLvlAgentCodeIn,
			 cd.wUsrRiD,
			 cd.wTeamRID,
			 ISNULL(SUM(cd.wRollingHKD), 0) AS wRollingHKD
		  FROM cteData cd
		  GROUP BY cd.wLvlAgentCodeIn,
				 cd.wUsrRiD,
				 cd.wTeamRID
	   ),
		   cteResultData AS
	   (
		  SELECT
			 ad.wUsrRiD,
			 ad.wTeamRID,
			 ISNULL(COUNT(DISTINCT ad.wLvlAgentCodeIn), 0) AS wAgentCnt,
			 ISNULL(SUM(ad.wRollingHKD), 0) AS wAmt
		  FROM cteAgentData ad
		  GROUP BY ad.wUsrRiD,
				 ad.wTeamRID
	   )
	   UPDATE sta
	   SET
		  sta.wTotalRollingCNY = d.wAmt,
		  sta.wTotalRollingCNYCnt = d.wAgentCnt
	   FROM #sTmpAchieve AS sta
	   INNER JOIN cteResultData AS d ON d.wTeamRID = sta.wTeamRID
								 AND d.wUsrRiD = sta.wUsrRid;

	   -- Top--> Tel Rolling
	   WITH cteData AS
	   (
		  SELECT
			 tl.wUsrRiD,
			 tl.wTeamRID,
			 COUNT(DISTINCT tl.wLvlAgentCodeIn) AS wAgentCnt,
			 SUM(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) AS wAmt
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE (mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
			   AND mabrd.wYearMth = @sCurYearMth
		  GROUP BY tl.wUsrRiD,
				 tl.wTeamRID
	   )
	   UPDATE sta
	   SET
		  sta.wTotalRollingTel = d.wAmt,
		  sta.wTotalRollingTelCnt = d.wAgentCnt
	   FROM #sTmpAchieve AS sta
	   INNER JOIN cteData AS d ON d.wTeamRID = sta.wTeamRID
							AND d.wUsrRiD = sta.wUsrRid;

	   --業績 --> 地區分佈     (跟進戶口[澳門] / [菲律賓] / [韓國] / [澳洲] / [越南] / [柬埔寨] / [海外團] 分佈% (HKD) )

	   WITH cteData AS
	   (
		  SELECT
			 tl.wUsrRiD,
			 tl.wTeamRID,
			 otds.wCompNo,
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  GROUP BY otds.wCompNo,
				 tl.wLvlAgentCodeIn,
				 tl.wUsrRiD,
				 tl.wTeamRID
		  UNION ALL
		  SELECT
			 tl.wUsrRiD,
			 tl.wTeamRID,
			 mabrd.wCompNo,
			 tl.wLvlAgentCodeIn,
			 SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE mabrd.wYearMth = @sCurYearMth
		  GROUP BY mabrd.wCompNo,
				 tl.wLvlAgentCodeIn,
				 tl.wUsrRiD,
				 tl.wTeamRID
	   ),
		   cteResultData AS
	   (
		  SELECT
			 cd.wUsrRiD,
			 cd.wTeamRID,
			 CASE
				 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
				 WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
				 WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
				 WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
				 WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
				 WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
			 END AS wArea,
			 COUNT(DISTINCT cd.wLvlAgentCodeIn) AS wAgentCnt,
			 ISNULL(SUM(cd.wRollingHKD), 0) AS wAmt
		  FROM cteData cd
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = cd.wCompNo
		  LEFT JOIN dbo.mLookUp mlu WITH (NOLOCK) ON mlu.wType = 'COUNTRY'
											AND mlu.wCode = c.wLocation
		  WHERE cd.wRollingHKD > 0
		  GROUP BY CASE
					 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
					 WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
					 WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
					 WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
					 WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
					 WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
				 END,
				 cd.wUsrRiD,
				 cd.wTeamRID
	   ),
		   cteTmpResult AS
	   (
		  SELECT
			 sta.wUsrRid,
			 sta.wTeamRID,
			 wArea_Macau = MAX(CASE d.wArea WHEN 'Area_Macau' THEN d.wAmt ELSE 0 END),
			 wArea_MacauCnt = MAX(CASE d.wArea WHEN 'Area_Macau' THEN d.wAgentCnt ELSE 0 END),
			 wArea_Korea = MAX(CASE d.wArea WHEN 'Area_Korea' THEN d.wAmt ELSE 0 END),
			 wArea_KoreaCnt = MAX(CASE d.wArea WHEN 'Area_Korea' THEN d.wAgentCnt ELSE 0 END),
			 wArea_Philippines = MAX(CASE d.wArea WHEN 'Area_Philippines' THEN d.wAmt ELSE 0 END),
			 wArea_PhilippinesCnt = MAX(CASE d.wArea WHEN 'Area_Philippines' THEN d.wAgentCnt ELSE 0 END),
			 wArea_Vietnam = MAX(CASE d.wArea WHEN 'Area_Vietnam' THEN d.wAmt ELSE 0 END),
			 wArea_VietnamCnt = MAX(CASE d.wArea WHEN 'Area_Vietnam' THEN d.wAgentCnt ELSE 0 END),
			 wArea_Australia = MAX(CASE d.wArea WHEN 'Area_Australia' THEN d.wAmt ELSE 0 END),
			 wArea_AustraliaCnt = MAX(CASE d.wArea WHEN 'Area_Australia' THEN d.wAgentCnt ELSE 0 END),
			 wArea_Cambodia = MAX(CASE d.wArea WHEN 'Area_Cambodia' THEN d.wAmt ELSE 0 END),
			 wArea_CambodiaCnt = MAX(CASE d.wArea WHEN 'Area_Cambodia' THEN d.wAgentCnt ELSE 0 END)
		  FROM #sTmpAchieve AS sta
		  INNER JOIN cteResultData AS d ON d.wTeamRID = sta.wTeamRID
									AND d.wUsrRiD = sta.wUsrRid
		  GROUP BY sta.wUsrRid,
				 sta.wTeamRID
	   )
	   UPDATE sta
	   SET
		  sta.wArea_Macau = d.wArea_Macau,
		  sta.wArea_MacauCnt = d.wArea_MacauCnt,
		  sta.wArea_Korea = d.wArea_Korea,
		  sta.wArea_KoreaCnt = d.wArea_KoreaCnt,
		  sta.wArea_Philippines = d.wArea_Philippines,
		  sta.wArea_PhilippinesCnt = d.wArea_PhilippinesCnt,
		  sta.wArea_Vietnam = d.wArea_Vietnam,
		  sta.wArea_VietnamCnt = d.wArea_VietnamCnt,
		  sta.wArea_Australia = d.wArea_Australia,
		  sta.wArea_AustraliaCnt = d.wArea_AustraliaCnt,
		  sta.wArea_Cambodia = d.wArea_Cambodia,
		  sta.wArea_CambodiaCnt = d.wArea_CambodiaCnt
	   FROM #sTmpAchieve AS sta
	   INNER JOIN cteTmpResult AS d ON d.wTeamRID = sta.wTeamRID
								AND d.wUsrRid = sta.wUsrRid;


	   WITH cteData AS
	   (
		  SELECT
			 tl.wUsrRiD,
			 tl.wTeamRID,
			 COUNT(DISTINCT tl.wLvlAgentCodeIn) AS wAgentCnt,
			 ISNULL(SUM(mabrd.wForeignTranHKD), 0) AS wAmt
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE mabrd.wForeignTranHKD > 0
			   AND mabrd.wYearMth = @sCurYearMth
		  GROUP BY tl.wUsrRiD,
				 tl.wTeamRID
	   )
	   UPDATE sta
	   SET
		  sta.wArea_Foreign = d.wAmt,
		  sta.wArea_ForeignCnt = d.wAgentCnt
	   FROM #sTmpAchieve AS sta
	   INNER JOIN cteData AS d ON d.wTeamRID = sta.wTeamRID
							AND d.wUsrRiD = sta.wUsrRid;

    END;

    --Top
    BEGIN

	   --SELECT * FROM #sTmpAgentList AS stal;
	   --SELECT * FROM #sTmpAgentListAmt AS stala;
	   --SELECT * FROM #sTmpRtnTable AS strt;
	   --SELECT * FROM #sTeamTarget AS stt;

	   -- KPI 比例
	   WITH cteOnDutyRatio AS
	   (
		  SELECT
			 srtt.wUsrRid,
			 srtt.wTeamRID,
			 ISNULL(MAX(stt.wPoint), 0) AS wPoint
		  FROM #sRtnTableTmp AS srtt
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_ONDUTY_RATIO_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE IIF(srtt.wTotalAgent = 0, 0, (CAST(srtt.wActiveAgent AS NUMERIC(18, 4)) / CAST(srtt.wTotalAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY srtt.wUsrRid,
				 srtt.wTeamRID
	   )
	   UPDATE srtt
	   SET srtt.wKPI_ONDUTY = onduty.wPoint
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN cteOnDutyRatio AS onduty ON onduty.wUsrRid = srtt.wUsrRid
									  AND onduty.wTeamRID = srtt.wTeamRID;

	   -- KPI 地區
	   WITH cteAreaMacau AS
	   (
		  SELECT
			 sta.wUsrRid,
			 sta.wTeamRID
		  FROM #sTmpAchieve AS sta
		  INNER JOIN #sRtnTableTmp AS srtt2 ON srtt2.wTeamRID = sta.wTeamRID
									    AND srtt2.wUsrRid = sta.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_MACAU'
									 --AND sta.wTeamRID = stt.wTeamRid
									 AND stt.wTeamRid = 0
		  WHERE IIF(srtt2.wActiveAgent = 0, 0, (CAST(sta.wArea_MacauCnt AS NUMERIC(18, 4)) / CAST(srtt2.wActiveAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY sta.wUsrRid,
				 sta.wTeamRID
	   ),
		   cteAreaPhilippines AS
	   (
		  SELECT
			 sta.wUsrRid,
			 sta.wTeamRID
		  FROM #sTmpAchieve AS sta
		  INNER JOIN #sRtnTableTmp AS srtt2 ON srtt2.wTeamRID = sta.wTeamRID
									    AND srtt2.wUsrRid = sta.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_PHILIPPINES'
									 --AND sta.wTeamRID = stt.wTeamRid
									 AND stt.wTeamRid = 0
		  WHERE IIF(srtt2.wActiveAgent = 0, 0, (CAST(sta.wArea_PhilippinesCnt AS NUMERIC(18, 4)) / CAST(srtt2.wActiveAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY sta.wUsrRid,
				 sta.wTeamRID
	   ),
		   cteAreaKorea AS
	   (
		  SELECT
			 sta.wUsrRid,
			 sta.wTeamRID
		  FROM #sTmpAchieve AS sta
		  INNER JOIN #sRtnTableTmp AS srtt2 ON srtt2.wTeamRID = sta.wTeamRID
									    AND srtt2.wUsrRid = sta.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_KOREA'
									 --AND sta.wTeamRID = stt.wTeamRid
									 AND stt.wTeamRid = 0
		  WHERE IIF(srtt2.wActiveAgent = 0, 0, (CAST(sta.wArea_KoreaCnt AS NUMERIC(18, 4)) / CAST(srtt2.wActiveAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY sta.wUsrRid,
				 sta.wTeamRID
	   ),
		   cteAreaVietnam AS
	   (
		  SELECT
			 sta.wUsrRid,
			 sta.wTeamRID
		  FROM #sTmpAchieve AS sta
		  INNER JOIN #sRtnTableTmp AS srtt2 ON srtt2.wTeamRID = sta.wTeamRID
									    AND srtt2.wUsrRid = sta.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_VIETNAM'
									 --AND sta.wTeamRID = stt.wTeamRid
									 AND stt.wTeamRid = 0
		  WHERE IIF(srtt2.wActiveAgent = 0, 0, (CAST(sta.wArea_VietnamCnt AS NUMERIC(18, 4)) / CAST(srtt2.wActiveAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY sta.wUsrRid,
				 sta.wTeamRID
	   ),
		   cteAreaAustralia AS
	   (
		  SELECT
			 sta.wUsrRid,
			 sta.wTeamRID
		  FROM #sTmpAchieve AS sta
		  INNER JOIN #sRtnTableTmp AS srtt2 ON srtt2.wTeamRID = sta.wTeamRID
									    AND srtt2.wUsrRid = sta.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_AUSTRALIA'
									 --AND sta.wTeamRID = stt.wTeamRid
									 AND stt.wTeamRid = 0
		  WHERE IIF(srtt2.wActiveAgent = 0, 0, (CAST(sta.wArea_AustraliaCnt AS NUMERIC(18, 4)) / CAST(srtt2.wActiveAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY sta.wUsrRid,
				 sta.wTeamRID
	   ),
		   cteAreaCambodia AS
	   (
		  SELECT
			 sta.wUsrRid,
			 sta.wTeamRID
		  FROM #sTmpAchieve AS sta
		  INNER JOIN #sRtnTableTmp AS srtt2 ON srtt2.wTeamRID = sta.wTeamRID
									    AND srtt2.wUsrRid = sta.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_CAMBODIA'
									 --AND sta.wTeamRID = stt.wTeamRid
									 AND stt.wTeamRid = 0
		  WHERE IIF(srtt2.wActiveAgent = 0, 0, (CAST(sta.wArea_CambodiaCnt AS NUMERIC(18, 4)) / CAST(srtt2.wActiveAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY sta.wUsrRid,
				 sta.wTeamRID
	   ),
		   cteAreaForeign AS
	   (
		  SELECT
			 sta.wUsrRid,
			 sta.wTeamRID
		  FROM #sTmpAchieve AS sta
		  INNER JOIN #sRtnTableTmp AS srtt2 ON srtt2.wTeamRID = sta.wTeamRID
									    AND srtt2.wUsrRid = sta.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_FOREIGNTOUR'
									 --AND sta.wTeamRID = stt.wTeamRid
									 AND stt.wTeamRid = 0
		  WHERE IIF(srtt2.wActiveAgent = 0, 0, (CAST(sta.wArea_ForeignCnt AS NUMERIC(18, 4)) / CAST(srtt2.wActiveAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY sta.wUsrRid,
				 sta.wTeamRID
	   ),
		   cteAreaCnt AS
	   (
		  SELECT
			 d.wUsrRid,
			 d.wTeamRID,
			 COUNT(1) AS wCnt
		  FROM
		  (	 SELECT *
			 FROM cteAreaMacau
			 UNION ALL
			 SELECT *
			 FROM cteAreaPhilippines
			 UNION ALL
			 SELECT *
			 FROM cteAreaKorea
			 UNION ALL
			 SELECT *
			 FROM cteAreaVietnam
			 UNION ALL
			 SELECT *
			 FROM cteAreaAustralia
			 UNION ALL
			 SELECT *
			 FROM cteAreaCambodia
			 UNION ALL
			 SELECT *
			 FROM cteAreaForeign
		  ) AS d
		  GROUP BY d.wUsrRid,
				 d.wTeamRID
	   ),
		   ctePoint AS
	   (
		  SELECT
			 srtt.wUsrRid,
			 srtt.wTeamRID,
			 ISNULL(MAX(stt.wPoint), 0) AS wPoint
		  FROM #sRtnTableTmp AS srtt
		  LEFT JOIN cteAreaCnt AS cac ON cac.wTeamRID = srtt.wTeamRID
								   AND cac.wUsrRid = srtt.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE ISNULL(cac.wCnt, 0) >= stt.wTarget
		  GROUP BY srtt.wUsrRid,
				 srtt.wTeamRID
	   )
	   UPDATE srtt
	   SET srtt.wKPI_AREA = p.wPoint
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN ctePoint AS p ON p.wUsrRid = srtt.wUsrRid
							 AND p.wTeamRID = srtt.wTeamRID;

	   --			 SELECT * FROM #sRtnTableTmp AS srtt
	   --INNER JOIN #sTmpAchieve AS sta ON sta.wUsrRid = srtt.wUsrRid
	   --					 AND sta.wTeamRID = srtt.wTeamRID;

	   -- KPI 產品
	   WITH cteProductRatio AS
	   (
		  SELECT
			 srtt.wUsrRid,
			 srtt.wTeamRID,
			 'OPERATE' AS wType,
			 IIF(MAX(srtt.wActiveAgent) = 0, 0, ISNULL(CAST(MAX(sta.wTotalRollingOperateCnt) AS NUMERIC(18, 4)), 0) / CAST(MAX(srtt.wActiveAgent) AS NUMERIC(18, 4))) * 100.0 AS wRatio
		  FROM #sRtnTableTmp AS srtt
		  INNER JOIN #sTmpAchieve AS sta ON sta.wUsrRid = srtt.wUsrRid
									 AND sta.wTeamRID = srtt.wTeamRID
		  GROUP BY srtt.wUsrRid,
				 srtt.wTeamRID
		  UNION
		  SELECT
			 srtt.wUsrRid,
			 srtt.wTeamRID,
			 'CNY' AS wType,
			 IIF(MAX(srtt.wActiveAgent) = 0, 0, ISNULL(CAST(MAX(sta.wTotalRollingCNYCnt) AS NUMERIC(18, 4)), 0) / CAST(MAX(srtt.wActiveAgent) AS NUMERIC(18, 4))) * 100.0 AS wRatio
		  FROM #sRtnTableTmp AS srtt
		  INNER JOIN #sTmpAchieve AS sta ON sta.wUsrRid = srtt.wUsrRid
									 AND sta.wTeamRID = srtt.wTeamRID
		  GROUP BY srtt.wUsrRid,
				 srtt.wTeamRID
		  UNION
		  SELECT
			 srtt.wUsrRid,
			 srtt.wTeamRID,
			 'TELB' AS wType,
			 IIF(MAX(srtt.wActiveAgent) = 0, 0, ISNULL(CAST(MAX(sta.wTotalRollingTelCnt) AS NUMERIC(18, 4)), 0) / CAST(MAX(srtt.wActiveAgent) AS NUMERIC(18, 4))) * 100.0 AS wRatio
		  FROM #sRtnTableTmp AS srtt
		  INNER JOIN #sTmpAchieve AS sta ON sta.wUsrRid = srtt.wUsrRid
									 AND sta.wTeamRID = srtt.wTeamRID
		  GROUP BY srtt.wUsrRid,
				 srtt.wTeamRID
	   ),
		   ctePoint AS
	   (
		  SELECT
			 d.wUsrRid,
			 d.wTeamRID,
			 MIN(d.wPoint) AS wPoint
		  FROM
		  (	 SELECT
				strt.wUsrRid,
				strt.wTeamRID,
				ISNULL(MAX(stt.wPoint), 0) AS wPoint
			 FROM cteProductRatio AS strt
			 INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_PRODUCT_OPERATE_%'
										--AND stt.wTeamRid = strt.wTeamRID
										AND stt.wTeamRid = 0
			 WHERE strt.wType = 'OPERATE'
				  AND strt.wRatio >= stt.wTarget
			 GROUP BY strt.wUsrRid,
					strt.wTeamRID
			 UNION
			 SELECT
				strt.wUsrRid,
				strt.wTeamRID,
				ISNULL(MAX(stt.wPoint), 0) AS wPoint
			 FROM cteProductRatio AS strt
			 INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_PRODUCT_CNY_%'
										--AND stt.wTeamRid = strt.wTeamRID
										AND stt.wTeamRid = 0
			 WHERE strt.wType = 'CNY'
				  AND strt.wRatio >= stt.wTarget
			 GROUP BY strt.wUsrRid,
					strt.wTeamRID
			 UNION
			 SELECT
				strt.wUsrRid,
				strt.wTeamRID,
				ISNULL(MAX(stt.wPoint), 0) AS wPoint
			 FROM cteProductRatio AS strt
			 INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_PRODUCT_TELB_%'
										--AND stt.wTeamRid = strt.wTeamRID
										AND stt.wTeamRid = 0
			 WHERE strt.wType = 'TELB'
				  AND strt.wRatio >= stt.wTarget
			 GROUP BY strt.wUsrRid,
					strt.wTeamRID
		  ) AS d
		  GROUP BY d.wUsrRid,
				 d.wTeamRID
	   )
	   UPDATE srtt
	   SET srtt.wKPI_PRODUCT = p.wPoint
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN ctePoint AS p ON p.wUsrRid = srtt.wUsrRid
							 AND p.wTeamRID = srtt.wTeamRID;

	   -- KPI 入場天數
	   DECLARE
		  @pAgentListXML  XML,
		  @pMinMeetTarget INT;

	   SET @pAgentListXML = (SELECT DISTINCT stgll.wAgentCodeIn FROM #sTmpGrpLevelList AS stgll FOR XML RAW('Record'), ROOT('DataSet'));

	   INSERT INTO #sTmpInDay
	   EXEC spq.GetMDInDay @pYearMth = @pYearMth, -- varchar(6)
	   @pMinMeetTarget = 3, -- int
	   @pAgentListXML = @pAgentListXML; -- xml

	   --SELECT
	   --DISTINCT
	   --stgll.wUsrRiD,
	   --stgll.wTeamRID,
	   --stgll.wLvlAgentCodeIn,
	   --stgll.wAgentCodeIn,
	   --stid.wMaxCnt
	   --FROM #sTmpGrpLevelList AS stgll
	   --INNER JOIN #sTmpInDay AS stid ON stid.wAgentCodeIn = stgll.wAgentCodeIn; RETURN;

	   WITH cteData AS
	   (
		  SELECT DISTINCT
			 stgll.wUsrRiD,
			 stgll.wTeamRID,
			 stgll.wLvlAgentCodeIn,
			 stgll.wAgentCodeIn,
			 stid.wMaxCnt
		  FROM #sTmpGrpLevelList AS stgll
		  INNER JOIN #sTmpInDay AS stid ON stid.wAgentCodeIn = stgll.wAgentCodeIn
	   ),
		   cteInDay AS
	   (
		  SELECT
			 stgll.wUsrRiD,
			 stgll.wTeamRID,
			 stgll.wLvlAgentCodeIn,
			 SUM(stgll.wMaxCnt) AS wInDayCnt
		  FROM cteData AS stgll
		  GROUP BY stgll.wUsrRiD,
				 stgll.wTeamRID,
				 stgll.wLvlAgentCodeIn
	   ),
		   cteTargetCnt AS
	   (
		  SELECT
			 srtt.wUsrRid,
			 srtt.wTeamRID,
			 IIF(srtt.wActiveAgent = 0, 0, (CAST(COUNT(DISTINCT cac.wLvlAgentCodeIn) AS NUMERIC(18, 4)) / CAST(srtt.wActiveAgent AS NUMERIC(18, 4))) * 100.0) AS wRatio
		  FROM #sRtnTableTmp AS srtt
		  INNER JOIN cteInDay AS cac ON srtt.wUsrRid = cac.wUsrRiD
								  AND srtt.wTeamRID = cac.wTeamRID
		  INNER JOIN #sTeamTarget AS avgt ON avgt.wType = 'KPI_AVG_AGENT_INPLACE'
									  AND avgt.wTeamRid = 0
		  WHERE cac.wInDayCnt >= avgt.wTarget
		  GROUP BY srtt.wUsrRid,
				 srtt.wTeamRID,
				 srtt.wActiveAgent
	   ),
		   ctePoint AS
	   (
		  SELECT
			 rt.wUsrRid,
			 rt.wTeamRID,
			 ISNULL(MAX(stt.wPoint), 0) AS wPoint
		  FROM #sRtnTableTmp AS rt
		  LEFT JOIN cteTargetCnt AS ctc ON ctc.wUsrRid = rt.wUsrRid
									AND ctc.wTeamRID = rt.wTeamRID
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_INPLACE_RATIO_T%'
									 --AND stt.wTeamRid = rt.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE CAST(ISNULL(ctc.wRatio, 0) AS NUMERIC(18, 4)) >= stt.wTarget
		  GROUP BY rt.wUsrRid,
				 rt.wTeamRID
	   )
	   UPDATE srtt
	   SET srtt.wKPI_INPLACE = p.wPoint
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN ctePoint AS p ON p.wUsrRid = srtt.wUsrRid
							 AND p.wTeamRID = srtt.wTeamRID;


	   -- KPI 新批額
	   WITH cteAllCreditTran AS
	   (
		  SELECT
			 ect.RowID,
			 ect.wAgentCodeIn,
			 ect.wCurDateTime,
			 ect.wCreditAmt,
			 ect.wCreditCapitalAmt,
			 ect.wCreditAmtYellow,
			 ect.wCreditAmtForeign,
			 ect.wCapitalAmt,
			 ect.wMasterCasinoCreditAmt
		  FROM dbo.eCreditTran AS ect WITH (NOLOCK)
		  UNION ALL
		  SELECT
			 vct.RowID,
			 vct.wAgentCodeIn,
			 vct.wCurDateTime,
			 vct.wCreditAmt,
			 vct.wCreditCapitalAmt,
			 vct.wCreditAmtYellow,
			 vct.wCreditAmtForeign,
			 vct.wCapitalAmt,
			 vct.wMasterCasinoCreditAmt
		  FROM arch.vwCreditTran AS vct WITH (NOLOCK)
	   ),
		   cteLastCreditTran AS
	   (	   --獲取每個月之前最後一次信貸的時間
		  SELECT
			 ct.wAgentCodeIn,
			 MAX(ct.wCurDateTime) AS wMaxCurDateTime
		  FROM cteAllCreditTran ct
		  INNER JOIN #sUniLevelAgentLst tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
		  WHERE ct.wCurDateTime < @sCurMonthStartDate
		  GROUP BY ct.wAgentCodeIn
	   ),
		   cteLastCreditTranAmt AS
	   (	   --獲取每個月之前最後一次額度
		  SELECT
			 lct.wAgentCodeIn,
			 (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)) AS wLastCreditAmt
		  FROM cteLastCreditTran lct
		  INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = lct.wAgentCodeIn
		  WHERE ct.wCurDateTime = lct.wMaxCurDateTime
	   ),
		   cteCurCreditTran AS
	   (	   --獲取每個月最開始的信貸時間
		  SELECT
			 ct.wAgentCodeIn,
			 MIN(ct.wCurDateTime) AS wMinCurDateTime
		  FROM cteAllCreditTran ct
		  INNER JOIN #sUniLevelAgentLst tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
		  WHERE (ct.wCurDateTime
			   BETWEEN @sCurMonthStartDate AND @sCurMonthEndDateTime
			   )
			   AND (	 ct.wCreditAmt > 0
					 OR ct.wCreditCapitalAmt > 0
					 OR ct.wCapitalAmt > 0
					 OR ct.wMasterCasinoCreditAmt > 0
				  )
		  GROUP BY ct.wAgentCodeIn
	   ),
		   cteCurCreditTranAmt AS
	   (	   --獲取每個月最開始的信貸金額
		  SELECT
			 cct.wAgentCodeIn,
			 (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)) AS wCurCreditAmt
		  FROM cteCurCreditTran cct
		  INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = cct.wAgentCodeIn
		  WHERE ct.wCurDateTime = cct.wMinCurDateTime
	   ),
		   cteAgentCnt AS
	   (	   --如果這個月之前的信貸額為0,這個月又有信貸，即為新增。   如果這個月之前一直有信貸額，這個這個月也算有信貸額
		  SELECT
			 IIF(lcta.wLastCreditAmt > 0 OR (lcta.wLastCreditAmt = 0 AND ccta.wCurCreditAmt > 0),
				1,
				0) AS wTotalAgentCnt,
			 IIF(lcta.wLastCreditAmt > 0 OR (lcta.wLastCreditAmt = 0 AND ccta.wCurCreditAmt > 0),
				tala.wAgentCodeIn,
				'') AS wTotalAgentCodeIn,
			 IIF(lcta.wLastCreditAmt = 0 AND ccta.wCurCreditAmt > 0,
				1,
				0) AS wNewAgentCnt,
			 IIF(lcta.wLastCreditAmt = 0 AND ccta.wCurCreditAmt > 0,
				tala.wAgentCodeIn,
				'') AS wNewAgentCodeIn
		  FROM #sUniLevelAgentLst AS tala
		  LEFT JOIN cteLastCreditTranAmt lcta ON lcta.wAgentCodeIn = tala.wAgentCodeIn
		  LEFT JOIN cteCurCreditTranAmt ccta ON ccta.wAgentCodeIn = tala.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT
			 staf.wUsrRiD,
			 staf.wTeamRID,
			 ISNULL(COUNT(DISTINCT staf.wAgentCodeIn), 0) AS wNewAgentCnt
		  FROM cteAgentCnt cac
		  INNER JOIN #sTmpAgentFollow AS staf ON cac.wNewAgentCodeIn = staf.wAgentCodeIn
		  GROUP BY staf.wUsrRiD,
				 staf.wTeamRID
	   ),
		   ctePoint AS
	   (
		  SELECT
			 d.wUsrRiD,
			 d.wTeamRID,
			 ISNULL(MAX(stt.wPoint), 0) AS wPoint,
			 ISNULL(MAX(d.wNewAgentCnt), 0) AS wCurrentMonthNewMarkerAgentCnt
		  FROM cteResult AS d
		  INNER JOIN #sTeamTarget AS stt ON stt.wType = 'KPI_NEW_MARKER_AGENT'
									 --AND stt.wTeamRid = d.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE d.wNewAgentCnt >= stt.wTarget
		  GROUP BY d.wUsrRiD,
				 d.wTeamRID
	   )
	   UPDATE srtt
	   SET
		  srtt.wKPI_NEW_MARKER_AGENT = p.wPoint,
		  srtt.wNEW_MARKER_AGENT_CNT = p.wCurrentMonthNewMarkerAgentCnt
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN ctePoint AS p ON p.wUsrRiD = srtt.wUsrRid
							 AND p.wTeamRID = srtt.wTeamRID;

	   -- KPI 預約比例
	   WITH cteAllRollTran AS
	   (
		  SELECT
			 ert.wTranNo,
			 ert.wAgentCodeIn
		  FROM dbo.eRollTran ert WITH (NOLOCK)
		  WHERE SUBSTRING(ert.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  UNION ALL
		  SELECT
			 vert.wTranNo,
			 vert.wAgentCodeIn
		  FROM arch.vwRollTran vert WITH (NOLOCK)
		  WHERE SUBSTRING(vert.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   ),
		   cteAllMDContactNotes AS
	   (
		  SELECT emcn.wRollTranNo, emcn.wIsValid FROM dbo.eMDContactNotes AS emcn
		  UNION ALL
		  SELECT vmcn.wRollTranNo, vmcn.wIsValid FROM arch.vwMDContactNotes AS vmcn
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
				 stgll.wTeamRID
	   ),
		   ctePoint AS
	   (
		  SELECT
			 srtt.wUsrRid,
			 srtt.wTeamRID,
			 ISNULL(MAX(stt.wPoint), 0) AS wPoint
		  FROM #sRtnTableTmp AS srtt
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_BOOKING_AGENT_RATIO_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  LEFT JOIN cteBookingAgent AS cba ON srtt.wUsrRid = cba.wUsrRiD
									   AND srtt.wTeamRID = cba.wTeamRID
		  WHERE IIF(srtt.wActiveAgent = 0, 0, (CAST(ISNULL(cba.wCnt, 0) AS NUMERIC(18, 4)) / CAST(srtt.wActiveAgent AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget
		  GROUP BY srtt.wUsrRid,
				 srtt.wTeamRID
	   )
	   UPDATE srtt
	   SET srtt.wKPI_BOOKING_AGENT_RATIO = p.wPoint
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN ctePoint AS p ON p.wUsrRid = srtt.wUsrRid
							 AND p.wTeamRID = srtt.wTeamRID
	   WHERE srtt.wGroupID = 'PLAYER';

	   -- KPI 轉碼倍數
	   WITH cteRollingRatio AS
	   (
		  SELECT
			 tala.wUsrRid,
			 tala.wTeamRID,
			 IIF(ISNULL(SUM(tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCapitalAmt + tala.wMasterCasinoCreditAmt), 0) = 0,
				0,
				(ISNULL(SUM(ISNULL(tala.wRollingHKD, 0)), 0) / SUM(tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCapitalAmt + tala.wMasterCasinoCreditAmt))) * 100 AS RollingRatio
		  FROM #sTmpAgentListAmt tala
		  GROUP BY tala.wUsrRid,
				 tala.wTeamRID
	   ),
		   ctePoint AS
	   (
		  SELECT
			 crr.wUsrRid,
			 crr.wTeamRID,
			 ISNULL(MAX(stt.wPoint), 0) AS wPoint,
			 ISNULL(MAX(crr.RollingRatio), 0) AS wRollingRatio
		  FROM cteRollingRatio AS crr
		  LEFT JOIN #sTeamTarget AS stt ON stt.wType = 'KPI_ROLLING_RATIO'
									--AND stt.wTeamRid = crr.wTeamRID
									AND stt.wTeamRid = 0
									AND crr.RollingRatio >= stt.wTarget
		  --WHERE RollingRatio >= stt.wTarget
		  GROUP BY crr.wUsrRid,
				 crr.wTeamRID
	   )
	   UPDATE srtt
	   SET
		  srtt.wKPI_ROLLIG_RATIO = p.wPoint,
		  srtt.wROLLIG_RATIO = wRollingRatio
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN ctePoint AS p ON p.wUsrRid = srtt.wUsrRid
							 AND p.wTeamRID = srtt.wTeamRID;

	   -- KPI 收帳率

	   WITH cteAllMarkerRtn AS
	   (
		  SELECT
			 rtn.wAgentCodeIn,
			 SUM(rtn.wAmountHKD) AS wAmountHKD
		  FROM
		  (	 SELECT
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
			 WHERE @sUseArchRollTran = 'Y'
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
	   )
	   SELECT * INTO #sAllMarkerRtn FROM cteAllMarkerRtn;

	   WITH cteAllMarker AS
	   (
		  SELECT
			 iou.wAgentCodeIn AS wAgentCodeIn,
			 SUM(iou.wAmountHKD) AS wAmountHKD,
			 iou.wRollSource
		  FROM
		  (	 SELECT
				stgll.wAgentCodeIn,
				SUM(eit.wAmountHKD) AS wAmountHKD,
				eit.wRollSource
			 FROM dbo.eIOUTran AS eit
			 INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 GROUP BY stgll.wAgentCodeIn,
					eit.wRollSource
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				SUM(eit.wAmountHKD) AS wAmountHKD,
				eit.wRollSource
			 FROM arch.vwIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE @sUseArchRollTran = 'Y'
				  AND eit.wTranType IN ('IO', 'SO', 'CIO','PO')
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 GROUP BY stgll.wAgentCodeIn,
					eit.wRollSource
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				SUM(eit.wAmountHKD) AS wAmountHKD,
				eit.wRollSource
			 FROM dbo.eSpecialIOUTran AS eit
			 INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 GROUP BY stgll.wAgentCodeIn,
					eit.wRollSource
			 UNION ALL
			 SELECT
				stgll.wAgentCodeIn,
				SUM(eit.wAmountHKD) AS wAmountHKD,
				eit.wRollSource
			 FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sAgentList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE @sUseArchSpecialIOUTran = 'Y'
				  AND eit.wTranType IN ('IO', 'SO', 'CIO')
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 GROUP BY stgll.wAgentCodeIn,
					eit.wRollSource
		  ) AS iou
		  GROUP BY iou.wAgentCodeIn,
				 iou.wRollSource
	   )
	   SELECT * INTO #sAllMarker FROM cteAllMarker;

	   WITH cteAllMarkerSum AS
	   (
		  SELECT sam.wAgentCodeIn, SUM(sam.wAmountHKD) AS wAmountHKD FROM #sAllMarker AS sam GROUP BY sam.wAgentCodeIn
	   ),
		   cteIOUAndRTN AS
	   (
		  SELECT DISTINCT
			 stal.wAgentCodeIn,
			 ISNULL(cam.wAmountHKD, 0) AS wIOU,
			 ISNULL(camr.wAmountHKD, 0) AS wRtn
		  FROM #sAgentList AS stal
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
		  FROM #sTmpAgentList fa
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
	   ),
		   ctePoint AS
	   (
		  SELECT
			 srtt.wTeamRID,
			 ISNULL(MAX(stt.wPoint), 0) AS wPoint,
			 ISNULL(MAX(cam.wIOURtnRatio), 0) AS wRatio
		  FROM #sRtnTableTmp AS srtt
		  LEFT JOIN cteResult AS cam ON cam.wTeamRID = srtt.wTeamRID
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_MARKER_RTN_RATIO_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE cam.wIOURtnRatio >= stt.wTarget
		  GROUP BY srtt.wTeamRID
	   )
	   UPDATE srtt
	   SET
		  srtt.wKPI_MARKER_RTN_RATIO = p.wPoint,
		  srtt.wMARKER_RTN_RATIO = wRatio
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN ctePoint AS p ON p.wTeamRID = srtt.wTeamRID;

	   WITH cteData AS
	   (
		  SELECT
			 srtt.wUsrRid,
			 srtt.wTeamRID,
			 MAX((CASE stt.wType WHEN 'KPI_ITEM_AREA_RATIO_' + srtt.wGroupID THEN stt.wTarget ELSE 0 END) / 100 * srtt.wKPI_AREA)
			 + MAX((CASE stt.wType WHEN 'KPI_ITEM_PRODUCT_RATIO_' + srtt.wGroupID THEN stt.wTarget ELSE 0 END) / 100 * srtt.wKPI_PRODUCT)
			 + MAX((CASE stt.wType WHEN 'KPI_ITEM_INPLACE_RATIO_' + srtt.wGroupID THEN stt.wTarget ELSE 0 END) / 100 * srtt.wKPI_INPLACE)
			 + MAX((CASE stt.wType WHEN 'KPI_ITEM_ONDUTY_RATIO_' + srtt.wGroupID THEN stt.wTarget ELSE 0 END) / 100 * srtt.wKPI_ONDUTY)
			 + MAX((CASE stt.wType WHEN 'KPI_ITEM_BOOKING_RATIO_' + srtt.wGroupID THEN stt.wTarget ELSE 0 END) / 100 * srtt.wKPI_BOOKING_AGENT_RATIO) AS wTotalPoint,
			 MAX(srtt.wKPI_NEW_MARKER_AGENT) * 0.05 + MAX(srtt.wKPI_ROLLIG_RATIO) * 0.05 + MAX(srtt.wKPI_MARKER_RTN_RATIO) AS wBouns
		  FROM #sRtnTableTmp AS srtt
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_ITEM_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  GROUP BY srtt.wUsrRid,
				 srtt.wTeamRID
	   )
	   UPDATE srtt
	   SET
		  srtt.wKPI_TOTAL = p.wTotalPoint,
		  srtt.wKPI_BOUNS = p.wBouns,
		  srtt.wKPI_FINAL_TOTAL = p.wTotalPoint + p.wBouns
	   FROM #sRtnTableTmp AS srtt
	   INNER JOIN cteData AS p ON p.wUsrRid = srtt.wUsrRid
							AND p.wTeamRID = srtt.wTeamRID;


    END;

    --SELECT * FROM #sTmpAchieve AS sta;

    -- 約見/飯局 /不達標 完成度
    BEGIN
	   INSERT INTO #sDinnerMeetingCnt
	   EXEC spq.GetMD_AgentDataAnalysis_V2_Manage_Dinner_Count @pUsrRid = @pUsrRid, -- bigint
	   @pYearMth = @pYearMth, -- varchar(6)
	   @pLineGrp = @pLineGrp, -- nvarchar(10)
	   @pRole = 'LEADER', -- varchar(30)
	   @pTeamRID = @pTeamRID, -- bigint
	   @pGroupby = 'M';

	   INSERT INTO #sDinnerMeetingCnt
	   EXEC spq.GetMD_AgentDataAnalysis_V2_Manage_Meeting_Count @pUsrRid = @pUsrRid, -- bigint
	   @pYearMth = @pYearMth, -- varchar(6)
	   @pLineGrp = @pLineGrp, -- nvarchar(10)
	   @pRole = 'LEADER', -- varchar(30)
	   @pTeamRID = @pTeamRID, -- bigint
	   @pGroupby = 'M';

	   WITH cteDinnerMeetingSum AS
	   (
		  SELECT
			 sdmc.wRefRID,
			 CAST(SUM(sdmc.wComplete) AS NUMERIC(18, 3)) AS wComplete,
			 CAST(SUM(sdmc.wInComplete) AS NUMERIC(18, 3)) AS wInComplete
		  FROM #sDinnerMeetingCnt AS sdmc
		  GROUP BY sdmc.wRefRID
	   ),
		   ctePoint AS
	   (
		  SELECT
			 srtt.wUsrRid,
			 ISNULL(MIN(stt.wPoint), 0) AS wPoint,
			 MAX(IIF(dms.wInComplete + dms.wComplete = 0, 0, dms.wInComplete / (dms.wInComplete + dms.wComplete))) AS wRatio
		  FROM #sRtnTableTmp AS srtt
		  LEFT JOIN cteDinnerMeetingSum AS dms ON dms.wRefRID = srtt.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_DINMEETINCOMP_RATIO_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE IIF(dms.wInComplete + dms.wComplete = 0, 0, dms.wInComplete / (dms.wInComplete + dms.wComplete)) * 100 >= stt.wTarget
		  GROUP BY srtt.wUsrRid
	   )
	   UPDATE srt
	   SET
		  srt.wDinnerMeetingInCompleteRatio = p.wRatio,
		  srt.wKPIDinnerMeetingInCompleteRatio = p.wPoint
	   FROM #sRtnTableTmp AS srt
	   INNER JOIN ctePoint AS p ON p.wUsrRid = srt.wUsrRid;

    END;

    -- 戶口自助訂務比例
    WITH cteData AS
    (
	   SELECT
		  stal.wUsrRiD,
		  CAST(SUM(stala.wBookingCnt) AS NUMERIC(18, 4)) AS wBookingCnt,
		  CAST(SUM(stala.wFollowBookingCnt) AS NUMERIC(18, 4)) AS wFollowBookingCnt
	   FROM #sTmpAgentList AS stal
	   INNER JOIN #sTmpAgentListAmt AS stala ON stala.wAgentCodeIn = stal.wAgentCodeIn
	   GROUP BY stal.wUsrRiD
    ),
	    ctePoint AS
    (
	   SELECT
		  srtt.wUsrRid,
		  ISNULL(MIN(stt.wPoint), 0) AS wPoint,
		  MAX(IIF(d.wBookingCnt = 0, 0, (d.wBookingCnt - d.wFollowBookingCnt) / d.wBookingCnt)) AS wRatio
	   FROM #sRtnTableTmp AS srtt
	   LEFT JOIN cteData AS d ON d.wUsrRiD = srtt.wUsrRid
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_NONFOLLOWBKING_RATIO_%'
								  --AND stt.wTeamRid = srtt.wTeamRID
								  AND stt.wTeamRid = 0
	   WHERE IIF(d.wBookingCnt = 0, 0, (d.wBookingCnt - d.wFollowBookingCnt) / d.wBookingCnt) * 100 >= stt.wTarget
	   GROUP BY srtt.wUsrRid
    )
    UPDATE srt
    SET srt.wNonFollowBookingRatio = p.wRatio, srt.wKPINonFollowBookingRatio = p.wPoint
    FROM #sRtnTableTmp AS srt
    INNER JOIN ctePoint AS p ON p.wUsrRid = srt.wUsrRid
						  AND srt.wGroupID = 'PLAYER';

    -- 開工戶口資料完成度
    WITH cteRollTran AS
    (
	   SELECT
		  rt.wAgentCodeIn,
		  rt.wTranNo
	   FROM dbo.eRollTran rt WITH (NOLOCK)
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   UNION ALL
	   SELECT
		  rt.wAgentCodeIn,
		  rt.wTranNo
	   FROM arch.vwRollTran rt WITH (NOLOCK)
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
    ),
	    cteMDContactNote AS
    (
	   SELECT emn.wRollTranNo FROM dbo.eMDContactNotes emn WHERE emn.wIsValid = 'Y'
	   UNION ALL
	   SELECT emn.wRollTranNo FROM arch.vwMDContactNotes emn WHERE emn.wIsValid = 'Y'
    ),
	    cteAgentValidCount AS
    (
	   SELECT
		  tal.wUsrRiD,
		  CAST(COUNT(DISTINCT tal.wAgentCodeIn) AS NUMERIC(18, 4)) AS wValidCnt,
		  CAST(COUNT(IIF(ISNULL(ma.wNickName, '') <> '' AND ISNULL(ma.wNationality, '') <> '' AND ISNULL(mae.wProvinceCode, '') <> '', NULL, 1)) AS NUMERIC(18, 4)) AS wInCompleteInfoCnt
	   FROM #sTmpAgentList tal
	   INNER JOIN cteRollTran crt ON (crt.wAgentCodeIn = tal.wAgentCodeIn)
	   INNER JOIN cteMDContactNote cmn ON (cmn.wRollTranNo = crt.wTranNo)
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = crt.wAgentCodeIn
	   INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	   GROUP BY tal.wUsrRiD
    ),
	    ctePoint AS
    (
	   SELECT
		  srtt.wUsrRid,
		  ISNULL(MIN(stt.wPoint), 0) AS wPoint,
		  MAX(IIF(cavc.wValidCnt = 0,
				0,
				cavc.wInCompleteInfoCnt / cavc.wValidCnt)
			) AS wRatio
	   FROM #sRtnTableTmp AS srtt
	   LEFT JOIN cteAgentValidCount AS cavc ON cavc.wUsrRiD = srtt.wUsrRid
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_ACTAGINFOCOMP_RATIO_%'
								  --AND stt.wTeamRid = srtt.wTeamRID
								  AND stt.wTeamRid = 0
	   WHERE IIF(cavc.wValidCnt = 0,
			   0,
			   cavc.wInCompleteInfoCnt / cavc.wValidCnt) * 100 >= stt.wTarget
	   GROUP BY srtt.wUsrRid
    )
    UPDATE rt
    SET rt.wActiveAgentInfoCompleteRatio = p.wRatio, rt.wKPIActiveAgentInfoCompleteRatio = p.wPoint
    FROM #sRtnTableTmp rt
    INNER JOIN ctePoint p ON (p.wUsrRid = rt.wUsrRid);

    -- 戶口批額使用率
    WITH cteMarker AS
    (
	   SELECT DISTINCT
		  stal.wUsrRiD,
		  sam.wAmountHKD,
		  sam.wRollSource,
		  sam.wAgentCodeIn,
		  stgll.wLvlAgentCodeIn
	   FROM #sAllMarker AS sam
	   INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = sam.wAgentCodeIn
	   INNER JOIN #sTmpAgentList AS stal ON stal.wAgentCodeIn = stgll.wLvlAgentCodeIn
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
		  m.wUsrRiD,
		  m.wLvlAgentCodeIn,
		  SUM(m.wAmountHKD) AS wAmountHKD
	   FROM cteMarker AS m
	   GROUP BY m.wUsrRiD,
			  m.wLvlAgentCodeIn
    ),
	    cteMarkerCnt AS
    (
	   SELECT
		  m.wUsrRiD,
		  CAST(COUNT(DISTINCT m.wLvlAgentCodeIn) AS NUMERIC(18, 4)) AS wCnt
	   FROM cteMarkerSum AS m
	   WHERE m.wAmountHKD > 0
	   GROUP BY m.wUsrRiD
    ),
	    cteCreditCnt AS
    (
	   SELECT
		  stal.wUsrRiD,
		  CAST(COUNT(1) AS NUMERIC(18, 4)) AS wCnt
	   FROM #sTmpAgentListAmt AS stala
	   INNER JOIN #sTmpAgentList AS stal ON stal.wAgentCodeIn = stala.wAgentCodeIn
	   WHERE stala.wCreditAmt > 0
		    OR stala.wCreditCapitalAmt > 0
		    OR stala.wCapitalAmt > 0
		    OR stala.wMasterCasinoCreditAmt > 0
	   GROUP BY stal.wUsrRiD
    ),
	    ctePoint AS
    (
	   SELECT
		  srtt.wUsrRid,
		  ISNULL(MIN(stt.wPoint), 0) AS wPoint,
		  MAX(IIF(cc.wCnt = 0,
				0,
				mc.wCnt / cc.wCnt)
			) AS wRatio
	   FROM #sRtnTableTmp AS srtt
	   LEFT JOIN cteMarkerCnt mc ON mc.wUsrRiD = srtt.wUsrRid
	   LEFT JOIN cteCreditCnt cc ON cc.wUsrRiD = srtt.wUsrRid
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_CREDITUSAGE_RATIO_%'
								  --AND stt.wTeamRid = srtt.wTeamRID
								  AND stt.wTeamRid = 0
	   WHERE IIF(cc.wCnt = 0,
			   0,
			   mc.wCnt / cc.wCnt) * 100 >= stt.wTarget
	   GROUP BY srtt.wUsrRid
    )
    UPDATE rt
    SET rt.wCreditUsageRatio = p.wRatio, rt.wKPICreditUsageRatio = p.wPoint
    FROM #sRtnTableTmp rt
    INNER JOIN ctePoint p ON (p.wUsrRid = rt.wUsrRid)
					    AND rt.wGroupID = 'AGENT';

    --戶口流失率,wAgentLossRatio
    BEGIN
	   WITH cteAllCustWinLossTran AS
	   (
		  SELECT
			 ecwlt.RowID,
			 ecwlt.wRollTranNo,
			 ecwlt.wStartTime
		  FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		  WHERE ecwlt.wStartTime
		  BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime
		  UNION ALL
		  SELECT
			 vcwlt.RowID,
			 vcwlt.wRollTranNo,
			 vcwlt.wStartTime
		  FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
		  WHERE 
		  --dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01')) = 'Y'
		  @sUseArchCustWinLossTran = 'Y'
			   AND vcwlt.wStartTime
			   BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime
	   ),
		   cteAllRollTran AS
	   (
		  SELECT rt.wAgentCodeIn, rt.wTranNo FROM dbo.eRollTran rt
		  UNION ALL
		  SELECT
			 vrt.wAgentCodeIn,
			 vrt.wTranNo
		  FROM arch.vwRollTran vrt
		  WHERE 
		  --dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01')) = 'Y'
		  @sUseArchRollTran2 = 'Y'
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
			 tal.wUsrRiD,
			 COUNT(DISTINCT tal.wAgentCodeIn) AS wCnt
		  FROM #sTmpAgentList tal
		  LEFT JOIN cteRollTranAgent rta ON rta.wLvlAgentCodeIn = tal.wAgentCodeIn
		  WHERE rta.wLvlAgentCodeIn IS NULL
		  GROUP BY tal.wUsrRiD
	   ),
		   ctePoint AS
	   (
		  SELECT
			 srtt.wUsrRid,
			 ISNULL(MIN(stt.wPoint), 0) AS wPoint,
			 MAX(IIF(CAST(srtt.wTotalAgent AS NUMERIC(18, 4)) = 0, 0, ISNULL(CAST(cd.wCnt AS NUMERIC(18, 4)), 0) / CAST(srtt.wTotalAgent AS NUMERIC(18, 4)))) AS wRatio
		  FROM #sRtnTableTmp AS srtt
		  LEFT JOIN cteData AS cd ON cd.wUsrRiD = srtt.wUsrRid
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AGENTLOSS_RATIO_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE IIF(CAST(srtt.wTotalAgent AS NUMERIC(18, 4)) = 0, 0, ISNULL(CAST(cd.wCnt AS NUMERIC(18, 4)), 0) / CAST(srtt.wTotalAgent AS NUMERIC(18, 4))) * 100 >= stt.wTarget
		  GROUP BY srtt.wUsrRid
	   )
	   UPDATE rt
	   SET rt.wAgentLossRatio = p.wRatio, rt.wKPIAgentLossRatio = p.wPoint
	   FROM #sRtnTableTmp rt
	   INNER JOIN ctePoint p ON (rt.wUsrRid = p.wUsrRid);
    END;

    SELECT
	   wUsrRid,
	   wTeamRID,
	   wUsrName,
	   wTeamName,
	   wKPI_FINAL_TOTAL,
	   wKPI_AREA,
	   wKPI_PRODUCT,
	   wKPI_ONDUTY,
	   wKPI_INPLACE,
	   wKPI_BOOKING_AGENT_RATIO,
	   wKPI_TOTAL,
	   wKPI_NEW_MARKER_AGENT,
	   wNEW_MARKER_AGENT_CNT,
	   wKPI_ROLLIG_RATIO,
	   wROLLIG_RATIO,
	   wKPI_MARKER_RTN_RATIO,
	   wMARKER_RTN_RATIO,
	   wKPI_BOUNS,
	   wTotalAgent,
	   wActiveAgent,
	   wActiveNoBookingAgent,
	   wCreditNoContactAgent,
	   wStarNoContactAgent,
	   wDinnerMeetingInCompleteRatio,
	   wAgentLossRatio,
	   wCreditUsageRatio,
	   wNonFollowBookingRatio,
	   wActiveAgentInfoCompleteRatio,
	   wKPIDinnerMeetingInCompleteRatio,
	   wKPIAgentLossRatio,
	   wKPICreditUsageRatio,
	   wKPINonFollowBookingRatio,
	   wKPIActiveAgentInfoCompleteRatio
    FROM #sRtnTableTmp;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
	   DROP TABLE #sTmpAgentListAmt;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
	   DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sAllTeamMembers') IS NOT NULL
	   DROP TABLE #sAllTeamMembers;
    IF OBJECT_ID('tempdb..#sAgentFollow') IS NOT NULL
	   DROP TABLE #sAgentFollow;
    IF OBJECT_ID('tempdb..#sTmpRtnTable') IS NOT NULL
	   DROP TABLE #sTmpRtnTable;
    IF OBJECT_ID('tempdb..#sTeamTarget') IS NOT NULL
	   DROP TABLE #sTeamTarget;
    IF OBJECT_ID('tempdb..#sUniAgentLst') IS NOT NULL
	   DROP TABLE #sUniAgentLst;
    IF OBJECT_ID('tempdb..#sUniLevelAgentLst') IS NOT NULL
	   DROP TABLE #sUniLevelAgentLst;
    IF OBJECT_ID('tempdb..#sTmpAchieve') IS NOT NULL
	   DROP TABLE #sTmpAchieve;
    IF OBJECT_ID('tempdb..#sRtnTableTmp') IS NOT NULL
	   DROP TABLE #sRtnTableTmp;
    IF OBJECT_ID('tempdb..#sTmpInDay') IS NOT NULL
	   DROP TABLE #sTmpInDay;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
	   DROP TABLE #sAgentList;
    IF OBJECT_ID('tempdb..#sIOUAndRTN') IS NOT NULL
	   DROP TABLE #sIOUAndRTN;
    IF OBJECT_ID('tempdb..#sAllMarkerRtn') IS NOT NULL
	   DROP TABLE #sAllMarkerRtn;
    IF OBJECT_ID('tempdb..#sAllMarker') IS NOT NULL
	   DROP TABLE #sAllMarker;
    IF OBJECT_ID('tempdb..#sDinnerMeetingCnt') IS NOT NULL
	   DROP TABLE #sDinnerMeetingCnt;
END;





































GO
