SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Achieve] (
    /*
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Achieve] 1000002276, '201802', '', 'MEMBER', 10000000010000
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_Achieve] 1000002276, '201802', '', 'MEMBER', 10000000010000	
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Achieve] 0,'201510','','LEADER',0

		版面:市場系統-->客戶數據分析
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
    --	wGroupAgentList VARCHAR(MAX) ,
    --       wGroupOtherAgentList VARCHAR(MAX)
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
	   @sIsCurrent			  VARCHAR(1)	 = 'Y',
	   @sTeamList			  VARCHAR(1000),
	   @sTotalAgentCnt		  INT,
	   @sTotalRollingHKD	  NUMERIC(18, 4),
	   @sDefaultMainCompNo	  INT		 = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14)	 = '9500000001',
	   @sGroupID			  NVARCHAR(100); --AGENT / PLAYER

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
	   wCapitalAmt		 NUMERIC(18, 4)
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

    --當前整年的時間
    CREATE TABLE #sSettlePeriod (
	   wYear		   VARCHAR(4),
	   wMonth		   VARCHAR(2),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2(7),
	   wEndDateTime   DATETIME2(7)
    );

    --返回的table
    CREATE TABLE #sRtnTable (
	   wTabType		 VARCHAR(30),
	   wGroupType		 VARCHAR(30),
	   wGroupCode		 VARCHAR(50),
	   wGroupName		 NVARCHAR(20),
	   wSeqNo			 INT, --用于排序 
	   wGroupAgentCnt	 INT,
	   wGroupOtherCnt	 INT,
	   wGroupAmtHKD	 NUMERIC(18, 4),
	   wGroupOtherAmtHKD NUMERIC(18, 4),
	   wGroupAgentList	 VARCHAR(MAX)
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

    SELECT @sGroupID = wGroupID
    FROM dbo.mTeam mt
    WHERE mt.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN '' ELSE @pYearMth END
		AND mt.wOrgRID = @pTeamRID;

    INSERT INTO #sSettlePeriod (	wYear,
							wMonth,
							wStartDate,
							wEndDate,
							wStartDateTime,
							wEndDateTime
						 )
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

    --SELECT * FROM #sSettlePeriod AS ssp;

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
						 wGroupOtherAmtHKD
					  )
    SELECT 'Top', 'Role', @pRole, N'身份', 0, 0, 0, 0
    --獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
    ;

    ------------------------------------------------------------------------------------------------------------------------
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

    --SELECT * FROM #sTmpAgentFollow AS staf;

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

    --SELECT * FROM #sTmpGrpLevelList AS stgll;

    ------------------------------------------------------------------------------------------------------------------------

    --總戶口數
    SELECT @sTotalAgentCnt = ISNULL(COUNT(DISTINCT wAgentCodeIn), 0)FROM #sTmpAgentList tal;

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
							   wCapitalAmt
						    )
    SELECT sa.wAgentCodeIn, 0, 0, 0, 0, 0, 0, '', '', 0, '', '', '', 0 FROM #sTmpAgentList sa GROUP BY sa.wAgentCodeIn;

    -- For Test
    --SELECT @sCurYearMth				as sCurYearMth			
    --,@sCurDateTime					as sCurDateTime			
    --,@sCurMonthStartDateTime 		as sCurMonthStartDateTime 
    --,@sCurMonthEndDateTime   		as sCurMonthEndDateTime   
    --,@sCurMonthStartDate     		as sCurMonthStartDate     
    --,@sCurMonthEndDate       		as sCurMonthEndDate       
    --,@sIsCurrent					as sIsCurrent				
    --,@sRole							as sRole					
    --,@sTeamRID						as sTeamRID			
    --,@sTotalAgentCnt				as sTotalAgentCnt			
    --,@sTotalRollingHKD				as sTotalRollingHKD		
    --,@sDefaultMainCompNo			as sDefaultMainCompNo		
    --,@sDefaultMainCageCodeIn 		as sDefaultMainCageCodeIn 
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
			 ect.wUpdDt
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
			 vct.wUpdDt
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
			 ect.wCapitalAmt
		  FROM cteAllCreditTranSource ect
	   ),
		   cteAgentCredit AS
	   (
		  --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
		  SELECT
			 a.wAgentCodeIn,
			 wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1))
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
		  FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN([wCreditAmt], [wCreditCapitalAmt], [wCreditAmtYellow], [wCreditAmtForeign], [wCapitalAmt]))pv
	   ),
		   cteAgentSum AS
	   (
		  SELECT
			 rt.wAgentCodeIn,
			 wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),  --信貸額
			 wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END),
																			  --可簽額
			 wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),
																			  --營運額
			 wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END),
																			  --海外額	
			 wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END) --股本
		  FROM cteCreditRtn rt
		  GROUP BY rt.wAgentCodeIn
	   )
	   UPDATE sa
	   SET
		  sa.wCreditAmt = rt.wCreditAmt,			  --信貸額
		  sa.wCreditCapitalAmt = rt.wCreditCapitalAmt, --可簽額
		  sa.wCreditAmtYellow = rt.wCreditAmtYellow,	  --營運額
		  sa.wCreditAmtForeign = rt.wCreditAmtForeign, --海外額	
		  sa.wIsCredit = IIF(
						 rt.wCreditAmt > 0 OR rt.wCreditCapitalAmt > 0 OR rt.wCreditAmtYellow > 0 OR rt.wCreditAmtForeign > 0,
						 'Y',
						 'N'),
		  sa.wCapitalAmt = rt.wCapitalAmt
	   FROM #sTmpAgentListAmt sa
	   LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;
    --SELECT * FROM #sTmpAgentListAmt	
    END;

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
	   SELECT cd.wLvlAgentCodeIn, ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD FROM cteData cd GROUP BY cd.wLvlAgentCodeIn
    )
    UPDATE
	   tala
    SET
	   tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0),
	   tala.wRollingRatio = IIF(
						   ISNULL(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign, 0) = 0,
						   0,
						   ISNULL(ad.wRollingHKD, 0) / (wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign))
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
	   --DECLARE @sUseArch VARCHAR(1);

	   --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheAgentContact VARCHAR(1);

	SET @sTable = 'eAgentContact';
	SET @sDateTime = @sCurMonthStartDateTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheAgentContact OUTPUT;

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

    --業績(Achieve)
    BEGIN
	   --業績 --> 地區分佈     (跟進戶口[澳門] / [菲律賓] / [韓國] / [澳洲] / [越南] / [柬埔寨] / [海外團] 分佈% (HKD) )
	   ;

	   WITH cteData AS
	   (
		  SELECT
			 otds.wCompNo,
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  GROUP BY otds.wCompNo,
				 tl.wLvlAgentCodeIn
		  UNION ALL
		  SELECT
			 mabrd.wCompNo,
			 tl.wLvlAgentCodeIn,
			 SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE mabrd.wYearMth = @sCurYearMth
		  GROUP BY mabrd.wCompNo,
				 tl.wLvlAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT
			 (CASE
				  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
				  WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
				  WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
				  WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
				  WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
				  WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
			  END
			 ) AS wGroupCode,
			 (IIF(
				 c.wLocationGrp IN ('philip01', 'philip02'),
				 N'菲律賓',
				 IIF(
					c.wLocationGrp IN ('aust01', 'aust02'),
					N'澳洲',
					mlu.wTitle))
			 ) AS wGroupName,
			 cd.wLvlAgentCodeIn AS wAgentCodeIn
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
				 IIF(
					c.wLocationGrp IN ('philip01', 'philip02'),
					N'菲律賓',
					IIF(
					    c.wLocationGrp IN ('aust01', 'aust02'),
					    N'澳洲',
					    mlu.wTitle)),
				 cd.wLvlAgentCodeIn
	   ),
		   cteAgentList AS
	   (
		  SELECT
			 cd.wGroupCode,
			 COUNT(DISTINCT cd.wAgentCodeIn) AS wGroupAgentCnt,
			 STUFF((SELECT DISTINCT ',' + ccd.wAgentCodeIn FROM cteResult ccd WHERE ccd.wGroupCode = cd.wGroupCode FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
		  FROM cteResult cd
		  GROUP BY cd.wGroupCode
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
		  'Achieve',
		  'Area',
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
			 IIF(
				c.wLocationGrp IN ('aust01', 'aust02'),
				N'澳洲',
				mlu.wTitle)),
		  --COUNT(DISTINCT cd.wLvlAgentCodeIn),
		  MAX(cal.wGroupAgentCnt),
		  0,
		  ISNULL(SUM(cd.wRollingHKD), 0),
		  0,
		  MAX(cal.wGroupAgentList)
	   FROM cteData cd
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = cd.wCompNo
	   LEFT JOIN dbo.mLookUp mlu WITH (NOLOCK) ON mlu.wType = 'COUNTRY'
										 AND mlu.wCode = c.wLocation
	   LEFT JOIN cteAgentList AS cal ON cal.wGroupCode = (CASE
												    WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
												    WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
												    WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
												    WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
												    WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
												    WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
											    END
											   )
	   GROUP BY CASE
				  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'Area_Australia'
				  WHEN c.wLocationGrp = 'kor01' THEN 'Area_Korea'
				  WHEN c.wLocationGrp = 'mac01' THEN 'Area_Macau'
				  WHEN c.wLocationGrp IN ('philip01', 'philip02') THEN 'Area_Philippines'
				  WHEN c.wLocationGrp = 'viet01' THEN 'Area_Vietnam'
				  WHEN c.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
			  END,
			  IIF(c.wLocationGrp IN ('philip01', 'philip02'),
				 N'菲律賓',
				 IIF(
					c.wLocationGrp IN ('aust01', 'aust02'),
					N'澳洲',
					mlu.wTitle));

	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
					    WHERE /*mabrd.wForeignTranHKD > 0
							AND*/ mabrd.wYearMth = @sCurYearMth
					    GROUP BY tl.wLvlAgentCodeIn
					    HAVING SUM(mabrd.wForeignTranHKD) > 0
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'Area',
		  'Area_Foreign',
		  N'海外',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(mabrd.wForeignTranHKD), 0),
		  0,
		  MAX(cal.wGroupAgentList)
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE /*mabrd.wForeignTranHKD > 0
		    AND*/ mabrd.wYearMth = @sCurYearMth;

	   --業績 --> 產品分佈    (跟進戶口[A數] / [B數] / [人民幣] / [營運] / [電投] 分佈% (HKD)  (A為單純A數, B為單純B數, 電投包含電投A & B))  
	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
					    WHERE /*mabrd.wRollingAPlayHKD > 0
							AND*/ mabrd.wYearMth = @sCurYearMth
					    GROUP BY tl.wLvlAgentCodeIn
					    HAVING SUM(mabrd.wRollingAPlayHKD) > 0
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'Product',
		  'Product_Rolling_A',
		  N'A數',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD), 0),
		  0,
		  MAX(cal.wGroupAgentList)	   
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE /*mabrd.wRollingAPlayHKD > 0
		    AND*/ mabrd.wYearMth = @sCurYearMth;

	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
					    WHERE /*mabrd.wRollingBPlayHKD > 0
							AND*/ mabrd.wYearMth = @sCurYearMth
					    GROUP BY tl.wLvlAgentCodeIn
					    HAVING SUM(mabrd.wRollingBPlayHKD) > 0
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'Product',
		  'Product_Rolling_B',
		  N'B數',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(mabrd.wRollingBPlayHKD), 0),
		  0,
		  MAX(cal.wGroupAgentList)
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE /*mabrd.wRollingBPlayHKD > 0
		    AND*/ mabrd.wYearMth = @sCurYearMth;

	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
					    WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
					            							AND*/ mabrd.wYearMth = @sCurYearMth
					    GROUP BY tl.wLvlAgentCodeIn
					    HAVING SUM((mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD)) > 0
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'Product',
		  'Product_Rolling_Tel',
		  N'電投',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD), 0),
		  0,
		  MAX(cal.wGroupAgentList)
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
	           		    AND*/ mabrd.wYearMth = @sCurYearMth;

	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
					    INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
					    WHERE otds.wStatusOperate NOT IN ('4', '9')
							AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
					    GROUP BY tl.wLvlAgentCodeIn
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'Product',
		  'Product_Rolling_Op',
		  N'營運',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0),
		  0,
		  MAX(cal.wGroupAgentList)
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth;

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
			   AND otds.wSettleCurrCode = 'CNY'
		  GROUP BY tl.wLvlAgentCodeIn
		  UNION ALL
		  SELECT
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  WHERE mabrd.wYearMth = @sCurYearMth
			   AND mabrd.wCurrCode = 'CNY'
		  GROUP BY tl.wLvlAgentCodeIn
	   ),
		   cteAgentData AS
	   (
		  SELECT cd.wLvlAgentCodeIn, ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD FROM cteData cd GROUP BY cd.wLvlAgentCodeIn
	   ),
		   cteAgentList AS
	   (
		  SELECT STUFF((SELECT ',' + wLvlAgentCodeIn FROM cteAgentData GROUP BY wLvlAgentCodeIn FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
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
		  'Achieve',
		  'Product',
		  'Product_Rolling_CNY',
		  N'人民幣',
		  COUNT(DISTINCT ad.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(ad.wRollingHKD), 0),
		  0,
		  MAX(cal.wGroupAgentList)
	   FROM cteAgentData ad
	   JOIN cteAgentList AS cal ON 1 = 1;

	   --業績 --> 現金及借貸業績比例     (跟進戶口現金轉碼 及 MARKER轉碼比例 (股本, 月息, HOLD佣出M 視為現金) (HKD))
	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
					    LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
					    WHERE /*(mabrd.wRollingAPlayTypeCHKD + mabrd.wRollingAPlayTypeMIHKD + mabrd.wRollingBPlayTypeCHKD + mabrd.wRollingBPlayTypeMIHKD) > 0
					            							AND*/ mabrd.wYearMth = @sCurYearMth
					    GROUP BY tl.wLvlAgentCodeIn
					    HAVING SUM((mabrd.wRollingAPlayTypeCHKD + mabrd.wRollingBPlayTypeCHKD)) > 0
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
	   ),
	   cteData AS (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(mabrd.wRollingAPlayTypeCHKD + mabrd.wRollingBPlayTypeCHKD), 0) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE /*(mabrd.wRollingAPlayTypeCHKD + mabrd.wRollingAPlayTypeMIHKD + mabrd.wRollingBPlayTypeCHKD + mabrd.wRollingBPlayTypeMIHKD) > 0
	           			   AND*/ mabrd.wYearMth = @sCurYearMth
		  GROUP BY tl.wLvlAgentCodeIn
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
		  'Achieve',
		  'RollingCashAndMarker',
		  'RollingCashAndMarker_Cash',
		  N'現金',
		  COUNT(DISTINCT IIF(d.wRollingHKD > 0, d.wLvlAgentCodeIn, NULL)),
		  0,
		  ISNULL(SUM(d.wRollingHKD), 0),
		  0,
		  MAX(cal.wGroupAgentList)	   
	   FROM cteData AS d
	   INNER JOIN cteAgentList AS cal ON 1 = 1;

	   WITH cteAgentList AS
	   (
		  SELECT
			 STUFF(
			 (
				SELECT ',' + tl.wLvlAgentCodeIn
				FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
				INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
				LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
				WHERE /*(mabrd.wRollingAPlayTypeSHKD + mabrd.wRollingAPlayTypeIHKD + mabrd.wRollingAPlayTypeCIHKD + mabrd.wRollingBPlayTypeSHKD + mabrd.wRollingBPlayTypeIHKD
				        					  + mabrd.wRollingBPlayTypeCIHKD
				        					 ) > 0
				        					 AND*/ mabrd.wYearMth = @sCurYearMth				
				GROUP BY tl.wLvlAgentCodeIn
				HAVING SUM((mabrd.wRollingAPlayTypeSHKD + mabrd.wRollingAPlayTypeIHKD + mabrd.wRollingAPlayTypeCIHKD + mabrd.wRollingBPlayTypeSHKD + mabrd.wRollingBPlayTypeIHKD
				           					  + mabrd.wRollingBPlayTypeCIHKD + mabrd.wRollingAPlayTypeMIHKD + mabrd.wRollingBPlayTypeMIHKD
				           					 )) > 0
				FOR XML PATH('')
			 ), 1, 1, ''
				 ) AS wGroupAgentList
	   ),
	   cteData AS (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 SUM(mabrd.wRollingAPlayTypeSHKD + mabrd.wRollingAPlayTypeIHKD + mabrd.wRollingAPlayTypeCIHKD + mabrd.wRollingBPlayTypeSHKD + mabrd.wRollingBPlayTypeIHKD
					 + mabrd.wRollingBPlayTypeCIHKD + mabrd.wRollingAPlayTypeMIHKD + mabrd.wRollingBPlayTypeMIHKD
					) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE /*(mabrd.wRollingAPlayTypeSHKD + mabrd.wRollingAPlayTypeIHKD + mabrd.wRollingAPlayTypeCIHKD + mabrd.wRollingBPlayTypeSHKD + mabrd.wRollingBPlayTypeIHKD + mabrd.wRollingBPlayTypeCIHKD) > 0
	           			   AND*/ mabrd.wYearMth = @sCurYearMth
		  GROUP BY tl.wLvlAgentCodeIn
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
		  'Achieve',
		  'RollingCashAndMarker',
		  'RollingCashAndMarker_Marker',
		  N'借貸',
		  COUNT(DISTINCT IIF(d.wRollingHKD > 0, d.wLvlAgentCodeIn, NULL)),
		  0,
		  ISNULL(SUM(d.wRollingHKD), 0),
		  0,
		  MAX(cal.wGroupAgentList)
	   FROM cteData AS d
	   INNER JOIN cteAgentList AS cal ON 1 = 1;

	   WITH cteData AS
	   (
		  SELECT
			 CAST(sp.wMonth AS INT) AS wMonth,
			 ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) AS wAgentCnt,
			 ISNULL(COUNT(DISTINCT ft.wForeignTourNo), 0) AS wTourCnt,
			 (SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
						    FROM #sSettlePeriod AS spp
						    LEFT JOIN mForeignTour ft WITH (NOLOCK) ON DATEPART(MONTH, ft.wStartDate) = spp.wMonth
															  AND DATEPART(YEAR, ft.wStartDate) = SUBSTRING(@sCurYearMth, 1, 4)
						    LEFT JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = ft.wAgentCodeIn
						    WHERE sp.wMonth = spp.wMonth
						    GROUP BY tl.wLvlAgentCodeIn
						    FOR XML PATH('')
						), 1, 1, ''
					    )
			 ) AS wGroupAgentList
		  FROM #sSettlePeriod sp
		  INNER JOIN mForeignTour ft WITH (NOLOCK) ON DATEPART(MONTH, ft.wStartDate) = sp.wMonth
											 AND DATEPART(YEAR, ft.wStartDate) = SUBSTRING(@sCurYearMth, 1, 4)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = ft.wAgentCodeIn
		  GROUP BY sp.wMonth
	   ),
		   cteResult AS
	   (
		  SELECT DISTINCT
			 sp.wMonth,
			 ISNULL(wAgentCnt, 0) AS wAgentCnt,
			 ISNULL(wTourCnt, 0) AS wTourCnt, 
			 ISNULL(wGroupAgentList, '') AS wGroupAgentList
		  FROM #sSettlePeriod sp
		  LEFT JOIN mForeignTour ft WITH (NOLOCK) ON DATEPART(MONTH, ft.wStartDate) = sp.wMonth
											AND DATEPART(YEAR, ft.wStartDate) = SUBSTRING(@sCurYearMth, 1, 4)
		  LEFT JOIN cteData d ON d.wMonth = sp.wMonth
	   )
	       INSERT  INTO #sRtnTable
	               ( wTabType ,
	                 wGroupType ,
	                 wGroupCode ,
	                 wGroupName ,
	                 wSeqNo ,
	                 wGroupAgentCnt ,
	                 wGroupOtherCnt ,
	                 wGroupAmtHKD ,
	                 wGroupOtherAmtHKD ,
	                 wGroupAgentList
	   )
	               SELECT  'Achieve' ,
	                       'ForeignTourCnt' ,
	                       CONCAT('ForeignTourCnt_', cd.wMonth) ,
	                       CONCAT(cd.wMonth, N'月') ,
	                       cd.wMonth AS wSeqNo ,
	                       cd.wAgentCnt ,
	                       cd.wTourCnt ,
	                       0 ,
	                       0 ,
	                       ISNULL(wGroupAgentList, '')
	               FROM    cteResult cd;

	   --業績 --> 澳門產品分佈  和  馬尼拉產品分佈      跟進戶口澳門區  和  馬尼拉區[A數] / [B數] / [人民幣] / [營運] / [電投] 分佈% (HKD)  (A為單純A數, B為單純B數, 電投包含電投A & B)
	   WITH cteData AS
	   (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A') AS wGroupCode,
			 mabrd.wRollingAPlayHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE /*mabrd.wRollingAPlayHKD > 0
		          			   AND*/ c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
			   AND mabrd.wYearMth = @sCurYearMth
	   --GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct'),
	   -- IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A')
	   ),
		   cteAgentList AS
	   (
		  SELECT
			 cd.wGroupCode,
			 COUNT(cd.wLvlAgentCodeIn) AS wGroupAgentCnt,
			 STUFF((	 SELECT ',' + ccd.wLvlAgentCodeIn
					 FROM cteData ccd
					 WHERE ccd.wGroupCode = cd.wGroupCode AND ccd.wRollingAPlayHKD > 0
					 GROUP BY ccd.wLvlAgentCodeIn
					 FOR XML PATH('')
				  ), 1, 1, ''
				 ) AS wGroupAgentList
		  FROM cteData cd
		  GROUP BY cd.wGroupCode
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
		  'Achieve',
		  cd.wGroupType,
		  cd.wGroupCode,
		  N'A數',
		  COUNT(DISTINCT cd.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(cd.wRollingAPlayHKD), 0),
		  0,
		  cal.wGroupAgentList
	   FROM cteData AS cd
	   INNER JOIN cteAgentList AS cal ON cal.wGroupCode = cd.wGroupCode
	   GROUP BY cd.wGroupType,
			  cd.wGroupCode,
			  cal.wGroupAgentList;

	   --dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   --INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   --LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   --WHERE mabrd.wRollingAPlayHKD > 0
	   --  AND c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
	   --  AND mabrd.wYearMth = @sCurYearMth
	   --GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct'),
	   -- IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A');
	   WITH cteData AS
	   (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_B', 'AreaManilaProduct_Rolling_B') AS wGroupCode,
			 mabrd.wRollingBPlayHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE /*mabrd.wRollingBPlayHKD > 0
		          			   AND*/ c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
			   AND mabrd.wYearMth = @sCurYearMth
	   --GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct'),
	   -- IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A')
	   ),
		   cteAgentList AS
	   (
		  SELECT
			 cd.wGroupCode,
			 COUNT(cd.wLvlAgentCodeIn) AS wGroupAgentCnt,
			 STUFF((	 SELECT ',' + ccd.wLvlAgentCodeIn
					 FROM cteData ccd
					 WHERE ccd.wGroupCode = cd.wGroupCode AND ccd.wRollingBPlayHKD > 0
					 GROUP BY ccd.wLvlAgentCodeIn
					 FOR XML PATH('')
				  ), 1, 1, ''
				 ) AS wGroupAgentList
		  FROM cteData cd
		  GROUP BY cd.wGroupCode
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
		  'Achieve',
		  cd.wGroupType,
		  cd.wGroupCode,
		  N'B數',
		  COUNT(DISTINCT cd.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(cd.wRollingBPlayHKD), 0),
		  0,
		  cal.wGroupAgentList
	   FROM cteData AS cd
	   INNER JOIN cteAgentList AS cal ON cal.wGroupCode = cd.wGroupCode
	   GROUP BY cd.wGroupType,
			  cd.wGroupCode,
			  cal.wGroupAgentList;

	   --dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   --INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   --LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   --WHERE mabrd.wRollingBPlayHKD > 0
	   --  AND c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
	   --  AND mabrd.wYearMth = @sCurYearMth
	   --GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct'),
	   -- IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_B', 'AreaManilaProduct_Rolling_B');
	   WITH cteData AS
	   (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Tel', 'AreaManilaProduct_Tel') AS wGroupCode,
			 ISNULL(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD, 0) AS wTelHKD		 
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
		          			   AND*/ c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
			   AND mabrd.wYearMth = @sCurYearMth
	   ),
		   cteAgentList AS
	   (
		  SELECT
			 cd.wGroupCode,
			 COUNT(cd.wLvlAgentCodeIn) AS wGroupAgentCnt,
			 STUFF((	 SELECT ',' + ccd.wLvlAgentCodeIn
					 FROM cteData ccd
					 WHERE ccd.wGroupCode = cd.wGroupCode AND ccd.wTelHKD > 0
					 GROUP BY ccd.wLvlAgentCodeIn
					 FOR XML PATH('')
				  ), 1, 1, ''
				 ) AS wGroupAgentList
		  FROM cteData cd
		  GROUP BY cd.wGroupCode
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
		  'Achieve',
		  cd.wGroupType,
		  cd.wGroupCode,
		  N'電投',
		  COUNT(DISTINCT cd.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(cd.wTelHKD), 0),
		  0,
		  cal.wGroupAgentList
	   FROM cteData cd
	   INNER JOIN cteAgentList AS cal ON cal.wGroupCode = cd.wGroupCode
	   GROUP BY cd.wGroupType,
			  cd.wGroupCode,
			  cal.wGroupAgentList;

	   WITH cteData AS
	   (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_Op', 'AreaManilaProduct_Rolling_Op') AS wGroupCode,
			 ISNULL(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0) AS wRollingOPHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   ),
		   cteAgentList AS
	   (
		  SELECT
			 cd.wGroupCode,
			 COUNT(cd.wLvlAgentCodeIn) AS wGroupAgentCnt,
			 STUFF((	 SELECT ',' + ccd.wLvlAgentCodeIn
					 FROM cteData ccd
					 WHERE ccd.wGroupCode = cd.wGroupCode
					 GROUP BY ccd.wLvlAgentCodeIn
					 FOR XML PATH('')
				  ), 1, 1, ''
				 ) AS wGroupAgentList
		  FROM cteData cd
		  GROUP BY cd.wGroupCode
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
		  'Achieve',
		  cd.wGroupType,
		  cd.wGroupCode,
		  N'營運',
		  COUNT(DISTINCT cd.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(cd.wRollingOPHKD), 0),
		  0,
		  cal.wGroupAgentList
	   FROM cteData cd
	   INNER JOIN cteAgentList AS cal ON cal.wGroupCode = cd.wGroupCode
	   GROUP BY cd.wGroupType,
			  cd.wGroupCode,
			  cal.wGroupAgentList;

	   --opt.eOPTranDtlSection otds WITH (NOLOCK)
	   --INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   --INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   --LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
	   --WHERE otds.wStatusOperate NOT IN ('4', '9')
	   --  AND c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
	   --  AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   --GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct'),
	   -- IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_Op', 'AreaManilaProduct_Rolling_Op');
	   WITH cteData AS
	   (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wLocation,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
			   AND otds.wSettleCurrCode = 'CNY'
			   AND c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
		  GROUP BY tl.wLvlAgentCodeIn,
				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct')
		  UNION ALL
		  SELECT
			 tl.wLvlAgentCodeIn,
			 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wLocation,
			 ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE mabrd.wYearMth = @sCurYearMth
			   AND mabrd.wCurrCode = 'CNY'
			   AND c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
		  GROUP BY tl.wLvlAgentCodeIn,
				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct')
	   ),
		   cteAgentData AS
	   (
		  SELECT
			 cd.wLocation,
			 cd.wLvlAgentCodeIn,
			 ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD
		  FROM cteData cd
		  GROUP BY cd.wLocation,
				 cd.wLvlAgentCodeIn
	   ),
		   cteAgentList AS
	   (
		  SELECT
			 cd.wLocation,
			 STUFF((	 SELECT ',' + ccd.wLvlAgentCodeIn
					 FROM cteAgentData ccd
					 WHERE ccd.wLocation = cd.wLocation
					 GROUP BY ccd.wLvlAgentCodeIn
					 FOR XML PATH('')
				  ), 1, 1, ''
				 ) AS wGroupAgentList
		  FROM cteAgentData cd
		  GROUP BY cd.wLocation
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
		  'Achieve',
		  ad.wLocation,
		  CONCAT(ad.wLocation, '_Rolling_CNY'),
		  N'人民幣',
		  COUNT(DISTINCT ad.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(ad.wRollingHKD), 0),
		  0,
		  cal.wGroupAgentList
	   FROM cteAgentData ad
	   INNER JOIN cteAgentList AS cal ON cal.wLocation = ad.wLocation
	   GROUP BY ad.wLocation,
			  CONCAT(ad.wLocation, '_Rolling_CNY'),
			  cal.wGroupAgentList
	   --業績 --> 海外廳轉碼分佈  除了澳門和菲律賓 之外的都是海外廳  其中 澳洲包括（澳洲和澳洲HKD），菲律賓包括 菲律賓和馬尼拉
	   ;

	   WITH cteData AS
	   (
		  SELECT
			 otds.wCompNo,
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  GROUP BY otds.wCompNo,
				 tl.wLvlAgentCodeIn
		  UNION ALL
		  SELECT
			 mabrd.wCompNo,
			 tl.wLvlAgentCodeIn,
			 SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
			   AND mabrd.wYearMth = @sCurYearMth		  
		  GROUP BY mabrd.wCompNo,
				 tl.wLvlAgentCodeIn
	   ),
		   cteResult AS
	   (
		  SELECT
			 CASE
				 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
				 WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
				 WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
				 WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
			 END AS wGroupCode,
			 --IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle) AS wGroupName,
			 tl.wLvlAgentCodeIn
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  GROUP BY CASE
					 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
					 WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
					 WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
					 WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
				 END,
				 --IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle),
				 tl.wLvlAgentCodeIn
		  UNION ALL
		  SELECT
			 CASE
				 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
				 WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
				 WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
				 WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
			 END AS wGroupCode,
			 --IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle) AS wGroupName,
			 tl.wLvlAgentCodeIn
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
			   AND mabrd.wYearMth = @sCurYearMth		  
		  GROUP BY CASE
					 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
					 WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
					 WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
					 WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
				 END,
				 --IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle),
				 tl.wLvlAgentCodeIn
	   ),
		   cteAgentList AS
	   (
		  SELECT
			 cd.wGroupCode,
			 STUFF((SELECT ',' + ccd.wLvlAgentCodeIn FROM cteResult ccd WHERE ccd.wGroupCode = cd.wGroupCode FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
		  FROM cteResult cd
		  GROUP BY cd.wGroupCode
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
		  'Achieve',
		  'AreaOversea',
		  CASE
			  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
			  WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
			  WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
			  WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
		  END,
		  IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle),
		  COUNT(DISTINCT cd.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(cd.wRollingHKD), 0),
		  0,
		  ISNULL(MAX(cal.wGroupAgentList), '')
	   FROM cteData cd
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = cd.wCompNo
	   LEFT JOIN dbo.mLookUp mlu WITH (NOLOCK) ON mlu.wType = 'COUNTRY'
										 AND mlu.wCode = c.wLocation
	   LEFT JOIN cteAgentList AS cal ON cal.wGroupCode = CASE
												   WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
												   WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
												   WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
												   WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
											   END
	   GROUP BY CASE
				  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
				  WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
				  WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
				  WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
			  END,
			  IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle);

	   --業績 --> 海外廳產品分佈
	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
					    LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
					    WHERE /*mabrd.wRollingAPlayHKD > 0
					            							AND*/ c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
							AND mabrd.wYearMth = @sCurYearMth					    
					    GROUP BY tl.wLvlAgentCodeIn
					    HAVING SUM(mabrd.wRollingAPlayHKD) > 0
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'AreaOverseaProduct',
		  'AreaOverseaProduct_Rolling_A',
		  N'A數',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD), 0),
		  0,
		  ISNULL(MAX(cal.wGroupAgentList), '')	   
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE /*mabrd.wRollingAPlayHKD > 0
	           		    AND*/ c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
		    AND mabrd.wYearMth = @sCurYearMth;

	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
					    LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
					    WHERE /*mabrd.wRollingBPlayHKD > 0
					            							AND*/ c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
							AND mabrd.wYearMth = @sCurYearMth					    
					    GROUP BY tl.wLvlAgentCodeIn
					    HAVING SUM(mabrd.wRollingBPlayHKD) > 0
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'AreaOverseaProduct',
		  'AreaOverseaProduct_Rolling_B',
		  N'B數',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(mabrd.wRollingBPlayHKD), 0),
		  0,
		  ISNULL(MAX(cal.wGroupAgentList), '')	   
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE /*mabrd.wRollingBPlayHKD > 0
	           		    AND*/ c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
		    AND mabrd.wYearMth = @sCurYearMth;

	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
					    LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
					    WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
					            							AND*/ c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
							AND mabrd.wYearMth = @sCurYearMth
					    GROUP BY tl.wLvlAgentCodeIn
					    HAVING SUM((mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD)) > 0
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'AreaOverseaProduct',
		  'AreaOverseaProduct_Rolling_Tel',
		  N'電投',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD), 0),
		  0,
		  ISNULL(MAX(cal.wGroupAgentList), '')
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
	           		    AND*/ c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
		    AND mabrd.wYearMth = @sCurYearMth;

	   WITH cteAgentList AS
	   (
		  SELECT STUFF((   SELECT ',' + tl.wLvlAgentCodeIn
					    FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
					    INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
					    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
					    LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
					    WHERE otds.wStatusOperate NOT IN ('4', '9')
							AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
							AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
					    GROUP BY tl.wLvlAgentCodeIn
					    FOR XML PATH('')
					), 1, 1, ''
				    ) AS wGroupAgentList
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
		  'Achieve',
		  'AreaOverseaProduct',
		  'AreaOverseaProduct_Rolling_Op',
		  N'營運',
		  COUNT(DISTINCT tl.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0),
		  0,
		  ISNULL(MAX(cal.wGroupAgentList), '')
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
	   INNER JOIN cteAgentList AS cal ON 1 = 1
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
		    AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth;

	   WITH cteData AS
	   (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
		  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
		  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
		  WHERE otds.wStatusOperate NOT IN ('4', '9')
			   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
			   AND otds.wSettleCurrCode = 'CNY'
			   AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
		  GROUP BY tl.wLvlAgentCodeIn
		  UNION ALL
		  SELECT
			 tl.wLvlAgentCodeIn,
			 ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
		  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
		  WHERE mabrd.wYearMth = @sCurYearMth
			   AND mabrd.wCurrCode = 'CNY'
			   AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
		  GROUP BY tl.wLvlAgentCodeIn
	   ),
		   cteAgentData AS
	   (
		  SELECT cd.wLvlAgentCodeIn, ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD FROM cteData cd GROUP BY cd.wLvlAgentCodeIn
	   ),
		   cteAgentList AS
	   (
		  SELECT STUFF((SELECT ',' + wLvlAgentCodeIn FROM cteAgentData GROUP BY wLvlAgentCodeIn FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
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
		  'Achieve',
		  'AreaOverseaProduct',
		  'AreaOverseaProduct_Rolling_CNY',
		  N'人民幣',
		  COUNT(DISTINCT ad.wLvlAgentCodeIn),
		  0,
		  ISNULL(SUM(ad.wRollingHKD), 0),
		  0,
		  ISNULL(MAX(cal.wGroupAgentList), '')
	   FROM cteAgentData ad
	   JOIN cteAgentList AS cal ON 1 = 1;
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
	   wGroupAgentList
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
END;


GO
