SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Top_Contact] (
    /*
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_Contact] 10000000010060,'201510','','LEADER',''
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_Contact] 1000000124,'201510','','MEMBER',99000000010023

		版面:市場系統-->客戶數據分析-->TOP接觸
	*/
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
					  --@pTabType VARCHAR(30) , -- Top(Top總數部分),Achieve(業績),PlaceIn(入場),Marker(借貸),Contact(接觸),AccountStructure(戶口結構)
    @pRole    VARCHAR(30), -- 身份
    @pTeamRID BIGINT	  --組別
)
AS
BEGIN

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
    --	wGroupOtherAgentList VARCHAR(MAX)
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
			@sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1),
			@sUseArcheMDContactNotes VARCHAR(1);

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
	   wContactCnt		 INT,
	   wValidCnt		 INT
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

    --所有組員
    CREATE TABLE #sAllTeamMembers (
	   RowID	  BIGINT,
	   wRole	  VARCHAR(10),
	   wTeamRID BIGINT,
	   wStatus  CHAR(1),
	   wYearMth VARCHAR(6),
	   wUsrRID  BIGINT
    );

    --所有跟進的戶口
    CREATE TABLE #sAgentFollow (
	   wAgentCodeIn VARCHAR(14),
	   wStatus	 CHAR(1),
	   wDtlStatus	 CHAR(1),
	   wUsrRid	 BIGINT,
	   wUpdDt		 DATETIME2,
	   wDtlUpdDt	 DATETIME2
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
	SET @sDateTime = @sCurMonthStartDateTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	SET @sTable = 'eMDContactNotes';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheMDContactNotes OUTPUT;
						
    SELECT @sGroupID = mt.wGroupID
    FROM dbo.mTeam mt
    WHERE mt.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN '' ELSE @pYearMth END
		AND mt.wOrgRID = @pTeamRID;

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
    FROM dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, @pTeamRID);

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


    --總戶口數
    SELECT @sTotalAgentCnt = ISNULL(COUNT(DISTINCT tal.wAgentCodeIn), 0)FROM #sTmpAgentList tal;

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
							   wContactCnt,
							   wValidCnt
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
	   0
    FROM #sTmpAgentList sa
    GROUP BY sa.wAgentCodeIn;

    WITH cteContactTran AS
    (
	   SELECT
		  ectp.wAgentCodeIn,
		  COUNT(IIF(ect.wCategoryCd LIKE '%04%' OR ect.wCategoryCd LIKE '%05%', 1, NULL)) AS wDinnerCnt,
		  COUNT(IIF(ect.wCategoryCd LIKE '%01%' OR ect.wCategoryCd LIKE '%03%' OR ect.wCategoryCd LIKE '%06%' OR ect.wCategoryCd LIKE '%07%' OR ect.wCategoryCd LIKE '%08%', 1, NULL)) AS wDatingCnt,
		  COUNT(IIF(ect.wCategoryCd LIKE '%02%' OR ect.wCategoryCd LIKE '%09%' OR ect.wCategoryCd LIKE '%10%' OR ect.wCategoryCd LIKE '%11%' OR ect.wCategoryCd LIKE '%12%', 1, NULL)) AS wEntertainCnt
	   FROM CRM.dbo.eContactTran AS ect
	   INNER JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wContactTranRid = ect.RowID
	   WHERE ect.wStatus = 'A'
		    AND ect.wDateFrom
		    BETWEEN @sCurMonthStartDate AND @sCurMonthEndDateTime
		    AND ect.wContactStatus = 'FINISHED'
	   GROUP BY ectp.wAgentCodeIn
    )
    SELECT DISTINCT ct.* INTO #sAllContactTran FROM cteContactTran AS ct 	   
    INNER JOIN #sTmpAgentList AS stal ON stal.wAgentCodeIn = ct.wAgentCodeIn;

    --接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 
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
	   tala.wRollingRatio = IIF(ISNULL(tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCreditAmtYellow + tala.wCreditAmtForeign, 0) = 0,
						   0,
						   ISNULL(ad.wRollingHKD, 0) / (tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCreditAmtYellow + tala.wCreditAmtForeign))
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

	   WITH cteAllRollTran AS
	   (
		  SELECT
			 tgll.wAgentCodeIn,
			 rt.wTranNo
		  FROM dbo.eRollTran rt WITH (NOLOCK)
		  INNER JOIN #sTmpAgentList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
		  WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  UNION ALL
		  SELECT
			 tgll.wAgentCodeIn,
			 rt.wTranNo
		  FROM arch.vwRollTran rt WITH (NOLOCK)
		  INNER JOIN #sTmpAgentList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
		  WHERE @sUseArcheIOUTran = 'Y'
			   AND SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   ),
		   cteMDContactCurrentMonth AS
	   (
		  SELECT emcn.wRollTranNo, emcn.wIsValid FROM dbo.eMDContactNotes AS emcn WHERE ISNULL(emcn.wFollowBy, 0) <> 0
		  UNION ALL
		  SELECT
			 vmcn.wRollTranNo,
			 vmcn.wIsValid
		  FROM arch.vwMDContactNotes AS vmcn
		  WHERE @sUseArcheMDContactNotes = 'Y'
			   AND ISNULL(vmcn.wFollowBy, 0) <> 0
	   ),
		   cteData AS
	   (
		  SELECT
			 rt.wAgentCodeIn,
			 COUNT(1) AS wContactCnt,
			 COUNT(IIF(mc.wIsValid = 'Y', 1, NULL)) AS wValidCnt
		  FROM cteAllRollTran AS rt
		  INNER JOIN cteMDContactCurrentMonth AS mc ON mc.wRollTranNo = rt.wTranNo
		  GROUP BY rt.wAgentCodeIn
	   )
	   UPDATE stala
	   SET
		  stala.wContactCnt = d.wContactCnt,
		  stala.wValidCnt = d.wValidCnt
	   FROM #sTmpAgentListAmt AS stala
	   INNER JOIN cteData AS d ON d.wAgentCodeIn = stala.wAgentCodeIn;
    END;

    --Top
    BEGIN

	   --Top-->有效入場接觸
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
		  'ValidInPlaceContactCnt',
		  'ValidInPlaceContactCnt',
		  N'有效入場接觸',
		  ISNULL(SUM(tala.wValidCnt), 0),
		  0,
		  0,
		  0,
		  ''
	   FROM #sTmpAgentListAmt tala;


	   --Top-->無效入場接觸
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
		  'InvalidInPlaceContactCnt',
		  'InvalidInPlaceContactCnt',
		  N'無效入場接觸',
		  ISNULL(SUM(tala.wContactCnt - tala.wValidCnt), 0),
		  0,
		  0,
		  0,
		  ''
	   FROM #sTmpAgentListAmt tala;


	   --Top-->飯局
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
		  'TotalDinnerCnt',
		  'TotalDinnerCnt',
		  N'飯局',
		  ISNULL(SUM(sact.wDinnerCnt), 0),
		  0,
		  0,
		  0,
		  ''
	   FROM #sAllContactTran AS sact;



	   --Top-->約會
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
		  'TotalDatingCnt',
		  'TotalDatingCnt',
		  N'約會',
		  ISNULL(SUM(sact.wDatingCnt), 0),
		  0,
		  0,
		  0,
		  ''
	   FROM #sAllContactTran AS sact;


	   --Top-->應酬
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
		  'TotalEntertainCnt',
		  'TotalEntertainCnt',
		  N'應酬',
		  ISNULL(SUM(sact.wEntertainCnt), 0),
		  0,
		  0,
		  0,
		  ''
	   FROM #sAllContactTran AS sact;

	   --Top-->接觸次數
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
		  'ContactCnt',
		  'ContactCnt',
		  N'接觸次數',
		  ISNULL(SUM(srt.wGroupAgentCnt), 0),
		  0,
		  0,
		  0,
		  ''
	   FROM #sRtnTable AS srt
	   WHERE srt.wGroupCode IN ('ValidInPlaceContactCnt', 'TotalDinnerCnt', 'TotalDatingCnt', 'TotalEntertainCnt');


    END;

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
    IF OBJECT_ID('tempdb..#sAllTeamMembers') IS NOT NULL
	   DROP TABLE #sAllTeamMembers;
    IF OBJECT_ID('tempdb..#sAgentFollow') IS NOT NULL
	   DROP TABLE #sAgentFollow;
    IF OBJECT_ID('tempdb..#sAllContactTran') IS NOT NULL
	   DROP TABLE #sAllContactTran;
END;
















GO
