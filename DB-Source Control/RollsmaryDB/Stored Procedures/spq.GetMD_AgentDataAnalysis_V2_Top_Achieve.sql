SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Top_Achieve] (
    /*
		  EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_Achieve] 1000002276, '201802', '', 'MEMBER', 10000000010000
		  EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_Achieve] 1000000124, '201510', '', 'MEMBER', 99000000010023

		版面:市場系統-->客戶數據分析-->TOP業績
	*/
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
					   --@pTabType VARCHAR(30), -- Top(Top總數部分),Achieve(業績),PlaceIn(入場),Marker(借貸),Contact(接觸),AccountStructure(戶口結構)
    @pRole    VARCHAR(30),  -- 身份
    @pTeamRID BIGINT --組別
)
AS
BEGIN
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
    --	wGroupOtherAgentList VARCHAR(MAX)
    --)
    --SELECT *  FROM @sRtnTable;
    --RETURN;

    --DECLARE @sUseArch VARCHAR(1);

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
			@sUseArcheAgentContact VARCHAR(1);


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
	   wMasterCasinoCreditAmt NUMERIC(18, 4)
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
	   @sCurMonthEndDate = wCurMonthEndDate,
	   @sCurMonthStartDateTime = wCurMonthStartDateTime,
	   @sCurMonthEndDateTime = wCurMonthEndDateTime,
	   @sIsCurrent = wIsCurrent
    FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'));

	SET @sTable = 'eAgentContact';
	SET @sDateTime = @sCurMonthStartDateTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime, -- varchar(20)
						@pUseArch = @sUseArcheAgentContact OUTPUT;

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
    SELECT 'Top', 'Role', ISNULL(@pRole, ''), N'身份', 0, 0, 0, 0, '';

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

    --SELECT * FROM #sTmpAgentList AS stal;

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList (   wAgentCodeIn,
							   wLvlAgentCodeIn,
							   wUsrRiD,
							   wRole
						    )
    SELECT wAgentCodeIn, wLvlAgentCodeIn, wUsrRiD, wRole FROM #sTmpAgentFollow;

    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniAgentLst FROM #sTmpGrpLevelList AS stgll;

    --SELECT * FROM #sUniAgentLst AS sual;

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

    --SELECT * FROM #sTmpAgentListAmt;
    --SELECT * FROM #sTmpGrpLevelList AS stgll;
    --SELECT * FROM #sTmpAgentList AS stal

    --Top和接觸才需要判斷是否 聯絡（接觸） 過,wIsContact = 'Y'表示有接觸過，否則沒接觸過
    BEGIN
	   --判斷Agent是否接觸過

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

    --Top
    BEGIN

	   --Top-->業績   (所有跟進戶口本月總轉碼（A數 + B數 + 營運 + 海外團）（HKD）)
	   WITH cteData AS
	   (
		  SELECT ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sUniAgentLst tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  UNION ALL
		  SELECT ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sUniAgentLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE mabrd.wYearMth = @sCurYearMth
	   )
	   SELECT @sTotalRollingHKD = ISNULL(ISNULL(SUM(tala.wRollingHKD), 0), 0)FROM cteData tala;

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
	   SELECT 'Top', 'TotalAchieve', 'TotalAchieve', N'業績', 0, 0, @sTotalRollingHKD, 0, ''

	   --Top-->營運轉碼       (所有跟進戶口營運轉碼（HKD）)
	   ;
	   WITH cteData AS
	   (
		  SELECT
			 tl.wAgentCodeIn,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRolling
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sUniAgentLst tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
			   --AND otds.wRolling > 0
		  GROUP BY tl.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT COUNT(DISTINCT staf.wLvlAgentCodeIn) AS wAgentCnt
		  FROM cteData cd
		  INNER JOIN #sTmpAgentFollow AS staf ON staf.wAgentCodeIn = cd.wAgentCodeIn
	   )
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
		  'TotalRollingOperate',
		  'TotalRollingOperate',
		  N'營運',
		  ISNULL(MAX(r.wAgentCnt), 0),
		  0,
		  ISNULL(SUM(d.wRolling), 0),
		  0,
		  ''
	   FROM cteData AS d
	   JOIN cteResult AS r ON 1 = 1


	   --Top-->人民幣轉碼        (所有跟進戶口CNY轉碼（CNY）)






	   ;
	   WITH cteData AS
	   (
		  SELECT
			 tl.wAgentCodeIn,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sUniAgentLst tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
			   AND otds.wSettleCurrCode = 'CNY'
		  GROUP BY tl.wAgentCodeIn
		  UNION ALL
		  SELECT
			 tl.wAgentCodeIn,
			 ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sUniAgentLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE mabrd.wYearMth = @sCurYearMth
		    AND mabrd.wCurrCode = 'CNY'
		  GROUP BY tl.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT COUNT(DISTINCT staf.wLvlAgentCodeIn) AS wAgentCnt
		  FROM cteData cd
		  INNER JOIN #sTmpAgentFollow AS staf ON staf.wAgentCodeIn = cd.wAgentCodeIn
	   )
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
		  'TotalRollingCNY',
		  'TotalRollingCNY',
		  N'人民幣',
		  ISNULL(MAX(ad.wAgentCnt), 0),
		  0,
		  ISNULL(SUM(d.wRollingHKD), 0),
		  0,
		  ''
	   FROM cteData d
	   JOIN cteResult ad ON 1 = 1;

	   --Top-->現金轉碼        (所有跟進戶口現金轉碼(HKD))
	   WITH cteData AS
	   (
		  SELECT
			 tl.wAgentCodeIn,
			 ISNULL(SUM(mabrd.wRollingAPlayTypeCHKD + mabrd.wRollingBPlayTypeCHKD), 0) AS wRolling
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sUniAgentLst AS tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE /*(mabrd.wRollingAPlayTypeCHKD + mabrd.wRollingAPlayTypeMIHKD + mabrd.wRollingBPlayTypeCHKD + mabrd.wRollingBPlayTypeMIHKD) > 0
		    AND*/ mabrd.wYearMth = @sCurYearMth
		  GROUP BY tl.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT DISTINCT
			 staf.wLvlAgentCodeIn,
			 ISNULL(cd.wRolling, 0) AS wRolling,
			 staf.wAgentCodeIn
		  FROM cteData cd
		  INNER JOIN #sTmpAgentFollow AS staf ON staf.wAgentCodeIn = cd.wAgentCodeIn
	   )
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
		  'TotalRollingCash',
		  'TotalRollingCash',
		  N'現金',
		  COUNT(DISTINCT r.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(r.wRolling), 0),
		  0,
		  ''
	   FROM cteResult AS r;

	   --Top-->借貸轉碼
	   WITH cteData AS
	   (
		  SELECT
			 tl.wAgentCodeIn,
			 ISNULL(
					 SUM(mabrd.wRollingAPlayTypeSHKD + mabrd.wRollingAPlayTypeIHKD + mabrd.wRollingAPlayTypeCIHKD + mabrd.wRollingBPlayTypeSHKD + mabrd.wRollingBPlayTypeIHKD
						+ mabrd.wRollingBPlayTypeCIHKD + mabrd.wRollingAPlayTypeMIHKD + mabrd.wRollingBPlayTypeMIHKD
					    ), 0
				  ) AS wRolling
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sUniAgentLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE /*(mabrd.wRollingAPlayTypeSHKD + mabrd.wRollingAPlayTypeIHKD + mabrd.wRollingAPlayTypeCIHKD + mabrd.wRollingBPlayTypeSHKD + mabrd.wRollingBPlayTypeIHKD + mabrd.wRollingBPlayTypeCIHKD) > 0
		    AND*/ mabrd.wYearMth = @sCurYearMth
		  GROUP BY tl.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT DISTINCT
			 staf.wLvlAgentCodeIn,
			 ISNULL(cd.wRolling, 0) AS wRolling,
			 staf.wAgentCodeIn
		  FROM cteData cd
		  INNER JOIN #sTmpAgentFollow AS staf ON staf.wAgentCodeIn = cd.wAgentCodeIn
	   )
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
		  'TotalRollingMarker',
		  'TotalRollingMarker',
		  N'借貸',
		  COUNT(DISTINCT r.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(r.wRolling), 0),
		  0,
		  ''
	   FROM cteResult AS r

	   -- Top--> Tel Rolling
	   ;
	   WITH cteData AS
	   (
		  SELECT
			 mabrd.wAgentCodeIn,
			 SUM(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) AS wRolling		  
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sUniAgentLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
		    AND*/ mabrd.wYearMth = @sCurYearMth
		  GROUP BY mabrd.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT DISTINCT
			 staf.wLvlAgentCodeIn,
			 ISNULL(cd.wRolling, 0) AS wRolling,
			 staf.wAgentCodeIn
		  FROM cteData cd
		  INNER JOIN #sTmpAgentFollow AS staf ON staf.wAgentCodeIn = cd.wAgentCodeIn
	   )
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
		  'TotalRollingTel',
		  'TotalRollingTel',
		  N'電投',
		  COUNT(DISTINCT cr.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(cr.wRolling), 0),
		  0,
		  ''
	   FROM cteResult AS cr;


    END;


    --業績(Achieve)
    BEGIN
	   --業績 --> 地區分佈     (跟進戶口[澳門] / [菲律賓] / [轉國] / [澳洲] / [越南] / [海外團] 分佈% (HKD) )
	   ;
	   WITH cteData AS
	   (
		  SELECT
			 otds.wCompNo,
			 tl.wAgentCodeIn,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sUniAgentLst AS tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
			   --AND otds.wRolling > 0
		  GROUP BY otds.wCompNo,
				 tl.wAgentCodeIn
		  UNION ALL
		  SELECT
			 mabrd.wCompNo,
			 tl.wAgentCodeIn,
			 SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sUniAgentLst AS tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE mabrd.wYearMth = @sCurYearMth
		  GROUP BY mabrd.wCompNo,
				 tl.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT DISTINCT
			 cd.wCompNo,
			 staf.wLvlAgentCodeIn
		  FROM cteData cd
		  INNER JOIN #sTmpAgentFollow AS staf ON staf.wAgentCodeIn = cd.wAgentCodeIn
		  WHERE ISNULL(cd.wRollingHKD, 0) > 0
	   ),
		   cteRolling AS
	   (
		  SELECT cr.wCompNo, SUM(ISNULL(cr.wRollingHKD, 0)) AS wRollingHKD FROM cteData AS cr GROUP BY cr.wCompNo
	   )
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
		  CASE
			  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
			  WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
			  WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
			  WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
			  WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
			  WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
		  END,
		  CASE
			  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
			  WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
			  WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
			  WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
			  WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
			  WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
		  END,
		  IIF(c.wLocationGrp IN ('philip01', 'philip02'),
			 N'菲律賓',
			 IIF(c.wLocationGrp IN ('aust01', 'aust02'),
				N'澳洲',
				mlu.wTitle)),
		  --(SELECT COUNT(DISTINCT r.wLvlAgentCodeIn)FROM cteResult r INNER JOIN cteRolling ON cteRolling.wCompNo = r.wCompNo),
		  (	 SELECT COUNT(DISTINCT r.wLvlAgentCodeIn)
			 FROM cteResult r
			 LEFT JOIN dbo.mCompany c2 WITH (NOLOCK) ON c2.wCompNo = r.wCompNo
			 WHERE (CASE
					   WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
					   WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
					   WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
					   WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
					   WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
					   WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
				   END
				  ) = (CASE
						  WHEN c2.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
						  WHEN c2.wLocationGrp = 'kor01' THEN 'Area_Korea'
						  WHEN c2.wLocationGrp = 'mac01' THEN 'Area_Macau'
						  WHEN c2.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
						  WHEN c2.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
						  WHEN c2.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
					  END
					 )
		  ),
		  0,
		  ISNULL(SUM(cd.wRollingHKD), 0),
		  0,
		  ''
	   FROM cteRolling cd
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = cd.wCompNo
	   LEFT JOIN dbo.mLookUp mlu WITH (NOLOCK) ON mlu.wType = 'COUNTRY'
										 AND mlu.wCode = c.wLocation
	   --WHERE cd.wRollingHKD > 0
	   GROUP BY CASE
				  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
				  WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
				  WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
				  WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
				  WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
				  WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
			  END,
			  CASE
				  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
				  WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
				  WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
				  WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
				  WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
				  WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
			  END,
			  IIF(c.wLocationGrp IN ('philip01', 'philip02'), N'菲律賓', IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle));

	   WITH cteData AS
	   (
		  SELECT
			 tl.wAgentCodeIn,
			 ISNULL(SUM(mabrd.wForeignTranHKD), 0) AS wForeignTranHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sUniAgentLst AS tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE /*mabrd.wForeignTranHKD > 0
		    AND*/ mabrd.wYearMth = @sCurYearMth
		  GROUP BY tl.wAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT DISTINCT
			 staf.wLvlAgentCodeIn,
			 ISNULL(cd.wForeignTranHKD, 0) AS wForeignTranHKD,
			 staf.wAgentCodeIn
		  FROM cteData cd
		  INNER JOIN #sTmpAgentFollow AS staf ON staf.wAgentCodeIn = cd.wAgentCodeIn
	   )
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
		  'Area_Foreign',
		  'Area_Foreign',
		  N'海外',
		  COUNT(DISTINCT r.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(r.wForeignTranHKD), 0),
		  0,
		  ''
	   FROM cteResult AS r;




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


    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sUniAgentLst') IS NOT NULL
	   DROP TABLE #sUniAgentLst;
    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
END;

















GO
