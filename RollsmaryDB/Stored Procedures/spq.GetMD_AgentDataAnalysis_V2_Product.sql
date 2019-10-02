SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Product]
    (
      /*
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Product] 10000000010060,'201310','','LEADER',10000000010039
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Product] 1000000124,'201510','','MEMBER',99000000010023

		版面:市場系統-->客戶數據分析-->產品CHART
	*/
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pRole VARCHAR(30) , -- 身份
      @pTeamRID BIGINT	  --組別
    )
AS
    BEGIN

    --   --返回的table
  --  DECLARE  @sRtnTable AS TABLE (
  --  	wTabType VARCHAR(30),
  --  	wGroupType VARCHAR(30),
  --  	wGroupCode VARCHAR(50),
  --  	wGroupName NVARCHAR(20),
  --  	wSeqNo   INT,--用于排序 
  --  	wGroupAgentCnt INT,
  --  	wGroupOtherCnt INT,
		--wGroupAgentList VARCHAR(MAX),
  --  	wGroupAmtHKD NUMERIC(18,4),
  --  	wGroupOtherAmtHKD NUMERIC(18,4),
  --  	wGroupOtherAgentList VARCHAR(MAX)
  --  )
  --  SELECT *  FROM @sRtnTable;
  --  RETURN;
        --DECLARE @sUseArch VARCHAR(1);


	DECLARE @sCurYearMth VARCHAR(6),
			@sCurDateTime DATETIME2(7),
			@sCurMonthStartDateTime DATETIME2(7),
			@sCurMonthEndDateTime DATETIME2(7),
			@sCurMonthStartDate DATE,
			@sCurMonthEndDate DATE,
			@sIsCurrent VARCHAR(1) = 'Y',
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

	--跟進戶口連下線
        CREATE TABLE #sTmpAgentFollow
            (
              [wTeamRID] BIGINT ,
              [wGroupID] NVARCHAR(100) ,
              [wUsrRiD] BIGINT ,
              [wRole] VARCHAR(30) ,
              [wLvlAgentCodeIn] VARCHAR(14) ,
              [wAgentCodeIn] VARCHAR(14) ,
              [wIsFollow] VARCHAR(1)
            )

	   -- 跟進戶口
	   ;
        CREATE TABLE #sTmpAgentList
            (
              wUsrRiD BIGINT ,
              wRole VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wTeamRID BIGINT
            );	

    -- 跟進戶口
        CREATE TABLE #sTmpAgentListAmt
            (
              wAgentCodeIn VARCHAR(14) ,
              wRollingHKD NUMERIC(18, 4) , --轉碼數，包括下線
              wCreditAmt NUMERIC(18, 4) , --批額戶口
              wCreditCapitalAmt NUMERIC(18, 4) , --U可簽額
              wCreditAmtYellow NUMERIC(18, 4) , --營運
              wCreditAmtForeign NUMERIC(18, 4) , --海外
              wRollingRatio NUMERIC(18, 4) , --轉碼倍數
              wLineGroup NVARCHAR(10) ,	  --線組
              wIsOverdue VARCHAR(1) ,	  --是否過期
              wDayPassed INT ,		  --過期天數
              wIsPlaceIn VARCHAR(1) ,	  --Y表示已入場，N表示未入場
              wIsCredit VARCHAR(1) ,	  --Y表示批額戶口，N表示不是批額戶口
              wIsContact VARCHAR(1) ,	  --Y表示已經接觸,N表示沒接觸過
              wCapitalAmt NUMERIC(18, 4),
		    wMasterCasinoCreditAmt NUMERIC(18, 4)
            );

    --跟進戶口的下線
        CREATE TABLE #sTmpGrpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wUsrRiD BIGINT ,
              wRole VARCHAR(30),
            );

    --當前港幣的匯率
        CREATE TABLE #sTmpCurrRate
            (
              wCurrCode VARCHAR(3) ,
              wFxRate DECIMAL(18, 6)
            );

    --返回的table
        CREATE TABLE #sRtnTable
            (
              wTabType VARCHAR(30) ,
              wGroupType VARCHAR(30) ,
              wGroupCode VARCHAR(50) ,
              wGroupName NVARCHAR(20) ,
              wSeqNo INT , --用于排序 
              wGroupAgentCnt INT ,
              wGroupOtherCnt INT ,
              wGroupAmtHKD NUMERIC(18, 4) ,
              wGroupOtherAmtHKD NUMERIC(18, 4) ,
              wGroupAgentList VARCHAR(MAX) ,
              wGroupOtherAgentList VARCHAR(MAX)
            );

    --獲取當前月份	
    --本月的開始時間和結束時間
        SELECT  @sCurYearMth = wCurYearMth ,
                @sCurDateTime = wCurDateTime ,
                @sCurMonthStartDate = wCurMonthStartDate ,
                @sCurMonthEndDate = wCurMonthEndDate ,
                @sCurMonthStartDateTime = wCurMonthStartDateTime ,
                @sCurMonthEndDateTime = wCurMonthEndDateTime ,
                @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth);

        SELECT  @sGroupID = wGroupID
        FROM    dbo.mTeam mt
        WHERE   mt.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN ''
                                   ELSE @pYearMth
                              END
                AND mt.wOrgRID = @pTeamRID;

        --SELECT  @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'));
		SET @sTable = 'eAgentContact';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheAgentContact OUTPUT;

    --當前所有貨幣換成港幣的匯率
        INSERT  INTO #sTmpCurrRate
                ( wCurrCode ,
                  wFxRate
						
                )
                SELECT  wCurrCode ,
                        wFxRate
                FROM    dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

        INSERT  INTO #sRtnTable
                ( wTabType ,
                  wGroupType ,
                  wGroupCode ,
                  wGroupName ,
                  wGroupAgentCnt ,
                  wGroupOtherCnt ,
                  wGroupAmtHKD ,
                  wGroupOtherAmtHKD ,
                  wGroupAgentList ,
                  wGroupOtherAgentList
					
                )
                SELECT  'Top' ,
                        'Role' ,
                        @pRole ,
                        N'身份' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        '';
	--------------------------------------------------------------------------------------------------------------------------------------------
	
        INSERT  INTO #sTmpAgentFollow
                ( wTeamRID ,
                  wGroupID ,
                  wUsrRiD ,
                  wRole ,
                  wLvlAgentCodeIn ,
                  wAgentCodeIn ,
                  wIsFollow
	           )
                SELECT  wTeamRID ,
                        wGroupID ,
                        wUsrRiD ,
                        wRole ,
                        wLvlAgentCodeIn ,
                        wAgentCodeIn ,
                        wIsFollow
                FROM    dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth,
                                                @pLineGrp, @pRole, @sIsCurrent,
                                                @pTeamRID);

        INSERT  INTO #sTmpAgentList
                ( wUsrRiD ,
                  wRole ,
                  wAgentCodeIn ,
                  wTeamRID
		      )
                SELECT  wUsrRiD ,
                        wRole ,
                        wAgentCodeIn ,
                        wTeamRID
                FROM    #sTmpAgentFollow
                WHERE   wIsFollow = 'Y';

	--獲取戶口的所有下線
        INSERT  INTO #sTmpGrpLevelList
                ( wAgentCodeIn ,
                  wLvlAgentCodeIn ,
                  wUsrRiD ,
                  wRole
		      )
                SELECT  wAgentCodeIn ,
                        wLvlAgentCodeIn ,
                        wUsrRiD ,
                        wRole
                FROM    #sTmpAgentFollow; 

    --總戶口數
        SELECT  @sTotalAgentCnt = ISNULL(COUNT(DISTINCT wAgentCodeIn), 0)
        FROM    #sTmpAgentList tal;

        SELECT DISTINCT
                stgll.wAgentCodeIn
        INTO    #sUniAgentLst
        FROM    #sTmpGrpLevelList AS stgll;

    --SELECT * FROM #sUniAgentLst AS sual;

        INSERT  INTO #sTmpAgentListAmt
                ( wAgentCodeIn ,
                  wRollingHKD ,
                  wCreditAmt ,
                  wCreditCapitalAmt ,
                  wCreditAmtYellow ,
                  wCreditAmtForeign ,
                  wRollingRatio ,
                  wLineGroup ,
                  wIsOverdue ,
                  wDayPassed ,
                  wIsPlaceIn ,
                  wIsCredit ,
                  wIsContact ,
                  wCapitalAmt,
			   wMasterCasinoCreditAmt
						
                )
                SELECT  sa.wAgentCodeIn ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        '' ,
                        0 ,
                        '' ,
                        '' ,
                        '' ,
                        0,
				    0
                FROM    #sTmpAgentList sa
                GROUP BY sa.wAgentCodeIn;

    --接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 
        WITH    cteData
                  AS ( SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD), 0) AS wRollingHKD
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    mabrd.wYearMth = @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                     ),
                cteAgentData
                  AS ( SELECT   cd.wLvlAgentCodeIn ,
                                ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD
                       FROM     cteData cd
                       GROUP BY cd.wLvlAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0) ,
                    tala.wRollingRatio = IIF(ISNULL(wCreditAmt
                                                    + wCreditCapitalAmt
                                                    + wCapitalAmt
                                                    + wMasterCasinoCreditAmt, 0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                    / ( wCreditAmt + wCreditCapitalAmt + wCapitalAmt
                        + wMasterCasinoCreditAmt ))
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn


    --判斷Agent是否入場
    ;
        WITH    cteHaveRollTranAgent
                  AS ( SELECT   tgll.wLvlAgentCodeIn
                       FROM     dbo.eRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tgll.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tgll.wLvlAgentCodeIn
                       FROM     arch.vwRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tgll.wLvlAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wIsPlaceIn = IIF(hrta.wLvlAgentCodeIn IS NULL, 'N', 'Y')
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteHaveRollTranAgent hrta ON hrta.wLvlAgentCodeIn = tala.wAgentCodeIn;

    --SELECT * FROM #sTmpAgentListAmt;
    --SELECT * FROM #sTmpGrpLevelList AS stgll;
    --SELECT * FROM #sTmpAgentList AS stal


    --Top和接觸才需要判斷是否 聯絡（接觸） 過,wIsContact = 'Y'表示有接觸過，否則沒接觸過
        BEGIN
	   --判斷Agent是否接觸過
            --SELECT  @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
            
            WITH    cteAgentContactCurrentMonth
                      AS ( SELECT   ac.wAgentCodeIn
                           FROM     dbo.eAgentContact ac
                                    INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                           WHERE    ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                        AND   @sCurMonthEndDateTime
                                    AND ac.wStatus = 'A'
                           GROUP BY ac.wAgentCodeIn
                           UNION ALL
                           SELECT   ac.wAgentCodeIn
                           FROM     arch.vwAgentContact ac
                                    INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                           WHERE    @sUseArcheAgentContact = 'Y'
                                    AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                            AND
                                                              @sCurMonthEndDateTime
                                    AND ac.wStatus = 'A'
                           GROUP BY ac.wAgentCodeIn
                         )
                UPDATE  tala
                SET     tala.wIsContact = IIF(accm.wAgentCodeIn IS NULL, 'N', 'Y')
                FROM    #sTmpAgentListAmt tala
                        LEFT JOIN cteAgentContactCurrentMonth accm ON accm.wAgentCodeIn = tala.wAgentCodeIn;
        END;

    --Top
        BEGIN

	   --Top-->營運轉碼       (所有跟進戶口營運轉碼（HKD）)
            WITH    cteAgents
                      AS ( SELECT   tl.wLvlAgentCodeIn
                           FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                    INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                           WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
							 AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                    AND otds.wRolling > 0
                           GROUP BY tl.wLvlAgentCodeIn
                         ),
                    cteAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + tl.wLvlAgentCodeIn
                                            FROM    cteAgents AS tl
                                            GROUP BY tl.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupAgentList
                         ),
                    cteOtherAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + tl.wLvlAgentCodeIn
                                            FROM    #sTmpGrpLevelList tl
                                                    LEFT JOIN cteAgents AS ca ON ca.wLvlAgentCodeIn = tl.wLvlAgentCodeIn
                                            WHERE   ca.wLvlAgentCodeIn IS NULL
                                            GROUP BY tl.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupOtherAgentList
                         )
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD ,
                          wGroupAgentList ,
                          wGroupOtherAgentList
						
                        )
                        SELECT  'Top' ,
                                'TotalRolling' ,
                                'TotalRollingOperate' ,
                                N'營運' ,
                                ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) ,
                                @sTotalAgentCnt
                                - ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) ,
                                0 ,
                                ISNULL(MAX(cal.wGroupAgentList), '') ,
                                ISNULL(MAX(ocal.wGroupOtherAgentList), '')
                        FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                INNER JOIN cteAgentList AS cal ON 1 = 1
                                INNER JOIN cteOtherAgentList AS ocal ON 1 = 1
                        WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth;

	   --Top-->人民幣轉碼        (所有跟進戶口CNY轉碼（CNY）)
            WITH    cteData
                      AS ( SELECT   tl.wLvlAgentCodeIn ,
                                    ISNULL(SUM(otds.wMutiplyPercentage / 100
                                               * otds.wRolling * tcr.wFxRate),
                                           0) AS wRollingHKD
                           FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                    INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                           WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                    AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                    AND otds.wSettleCurrCode = 'CNY'
                           GROUP BY tl.wLvlAgentCodeIn
                           UNION ALL
                           SELECT   tl.wLvlAgentCodeIn ,
                                    ISNULL(SUM(mabrd.wRollingAPlayHKD
                                               + mabrd.wRollingBPlayHKD
                                               + mabrd.wForeignTranHKD), 0) AS wRollingHKD
                           FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                           WHERE    mabrd.wYearMth = @sCurYearMth
                                    AND mabrd.wCurrCode = 'CNY'
                           GROUP BY tl.wLvlAgentCodeIn
                         ),
                    cteAgentData
                      AS ( SELECT   cd.wLvlAgentCodeIn ,
                                    ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD
                           FROM     cteData cd
                           GROUP BY cd.wLvlAgentCodeIn
                         ),
                    cteAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + wLvlAgentCodeIn
                                            FROM    cteAgentData
                                            GROUP BY wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupAgentList
                         ),
                    cteOtherAgentList
                      AS ( SELECT   STUFF(( SELECT  ','
                                                    + stgll.wLvlAgentCodeIn
                                            FROM    #sTmpGrpLevelList AS stgll
                                                    LEFT JOIN cteAgentData AS cad ON stgll.wLvlAgentCodeIn = cad.wLvlAgentCodeIn
                                            WHERE   cad.wLvlAgentCodeIn IS NULL
                                            GROUP BY stgll.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupOtherAgentList
                         )
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD ,
                          wGroupAgentList ,
                          wGroupOtherAgentList
						
                        )
                        SELECT  'Top' ,
                                'TotalRolling' ,
                                'TotalRollingCNY' ,
                                N'人民幣' ,
                                ISNULL(COUNT(DISTINCT wLvlAgentCodeIn), 0) ,
                                @sTotalAgentCnt
                                - ISNULL(COUNT(DISTINCT wLvlAgentCodeIn), 0) ,
                                ISNULL(SUM(wRollingHKD), 0) ,
                                0 ,
                                ISNULL(MAX(cal.wGroupAgentList), '') ,
                                ISNULL(MAX(coal.wGroupOtherAgentList), '')
                        FROM    cteAgentData ad
                                INNER JOIN cteAgentList AS cal ON 1 = 1
                                INNER JOIN cteOtherAgentList AS coal ON 1 = 1;

	   --Top-->現金轉碼        (所有跟進戶口現金轉碼(HKD))
            WITH    cteAgents
                      AS ( SELECT   tl.wLvlAgentCodeIn
                           FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                    LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                           WHERE    ( mabrd.wRollingAPlayTypeCHKD
                                      + mabrd.wRollingAPlayTypeMIHKD
                                      + mabrd.wRollingBPlayTypeCHKD
                                      + mabrd.wRollingBPlayTypeMIHKD ) > 0
                                    AND mabrd.wYearMth = @sCurYearMth
                           GROUP BY tl.wLvlAgentCodeIn
                         ),
                    cteAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + tl.wLvlAgentCodeIn
                                            FROM    cteAgents AS tl
                                            GROUP BY tl.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupAgentList
                         ),
                    cteOtherAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + tl.wLvlAgentCodeIn
                                            FROM    #sTmpGrpLevelList tl
                                                    LEFT JOIN cteAgents AS ca ON ca.wLvlAgentCodeIn = tl.wLvlAgentCodeIn
                                            WHERE   ca.wLvlAgentCodeIn IS NULL
                                            GROUP BY tl.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupOtherAgentList
                         )
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD ,
                          wGroupAgentList ,
                          wGroupOtherAgentList
						
                        )
                        SELECT  'Top' ,
                                'TotalRolling' ,
                                'TotalRollingCash' ,
                                N'現金' ,
                                ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) ,
                                @sTotalAgentCnt
                                - ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) ,
                                ISNULL(SUM(mabrd.wRollingAPlayTypeCHKD
                                           + mabrd.wRollingAPlayTypeMIHKD
                                           + mabrd.wRollingBPlayTypeCHKD
                                           + mabrd.wRollingBPlayTypeMIHKD), 0) ,
                                0 ,
                                ISNULL(MAX(cal.wGroupAgentList), '') ,
                                ISNULL(MAX(ocal.wGroupOtherAgentList), '')

                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                INNER JOIN cteAgentList AS cal ON 1 = 1
                                INNER JOIN cteOtherAgentList AS ocal ON 1 = 1
                        WHERE   ( mabrd.wRollingAPlayTypeCHKD
                                  + mabrd.wRollingAPlayTypeMIHKD
                                  + mabrd.wRollingBPlayTypeCHKD
                                  + mabrd.wRollingBPlayTypeMIHKD ) > 0
                                AND mabrd.wYearMth = @sCurYearMth;

	   --Top-->借貸轉碼
            WITH    cteAgents
                      AS ( SELECT   tl.wLvlAgentCodeIn
                           FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                    INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                    LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                           WHERE    ( mabrd.wRollingAPlayTypeSHKD
                                      + mabrd.wRollingAPlayTypeIHKD
                                      + mabrd.wRollingAPlayTypeCIHKD
                                      + mabrd.wRollingBPlayTypeSHKD
                                      + mabrd.wRollingBPlayTypeIHKD
                                      + mabrd.wRollingBPlayTypeCIHKD ) > 0
                                    AND mabrd.wYearMth = @sCurYearMth					  
                           GROUP BY tl.wLvlAgentCodeIn
                         ),
                    cteAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + tl.wLvlAgentCodeIn
                                            FROM    cteAgents AS tl
                                            GROUP BY tl.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupAgentList
                         ),
                    cteOtherAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + tl.wLvlAgentCodeIn
                                            FROM    #sTmpGrpLevelList tl
                                                    LEFT JOIN cteAgents AS ca ON ca.wLvlAgentCodeIn = tl.wLvlAgentCodeIn
                                            WHERE   ca.wLvlAgentCodeIn IS NULL
                                            GROUP BY tl.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupOtherAgentList
                         )
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD ,
                          wGroupAgentList ,
                          wGroupOtherAgentList
						
                        )
                        SELECT  'Top' ,
                                'TotalRolling' ,
                                'TotalRollingMarker' ,
                                N'借貸' ,
                                ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) ,
                                @sTotalAgentCnt
                                - ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) ,
                                ISNULL(SUM(mabrd.wRollingAPlayTypeSHKD
                                           + mabrd.wRollingAPlayTypeIHKD
                                           + mabrd.wRollingAPlayTypeCIHKD
                                           + mabrd.wRollingBPlayTypeSHKD
                                           + mabrd.wRollingBPlayTypeIHKD
                                           + mabrd.wRollingBPlayTypeCIHKD), 0) ,
                                0 ,
                                ISNULL(MAX(cal.wGroupAgentList), '') ,
                                ISNULL(MAX(ocal.wGroupOtherAgentList), '')
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                INNER JOIN cteAgentList AS cal ON 1 = 1
                                INNER JOIN cteOtherAgentList AS ocal ON 1 = 1
                        WHERE   ( mabrd.wRollingAPlayTypeSHKD
                                  + mabrd.wRollingAPlayTypeIHKD
                                  + mabrd.wRollingAPlayTypeCIHKD
                                  + mabrd.wRollingBPlayTypeSHKD
                                  + mabrd.wRollingBPlayTypeIHKD
                                  + mabrd.wRollingBPlayTypeCIHKD ) > 0
                                AND mabrd.wYearMth = @sCurYearMth

	   -- Top--> Tel Rolling
	   ;
            WITH    cteRolling
                      AS ( SELECT   mabrd.wAgentCodeIn ,
                                    SUM(mabrd.wTelAPlayHKD
                                        + mabrd.wTelBPlayHKD) AS wRollingHKD
                           FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                    INNER JOIN #sUniAgentLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                           WHERE    ( mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD ) > 0
                                    AND mabrd.wYearMth = @sCurYearMth
                           GROUP BY mabrd.wAgentCodeIn
                         ),
                    cteFollowAgent
                      AS ( SELECT DISTINCT
                                    stgll.wLvlAgentCodeIn
                           FROM     cteRolling AS cr
                                    INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = cr.wAgentCodeIn
                         ),
                    cteAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + tl.wLvlAgentCodeIn
                                            FROM    cteFollowAgent AS tl
                                            GROUP BY tl.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupAgentList
                         ),
                    cteOtherAgentList
                      AS ( SELECT   STUFF(( SELECT  ',' + tl.wLvlAgentCodeIn
                                            FROM    #sTmpGrpLevelList AS tl
                                                    LEFT JOIN cteFollowAgent
                                                    AS cfa ON cfa.wLvlAgentCodeIn = tl.wLvlAgentCodeIn
                                            WHERE   cfa.wLvlAgentCodeIn IS NULL
                                            GROUP BY tl.wLvlAgentCodeIn
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wGroupOtherAgentList
                         )
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD ,
                          wGroupAgentList ,
                          wGroupOtherAgentList
						
                        )
                        SELECT  'Top' ,
                                'TotalRolling' ,
                                'TotalRollingTelebet' ,
                                N'電投' ,
                                ISNULL(COUNT(DISTINCT cfa.wLvlAgentCodeIn), 0) ,
                                @sTotalAgentCnt
                                - ISNULL(COUNT(DISTINCT cfa.wLvlAgentCodeIn),
                                         0) ,
                                ISNULL(SUM(cr.wRollingHKD), 0) ,
                                0 ,
                                ISNULL(MAX(cal.wGroupAgentList), '') ,
                                ISNULL(MAX(ocal.wGroupOtherAgentList), '')
                        FROM    cteRolling AS cr
                                JOIN cteFollowAgent AS cfa ON 1 = 1
                                JOIN cteAgentList AS cal ON 1 = 1
                                JOIN cteOtherAgentList AS ocal ON 1 = 1;


        END;

        SELECT  wTabType ,
                wGroupType ,
                wGroupCode ,
                wGroupName ,
                wSeqNo ,
                wGroupAgentCnt ,
                wGroupOtherCnt ,
                wGroupAmtHKD ,
                wGroupOtherAmtHKD ,
                wGroupAgentList ,
                wGroupOtherAgentList
        FROM    #sRtnTable;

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
        IF OBJECT_ID('tempdb..#sUniAgentLst') IS NOT NULL
            DROP TABLE #sUniAgentLst;
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;
    END;













GO
