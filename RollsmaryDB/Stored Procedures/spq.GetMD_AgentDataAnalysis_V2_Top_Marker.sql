SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Top_Marker] (
    /*
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_Marker] 1000000124,'201510','','LEADER',''
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_Marker] 1000002691,'201704','','LEADER',10000000010002

		版面:市場系統-->客戶數據分析-->TOP借貸
	*/
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
					  --@pTabType VARCHAR(30), -- Top(Top總數部分),Achieve(業績),PlaceIn(入場),Marker(借貸),Contact(接觸),AccountStructure(戶口結構)
    @pRole    VARCHAR(30), -- 身份
    @pTeamRID BIGINT	  --組別
)
AS
BEGIN
    DECLARE @sUseArch VARCHAR(1);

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
    FROM dbo.fnGetMD_MthPeriod(@pYearMth);

    SELECT @sGroupID = mt.wGroupID
    FROM dbo.mTeam mt
    WHERE mt.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN '' ELSE @pYearMth END
		AND mt.wOrgRID = @pTeamRID;
		   

    SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'));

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
		  FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN([wCreditAmt], [wCreditCapitalAmt], [wCreditAmtYellow], [wCreditAmtForeign], [wCapitalAmt], [wMasterCasinoCreditAmt]))pv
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

	   SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);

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
		  WHERE @sUseArch = 'Y'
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

	   DECLARE
		  @sTtlCredit			 DECIMAL(18, 4) = 0,
		  @sNewCredit			 DECIMAL(18, 4) = 0,
		  @sCreditAgentCount	 INT,
		  @sNewCreditAgentCount	 INT,
		  @sOverDueAgentCount	 INT,
		  @sTtlRealOutStanding	 DECIMAL(18, 4) = 0,
		  @sTtlRealOutStanding_OD DECIMAL(18, 4) = 0,
		  @sTtlRealOutStanding_N	 DECIMAL(18, 4) = 0;


	   WITH cteAgentList AS
	   (
		  SELECT DISTINCT
			 al.wAgentCodeIn
		  FROM #sTmpAgentList al
		  INNER JOIN dbo.mAgent ma ON al.wAgentCodeIn = ma.wAgentCodeIn
								AND ma.wIsDirectCreditAcc = 'Y'
	   )
	   SELECT
		  @sTtlCredit = SUM(mac.wCreditAmt + mac.wCapitalAmt + mac.wMthInterestAmt + mac.wCreditCapitalAmt + mac.wCashLoanAmt + mac.wMasterCasinoCreditAmt + mac.wCreditAmtYellow + mac.wCreditAmtForeign + mac.wPokerCreditAmt),
		  @sCreditAgentCount = SUM(CASE WHEN (mac.wCreditAmt + mac.wCapitalAmt + mac.wMthInterestAmt + mac.wCreditCapitalAmt + mac.wCashLoanAmt + mac.wMasterCasinoCreditAmt + mac.wCreditAmtYellow + mac.wCreditAmtForeign + mac.wPokerCreditAmt) > 0 THEN 1 ELSE 0 END),
		  @sTtlRealOutStanding
			 = SUM(mac.wRealOutstanding_CAP + mac.wRealOutstanding_MTH + mac.wRealOutstanding_MASTER + mac.wRealOutstanding_CREDIT + mac.wRealOutstanding_IOU + mac.wRealOutstanding_CIO + mac.wOutstanding_CH
				  + mac.wRealOutstanding_Y + mac.wRealOutstanding_F + mac.wRealOutstanding_POKER
				 ),
		  @sTtlRealOutStanding_OD
			 = SUM(mac.wRealOutstanding_CAP_OD + mac.wRealOutstanding_MTH_OD + mac.wRealOutstanding_MASTER_OD + mac.wRealOutstanding_CREDIT_OD + mac.wRealOutstanding_IOU_OD + mac.wRealOutstanding_CIO_OD
				  + mac.wOutstanding_CH_OD + mac.wRealOutstanding_Y_OD + mac.wRealOutstanding_F_OD + mac.wRealOutstanding_POKER_OD
				 ),
		  @sTtlRealOutStanding_N
			 = SUM(mac.wRealOutstanding_CAP_N + mac.wRealOutstanding_MTH_N + mac.wRealOutstanding_MASTER_N + mac.wRealOutstanding_CREDIT_N + mac.wRealOutstanding_IOU_N + mac.wRealOutstanding_CIO_N
				  + mac.wOutstanding_CH_N + mac.wRealOutstanding_Y_N + mac.wRealOutstanding_F_N + mac.wRealOutstanding_POKER_N
				 ),
		  @sOverDueAgentCount = SUM(CASE WHEN (mac.wRealOutstanding_CAP_OD + mac.wRealOutstanding_MTH_OD + mac.wRealOutstanding_MASTER_OD + mac.wRealOutstanding_CREDIT_OD + mac.wRealOutstanding_IOU_OD + mac.wRealOutstanding_CIO_OD
				  + mac.wOutstanding_CH_OD + mac.wRealOutstanding_Y_OD + mac.wRealOutstanding_F_OD + mac.wRealOutstanding_POKER_OD
				 ) > 0 THEN 1 ELSE 0 END)
	   FROM dbo.mAgentCredit mac
	   INNER JOIN cteAgentList al ON mac.wAgentCodeIn = al.wAgentCodeIn
							   AND ((	  @sIsCurrent = 'Y'
									  AND mac.wType = 'LIVE'
								   )
								   OR (	@sIsCurrent = 'N'
										AND mac.wDate = FORMAT(@sCurDateTime, 'yyyy-MM-dd')
								   )
								  );

	   SET @sTtlRealOutStanding = CEILING(@sTtlRealOutStanding / 10000) * 10000;
	   SET @sTtlRealOutStanding_OD = CEILING(@sTtlRealOutStanding_OD / 10000) * 10000;
	   SET @sTtlCredit = CEILING(@sTtlCredit / 10000) * 10000;

	   ;
        WITH    cteAllCreditTran
                  AS ( SELECT   ect.RowID ,
                                ect.wAgentCodeIn ,
                                ect.wCurDateTime ,
                                ect.wCreditAmt ,
                                ect.wCreditCapitalAmt ,
                                ect.wCreditAmtYellow ,
                                ect.wCreditAmtForeign,
						  ect.wCurrCode,
						  ect.wCapitalAmt,
						  ect.wMasterCasinoCreditAmt
                       FROM     dbo.eCreditTran AS ect WITH ( NOLOCK )
                       UNION ALL
                       SELECT   vct.RowID ,
                                vct.wAgentCodeIn ,
                                vct.wCurDateTime ,
                                vct.wCreditAmt ,
                                vct.wCreditCapitalAmt ,
                                vct.wCreditAmtYellow ,
                                vct.wCreditAmtForeign,
						  vct.wCurrCode,
						  vct.wCapitalAmt,
						  vct.wMasterCasinoCreditAmt
                       FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                     ),
                cteLastCreditTran
                  AS ( --獲取當月之前最後一次信貸的時間
                       SELECT   ct.wAgentCodeIn ,
                                MAX(ct.wCurDateTime) AS wMaxCurDateTime
                       FROM     cteAllCreditTran ct
                                INNER JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
                       WHERE    ct.wCurDateTime < @sCurMonthStartDate
                       GROUP BY ct.wAgentCodeIn
                     ),
                cteLastCreditTranAmt
                  AS ( --獲取當月之前最後一次額度
                       SELECT   lct.wAgentCodeIn ,
                                ( ISNULL(ct.wCreditAmt * ISNULL(stcr.wFxRate, 0),0)
                                  + ISNULL(ct.wCreditCapitalAmt* ISNULL(stcr.wFxRate, 0),0)
                                  + ISNULL(ct.wCapitalAmt* ISNULL(stcr.wFxRate, 0),0)
                                  + ISNULL(ct.wMasterCasinoCreditAmt* ISNULL(stcr.wFxRate, 0),0) ) AS wLastCreditAmt
                       FROM     cteLastCreditTran lct
                                INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = lct.wAgentCodeIn
								INNER JOIN #sTmpCurrRate stcr ON stcr.wCurrCode = ct.wCurrCode
                       WHERE    ct.wCurDateTime = lct.wMaxCurDateTime
                     ),
                cteCurCreditTran
                  AS ( --獲取當月最開始的信貸時間
                       SELECT   ct.wAgentCodeIn ,
                                MIN(ct.wCurDateTime) AS wMinCurDateTime
                       FROM     cteAllCreditTran ct
                                INNER JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
                       WHERE    ( ct.wCurDateTime BETWEEN @sCurMonthStartDate
                                                  AND     @sCurMonthEndDate )
                                AND ( ct.wCreditAmt > 0
                                      OR ct.wCreditCapitalAmt > 0
                                      OR ct.wCapitalAmt > 0
                                      OR ct.wMasterCasinoCreditAmt > 0
                                    )
                       GROUP BY ct.wAgentCodeIn
                     ),
                cteCurCreditTranAmt
                  AS ( --獲取每個月最開始的信貸金額
                       SELECT   cct.wAgentCodeIn ,
                                ( ISNULL(ct.wCreditAmt* ISNULL(stcr.wFxRate, 0),0)
                                  + ISNULL(ct.wCreditCapitalAmt* ISNULL(stcr.wFxRate, 0),0)
                                  + ISNULL(ct.wCapitalAmt* ISNULL(stcr.wFxRate, 0),0)
                                  + ISNULL(ct.wMasterCasinoCreditAmt* ISNULL(stcr.wFxRate, 0),0) ) AS wCurCreditAmt
                       FROM     cteCurCreditTran cct
                                INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = cct.wAgentCodeIn
								INNER JOIN #sTmpCurrRate stcr ON stcr.wCurrCode = ct.wCurrCode
                       WHERE    ct.wCurDateTime = cct.wMinCurDateTime
                     ),
                cteData
                  AS ( --如果這個月之前的信貸額為0,這個月又有信貸，即為新增。   如果這個月之前一直有信貸額，這個這個月也算有信貸額
                       SELECT   
                                tala.wAgentCodeIn,
								ccta.wCurCreditAmt
                       FROM     #sTmpAgentListAmt tala
                                LEFT JOIN cteLastCreditTranAmt lcta ON lcta.wAgentCodeIn = tala.wAgentCodeIn
                                LEFT JOIN cteCurCreditTranAmt ccta ON ccta.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wIsCredit = 'Y'
                                AND lcta.wLastCreditAmt = 0
                                AND ccta.wCurCreditAmt > 0
                     )
					 SELECT @sNewCredit = ISNULL(SUM(cd.wCurCreditAmt), 0), @sNewCreditAgentCount = COUNT(1) FROM cteData cd


	   --總批額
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
	   SELECT 'Top', 'TotalCreditAmtHKD', 'TotalCreditAmtHKD', N'總批額', 0, 0, @sTtlCredit, 0, '';

	   --總批額戶口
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
	   SELECT 'Top', 'TotalCreditAgentCount', 'TotalCreditAgentCount', N'總批額戶口', 0, 0, @sCreditAgentCount, 0, '';

	     --新批額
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
	   SELECT 'Top', 'TotalNewCreditAmtHKD', 'TotalNewCreditAmtHKD', N'新批額', 0, 0, @sNewCredit, 0, '';

	   --新批額戶口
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
	   SELECT 'Top', 'TotalNewCreditAgentCount', 'TotalNewCreditAgentCount', N'新批額戶口', 0, 0, @sNewCreditAgentCount, 0, '';

	   --總借貸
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
	   SELECT 'Top', 'TotalMarkerAmtHKD', 'TotalMarkerAmtHKD', N'總借貸', 0, 0, @sTtlRealOutStanding, 0, '';

	   --未用批額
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
		  'TotalPendingreditAmtHKD',
		  'TotalPendingCreditAmtHKD',
		  N'未用額',
		  0,
		  0,
		  @sTtlCredit - @sTtlRealOutStanding,
		  0,
		  '';

	   --總過期額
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
	   SELECT 'Top', 'TotalOverdueMarkerAmtHKD', 'TotalOverdueMarkerAmtHKD', N'總過期額', 0, 0, @sTtlRealOutStanding_OD, 0, '';

	   --總未過期額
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
	   SELECT 'Top', 'TotalNonOverdueMarkerAmtHKD', 'TotalNonOverdueMarkerAmtHKD', N'未過期額', 0, 0, @sTtlRealOutStanding_N, 0, '';

	   --總過期率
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
	   SELECT 'Top', 'TotalOverdueMarkeRatio', 'TotalOverdueMarkerRatio', N'總過期率', 0, 0, IIF(ISNULL(@sTtlRealOutStanding, 0) = 0, 0, (@sTtlRealOutStanding_OD / @sTtlRealOutStanding) * 100), 0, '';

	   --總過期戶口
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
	   SELECT 'Top', 'TotalOverdueAgentCount', 'TotalOverdueAgentCount', N'總過期戶口', 0, 0, @sOverDueAgentCount, 0, '';

	   --借貸率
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
		  'TotalMarkerRatio',
		  'TotalMarkerRatio',
		  N'借貸率',
		  CASE WHEN @sTtlCredit = 0 THEN 100 ELSE @sTtlRealOutStanding / @sTtlCredit * 100 END,
		  0,
		  0,
		  0,
		  '';

	   WITH cteAllMarkerRtn AS
	   (
		  SELECT DISTINCT
			 iou.wAgentCodeIn,
			 iou.wAmountHKD
		  FROM
		  (	 SELECT
				eit.wAgentCodeIn,
				eit.wAmountHKD
			 FROM dbo.eIOUTran AS eit
			 INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
				  AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 UNION ALL
			 SELECT
				eit.wAgentCodeIn,
				eit.wAmountHKD
			 FROM arch.vwIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR','PR')
				  AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
				  AND dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01')) = 'Y'
			 UNION ALL
			 SELECT
				eit.wAgentCodeIn,
				eit.wAmountHKD
			 FROM dbo.eSpecialIOUTran AS eit
			 INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR')
				  AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
			 UNION ALL
			 SELECT
				eit.wAgentCodeIn,
				eit.wAmountHKD
			 FROM arch.vwSpecialIOUTran AS eit WITH (NOLOCK)
			 INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = eit.wAgentCodeIn
			 WHERE eit.wTranType IN ('IR', 'SR', 'CIR')
				  AND eit.wStatus = 'C'
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) >= @sCurMonthStartDate
				  AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < @sCurMonthEndDate
				  AND dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01')) = 'Y'
		  ) AS iou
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
		  'TotalReturnMarker',
		  'TotalReturnMarker',
		  N'回M額',
		  0,
		  0,
		  ISNULL(CEILING(SUM(cteAllMarkerRtn.wAmountHKD) / 10000) * 10000, 0),
		  0,
		  ''
	   FROM cteAllMarkerRtn;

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
    IF OBJECT_ID('tempdb..#sAllTeamMembers') IS NOT NULL
	   DROP TABLE #sAllTeamMembers;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
END;
















GO
