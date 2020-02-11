SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Top_KPI_V2] (
    /*
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_KPI_V2] 1000000124,'201510','','LEADER','', 'Y', ''
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_KPI_V2] 1000002276, '201802', '', 'MEMBER', 10000000010000, 'Y', ''

		版面:市場系統-->客戶數據分析-->TOP KPI
	*/
    @pUsrRid	BIGINT,
    @pYearMth	VARCHAR(6),
    @pLineGrp	NVARCHAR(10),
    @pRole	VARCHAR(30), -- 身份
    @pTeamRID	BIGINT,	   --組別
    @pIsRtn	CHAR(1) = 'Y',
    @pRtnTable XML	   OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    --DECLARE @sUseArch VARCHAR(1);

    --   --返回的table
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
    --	wGroupAgentList VARCHAR(MAX),
    --    wGroupOtherAgentList VARCHAR(MAX)
    --)
    --SELECT *  FROM @sRtnTable;
    --RETURN;


	DECLARE @sCurYearMth VARCHAR(6),
			@sCurDateTime DATETIME2(7),
			@sCurMonthStartDateTime DATETIME2(7),
			@sCurMonthEndDateTime DATETIME2(7),
			@sCurMonthStartDate DATE,
			@sCurMonthEndDate DATE,
			@sIsCurrent VARCHAR(1) = 'Y',
			@sTeamMemberCnt INT,
			@sTotalAgentCnt INT,
			@sTotalRollingHKD NUMERIC(18, 4),
			@sDefaultMainCompNo INT = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
			@sDefaultMainCageCodeIn VARCHAR(14) = '9500000001',
			@sCurYearMthBeforeSixMth VARCHAR(6),
			@sCurYearMthFm DATETIME2,
			@sCurYearMthTo DATETIME2,
			@sGroupID NVARCHAR(100),      --AGENT / PLAYER
			@sLeaderRid BIGINT,
			@sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheAgentContact VARCHAR(1),
			@sUseArcheIOUTran VARCHAR(1),
			@sUseArcheSpecialIOUTran VARCHAR(1);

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
    CREATE TABLE #sTmpAgentList_KPI (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );

    -- 跟進戶口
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
	   wMasterCasinoCreditAmt NUMERIC(18, 4)
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

    CREATE TABLE #sTmpTeamGrpLevelList (wAgentCodeIn VARCHAR(14));

    --當前港幣的匯率
    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );

    --所有組員
    CREATE TABLE #sAllTeamMembers (
	   RowID	  BIGINT,
	   wRole	  VARCHAR(30),
	   wTeamRID BIGINT,
	   wStatus  CHAR(1),
	   wYearMth VARCHAR(6),
	   wUsrRID  BIGINT
    );

    CREATE TABLE #sTmpRtnTable (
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


    --返回的table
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

		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate,'1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheIOUTran OUTPUT;

		SET @sTable = 'eSpecialIOUTran';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSpecialIOUTran OUTPUT;

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheAgentContact OUTPUT;

    SELECT @sGroupID = mt.wGroupID, @pTeamRID = mt.wOrgRID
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

    SELECT TOP 1 @sLeaderRid = etm.wUsrRID FROM dbo.eTeamMembers AS etm WHERE etm.wTeamRID = @pTeamRID AND etm.wStatus = 'A' AND etm.wRole = 'LEADER';

    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'));


    --當前所有貨幣換成港幣的匯率
    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList
					  )
    SELECT 'Top', 'Role', @pRole, N'身份', 0, 0, 0, 0, '';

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
    FROM dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '');

    INSERT INTO #sTmpAgentList_KPI (	wUsrRiD,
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

    INSERT INTO #sTmpTeamGrpLevelList (wAgentCodeIn) SELECT DISTINCT staf.wAgentCodeIn FROM #sTmpAgentFollow AS staf;

    SELECT DISTINCT wAgentCodeIn INTO #sTmpAllTeamFollowAgent FROM dbo.fnGetMD_AgentFollow(@sLeaderRid, @sCurYearMth, @pLineGrp, 'LEADER', @sIsCurrent, @pTeamRID);

    --總戶口數
    SELECT @sTotalAgentCnt = ISNULL(COUNT(DISTINCT tal.wAgentCodeIn), 0)FROM #sTmpAgentList_KPI tal;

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
    SELECT sa.wAgentCodeIn, 0, 0, 0, 0, 0, 0, '', '', 0, '', '', '', 0, 0 FROM #sTmpAgentList_KPI sa GROUP BY sa.wAgentCodeIn;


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
		  FROM #sTmpAgentListAmt a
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

    --SELECT * FROM #sTmpAgentListAmt	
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
    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn


    --判斷Agent是否入場
    ;
    WITH cteHaveRollTranAgent AS
    (
	   SELECT tgll.wLvlAgentCodeIn
	   FROM dbo.eRollTran rt WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tgll.wLvlAgentCodeIn
	   UNION ALL
	   SELECT tgll.wLvlAgentCodeIn
	   FROM arch.vwRollTran rt WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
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

	   --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
	   WITH cteAgentContactCurrentMonth AS
	   (
		  SELECT ac.wAgentCodeIn
		  FROM dbo.eAgentContact ac
		  INNER JOIN #sTmpAgentList_KPI tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
		  WHERE ac.wContactDateTime
			   BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			   AND ac.wStatus = 'A'
		  GROUP BY ac.wAgentCodeIn
		  UNION ALL
		  SELECT ac.wAgentCodeIn
		  FROM arch.vwAgentContact ac
		  INNER JOIN #sTmpAgentList_KPI tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
		  WHERE @sUseArcheAgentContact = 'Y'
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

    -- Get Target
    INSERT INTO #sTeamTarget
    EXEC spq.GetTeamTargetSet @pTeamName = N'', -- nvarchar(30)
    @pDeptRid = 0, -- bigint
    @pDeptCode = '', -- varchar(20)
    @pLineGrp = @pLineGrp, -- nvarchar(10)
    @pTeamRid = 0, -- @pTeamRID, -- bigint
    @pYearMth = @pYearMth; -- varchar(6)

    -- Temp Handle for Team Target
    DELETE #sTeamTarget WHERE wTeamRid <> 0;

    -- Get Data From other TOP SP for calculation
    INSERT INTO #sTmpRtnTable
    EXEC spq.GetMD_AgentDataAnalysis_V2_Top_Achieve @pUsrRid, @pYearMth, @pLineGrp, @pRole, @pTeamRID;

    --INSERT INTO #sTmpRtnTable
    --EXEC spq.GetMD_AgentDataAnalysis_V2_Top_Contact @pUsrRid, @pYearMth, @pLineGrp, @pRole, @pTeamRID;

    --INSERT INTO #sTmpRtnTable
    --EXEC spq.GetMD_AgentDataAnalysis_V2_Top_Marker @pUsrRid, @pYearMth, @pLineGrp, @pRole, @pTeamRID;

    INSERT INTO #sTmpRtnTable
    EXEC spq.GetMD_AgentDataAnalysis_V2_Top_PlaceIn @pUsrRid, @pYearMth, @pLineGrp, @pRole, @pTeamRID;

    DECLARE @sActiveAgentCnt NUMERIC(18, 4) = 0;

    SELECT @sActiveAgentCnt = strt.wGroupAgentCnt FROM #sTmpRtnTable AS strt WHERE strt.wGroupCode = 'Active';

    DECLARE
	   @sKPI_ITEM_AREA_RATIO_PLAYER	NUMERIC(18, 4) = 0,
	   @sKPI_ITEM_PRODUCT_RATIO_PLAYER NUMERIC(18, 4) = 0,
	   @sKPI_ITEM_ONDUTY_RATIO_PLAYER	NUMERIC(18, 4) = 0,
	   @sKPI_ITEM_INPLACE_RATIO_PLAYER NUMERIC(18, 4) = 0,
	   @sKPI_ITEM_BOOKING_RATIO_PLAYER NUMERIC(18, 4) = 0;

    DECLARE
	   @sKPI_ITEM_AREA_RATIO_AGENT    NUMERIC(18, 4) = 0,
	   @sKPI_ITEM_PRODUCT_RATIO_AGENT NUMERIC(18, 4) = 0,
	   @sKPI_ITEM_ONDUTY_RATIO_AGENT  NUMERIC(18, 4) = 0,
	   @sKPI_ITEM_INPLACE_RATIO_AGENT NUMERIC(18, 4) = 0;

    DECLARE
	   @sKPI_AREA	  NUMERIC(18, 4) = 0,
	   @sKPI_PRODUCT NUMERIC(18, 4) = 0,
	   @sKPI_ONDUTY  NUMERIC(18, 4) = 0,
	   @sKPI_INPLACE NUMERIC(18, 4) = 0,
	   @sKPI_CREDIT  NUMERIC(18, 4) = 0,
	   @sKPI_TOTAL	  NUMERIC(18, 4) = 0,
	   @sKPI_BOUNS	  NUMERIC(18, 4) = 0;

    DECLARE
	   @sKPI_AREA_MACAU		 NUMERIC(18, 4) = 0, -- Point
	   @sKPI_AREA_PHILIPPINES NUMERIC(18, 4) = 0, -- Meet Target
	   @sKPI_AREA_KOREA		 NUMERIC(18, 4) = 0, -- Meet Target
	   @sKPI_AREA_VIETNAM	 NUMERIC(18, 4) = 0, -- Meet Target
	   @sKPI_AREA_AUSTRALIA	 NUMERIC(18, 4) = 0, -- Meet Target
	   @sKPI_AREA_CAMBODIA	 NUMERIC(18, 4) = 0, -- Meet Target
	   @sKPI_AREA_FOREIGNAREA NUMERIC(18, 4) = 0, -- Point
	   @sKPI_AREA_FOREIGNTOUR NUMERIC(18, 4) = 0; -- Point

    DECLARE
	   @sKPI_NEW_MARKER_AGENT    NUMERIC(18, 4) = 0, -- Meet Target
	   @sKPI_BOOKING_AGENT_RATIO NUMERIC(18, 4) = 0, -- Meet Target
	   @sKPI_ROLLIG_RATIO	    NUMERIC(18, 4) = 0, -- Meet Target
	   @sKPI_MARKER_RTN_RATIO    NUMERIC(18, 4) = 0; -- Meet Target

    --Top
    BEGIN

	   --SELECT * FROM #sTmpAgentList_KPI AS stal;
	   --SELECT * FROM #sTmpAgentListAmt AS stala;
	   --SELECT * FROM #sTmpRtnTable AS strt;
	   --SELECT * FROM #sTeamTarget AS stt;

	   -- KPI 比例
	   SELECT @sKPI_ONDUTY = ISNULL(MAX(stt.wPoint), 0)
	   FROM #sTmpRtnTable AS strt
	   INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_ONDUTY_RATIO_%'
	   WHERE strt.wGroupCode = 'Active'
		    AND IIF(@sTotalAgentCnt = 0, 0, (CAST(strt.wGroupAgentCnt AS NUMERIC(18, 4)) / CAST(@sTotalAgentCnt AS NUMERIC(18, 4))) * 100.0) >= stt.wTarget;

	   -- KPI 地區
	   SELECT @sKPI_AREA_MACAU = 1
	   FROM #sTmpRtnTable AS strt
	   WHERE strt.wGroupCode = 'Area_Macau'
		    AND strt.wGroupAgentCnt > 0;

	   SELECT @sKPI_AREA_PHILIPPINES = 1
	   FROM #sTmpRtnTable AS strt
	   WHERE strt.wGroupCode = 'Area_Philippines'
		    AND strt.wGroupAgentCnt > 0;

	   SELECT @sKPI_AREA_KOREA = 1
	   FROM #sTmpRtnTable AS strt
	   WHERE strt.wGroupCode = 'Area_Korea'
		    AND strt.wGroupAgentCnt > 0;

	   SELECT @sKPI_AREA_VIETNAM = 1
	   FROM #sTmpRtnTable AS strt
	   WHERE strt.wGroupCode = 'Area_Vietnam'
		    AND strt.wGroupAgentCnt > 0;

	   SELECT @sKPI_AREA_AUSTRALIA = 1
	   FROM #sTmpRtnTable AS strt
	   WHERE strt.wGroupCode = 'Area_Australia'
		    AND strt.wGroupAgentCnt > 0;

	   SELECT @sKPI_AREA_CAMBODIA = 1
	   FROM #sTmpRtnTable AS strt
	   WHERE strt.wGroupCode = 'Area_Cambodia'
		    AND strt.wGroupAgentCnt > 0;

	   SELECT @sKPI_AREA_FOREIGNTOUR = 1
	   FROM #sTmpRtnTable AS strt
	   WHERE strt.wGroupCode = 'Area_Foreign'
		    AND strt.wGroupAgentCnt > 0;

	   SELECT @sKPI_AREA = ISNULL(MAX(stt.wPoint), 0)
	   FROM #sTeamTarget AS stt
	   WHERE stt.wType LIKE 'KPI_AREA_%'
		    AND (@sKPI_AREA_MACAU + @sKPI_AREA_PHILIPPINES + @sKPI_AREA_KOREA + @sKPI_AREA_VIETNAM + @sKPI_AREA_AUSTRALIA + @sKPI_AREA_CAMBODIA + @sKPI_AREA_FOREIGNTOUR) >= stt.wTarget;

	   -- KPI 產品
	   WITH cteProductRatio AS
	   (
		  SELECT
			 'TotalRollingOperate' AS wGroupCode,
			 MAX(   CASE strt.wGroupCode
					   WHEN 'TotalRollingOperate' THEN ISNULL(IIF(@sActiveAgentCnt = 0,
														 0,
														 ISNULL(strt.wGroupAgentCnt, 0) / @sActiveAgentCnt) * 100.0, 0
													 )
					   ELSE 0
				   END
			    ) AS wRatio
		  FROM #sTmpRtnTable AS strt
		  UNION
		  SELECT
			 'TotalRollingCNY' AS wGroupCode,
			 MAX(   CASE strt.wGroupCode
					   WHEN 'TotalRollingCNY' THEN ISNULL(IIF(@sActiveAgentCnt = 0,
													  0,
													  ISNULL(strt.wGroupAgentCnt, 0) / @sActiveAgentCnt) * 100.0, 0
												  )
					   ELSE 0
				   END
			    ) AS wRatio
		  FROM #sTmpRtnTable AS strt
		  WHERE strt.wGroupCode IN ('TotalRollingCNY')
		  UNION
		  SELECT
			 'TotalRollingTel' AS wGroupCode,
			 MAX(   CASE strt.wGroupCode
					   WHEN 'TotalRollingTel' THEN ISNULL(IIF(@sActiveAgentCnt = 0,
													  0,
													  ISNULL(strt.wGroupAgentCnt, 0) / @sActiveAgentCnt) * 100.0, 0
												  )
					   ELSE 0
				   END
			    ) AS wRatio
		  FROM #sTmpRtnTable AS strt
		  WHERE strt.wGroupCode IN ('TotalRollingTel')
	   ),
		   ctePoint AS
	   (
		  SELECT ISNULL(MAX(stt.wPoint), 0) AS wPoint
		  FROM cteProductRatio AS strt
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_PRODUCT_OPERATE_%'
		  WHERE strt.wGroupCode = 'TotalRollingOperate'
			   AND strt.wRatio >= stt.wTarget
		  UNION
		  SELECT ISNULL(MAX(stt.wPoint), 0) AS wPoint
		  FROM cteProductRatio AS strt
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_PRODUCT_CNY_%'
		  WHERE strt.wGroupCode = 'TotalRollingCNY'
			   AND strt.wRatio >= stt.wTarget
		  UNION
		  SELECT ISNULL(MAX(stt.wPoint), 0) AS wPoint
		  FROM cteProductRatio AS strt
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_PRODUCT_TELB_%'
		  WHERE strt.wGroupCode = 'TotalRollingTel'
			   AND strt.wRatio >= stt.wTarget
	   )
	   SELECT @sKPI_PRODUCT = MIN(cp.wPoint)FROM ctePoint AS cp;

	   -- KPI 入場天數
	   DECLARE
		  @pAgentListXML  XML,
		  @pMinMeetTarget INT;

	   SET @pAgentListXML = (SELECT DISTINCT stgll.wAgentCodeIn FROM #sTmpGrpLevelList AS stgll FOR XML RAW('Record'), ROOT('DataSet'));

	   INSERT INTO #sTmpInDay
	   EXEC spq.GetMDInDay @pYearMth = @pYearMth, -- varchar(6)
	   @pMinMeetTarget = 3, -- int
	   @pAgentListXML = @pAgentListXML; -- xml

	   WITH cteInDay AS
	   (
		  SELECT
			 stgll.wLvlAgentCodeIn,
			 SUM(stid.wMaxCnt) AS wInDayCnt
		  FROM #sTmpGrpLevelList AS stgll
		  INNER JOIN #sTmpInDay AS stid ON stid.wAgentCodeIn = stgll.wAgentCodeIn
		  GROUP BY stgll.wLvlAgentCodeIn
	   ),
		   cteTargetCnt AS
	   (
		  SELECT (IIF(@sTotalAgentCnt = 0, 0, CAST(COUNT(1) AS NUMERIC(18, 4)) / @sActiveAgentCnt) * 100.0) AS wRatio
		  FROM cteInDay AS cac
		  INNER JOIN #sTeamTarget AS avgt ON avgt.wType = 'KPI_AVG_AGENT_INPLACE'
		  WHERE cac.wInDayCnt >= avgt.wTarget
	   ),
		   ctePoint AS
	   (
		  SELECT ISNULL(MAX(stt.wPoint), 0) AS wPoint
		  FROM cteTargetCnt AS ctc
		  INNER JOIN #sTeamTarget AS stt ON stt.wType LIKE 'KPI_INPLACE_RATIO__%'
		  WHERE ISNULL(ctc.wRatio, 0) >= stt.wTarget
	   )
	   SELECT @sKPI_INPLACE = ISNULL(MAX(p.wPoint), 0)FROM ctePoint AS p;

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
		  INNER JOIN #sTmpTeamGrpLevelList tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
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
		  INNER JOIN #sTmpTeamGrpLevelList tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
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
		  FROM #sTmpTeamGrpLevelList tala
		  LEFT JOIN cteLastCreditTranAmt lcta ON lcta.wAgentCodeIn = tala.wAgentCodeIn
		  LEFT JOIN cteCurCreditTranAmt ccta ON ccta.wAgentCodeIn = tala.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT ISNULL(SUM(cac.wNewAgentCnt), 0) AS wNewAgentCnt FROM cteAgentCnt cac
	   )
	   SELECT @sKPI_NEW_MARKER_AGENT = ISNULL(MAX(stt.wPoint), 0)
	   FROM #sTeamTarget AS stt
	   JOIN cteResult ON 1 = 1
	   WHERE stt.wType = 'KPI_NEW_MARKER_AGENT'
		    AND cteResult.wNewAgentCnt >= stt.wTarget;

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
		  SELECT COUNT(DISTINCT stgll.wAgentCodeIn) AS wCnt
		  FROM #sTmpAgentList_KPI AS stgll
		  INNER JOIN cteAllRollTran AS cart ON cart.wAgentCodeIn = stgll.wAgentCodeIn
		  INNER JOIN cteAllMDContactNotes AS camdcn ON camdcn.wRollTranNo = cart.wTranNo
		  WHERE camdcn.wIsValid = 'Y'
	   )
	   SELECT @sKPI_BOOKING_AGENT_RATIO = ISNULL(MAX(stt.wPoint), 0)
	   FROM #sTeamTarget AS stt
	   JOIN cteBookingAgent AS cba ON 1 = 1
	   WHERE stt.wType LIKE 'KPI_BOOKING_AGENT_RATIO_%'
		    AND (cba.wCnt / @sActiveAgentCnt) * 100.0 >= stt.wTarget
		    AND @sGroupID = 'PLAYER';

	   -- KPI 轉碼倍數
	   WITH cteRollingRatio AS
	   (
		  SELECT
			 IIF(ISNULL(SUM(tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCapitalAmt + tala.wMasterCasinoCreditAmt), 0) = 0,
				0,
				(ISNULL(SUM(ISNULL(tala.wRollingHKD, 0)), 0) / SUM(tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCapitalAmt + tala.wMasterCasinoCreditAmt))) * 100 AS RollingRatio
		  FROM #sTmpAgentListAmt tala
	   )
	   SELECT @sKPI_ROLLIG_RATIO = ISNULL(MAX(stt.wPoint), 0)
	   FROM #sTeamTarget AS stt
	   JOIN cteRollingRatio ON 1 = 1
	   WHERE stt.wType = 'KPI_ROLLING_RATIO'
		    AND cteRollingRatio.RollingRatio >= stt.wTarget;

	   -- KPI 收帳率
	   WITH cteAllMarkerRtn AS
	   (
		  SELECT ISNULL(SUM(rtn.wAmountHKD), 0) AS wAmountHKD
		  FROM
		  (	 SELECT SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM dbo.eIOUTran AS eit
			 INNER JOIN #sTmpAllTeamFollowAgent AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
				  AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 UNION ALL
			 SELECT SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM arch.vwIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sTmpAllTeamFollowAgent AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
				  AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
				  AND @sUseArcheAgentContact = 'Y'
			 UNION ALL
			 SELECT SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM dbo.eSpecialIOUTran AS eit
			 INNER JOIN #sTmpAllTeamFollowAgent AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR')
				  AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 UNION ALL
			 SELECT SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sTmpAllTeamFollowAgent AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR', 'CWR', 'TSR')
				  AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
				  AND @sUseArcheSpecialIOUTran = 'Y'
		  ) AS rtn
	   ),
		   cteAllMarker AS
	   (
		  SELECT ISNULL(SUM(iou.wAmountHKD), 0) AS wAmountHKD
		  FROM
		  (	 SELECT SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM dbo.eIOUTran AS eit
			 INNER JOIN #sTmpAllTeamFollowAgent AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
				  --AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 UNION ALL
			 SELECT SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM arch.vwIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sTmpAllTeamFollowAgent AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IO', 'SO', 'CIO','PO')
				  --AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
				  AND @sUseArcheIOUTran = 'Y'
			 UNION ALL
			 SELECT SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM dbo.eSpecialIOUTran AS eit
			 INNER JOIN #sTmpAllTeamFollowAgent AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IO', 'SO', 'CIO')
				  --AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 UNION ALL
			 SELECT SUM(eit.wAmountHKD) AS wAmountHKD
			 FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sTmpAllTeamFollowAgent AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IO', 'SO', 'CIO', 'CWO', 'TSO')
				  --AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
				  AND dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01')) = 'Y'
		  ) AS iou
	   )
	   SELECT @sKPI_MARKER_RTN_RATIO = ISNULL(MAX(stt.wPoint), 0)
	   FROM cteAllMarkerRtn AS camr
	   JOIN cteAllMarker AS cam ON 1 = 1
	   JOIN #sTeamTarget AS stt ON 1 = 1
	   WHERE stt.wType LIKE 'KPI_MARKER_RTN_RATIO_%'
		    AND IIF(cam.wAmountHKD = 0, 0, (camr.wAmountHKD / cam.wAmountHKD) * 100.0) >= stt.wTarget;

	   --SET @sKPI_CREDIT = @sKPI_NEW_MARKER_AGENT * 0.5 + @sKPI_BOOKING_AGENT_RATIO * 0.5 + @sKPI_ROLLIG_RATIO * 0.5;

	   IF @sGroupID = 'PLAYER'
	   BEGIN
		  SELECT
			 @sKPI_TOTAL
			 = MAX((CASE stt.wType WHEN 'KPI_ITEM_AREA_RATIO_PLAYER' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_AREA)
			   + MAX((CASE stt.wType WHEN 'KPI_ITEM_PRODUCT_RATIO_PLAYER' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_PRODUCT)
			   + MAX((CASE stt.wType WHEN 'KPI_ITEM_INPLACE_RATIO_PLAYER' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_INPLACE)
			   + MAX((CASE stt.wType WHEN 'KPI_ITEM_ONDUTY_RATIO_PLAYER' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_ONDUTY)
			   + MAX((CASE stt.wType WHEN 'KPI_ITEM_BOOKING_RATIO_PLAYER' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_BOOKING_AGENT_RATIO)
		  FROM #sTeamTarget AS stt;
	   END;
	   ELSE IF @sGroupID = 'AGENT'
	   BEGIN
		  SELECT
			 @sKPI_TOTAL
			 = MAX((CASE stt.wType WHEN 'KPI_ITEM_AREA_RATIO_AGENT' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_AREA)
			   + MAX((CASE stt.wType WHEN 'KPI_ITEM_PRODUCT_RATIO_AGENT' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_PRODUCT)
			   + MAX((CASE stt.wType WHEN 'KPI_ITEM_INPLACE_RATIO_AGENT' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_INPLACE)
			   + MAX((CASE stt.wType WHEN 'KPI_ITEM_ONDUTY_RATIO_AGENT' THEN stt.wTarget ELSE 0 END) / 100 * @sKPI_ONDUTY)
		  FROM #sTeamTarget AS stt;
	   END;

	   SET @sKPI_BOUNS = @sKPI_NEW_MARKER_AGENT * 0.05 + @sKPI_ROLLIG_RATIO * 0.05 + @sKPI_MARKER_RTN_RATIO;

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_AREA', 'KPI_AREA', N'地區', 0, 0, 0, @sKPI_AREA, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_PRODUCT', 'KPI_PRODUCT', N'產品', 0, 0, 0, @sKPI_PRODUCT, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_ONDUTY', 'KPI_ONDUTY', N'比例', 0, 0, 0, @sKPI_ONDUTY, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_INPLACE', 'KPI_INPLACE', N'天數', 0, 0, 0, @sKPI_INPLACE, '';

	   --INSERT INTO #sRtnTable (	wTabType,
	   --			wGroupType,
	   --			wGroupCode,
	   --			wGroupName,
	   --			wGroupAgentCnt,
	   --			wGroupOtherCnt,
	   --			wGroupAmtHKD,
	   --			wGroupOtherAmtHKD,
	   --			wGroupAgentList
	   --		 )
	   --SELECT
	   --'Top',
	   --'KPI_CREDIT_BOOKING',
	   --CASE WHEN @sGroupID = 'AGENT' THEN 'KPI_CREDIT' ELSE 'KPI_BOOKING' END,
	   --CASE WHEN @sGroupID = 'AGENT' THEN N'新批額' ELSE N'預約' END,
	   --0,
	   --0,
	   --0,
	   --@sKPI_CREDIT,
	   --'';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_TOTAL', 'KPI_TOTAL', N'工作總分', 0, 0, 0, @sKPI_TOTAL, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_NEW_MARKER_AGENT', 'KPI_NEW_MARKER_AGENT', N'新批額', 0, 0, 0, @sKPI_NEW_MARKER_AGENT, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_BOOKING_AGENT_RATIO', 'KPI_BOOKING_AGENT_RATIO', N'預約比例', 0, 0, 0, @sKPI_BOOKING_AGENT_RATIO, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_ROLLIG_RATIO', 'KPI_ROLLIG_RATIO', N'轉碼倍數', 0, 0, 0, @sKPI_ROLLIG_RATIO, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_MARKER_RTN_RATIO', 'KPI_MARKER_RTN_RATIO', N'收帳率', 0, 0, 0, @sKPI_MARKER_RTN_RATIO, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT 'Top', 'KPI_BOUNS', 'KPI_BOUNS', N'Bouns', 0, 0, 0, @sKPI_BOUNS, '';

	   INSERT INTO #sRtnTable (	wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList
						 )
	   SELECT
		  'Top',
		  'KPI_POINT_LEVEL',
		  ISNULL(MAX(stt.wType), ''),
		  ISNULL(MAX(stt.wType), ''),
		  0,
		  0,
		  0,
		  ISNULL(MAX(stt.wPoint), 0),
		  ''
	   FROM #sTeamTarget AS stt
	   WHERE stt.wType LIKE 'KPI_POINT_LEVEL_%'
		    AND @sKPI_TOTAL >= stt.wPoint;
    END;

    SET @pRtnTable = (	SELECT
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
					FROM #sRtnTable
					FOR XML RAW('Record'), ROOT('DataSet')
				 );

    IF @pIsRtn = 'Y'
    BEGIN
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
    END;

    IF OBJECT_ID('tempdb..#sTmpAgentList_KPI') IS NOT NULL
	   DROP TABLE #sTmpAgentList_KPI;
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
    IF OBJECT_ID('tempdb..#sAllTeamMembers') IS NOT NULL
	   DROP TABLE #sAllTeamMembers;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sTmpRtnTable') IS NOT NULL
	   DROP TABLE #sTmpRtnTable;
    IF OBJECT_ID('tempdb..#sTmpTeamGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpTeamGrpLevelList;
    IF OBJECT_ID('tempdb..#sTeamTarget') IS NOT NULL
	   DROP TABLE #sTeamTarget;
    IF OBJECT_ID('tempdb..#sTmpInDay') IS NOT NULL
	   DROP TABLE #sTmpInDay;
    IF OBJECT_ID('tempdb..#sTmpAllTeamFollowAgent') IS NOT NULL
	   DROP TABLE #sTmpAllTeamFollowAgent;
END;























GO
