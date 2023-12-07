SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDTeamMemberList_MDD_V2] (
    --EXEC [spq].[GetMDTeamMemberList_MDD_V2] 1000002721, 201802, '', 'LEADER', 0
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
    @pRole    VARCHAR(30), -- 身份
    @pTeamRID BIGINT	  --組別
)
AS
--DECLARE @pUsrRid	   BIGINT		 = 1000002721,
--    @pYearMth	   VARCHAR(6)	 = '201802',
--    @pLineGrp	   NVARCHAR(10) = '',
--    @pRole	   VARCHAR(30)	 = 'LEADER', -- 身份
--    @pTeamRID BIGINT = 10000000010001
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    --DECLARE @sRtnTable AS TABLE (
    --wUsrRiD			 BIGINT,
    --wUsrName			 NVARCHAR(30),
    --wRole				 VARCHAR(30),
    --wKPITotal			 NUMERIC(18, 4), --工作總分
    --wKPIOnDuty			 NUMERIC(18, 4), --比例
    --wKPIInPlace		 NUMERIC(18, 4), --入場天數
    --wKPIBookingAgentRatio NUMERIC(18, 4), --預約比例
    --wKPIArea			 NUMERIC(18, 4), --地區
    --wKPIProduct		 NUMERIC(18, 4), --產品
    --wKPIBonus			 NUMERIC(18, 4), --Bonus
    --wKPIKPINewMarkerAgent NUMERIC(18, 4), --新批額
    --wKPIRollingRatio	 NUMERIC(18, 4), --轉碼倍數
    --wKPIMarkerRtnRatio	 NUMERIC(18, 4), --收帳率
    --wTotalAgentCnt		 INT,		  --總戶口數
    --wActiveAgentCnt		 INT,			  --有開工戶口數
    --wDinnerMeetingInCompleteRatio NUMERIC(22, 4) DEFAULT (0),
    --wAgentLossRatio			    NUMERIC(22, 4) DEFAULT (0),
    --wCreditUsageRatio		    NUMERIC(22, 4) DEFAULT (0),
    --wNonFollowBookingRatio	    NUMERIC(22, 4) DEFAULT (0),
    --wActiveAgentInfoCompleteRatio NUMERIC(22, 4) DEFAULT (0),
    --wOutstandingComm			   NUMERIC(22, 4) DEFAULT (0)
    --);
    --SELECT * FROM @sRtnTable;
    --RETURN;

    -- Insert statements for procedure here
    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)	= 'Y',
	   @pAgentListXML		  XML,
	   @sMinMeetTarget		  INT,
	   @sTeamGroupID		  NVARCHAR(50),
	   @sTeamList			  VARCHAR(1000),
	   @sDefaultMainCompNo	  INT		= 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14)	= '9500000001';

    DECLARE
	   @sDinnerMeetingInCompleteAgentLstStr VARCHAR(MAX) = '',
	   @sDinnerMeetingCompleteAgentLstStr	VARCHAR(MAX) = '',
	   @sRecordCount					INT		   = 0,
	   @sLoopStart						INT		   = 1,
	   @sTmpIncompleteCnt				INT		   = 0,
	   @sTmpCompleteCnt					INT		   = 0;

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1),
			@sUseArcheSpecialIOUTran VARCHAR(1);		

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
	SET @sDateTime = @sCurMonthStartDateTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	SET @sTable = 'eCustWinLossTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	SET @sTable = 'eSpecialIOUTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSpecialIOUTran OUTPUT;

    --返回的table
    ;
    CREATE TABLE #sRtnTable (
	   wUsrRiD				   BIGINT,
	   wUsrName				   NVARCHAR(30),
	   wRole					   VARCHAR(30),
	   wKPITotal				   NUMERIC(18, 4), --工作總分
	   wKPIOnDuty				   NUMERIC(18, 4), --比例
	   wKPIInPlace				   NUMERIC(18, 4), --入場天數
	   wKPIBookingAgentRatio		   NUMERIC(18, 4), --預約比例
	   wKPIArea				   NUMERIC(18, 4), --地區
	   wKPIProduct				   NUMERIC(18, 4), --產品
	   wKPIBonus				   NUMERIC(18, 4), --Bonus
	   wKPIKPINewMarkerAgent		   NUMERIC(18, 4), --新批額
	   wKPIRollingRatio			   NUMERIC(18, 4), --轉碼倍數
	   wKPIMarkerRtnRatio		   NUMERIC(18, 4), --收帳率
	   wTotalAgentCnt			   INT,		    --總戶口數
	   wActiveAgentCnt			   INT,		    --有開工戶口數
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
    )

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

    -- 跟進戶口(轉碼數)
    ;
    CREATE TABLE #sTmpAgentListAmt (
	   wAgentCodeIn	 VARCHAR(14),
	   wRollingHKD		 NUMERIC(18, 4), --轉碼數，包括下線
	   wCreditAmt		 NUMERIC(18, 4), --批額戶口
	   wCreditCapitalAmt NUMERIC(18, 4), --U可簽額
	   wCreditAmtYellow	 NUMERIC(18, 4), --營運
	   wCreditAmtForeign NUMERIC(18, 4), --海外
	   wRollingRatio	 NUMERIC(18, 4), --轉碼倍數
	   wLineGroup		 NVARCHAR(10),	  --線組
	   wIsOverdue		 VARCHAR(1),	  --是否過期
	   wDayPassed		 INT,		  --過期天數
	   wIsPlaceIn		 VARCHAR(1),	  --Y表示已入場，N表示未入場
	   wIsCredit		 VARCHAR(1),	  --Y表示批額戶口，N表示不是批額戶口
	   wIsContact		 VARCHAR(1),	  --Y表示已經接觸,N表示沒接觸過
	   wCapitalAmt		 NUMERIC(18, 4),
	   wBookingCnt		 NUMERIC(18, 4),
	   wFollowBookingCnt NUMERIC(18, 4),
	   wMasterCasinoCreditAmt NUMERIC(18, 4)
    );

    CREATE TABLE #sDinnerMeetingCnt (
	   wRefRID	BIGINT,
	   wComplete	NUMERIC(18, 4),
	   wInComplete NUMERIC(18, 4)
    );

    --Team Target
    ;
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

    --For 天數
    ;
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

    -- Get Team Group ID

    SELECT @sTeamGroupID = wGroupID
    FROM dbo.mTeam mt
    INNER JOIN dbo.eTeamMembers AS etm ON etm.wTeamRID = mt.RowID
    WHERE (   mt.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN '' ELSE @pYearMth END
		    AND mt.wOrgRID = @pTeamRID
		    AND mt.wStatus = 'A'
		)
		OR (	  etm.wUsrRID = @pUsrRid
			  AND etm.wStatus = 'A'
			  AND etm.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN '' ELSE @pYearMth END
		   );

    -- Get Target

    INSERT INTO #sTeamTarget
    EXEC spq.GetTeamTargetSet @pTeamName = N'', -- nvarchar(30)
    @pDeptRid = 0, -- bigint
    @pDeptCode = '', -- varchar(20)
    @pLineGrp = @pLineGrp, -- nvarchar(10)
    @pTeamRid = 0, --@pTeamRID, -- bigint
    @pYearMth = @sCurYearMth; -- varchar(6)

    -- Temp Handle For Team Target
    DELETE #sTeamTarget WHERE wTeamRid <> 0;

    --SELECT * FROM #sTeamTarget AS stt;

    --當前所有貨幣換成港幣的匯率

    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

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

    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniLevelAgentLst FROM #sTmpGrpLevelList AS stgll;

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
							   wMasterCasinoCreditAmt
						    )
    SELECT DISTINCT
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
	   0
    FROM #sTmpAgentList sa
    GROUP BY sa.wAgentCodeIn;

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
		  vct.wCapitalAmt,
		  vct.wMasterCasinoCreditAmt
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
	   WHERE vct.wCreateDate < @sCurMonthEndDate
    ),
	    cteAllCreditTran AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, wCurrCode ORDER BY ect.wCreateDate DESC) RN,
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
	   FROM #sUniLevelAgentLst a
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
	   FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN(wCreditAmt, wCreditCapitalAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt, wMasterCasinoCreditAmt))pv
    ),
	    cteAgentSum AS
    (
	   SELECT
		  a.wLvlAgentCodeIn AS wAgentCodeIn,
		  wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),			 --信貸額
		  wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END), --可簽額
		  wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),	 --營運額
		  wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END), --海外額	
		  wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END),			 --股本
		  wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt' THEN rt.wAmount ELSE 0 END)
	   FROM #sTmpGrpLevelList a
	   LEFT JOIN cteCreditRtn rt ON rt.wAgentCodeIn = a.wAgentCodeIn
	   GROUP BY a.wLvlAgentCodeIn
    )
    UPDATE sa
    SET
	   sa.wCreditAmt = rt.wCreditAmt,			   --信貸額
	   sa.wCreditCapitalAmt = rt.wCreditCapitalAmt, --可簽額
	   sa.wCreditAmtYellow = rt.wCreditAmtYellow,   --營運額
	   sa.wCreditAmtForeign = rt.wCreditAmtForeign, --海外額	
	   sa.wIsCredit = IIF(rt.wCreditAmt > 0 OR rt.wCreditCapitalAmt > 0 OR rt.wCapitalAmt > 0 OR rt.wMasterCasinoCreditAmt > 0,
					  'Y',
					  'N'),
	   sa.wCapitalAmt = rt.wCapitalAmt,
	   sa.wMasterCasinoCreditAmt = rt.wMasterCasinoCreditAmt
    FROM #sTmpAgentListAmt sa
    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

    --接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 
    --判斷是否過期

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

    --轉碼數和轉碼倍數   轉碼倍數 = 轉碼數/批額數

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
	   tala.wRollingRatio = IIF(ISNULL(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign, 0) = 0,
						   0,
						   ISNULL(ad.wRollingHKD, 0) / (wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign))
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

    -------------------------------------------------------------------------------------------------------------------------------------------------------------------

    --KPI 入場天數
    ;
    SET @pAgentListXML = (SELECT DISTINCT stgll.wAgentCodeIn FROM #sTmpGrpLevelList AS stgll FOR XML RAW('Record'), ROOT('DataSet'));

    SELECT @sMinMeetTarget = CAST(MAX(ISNULL(stt.wTarget, 0)) AS INT)
    FROM #sTeamTarget stt
    WHERE stt.wType = 'KPI_AVG_AGENT_INPLACE';

    INSERT INTO #sTmpInDay
    EXEC spq.GetMDInDay @pYearMth = @sCurYearMth, -- varchar(6)
    @pMinMeetTarget = @sMinMeetTarget, -- int
    @pAgentListXML = @pAgentListXML; -- xml

    /****************/
    /* Return value */
    /****************/
    WITH cteResult AS
    (
	   SELECT
		  tal.wUsrRiD AS wUsrRiD,
		  mu.wCName AS wUsrName,
		  tal.wRole,
		  COUNT(tal.wAgentCodeIn) AS wTotalAgentCnt,
		  SUM(IIF(tala.wRollingHKD > 0, 1, 0)) AS wActiveAgentCnt
	   FROM #sTmpAgentList tal
	   INNER JOIN dbo.mUsr mu ON (mu.RowID = tal.wUsrRiD)
	   INNER JOIN #sTmpAgentListAmt tala ON (tal.wAgentCodeIn = tala.wAgentCodeIn)
	   GROUP BY tal.wUsrRiD,
			  mu.wCName,
			  tal.wRole
    )
    INSERT INTO #sRtnTable (	 wUsrRiD,
						 wUsrName,
						 wRole,
						 wKPITotal,
						 wKPIOnDuty,
						 wKPIInPlace,
						 wKPIBookingAgentRatio,
						 wKPIArea,
						 wKPIProduct,
						 wKPIBonus,
						 wKPIKPINewMarkerAgent,
						 wKPIRollingRatio,
						 wKPIMarkerRtnRatio,
						 wOutstandingComm,
						 wTotalAgentCnt,
						 wActiveAgentCnt
					  )
    SELECT
	   cr.wUsrRiD,
	   cr.wUsrName,
	   cr.wRole,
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
	   cr.wTotalAgentCnt,
	   cr.wActiveAgentCnt
    FROM cteResult cr;

    SELECT @sRecordCount = COUNT(DISTINCT srt.wUsrRiD)FROM #sRtnTable AS srt;

    --SELECT * FROM #sTmpAgentListAmt AS stala;

    -- KPI 比例

    WITH cteResult AS
    (
	   SELECT
		  rt.wUsrRiD,
		  MAX(ISNULL(stt.wPoint, 0)) AS wKPIOnDuty
	   FROM #sRtnTable rt
	   INNER JOIN #sTeamTarget stt ON stt.wType LIKE 'KPI_ONDUTY_RATIO_%'
	   WHERE IIF(rt.wTotalAgentCnt > 0,
			   CAST(rt.wActiveAgentCnt AS NUMERIC(18, 4)) / CAST(rt.wTotalAgentCnt AS NUMERIC(18, 4)) * 100,
			   0) >= stt.wTarget
	   GROUP BY rt.wUsrRiD
    )
    UPDATE rt SET rt.wKPIOnDuty = cr.wKPIOnDuty FROM #sRtnTable rt INNER JOIN cteResult cr ON (cr.wUsrRiD = rt.wUsrRiD);

    -- KPI 入場天數

    WITH cteInDay AS
    (
	   SELECT
		  stgll.wLvlAgentCodeIn,
		  SUM(stid.wMaxCnt) AS wInDayCnt
	   FROM #sTmpGrpLevelList AS stgll
	   INNER JOIN #sTmpInDay AS stid ON stid.wAgentCodeIn = stgll.wAgentCodeIn
	   GROUP BY stgll.wLvlAgentCodeIn
    ),
	    cteData AS
    (
	   SELECT
		  tal.wUsrRiD AS wUsrRiD,
		  SUM(IIF(ISNULL(cid.wInDayCnt, 0) >= @sMinMeetTarget, 1, 0)) AS wKPIInPlaceMeetTarget
	   FROM #sTmpAgentList tal
	   LEFT JOIN cteInDay cid ON (cid.wLvlAgentCodeIn = tal.wAgentCodeIn)
	   GROUP BY tal.wUsrRiD
    ),
	    cteResult AS
    (
	   SELECT
		  rt.wUsrRiD,
		  MAX(ISNULL(stt.wPoint, 0)) AS wKPIInPlace
	   FROM cteData cd
	   INNER JOIN #sTeamTarget stt ON stt.wType LIKE 'KPI_INPLACE_RATIO__%'
	   INNER JOIN #sRtnTable rt ON (cd.wUsrRiD = rt.wUsrRiD)
	   WHERE IIF(rt.wActiveAgentCnt > 0,
			   cd.wKPIInPlaceMeetTarget / CAST(rt.wActiveAgentCnt AS NUMERIC(18, 4)) * 100,
			   0) >= stt.wTarget
	   GROUP BY rt.wUsrRiD
    )
    UPDATE rt SET rt.wKPIInPlace = cr.wKPIInPlace FROM #sRtnTable rt INNER JOIN cteResult cr ON (cr.wUsrRiD = rt.wUsrRiD);

    -- KPI 預約比例

    WITH cteAllRollTran AS
    (
	   SELECT
		  wTranNo,
		  wAgentCodeIn
	   FROM dbo.eRollTran ert WITH (NOLOCK)
	   WHERE SUBSTRING(ert.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   UNION ALL
	   SELECT
		  wTranNo,
		  wAgentCodeIn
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
	   SELECT DISTINCT
		  cart.wAgentCodeIn
	   FROM cteAllRollTran AS cart
	   INNER JOIN cteAllMDContactNotes AS camdcn ON camdcn.wRollTranNo = cart.wTranNo
	   WHERE camdcn.wIsValid = 'Y'
		    AND @sTeamGroupID = 'PLAYER'
    ),
	    cteData AS
    (
	   SELECT
		  tal.wUsrRiD AS wUsrRiD,
		  SUM(IIF(cba.wAgentCodeIn IS NOT NULL, 1, 0)) AS wKPIBookingAgentRatio
	   FROM #sTmpAgentList tal
	   LEFT JOIN cteBookingAgent cba ON (cba.wAgentCodeIn = tal.wAgentCodeIn)
	   GROUP BY tal.wUsrRiD
    ),
	    cteResult AS
    (
	   SELECT
		  cd.wUsrRiD,
		  MAX(ISNULL(stt.wPoint, 0)) AS wKPIBookingAgentRatio
	   FROM cteData cd
	   INNER JOIN #sTeamTarget stt ON stt.wType LIKE 'KPI_BOOKING_AGENT_RATIO_%'
	   INNER JOIN #sRtnTable rt ON (cd.wUsrRiD = rt.wUsrRiD)
	   WHERE IIF(rt.wActiveAgentCnt > 0,
			   cd.wKPIBookingAgentRatio / CAST(rt.wActiveAgentCnt AS NUMERIC(18, 4)) * 100,
			   0) >= stt.wTarget
	   GROUP BY cd.wUsrRiD
    )
    UPDATE rt
    SET rt.wKPIBookingAgentRatio = cr.wKPIBookingAgentRatio
    FROM #sRtnTable rt
    INNER JOIN cteResult cr ON (cr.wUsrRiD = rt.wUsrRiD)
						 AND @sTeamGroupID = 'PLAYER';

    -- KPI 地區

    WITH cteArea AS
    (
	   SELECT DISTINCT
		  c.wLocationGrp,
		  tl.wLvlAgentCodeIn
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
		    AND otds.wRolling > 0
	   UNION ALL
	   SELECT DISTINCT
		  c.wLocationGrp AS wLocationGrp,
		  tl.wLvlAgentCodeIn
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   WHERE mabrd.wYearMth = @sCurYearMth
		    AND mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD > 0
	   UNION ALL
	   SELECT DISTINCT
		  'foreign' AS wLocationGrp,
		  tl.wLvlAgentCodeIn
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   WHERE mabrd.wYearMth = @sCurYearMth
		    AND mabrd.wForeignTranHKD > 0
    ),
	    cteData AS
    (
	   SELECT
		  tal.wUsrRiD,
		  ca.wLocationGrp,
		  COUNT(ca.wLvlAgentCodeIn) AS wCnt
	   FROM #sTmpAgentList tal
	   INNER JOIN cteArea ca ON (ca.wLvlAgentCodeIn = tal.wAgentCodeIn)
	   GROUP BY tal.wUsrRiD,
			  ca.wLocationGrp
    ),
	    cteResult AS
    (
	   SELECT
		  cd.wUsrRiD,
		  MAX(IIF(cd.wLocationGrp = 'mac01' AND cd.wCnt > 0,
				1,
				0)
			) + MAX(IIF(cd.wLocationGrp IN ('philip01', 'philip02') AND cd.wCnt > 0,
					  1,
					  0)
				  ) + MAX(IIF(cd.wLocationGrp = 'kor01' AND cd.wCnt > 0,
						    1,
						    0)
					    ) + MAX(IIF(cd.wLocationGrp = 'viet01' AND cd.wCnt > 0,
								 1,
								 0)
							 ) + MAX(IIF(cd.wLocationGrp IN ('aust01', 'aust02') AND cd.wCnt > 0,
									   1,
									   0)
								   ) + MAX(IIF(cd.wLocationGrp IN ('camb01') AND cd.wCnt > 0,
											1,
											0)
										) + MAX(IIF(cd.wLocationGrp = 'foreign' AND cd.wCnt > 0,
												  1,
												  0)
											  ) AS wKPIArea
	   FROM cteData cd
	   INNER JOIN #sRtnTable rt ON (cd.wUsrRiD = rt.wUsrRiD)
	   GROUP BY cd.wUsrRiD
    ),
	    ctePoint AS
    (
	   SELECT
		  cac.wUsrRiD,
		  ISNULL(MAX(stt.wPoint), 0) AS wPoint
	   FROM cteResult AS cac
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AREA_%'
	   WHERE cac.wKPIArea >= stt.wTarget
	   GROUP BY cac.wUsrRiD
    )
    UPDATE rt SET rt.wKPIArea = cr.wPoint FROM #sRtnTable rt INNER JOIN ctePoint cr ON (cr.wUsrRiD = rt.wUsrRiD);

    --KPI 產品

    WITH cteOperate AS
    (
	   SELECT
		  tl.wUsrRiD,
		  ISNULL(d.wCnt, 0) AS wCnt,
		  'OPERATE' AS wType
	   FROM #sTmpGrpLevelList tl
	   LEFT JOIN
		   (	  SELECT
				 tl.wUsrRiD,
				 ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) AS wCnt
			  FROM #sTmpGrpLevelList tl
			  LEFT JOIN opt.eOPTranDtlSection otds WITH (NOLOCK) ON tl.wAgentCodeIn = otds.wAgentCodeIn
			  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
			  WHERE otds.wStatusOperate NOT IN ('4', '9')
				   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
				   AND otds.wRolling > 0
			  GROUP BY tl.wUsrRiD
		   ) AS d ON d.wUsrRiD = tl.wUsrRiD
    ),
	    cteCNY AS
    (
	   SELECT
		  tl.wUsrRiD,
		  ISNULL(COUNT(DISTINCT d.wLvlAgentCodeIn), 0) AS wCnt,
		  'CNY' AS wType
	   FROM #sTmpGrpLevelList tl
	   LEFT JOIN
		   (	  SELECT
				 tl.wUsrRiD,
				 tl.wLvlAgentCodeIn
			  FROM #sTmpGrpLevelList tl
			  LEFT JOIN opt.eOPTranDtlSection otds WITH (NOLOCK) ON tl.wAgentCodeIn = otds.wAgentCodeIn
			  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
			  WHERE otds.wStatusOperate NOT IN ('4', '9')
				   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
				   AND otds.wSettleCurrCode = 'CNY'
			  GROUP BY tl.wLvlAgentCodeIn,
					 tl.wUsrRiD
			  UNION ALL
			  SELECT
				 tl.wUsrRiD,
				 tl.wLvlAgentCodeIn
			  FROM #sTmpGrpLevelList tl
			  LEFT JOIN dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK) ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
			  WHERE mabrd.wYearMth = @sCurYearMth
				   AND mabrd.wCurrCode = 'CNY'
			  GROUP BY tl.wLvlAgentCodeIn,
					 tl.wUsrRiD
		   ) AS d ON d.wUsrRiD = tl.wUsrRiD
	   GROUP BY tl.wUsrRiD
    ),
	    cteTEL AS
    (
	   SELECT
		  tl.wUsrRiD,
		  ISNULL(d.wCnt, 0) AS wCnt,
		  'TEL' AS wType
	   FROM #sTmpGrpLevelList tl
	   LEFT JOIN
		   (	  SELECT
				 tl.wUsrRiD,
				 ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) AS wCnt
			  FROM #sTmpGrpLevelList tl
			  LEFT JOIN dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK) ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
			  WHERE (mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
				   AND mabrd.wYearMth = @sCurYearMth
			  GROUP BY tl.wUsrRiD
		   ) AS d ON d.wUsrRiD = tl.wUsrRiD
    ),
	    cteCount AS
    (
	   SELECT * FROM cteOperate
	   UNION
	   SELECT * FROM cteCNY
	   UNION
	   SELECT * FROM cteTEL
    ),
	    cteData AS
    (
	   SELECT
		  cd.wUsrRiD,
		  cd.wType,
		  MAX(   CASE
				    WHEN cd.wType = 'OPERATE' THEN
					   IIF(
						  stt.wType LIKE 'KPI_PRODUCT_OPERATE_%'
						  AND IIF(rt.wActiveAgentCnt > 0,
								CAST(cd.wCnt AS NUMERIC(18, 4)) / CAST(rt.wActiveAgentCnt AS NUMERIC(18, 4)) * 100,
								0) >= stt.wTarget,
						  stt.wPoint,
						  0)
				    WHEN cd.wType = 'CNY' THEN
					   IIF(
						  stt.wType LIKE 'KPI_PRODUCT_CNY_%' AND IIF(rt.wActiveAgentCnt > 0,
															CAST(cd.wCnt AS NUMERIC(18, 4)) / CAST(rt.wActiveAgentCnt AS NUMERIC(18, 4)) * 100,
															0) >= stt.wTarget,
						  stt.wPoint,
						  0)
				    WHEN cd.wType = 'TEL' THEN
					   IIF(
						  stt.wType LIKE 'KPI_PRODUCT_TELB_%' AND IIF(rt.wActiveAgentCnt > 0,
															 CAST(cd.wCnt AS NUMERIC(18, 4)) / CAST(rt.wActiveAgentCnt AS NUMERIC(18, 4)) * 100,
															 0) >= stt.wTarget,
						  stt.wPoint,
						  0)
			    END
			) AS wKPIProduct
	   FROM cteCount cd
	   INNER JOIN #sRtnTable rt ON (rt.wUsrRiD = cd.wUsrRiD)
	   INNER JOIN #sTeamTarget stt ON stt.wType LIKE 'KPI_PRODUCT_OPERATE_%'
							    OR stt.wType LIKE 'KPI_PRODUCT_CNY_%'
							    OR stt.wType LIKE 'KPI_PRODUCT_TELB_%'
	   GROUP BY cd.wUsrRiD,
			  cd.wType
    ),
	    cteResult AS
    (
	   SELECT cd.wUsrRiD, MIN(cd.wKPIProduct) AS wKPIProduct FROM cteData cd GROUP BY cd.wUsrRiD
    )
    UPDATE rt SET rt.wKPIProduct = cr.wKPIProduct FROM #sRtnTable rt INNER JOIN cteResult cr ON (cr.wUsrRiD = rt.wUsrRiD);

    -- KPI 新批額

    WITH cteAllCreditTran AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign
	   FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurDateTime,
		  wCreditAmt,
		  wCreditCapitalAmt,
		  wCreditAmtYellow,
		  wCreditAmtForeign
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
    ),
	    cteLastCreditTran AS
    (    --獲取每個月之前最後一次信貸的時間
	   SELECT
		  ct.wAgentCodeIn,
		  MAX(ct.wCurDateTime) AS wMaxCurDateTime
	   FROM cteAllCreditTran ct
	   INNER JOIN #sUniLevelAgentLst tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
	   WHERE ct.wCurDateTime < @sCurMonthStartDate
	   GROUP BY ct.wAgentCodeIn
    ),
	    cteLastCreditTranAmt AS
    (    --獲取每個月之前最後一次額度
	   SELECT
		  lct.wAgentCodeIn,
		  (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCreditAmtYellow, 0) + ISNULL(ct.wCreditAmtForeign, 0)) AS wLastCreditAmt
	   FROM cteLastCreditTran lct
	   INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = lct.wAgentCodeIn
	   WHERE ct.wCurDateTime = lct.wMaxCurDateTime
    ),
	    cteCurCreditTran AS
    (    --獲取每個月最開始的信貸時間
	   SELECT
		  ct.wAgentCodeIn,
		  MIN(ct.wCurDateTime) AS wMinCurDateTime
	   FROM cteAllCreditTran ct
	   INNER JOIN #sUniLevelAgentLst tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
	   WHERE (ct.wCurDateTime
		    BETWEEN @sCurMonthStartDate AND @sCurMonthEndDateTime
		    )
		    AND (	  ct.wCreditAmt > 0
				  OR ct.wCreditCapitalAmt > 0
				  OR ct.wCreditAmtYellow > 0
				  OR ct.wCreditAmtForeign > 0
			   )
	   GROUP BY ct.wAgentCodeIn
    ),
	    cteCurCreditTranAmt AS
    (    --獲取每個月最開始的信貸金額
	   SELECT
		  cct.wAgentCodeIn,
		  (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCreditAmtYellow, 0) + ISNULL(ct.wCreditAmtForeign, 0)) AS wCurCreditAmt
	   FROM cteCurCreditTran cct
	   INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = cct.wAgentCodeIn
	   WHERE ct.wCurDateTime = cct.wMinCurDateTime
    ),
	    cteAgentCnt AS
    (    --如果這個月之前的信貸額為0,這個月又有信貸，即為新增。   如果這個月之前一直有信貸額，這個這個月也算有信貸額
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
	   WHERE wNewAgentCnt >= stt.wTarget
	   GROUP BY d.wUsrRiD,
			  d.wTeamRID
    )
    UPDATE rt
    SET rt.wKPIKPINewMarkerAgent = cr.wPoint
    FROM #sRtnTable rt
    INNER JOIN ctePoint cr ON (cr.wUsrRiD = rt.wUsrRiD);

    -- KPI 轉碼倍數

    WITH cteData AS
    (
	   SELECT
		  tal.wUsrRiD,
		  IIF(ISNULL(SUM(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign), 0) = 0,
			 0,
			 (ISNULL(SUM(ISNULL(tala.wRollingHKD, 0)), 0) / SUM(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign))) * 100 AS wKPIRollingRatio,
		  ISNULL(SUM(ISNULL(tala.wRollingHKD, 0)), 0) AS wRollingHKD,
		  SUM(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign) AS wTTLCredit
	   FROM #sTmpAgentList tal
	   INNER JOIN #sTmpAgentListAmt tala ON (tala.wAgentCodeIn = tal.wAgentCodeIn)
	   GROUP BY tal.wUsrRiD
    ),
	    cteResult AS
    (
	   SELECT
		  cd.wUsrRiD,
		  ISNULL(MAX(stt.wPoint), 0) AS wKPIRollingRatio
	   FROM cteData cd
	   INNER JOIN #sTeamTarget stt ON stt.wType = 'KPI_ROLLING_RATIO'
	   WHERE cd.wKPIRollingRatio >= stt.wTarget
	   GROUP BY cd.wUsrRiD
    )
    UPDATE rt
    SET rt.wKPIRollingRatio = cr.wKPIRollingRatio
    FROM #sRtnTable rt
    INNER JOIN cteResult cr ON (cr.wUsrRiD = rt.wUsrRiD);

    -- KPI 收帳率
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
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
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
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			   AND @sUseArcheIOUTran = 'Y'
		  GROUP BY stgll.wAgentCodeIn
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD
		  FROM dbo.eSpecialIOUTran AS eit
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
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
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IR', 'SR', 'CIR', 'CWR', 'TSR')
			   AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			   AND @sUseArcheSpecialIOUTran = 'Y'
		  GROUP BY stgll.wAgentCodeIn
	   ) AS rtn
	   GROUP BY rtn.wAgentCodeIn
    )
    SELECT * INTO #sAllMarkerRtn FROM cteAllMarkerRtn;

    WITH cteAllMarker AS
    (
	   SELECT
		  iou.wAgentCodeIn,
		  SUM(iou.wAmountHKD) AS wAmountHKD,
		  iou.wRollSource
	   FROM
	   (	  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD,
			 eit.wRollSource
		  FROM dbo.eIOUTran AS eit
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   --AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
		  GROUP BY stgll.wAgentCodeIn,
				 wRollSource
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD,
			 eit.wRollSource
		  FROM arch.vwIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
			   --AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			   AND @sUseArcheIOUTran = 'Y'
		  GROUP BY stgll.wAgentCodeIn,
				 wRollSource
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD,
			 eit.wRollSource
		  FROM dbo.eSpecialIOUTran AS eit
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
			   --AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
		  GROUP BY stgll.wAgentCodeIn,
				 wRollSource
		  UNION ALL
		  SELECT
			 stgll.wAgentCodeIn,
			 SUM(eit.wAmountHKD) AS wAmountHKD,
			 eit.wRollSource
		  FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
		  INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
		  WHERE eit.wTranType IN ('IO', 'SO', 'CIO', 'CWO', 'TSO')
			   --AND eit.wStatus = 'C'
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
			   AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			   AND @sUseArcheSpecialIOUTran = 'Y'
		  GROUP BY stgll.wAgentCodeIn,
				 wRollSource
	   ) AS iou
	   GROUP BY iou.wAgentCodeIn,
			  wRollSource
    )
    SELECT * INTO #sAllMarker FROM cteAllMarker;

    WITH cteAllMarkerSum AS (
	   SELECT sam.wAgentCodeIn, SUM(sam.wAmountHKD) AS wAmountHKD FROM #sAllMarker AS sam GROUP BY sam.wAgentCodeIn
    ), 
    cteUniTeamAgentFollow AS
    (
	   SELECT DISTINCT wTeamRID, wAgentCodeIn FROM #sTmpAgentFollow
    ),
	    cteIOUAndRTN AS
    (
	   SELECT DISTINCT
		  staf.wTeamRID,
		  SUM(ISNULL(cam.wAmountHKD, 0)) AS wIOU,
		  SUM(ISNULL(camr.wAmountHKD, 0)) AS wRtn
	   FROM cteUniTeamAgentFollow AS staf
	   LEFT JOIN cteAllMarkerSum AS cam ON cam.wAgentCodeIn = staf.wAgentCodeIn
	   LEFT JOIN #sAllMarkerRtn AS camr ON camr.wAgentCodeIn = staf.wAgentCodeIn
	   GROUP BY staf.wTeamRID
    ),
	    ctePoint AS
    (
	   SELECT
		  ISNULL(MAX(stt.wPoint), 0) AS wPoint,
		  IIF(MAX(cam.wIOU) = 0, 0, ISNULL((MAX(cam.wRtn) / MAX(cam.wIOU)), 0) * 100.0) AS wRatio
	   FROM #sRtnTable AS srtt,
		   cteIOUAndRTN AS cam
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_MARKER_RTN_RATIO_%'
								  --AND stt.wTeamRid = srtt.wTeamRID
								  AND stt.wTeamRid = 0
	   WHERE IIF(cam.wIOU = 0, 0, ISNULL((cam.wRtn / cam.wIOU), 0) * 100.0) >= stt.wTarget
    )
    UPDATE srtt SET srtt.wKPIMarkerRtnRatio = p.wPoint FROM #sRtnTable AS srtt, ctePoint AS p;


    -- KPI Bonus

    UPDATE #sRtnTable SET wKPIBonus = wKPIKPINewMarkerAgent * 0.05 + wKPIRollingRatio * 0.05 + wKPIMarkerRtnRatio;

    -- KPI 工作總分

    WITH cteResult AS
    (
	   SELECT
		  rt.wUsrRiD,
		  MAX((CASE stt.wType WHEN 'KPI_ITEM_AREA_RATIO_' + @sTeamGroupID THEN stt.wTarget ELSE 0.0 END) / 100 * wKPIArea)
		  + MAX((CASE stt.wType WHEN 'KPI_ITEM_PRODUCT_RATIO_' + @sTeamGroupID THEN stt.wTarget ELSE 0.0 END) / 100 * wKPIProduct)
		  + MAX((CASE stt.wType WHEN 'KPI_ITEM_INPLACE_RATIO_' + @sTeamGroupID THEN stt.wTarget ELSE 0.0 END) / 100 * wKPIInPlace)
		  + MAX((CASE stt.wType WHEN 'KPI_ITEM_ONDUTY_RATIO_' + @sTeamGroupID THEN stt.wTarget ELSE 0.0 END) / 100 * wKPIOnDuty)
		  + MAX((CASE stt.wType WHEN 'KPI_ITEM_BOOKING_RATIO_' + @sTeamGroupID THEN stt.wTarget ELSE 0.0 END) / 100 * wKPIBookingAgentRatio) AS wKPITotal
	   FROM #sRtnTable rt
	   INNER JOIN #sTeamTarget stt ON stt.wType LIKE 'KPI_ITEM_%'
	   GROUP BY rt.wUsrRiD
    )
    UPDATE rt SET rt.wKPITotal = cr.wKPITotal FROM #sRtnTable rt INNER JOIN cteResult cr ON cr.wUsrRiD = rt.wUsrRiD;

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
			 CAST(SUM(sdmc.wComplete) AS NUMERIC(18, 4)) AS wComplete,
			 CAST(SUM(sdmc.wInComplete) AS NUMERIC(18, 4)) AS wInComplete
		  FROM #sDinnerMeetingCnt AS sdmc
		  GROUP BY sdmc.wRefRID
	   ),
		   ctePoint AS
	   (
		  SELECT
			 srtt.wUsrRiD,
			 ISNULL(MIN(stt.wPoint), 0) AS wPoint,
			 MAX(IIF(dms.wInComplete + dms.wComplete = 0, 0, dms.wInComplete / (dms.wInComplete + dms.wComplete))) * 100.0 AS wRatio
		  FROM #sRtnTable AS srtt
		  LEFT JOIN cteDinnerMeetingSum AS dms ON dms.wRefRID = srtt.wUsrRiD
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_DINMEETINCOMP_RATIO_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE IIF(dms.wInComplete + dms.wComplete = 0, 0, dms.wInComplete / (dms.wInComplete + dms.wComplete)) * 100 >= stt.wTarget
		  GROUP BY srtt.wUsrRiD
	   )
	   UPDATE srt
	   SET srt.wDinnerMeetingInCompleteRatio = p.wPoint
	   FROM #sRtnTable AS srt
	   INNER JOIN ctePoint AS p ON p.wUsrRiD = srt.wUsrRiD;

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
		  srtt.wUsrRiD,
		  ISNULL(MIN(stt.wPoint), 0) AS wPoint,
		  MAX(IIF(d.wBookingCnt = 0, 0, (d.wBookingCnt - d.wFollowBookingCnt) / d.wBookingCnt)) * 100.0 AS wRatio
	   FROM #sRtnTable AS srtt
	   LEFT JOIN cteData AS d ON d.wUsrRiD = srtt.wUsrRiD
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_NONFOLLOWBKING_RATIO_%'
								  --AND stt.wTeamRid = srtt.wTeamRID
								  AND stt.wTeamRid = 0
	   WHERE IIF(d.wBookingCnt = 0, 0, (d.wBookingCnt - d.wFollowBookingCnt) / d.wBookingCnt) * 100 >= stt.wTarget
	   GROUP BY srtt.wUsrRiD
    )
    UPDATE srt
    SET srt.wNonFollowBookingRatio = p.wPoint
    FROM #sRtnTable AS srt
    INNER JOIN ctePoint AS p ON p.wUsrRiD = srt.wUsrRiD
						  AND @sTeamGroupID = 'PLAYER';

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
	    cteValidResult AS
    (
	   SELECT DISTINCT
		  tal.wUsrRiD,
		  tal.wAgentCodeIn,
		  ma.wNickName,
		  ma.wNationality,
		  mae.wProvinceCode
	   FROM #sTmpAgentList tal
	   INNER JOIN cteRollTran crt ON (crt.wAgentCodeIn = tal.wAgentCodeIn)
	   INNER JOIN cteMDContactNote cmn ON (cmn.wRollTranNo = crt.wTranNo)
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = crt.wAgentCodeIn
	   INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
    ),
	    cteAgentValidCount AS
    (
	   SELECT
		  vr.wUsrRiD,
		  CAST(ISNULL(COUNT(DISTINCT vr.wAgentCodeIn), 0) AS NUMERIC(18, 4)) AS wValidCnt,
		  CAST(ISNULL(COUNT(IIF(ISNULL(vr.wNickName, '') <> '' AND ISNULL(vr.wNationality, '') <> '' AND ISNULL(vr.wProvinceCode, '') <> '', NULL, 1)), 0) AS NUMERIC(18, 4)) AS wInCompleteInfoCnt
	   FROM cteValidResult AS vr
	   GROUP BY vr.wUsrRiD
    ),
	    ctePoint AS
    (
	   SELECT
		  srtt.wUsrRiD,
		  ISNULL(MIN(stt.wPoint), 0) AS wPoint,
		  MAX(IIF(cavc.wValidCnt = 0,
				0,
				cavc.wInCompleteInfoCnt / cavc.wValidCnt)
			) * 100.0 AS wRatio
	   FROM #sRtnTable AS srtt
	   LEFT JOIN cteAgentValidCount AS cavc ON cavc.wUsrRiD = srtt.wUsrRiD
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_ACTAGINFOCOMP_RATIO_%'
								  --AND stt.wTeamRid = srtt.wTeamRID
								  AND stt.wTeamRid = 0
	   WHERE IIF(cavc.wValidCnt = 0,
			   0,
			   cavc.wInCompleteInfoCnt / cavc.wValidCnt) * 100 >= stt.wTarget
	   GROUP BY srtt.wUsrRiD
    )
    UPDATE rt
    SET rt.wActiveAgentInfoCompleteRatio = p.wPoint
    FROM #sRtnTable rt
    INNER JOIN ctePoint p ON (p.wUsrRiD = rt.wUsrRiD);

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
		  cm.wUsrRiD,
		  SUM(cm.wAmountHKD) AS wAmountHKD,
		  cm.wLvlAgentCodeIn
	   FROM cteMarker AS cm
	   GROUP BY cm.wUsrRiD,
			  cm.wLvlAgentCodeIn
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
		  srtt.wUsrRiD,
		  ISNULL(MIN(stt.wPoint), 0) AS wPoint,
		  MAX(IIF(cc.wCnt = 0,
				0,
				mc.wCnt / cc.wCnt)
			) * 100.0 AS wRatio
	   FROM #sRtnTable AS srtt
	   LEFT JOIN cteMarkerCnt mc ON mc.wUsrRiD = srtt.wUsrRiD
	   LEFT JOIN cteCreditCnt cc ON cc.wUsrRiD = srtt.wUsrRiD
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_CREDITUSAGE_RATIO_%'
								  --AND stt.wTeamRid = srtt.wTeamRID
								  AND stt.wTeamRid = 0
	   WHERE IIF(cc.wCnt = 0,
			   0,
			   mc.wCnt / cc.wCnt) * 100 >= stt.wTarget
	   GROUP BY srtt.wUsrRiD
    )
    UPDATE rt
    SET rt.wCreditUsageRatio = p.wPoint
    FROM #sRtnTable rt
    INNER JOIN ctePoint p ON (p.wUsrRiD = rt.wUsrRiD)
					    AND @sTeamGroupID = 'AGENT';

    --戶口流失率,wAgentLossRatio
    BEGIN
	   WITH cteAllCustWinLossTran AS
	   (
		  SELECT
			 RowID,
			 wRollTranNo,
			 wStartTime
		  FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		  WHERE ecwlt.wStartTime
		  BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime
		  UNION ALL
		  SELECT
			 RowID,
			 wRollTranNo,
			 wStartTime
		  FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
		  WHERE @sUseArcheCustWinLossTran = 'Y'
			   AND vcwlt.wStartTime
			   BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime
	   ),
		   cteAllRollTran AS
	   (
		  SELECT wAgentCodeIn, wTranNo FROM dbo.eRollTran rt
		  UNION ALL
		  SELECT
			 wAgentCodeIn,
			 wTranNo
		  FROM arch.vwRollTran vrt
		  WHERE @sUseArcheIOUTran = 'Y'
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
		  WHERE (ci.wStartTime BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime AND stala.wIsCredit = 'Y')
		  OR (ci.wStartTime BETWEEN DATEADD(DAY, -90, @sCurDateTime) AND @sCurDateTime AND stala.wIsCredit = 'N')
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
			 srtt.wUsrRiD,
			 ISNULL(MIN(stt.wPoint), 0) AS wPoint,
			 MAX(IIF(CAST(srtt.wTotalAgentCnt AS NUMERIC(18, 4)) = 0, 0, ISNULL(CAST(cd.wCnt AS NUMERIC(18, 4)), 0) / CAST(srtt.wTotalAgentCnt AS NUMERIC(18, 4)))) * 100.0 AS wRatio
		  FROM #sRtnTable AS srtt
		  LEFT JOIN cteData AS cd ON cd.wUsrRiD = srtt.wUsrRiD
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_AGENTLOSS_RATIO_%'
									 --AND stt.wTeamRid = srtt.wTeamRID
									 AND stt.wTeamRid = 0
		  WHERE IIF(CAST(srtt.wTotalAgentCnt AS NUMERIC(18, 4)) = 0, 0, ISNULL(CAST(cd.wCnt AS NUMERIC(18, 4)), 0) / CAST(srtt.wTotalAgentCnt AS NUMERIC(18, 4))) * 100 >= stt.wTarget
		  GROUP BY srtt.wUsrRiD
	   )
	   UPDATE rt SET rt.wAgentLossRatio = p.wPoint FROM #sRtnTable rt INNER JOIN ctePoint p ON (rt.wUsrRiD = p.wUsrRiD);
    END;

    -- 未回M佣
    WITH cteData AS
    (
	   SELECT
		  stgll.wAgentCodeIn,
		  symism.wYearMth,
		  SUM(CAST((iou.wOutstanding * iou.wFxRate) AS NUMERIC(18, 4))) AS wOutstandingHKD		  
	   FROM dbo.mAgentIOU AS iou
	   INNER JOIN #sUniLevelAgentLst AS stgll ON stgll.wAgentCodeIn = iou.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS symism ON ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) >= symism.wStartDateTime
									  AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < symism.wEndDateTime	   
	   WHERE iou.wRollSource IN ('IOU', 'CIOU', 'CIO') AND iou.wMType <> 'Y'
	   GROUP BY stgll.wAgentCodeIn,
			  symism.wYearMth
    ),
	    cteLvSum AS
    (
	   SELECT DISTINCT
		  staf.wLvlAgentCodeIn,
		  staf.wAgentCodeIn,
		  staf.wUsrRiD,
		  d.wYearMth,
		  d.wOutstandingHKD,
		  IIF(ISNULL(ermcsu.wCommRate, 0) = 0, ISNULL(ermcs.wCommRate, 0), ISNULL(ermcsu.wCommRate, 0)) AS wCommRate
	   FROM #sTmpAgentFollow AS staf
	   INNER JOIN cteData AS d ON d.wAgentCodeIn = staf.wAgentCodeIn
	   LEFT JOIN dbo.eReturnMCommSet AS ermcs ON ermcs.wYearMth = d.wYearMth
										AND ermcs.wStatus = 'A'
										AND ermcs.wRole = 'MEMBER'
	   LEFT JOIN dbo.eReturnMCommSet_Usr AS ermcsu ON ermcsu.wYearMth = d.wYearMth
										AND ermcsu.wStatus = 'A'
										AND ermcsu.wUsrRid = staf.wUsrRiD
    ), cteResult AS (
	   SELECT
		  ls.wUsrRiD,
		  SUM(ls.wOutstandingHKD * ls.wCommRate / 100) AS wOutstandingComm
	   FROM cteLvSum AS ls
	   GROUP BY ls.wUsrRiD
    )
    UPDATE srt SET srt.wOutstandingComm = r.wOutstandingComm FROM #sRtnTable AS srt
    INNER JOIN cteResult AS r ON r.wUsrRiD = srt.wUsrRiD

    SELECT
	   wUsrRiD,
	   wUsrName,
	   wRole,
	   wKPITotal,
	   wKPIOnDuty,
	   wKPIInPlace,
	   wKPIBookingAgentRatio,
	   wKPIArea,
	   wKPIProduct,
	   wKPIBonus,
	   wKPIKPINewMarkerAgent,
	   wKPIRollingRatio,
	   wKPIMarkerRtnRatio,
	   wTotalAgentCnt,
	   wActiveAgentCnt,
	   wDinnerMeetingInCompleteRatio,
	   wAgentLossRatio,
	   wCreditUsageRatio,
	   wNonFollowBookingRatio,
	   wActiveAgentInfoCompleteRatio,
	   wOutstandingComm
    FROM #sRtnTable
    WHERE wRole = 'MEMBER';

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
	   DROP TABLE #sRtnTable;
    IF OBJECT_ID('tempdb..#sTeamTarget') IS NOT NULL
	   DROP TABLE #sTeamTarget;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;
    IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
	   DROP TABLE #sTmpAgentListAmt;
    IF OBJECT_ID('tempdb..#sTmpInDay') IS NOT NULL
	   DROP TABLE #sTmpInDay;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sUniLevelAgentLst') IS NOT NULL
	   DROP TABLE #sUniLevelAgentLst;
    IF OBJECT_ID('tempdb..#sDinnerMeetingCnt') IS NOT NULL
	   DROP TABLE #sDinnerMeetingCnt;
    IF OBJECT_ID('tempdb..#sAllMarker') IS NOT NULL
	   DROP TABLE #sAllMarker;
    IF OBJECT_ID('tempdb..#sAllMarkerRtn') IS NOT NULL
	   DROP TABLE #sAllMarkerRtn;

END;



















GO
