SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Manage_Meeting]
    (
      -- Add the parameters for the stored procedure here
	 --EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_Meeting] 10000000010060, 201510, '', 'LEADER',0
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pRole VARCHAR(30), -- 身份
	 @pTeamRID BIGINT
    )
AS
--DECLARE @pUsrRid BIGINT = 0,
--      @pYearMth VARCHAR(6) = '201801',
--      @pLineGrp NVARCHAR(10)  = '',
--      @pRole VARCHAR(30) = 'LEADER', -- 身份
--	 @pTeamRID BIGINT = 0

    BEGIN
	
	/*
	Declare @sRtnTable TABLE
            (
              wGroupType VARCHAR(30) ,
              wFirstGroupCode VARCHAR(50) ,
              wFirstGroupName NVARCHAR(50) ,
              wSecondGroupCode VARCHAR(50) ,
              wSecondGroupName NVARCHAR(50) ,
              wSeqNo INT ,--用于排序 
              wGroupAgentCnt INT ,
              wGroupOtherCnt INT ,
              wGroupAmtHKD NUMERIC(18, 4) ,
              wGroupOtherAmtHKD NUMERIC(18, 4) ,
              wGroupAgentList VARCHAR(MAX) ,
              wGroupOtherAgentList VARCHAR(MAX)
            );
			select * from @sRtnTable
			return;
			--*/
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sCurMonthStartDate DATE ,
            @sCurMonthEndDate DATE ,
            --@sUseArch VARCHAR(1) ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sLast12YearMth VARCHAR(6) ,
            @sLast12MonthStartDateTime DATETIME2(7) ,
            @sLast12MonthEndDateTime DATETIME2(7) ,
            @sLast30DaysDateTime DATETIME2(7) ,
		  @sLast60DaysDateTime DATETIME2(7) ,
            @sCnt INT ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

        --SELECT  @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'));

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
	   SELECT
		  @sCurYearMth = wCurYearMth,
		  @sCurDateTime = wCurDateTime,
		  @sCurMonthStartDate = wCurMonthStartDate,
		  @sCurMonthEndDate = wCurMonthEndDate,
		  @sCurMonthStartDateTime = wCurMonthStartDateTime,
		  @sCurMonthEndDateTime = wCurMonthEndDateTime,
		  @sIsCurrent = wIsCurrent
	   FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

        SET @sLast12YearMth = FORMAT(DATEADD(MONTH, -12,
                                             DATEFROMPARTS(LEFT(@sCurYearMth,
                                                              4),
                                                           RIGHT(@sCurYearMth,
                                                              2), 1)),
                                     'yyyyMM');

	   SELECT  @sLast12MonthStartDateTime = wCurMonthStartDateTime ,
                @sLast12MonthEndDateTime = wCurMonthEndDateTime
        FROM    [dbo].[fnGetMD_MthPeriod](@sLast12YearMth);

        --SET @sLast12MonthStartDateTime = DATEADD(MONTH, -12,
        --                                         @sCurMonthStartDateTime);
        --SET @sLast12MonthEndDateTime = DATEADD(MONTH, -12,
        --                                       @sCurMonthEndDateTime);
        SET @sLast30DaysDateTime = DATEADD(DAY, -30, @sCurDateTime);
	   SET @sLast60DaysDateTime = DATEADD(DAY, -60, DATEADD(SECOND, -1, @sCurMonthStartDateTime));

	    --返回的table
	    ;       	           
        CREATE TABLE #sRtnTable
            (
              wGroupType VARCHAR(30) ,
              wFirstGroupCode VARCHAR(50) ,
              wFirstGroupName NVARCHAR(50) ,
              wSecondGroupCode VARCHAR(50) ,
              wSecondGroupName NVARCHAR(50) ,
              wSeqNo INT ,--用于排序 
              wGroupAgentCnt INT ,
              wGroupOtherCnt INT ,
              wGroupAmtHKD NUMERIC(18, 4) ,
              wGroupOtherAmtHKD NUMERIC(18, 4) ,
              wGroupAgentList VARCHAR(MAX) ,
              wGroupOtherAgentList VARCHAR(MAX)
            );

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
            );

	   -- 跟進戶口
	   ;
        CREATE TABLE #sTmpAgentList
            (
              wUsrRiD BIGINT ,
              wRole VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wTeamRID BIGINT
            );

	   --跟進戶口的下線
	   ;
        CREATE TABLE #sTmpGrpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wUsrRiD BIGINT ,
              wRole VARCHAR(30),
	       );

	   --當前港幣的匯率
	   ;
        CREATE TABLE #sTmpCurrRate
            (
              wCurrCode VARCHAR(3) ,
              wFxRate DECIMAL(18, 6)
            );

	   -- 跟進戶口(轉碼數)
	   ;
        CREATE TABLE #sTmpAgentListAmt
            (
              wAgentCodeIn VARCHAR(14) ,
              wRollingHKD NUMERIC(18, 4) ,--轉碼數，包括下線
              wLast12YearMthRollingHKD NUMERIC(18, 4) , -- 過去十二個月轉碼數
              wLastYearMthRollingHKD NUMERIC(18, 4) ,--上個月轉碼數
              wLast2YearMthRollingHKD NUMERIC(18, 4) ,--上兩個轉碼數
              wLast3YearMthRollingHKD NUMERIC(18, 4) ,--上三個轉碼數
              wLast30DaysRollingHKD NUMERIC(18, 4) , --30天轉碼數
              wCreditAmt NUMERIC(18, 4) ,  --批額戶口
              wCreditCapitalAmt NUMERIC(18, 4) ,	--U可簽額
              wCreditAmtYellow NUMERIC(18, 4) ,	--營運
              wCreditAmtForeign NUMERIC(18, 4) ,	--海外
              wLastYearMthCredit NUMERIC(18, 4) , --上個月批額
              wLast2YearMthCredit NUMERIC(18, 4) , --上兩個月批額
              wLast3YearMthCredit NUMERIC(18, 4) , --上三個月批額
              wRollingRatio NUMERIC(18, 4) ,--轉碼倍數
              wLastYearMthRollingRatio NUMERIC(18, 4) ,--上個月轉碼倍數
              wLast2YearMthRollingRatio NUMERIC(18, 4) ,--上兩個月轉碼倍數
              wLast3YearMthRollingRatio NUMERIC(18, 4) ,--上三個月轉碼倍數
              wLineGroup NVARCHAR(10) , --線組
              wIsOverdue VARCHAR(1) , --是否過期
              wDayPassed INT ,  --過期天數
              wIsPlaceIn VARCHAR(1) ,--Y表示已入場，N表示未入場
              wIsCredit VARCHAR(1) ,--Y表示批額戶口，N表示不是批額戶口
              wIsLast12MthsContact VARCHAR(1) , --Y表示已經接觸,N表示沒接觸過
              wIsCurMthsContact VARCHAR(1) , --Y表示已經接觸,N表示沒接觸過
              wIsLastContact VARCHAR(1) , --Y表示已經接觸,N表示沒接觸過
              wCapitalAmt NUMERIC(18, 4),
		    wLast60daysCreditDiff NUMERIC(18, 4), --60天批額
		    wMasterCasinoCreditAmt NUMERIC(18, 4)
            );

	   --當前整年的時間
	   CREATE TABLE #sSettlePeriod (
		  RowNum	    INT IDENTITY(0, 1) NOT NULL,
		  wYear		    VARCHAR(4),
		  wMonth	    VARCHAR(2),
		  wStartDate	    DATE,
		  wEndDate	    DATE,
		  wStartDateTime DATETIME2(7),
		  wEndDateTime   DATETIME2(7)
	   );

	   INSERT INTO #sSettlePeriod (	 wYear,
							    wMonth,
							    wStartDate,
							    wEndDate,
							    wStartDateTime,
							    wEndDateTime
							)
	   SELECT
		  sp.wYear,
		  sp.wMonth,
		  wStartDate = sp.wStartDate,
		  wEndDate = sp.wEndDate,
		  wStartDateTime = sp.wStartDateTime,
		  wEndDateTime = sp.wEndDateTime
	   FROM dbo.mSettlePeriod sp WITH (NOLOCK)
	   WHERE sp.wCompNo = @sDefaultMainCompNo
		    AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		    AND (sp.wYear + sp.wMonth) <= @sCurYearMth
	   ORDER BY sp.wYear + sp.wMonth DESC;
	   
	   --之前三個月
	   ;
        CREATE TABLE #sTmpLastThreeYearMth
            (
              RowNum INT ,
              wYearMth VARCHAR(6),
		    wStartDate DATE,
              wEndDate DATE,
		    wStartDateTime DATETIME2,
		    wEndDateTime DATETIME2
            );

	   --當前所有貨幣換成港幣的匯率
	   ;
        INSERT  INTO #sTmpCurrRate
                ( wCurrCode ,
                  wFxRate
                )
                SELECT  wCurrCode ,
                        wFxRate
                FROM    dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

	   --最近前三個月(包括當月)
	   ;
        SET @sCnt = 0;
        WHILE @sCnt < 4
            BEGIN
                INSERT  INTO #sTmpLastThreeYearMth
                	   ( RowNum,
                		wYearMth,
					wStartDate,
                		wEndDate,
                		wStartDateTime,
                		wEndDateTime )
                        SELECT  @sCnt ,
                                wCurYearMth,
						  wCurMonthStartDate,
						  wCurMonthEndDate,
						  wCurMonthStartDateTime,
						  wCurMonthEndDateTime
				    FROM    [dbo].[fnGetMD_MthPeriod](FORMAT(DATEADD(MONTH, -@sCnt,
												   DATEFROMPARTS(LEFT(@sCurYearMth,
															   4),
															  RIGHT(@sCurYearMth,
															   2), 1)),
                                       'yyyyMM'));
                SET @sCnt = @sCnt + 1;
            END;

		  INSERT INTO #sTmpLastThreeYearMth (   RowNum,
										wYearMth,
										wStartDate,
										wEndDate,
										wStartDateTime,
										wEndDateTime
									 )
		  VALUES (
				   @sCnt,
				   '',
				   @sLast60DaysDateTime,
				   DATEADD(DAY, -1, @sCurMonthStartDate),
				   @sLast60DaysDateTime,
				   DATEADD(SECOND, -1, @sCurMonthStartDateTime)
			    );

		  --SELECT * FROM #sTmpLastThreeYearMth AS stltym;

	   WITH cteContactTran AS
	   (
		  SELECT
			 ectp.wAgentCodeIn,
			 ssp.wYear + ssp.wMonth AS wYearMth,
			 ssp.RowNum AS wNumOfMth,
			 MAX(IIF(ect.wCategoryCd LIKE '%04%', 'Y', 'N')) AS wContact04,
			 MAX(IIF(ect.wCategoryCd LIKE '%05%', 'Y', 'N')) AS wContact05,
			 MAX(IIF(ect.wCategoryCd LIKE '%01%', 'Y', 'N')) AS wContact01,
			 MAX(IIF(ect.wCategoryCd LIKE '%03%', 'Y', 'N')) AS wContact03,
			 MAX(IIF(ect.wCategoryCd LIKE '%06%', 'Y', 'N')) AS wContact06,
			 MAX(IIF(ect.wCategoryCd LIKE '%07%', 'Y', 'N')) AS wContact07,
			 MAX(IIF(ect.wCategoryCd LIKE '%08%', 'Y', 'N')) AS wContact08
		  FROM CRM.dbo.eContactTran AS ect
		  INNER JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wContactTranRid = ect.RowID
		  INNER JOIN #sSettlePeriod AS ssp ON 1 = 1
		  WHERE ect.wDateFrom
		  BETWEEN ssp.wStartDateTime AND ssp.wEndDateTime
		  AND ect.wStatus = 'A'
		  AND ect.wContactStatus = 'FINISHED'
		  GROUP BY ssp.wYear + ssp.wMonth,
				 ectp.wAgentCodeIn,
				 ssp.RowNum
	   )
	   SELECT * INTO #sAllContactTran FROM cteContactTran;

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

        INSERT  INTO #sTmpAgentListAmt
                ( wAgentCodeIn ,
                  wRollingHKD ,
                  wLast12YearMthRollingHKD ,
                  wLastYearMthRollingHKD ,
                  wLast2YearMthRollingHKD ,
                  wLast3YearMthRollingHKD ,
                  wLast30DaysRollingHKD ,
                  wCreditAmt ,
                  wCreditCapitalAmt ,
                  wCreditAmtYellow ,
                  wCreditAmtForeign ,
                  wLastYearMthCredit ,
                  wLast2YearMthCredit ,
                  wLast3YearMthCredit ,
                  wRollingRatio ,
                  wLastYearMthRollingRatio ,
                  wLast2YearMthRollingRatio ,
                  wLast3YearMthRollingRatio ,
                  wLineGroup ,
                  wIsOverdue ,
                  wDayPassed ,
                  wIsPlaceIn ,
                  wIsCredit ,
                  wIsLast12MthsContact ,
                  wIsCurMthsContact ,
                  wIsLastContact ,
                  wCapitalAmt,
			   wLast60daysCreditDiff,
			   wMasterCasinoCreditAmt
                )
                SELECT  sa.wAgentCodeIn ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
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
                        '' ,
                        '' ,
                        0,
				    0,
				    0
                FROM    #sTmpAgentList sa
                GROUP BY sa.wAgentCodeIn;

	   --批額
	   ;
        WITH    cteAllCreditTranSource
                  AS ( SELECT   ect.RowID ,
                                ect.wAgentCodeIn ,
                                ect.wCreditAmt ,
                                ect.wCreditCapitalAmt ,
                                ect.wCreditAmtYellow ,
                                ect.wCreditAmtForeign ,
						  ect.wCreditAmtDiff,
						  ect.wCreditCapitalAmtDiff,
						  ect.wCapitalAmtDiff,
						  ect.wMasterCasinoCreditAmtDiff,
                                ect.wStatus ,
                                ect.wCurrCode ,
                                ect.wCreateDate ,
                                tlty.RowNum AS wYearMthRN , --0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
                                tlty.wYearMth,
						  ect.wUpdDt,
						  ect.wCapitalAmt,
						  ect.wMasterCasinoCreditAmt
                       FROM     dbo.eCreditTran AS ect WITH ( NOLOCK )
						  --INNER JOIN #sTmpLastThreeYearMth tlty ON FORMAT(ect.wCreateDate,
        --                                                      'yyyyMM') < tlty.wYearMth
                                INNER JOIN #sTmpLastThreeYearMth tlty ON ect.wCreateDate < tlty.wEndDateTime
                       UNION ALL
                       SELECT   vct.RowID ,
                                vct.wAgentCodeIn ,
                                vct.wCreditAmt ,
                                vct.wCreditCapitalAmt ,
                                vct.wCreditAmtYellow ,
                                vct.wCreditAmtForeign ,
						  vct.wCreditAmtDiff,
						  vct.wCreditCapitalAmtDiff,
						  vct.wCapitalAmtDiff,
						  vct.wMasterCasinoCreditAmtDiff,
                                vct.wStatus ,
                                vct.wCurrCode ,
                                vct.wCreateDate ,
                                tlty.RowNum AS wYearMthRN , --0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
                                tlty.wYearMth,
						  vct.wUpdDt,
						  vct.wCapitalAmt,
						  vct.wMasterCasinoCreditAmt
                       FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                                --INNER JOIN #sTmpLastThreeYearMth tlty ON FORMAT(vct.wCreateDate,
                                --                              'yyyyMM') < tlty.wYearMth
						  INNER JOIN #sTmpLastThreeYearMth tlty ON vct.wCreateDate < tlty.wEndDateTime
                     ),
                cteAllCreditTran
                  AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn,
                                                    wYearMthRN, wYearMth,
                                                    wCurrCode ORDER BY ect.wCreateDate DESC, ect.wUpdDt DESC ) RN ,
                                ect.RowID ,
                                ect.wAgentCodeIn ,
                                ect.wCreditAmt ,
                                ect.wCreditCapitalAmt ,
                                ect.wCreditAmtYellow ,
                                ect.wCreditAmtForeign ,
						  ect.wCreditAmtDiff,
						  ect.wCreditCapitalAmtDiff,
						  ect.wCapitalAmtDiff,
						  ect.wMasterCasinoCreditAmtDiff,
                                ect.wStatus ,
                                ect.wCurrCode ,
                                ect.wYearMthRN ,--0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
                                ect.wYearMth,
						  ect.wCreateDate,
						  ect.wCapitalAmt,
						  ect.wMasterCasinoCreditAmt
                       FROM     cteAllCreditTranSource ect
                     ),
			 cte60DaysCT AS (
				    SELECT 
					   c.wAgentCodeIn, 
					   c.wYearMthRN,
					   wCreditDiff = CAST(SUM(ISNULL(c.wCreditAmtDiff + c.wCreditCapitalAmtDiff + c.wCapitalAmtDiff + c.wMasterCasinoCreditAmtDiff, 0)) AS NUMERIC(18, 4)) 
				    FROM cteAllCreditTran AS c WHERE c.wYearMthRN = 4 
					   AND wCreateDate >= @sLast60DaysDateTime 
					   AND ISNULL(c.wCreditAmtDiff + c.wCreditCapitalAmtDiff + c.wCapitalAmtDiff + c.wMasterCasinoCreditAmtDiff, 0) > 0
				    GROUP BY c.wAgentCodeIn,
						   c.wYearMthRN
				    HAVING CAST(SUM(ISNULL(c.wCreditAmtDiff + c.wCreditCapitalAmtDiff + c.wCapitalAmtDiff + c.wMasterCasinoCreditAmtDiff, 0)) AS NUMERIC(18, 4)) > 0
			 ),
                cteAgentCredit
                  AS ( --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
                       SELECT   a.wAgentCodeIn ,
                                ct.wYearMthRN ,--0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
                                ct.wYearMth ,
                                wCreditAmt = CAST(SUM(ISNULL(ct.wCreditAmt, 0)
                                                 * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4)) ,
                                wCreditCapitalAmt = CAST(SUM(ISNULL(ct.wCreditCapitalAmt,
                                                              0)
                                                        * ISNULL(mcp.wFxRate,
                                                              1)) AS NUMERIC(18, 4)) ,
                                wCreditAmtYellow = CAST(SUM(ISNULL(ct.wCreditAmtYellow,
                                                              0)
                                                       * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4)) ,
                                wCreditAmtForeign = CAST(SUM(ISNULL(ct.wCreditAmtForeign,
                                                              0)
                                                        * ISNULL(mcp.wFxRate,
                                                              1)) AS NUMERIC(18, 4)),
						  wCreditDiff = CAST(MAX(ISNULL(dct.wCreditDiff, 0)) AS NUMERIC(18, 4)),
						  wMasterCasinoCreditAmt = CAST(SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4)),
						  wCapitalAmt = CAST(SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4))
                       FROM     #sTmpAgentListAmt a
                                LEFT JOIN cteAllCreditTran ct WITH ( NOLOCK ) ON a.wAgentCodeIn = ct.wAgentCodeIn
                                                              AND RN = 1
                                LEFT JOIN cte60DaysCT dct ON dct.wAgentCodeIn = a.wAgentCodeIn AND dct.wYearMthRN = ct.wYearMthRN
						  LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
						  WHERE ct.wYearMthRN IS NOT NULL
                       GROUP BY ct.wYearMthRN ,
                                ct.wYearMth ,
                                a.wAgentCodeIn
                     ),
                cteCreditRtn
                  AS ( SELECT   wAgentCodeIn ,
                                wYearMthRN ,--0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
                                wYearMth ,
                                wType ,
                                wAmount
                       FROM     cteAgentCredit UNPIVOT( wAmount FOR wType IN ( [wCreditAmt],
                                                              [wCreditCapitalAmt],
                                                              [wCreditAmtYellow],
                                                              [wCreditAmtForeign],
												  [wCreditDiff],
												  [wCapitalAmt],
												  [wMasterCasinoCreditAmt] ) ) pv
                     ),
                cteAgentSum
                  AS ( SELECT   rt.wAgentCodeIn ,
						  --當月批額
                                wCreditAmt = SUM(CASE WHEN rt.wYearMthRN = 0
                                                           AND rt.wType = 'wCreditAmt'
                                                      THEN rt.wAmount
                                                      ELSE 0
                                                 END) ,			--信貸額
                                wCreditCapitalAmt = SUM(CASE WHEN rt.wYearMthRN = 0
                                                              AND rt.wType = 'wCreditCapitalAmt'
                                                             THEN rt.wAmount
                                                             ELSE 0
                                                        END) ,	--可簽額
                                wCreditAmtYellow = SUM(CASE WHEN rt.wYearMthRN = 0
                                                              AND rt.wType = 'wCreditAmtYellow'
                                                            THEN rt.wAmount
                                                            ELSE 0
                                                       END) ,     --營運額
                                wCreditAmtForeign = SUM(CASE WHEN rt.wYearMthRN = 0
                                                              AND rt.wType = 'wCreditAmtForeign'
                                                             THEN rt.wAmount
                                                             ELSE 0
                                                        END) ,	--海外額
						  wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wYearMthRN = 0
                                                              AND rt.wType = 'wMasterCasinoCreditAmt'
                                                             THEN rt.wAmount
                                                             ELSE 0
                                                        END),
						  wCapitalAmt = SUM(CASE WHEN rt.wYearMthRN = 0
                                                              AND rt.wType = 'wCapitalAmt'
                                                             THEN rt.wAmount
                                                             ELSE 0
                                                        END),
						  --上月批額
                                wLastYearMthCredit = SUM(CASE WHEN rt.wYearMthRN = 1
                                                              AND rt.wType IN (
                                                              'wCreditAmt',
                                                              'wCreditCapitalAmt',
                                                              'wCapitalAmt',
                                                              'wMasterCasinoCreditAmt' )
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                         END) ,
						  --上兩個月批額
                                wLast2YearMthCredit = SUM(CASE
                                                              WHEN rt.wYearMthRN = 2
                                                              AND rt.wType IN (
                                                              'wCreditAmt',
                                                              'wCreditCapitalAmt',
                                                              'wCapitalAmt',
                                                              'wMasterCasinoCreditAmt' )
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                          END) ,
						  --上三個月批額
                                wLast3YearMthCredit = SUM(CASE
                                                              WHEN rt.wYearMthRN = 3
                                                              AND rt.wType IN (
                                                              'wCreditAmt',
                                                              'wCreditCapitalAmt',
                                                              'wCapitalAmt',
                                                              'wMasterCasinoCreditAmt' )
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                          END),
						  --60天批額
                                wLast60daysCredit = SUM(CASE WHEN rt.wYearMthRN = 4 AND rt.wType = 'wCreditDiff' THEN rt.wAmount ELSE 0 END)

                       FROM     cteCreditRtn rt
                       GROUP BY rt.wAgentCodeIn
                     )
            UPDATE  sa
            SET     sa.wCreditAmt = rt.wCreditAmt ,			--信貸額
                    sa.wCreditCapitalAmt = rt.wCreditCapitalAmt ,	--可簽額
                    sa.wCreditAmtYellow = rt.wCreditAmtYellow ,     --營運額
                    sa.wCreditAmtForeign = rt.wCreditAmtForeign ,	--海外額
                    sa.wLastYearMthCredit = rt.wLastYearMthCredit , --上月批額
                    sa.wLast2YearMthCredit = rt.wLast2YearMthCredit , --上兩月批額
                    sa.wLast3YearMthCredit = rt.wLast3YearMthCredit , --上三月批額
				sa.wLast60daysCreditDiff = rt.wLast60daysCredit , --60天批額
                    sa.wIsCredit = IIF(rt.wCreditAmt > 0
                    OR rt.wCreditCapitalAmt > 0
                    OR rt.wCapitalAmt > 0
                    OR rt.wMasterCasinoCreditAmt > 0, 'Y', 'N'),
				sa.wCapitalAmt = rt.wCapitalAmt,
				sa.wMasterCasinoCreditAmt = rt.wMasterCasinoCreditAmt
            FROM    #sTmpAgentListAmt sa
                    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

    --轉碼數和轉碼倍數   轉碼倍數 = 轉碼數/批額數
    ;
        WITH    cteLastThreeYearMth
                  AS ( --最近三個月, CurMth-3,CurMth-2,CurMth-1
                       SELECT   
						  --MAX(IIF(RowNum = 3, tlty.wStartDate, '')) AS wLast3YearMthStartDate,
						  --MAX(IIF(RowNum = 3, tlty.wEndDate, '')) AS wLast3YearMthEndDate,
						  --MAX(IIF(RowNum = 2, tlty.wStartDate, '')) AS wLast2YearMthStartDate,
						  --MAX(IIF(RowNum = 2, tlty.wEndDate, '')) AS wLast2YearMthEndDate,
						  --MAX(IIF(RowNum = 1, tlty.wStartDate, '')) AS wLastYearMthStartDate,
						  --MAX(IIF(RowNum = 1, tlty.wEndDate, '')) AS wLastYearMthEndDate,
						  --MAX(IIF(RowNum = 3, tlty.wStartDateTime, '')) AS wLast3YearMthStartDateTime,
						  --MAX(IIF(RowNum = 3, tlty.wEndDateTime, '')) AS wLast3YearMthEndDateTime,
						  --MAX(IIF(RowNum = 2, tlty.wStartDateTime, '')) AS wLast2YearMthStartDateTime,
						  --MAX(IIF(RowNum = 2, tlty.wEndDateTime, '')) AS wLast2YearMthEndDateTime,
						  --MAX(IIF(RowNum = 1, tlty.wStartDateTime, '')) AS wLastYearMthStartDateTime,
						  --MAX(IIF(RowNum = 1, tlty.wEndDateTime, '')) AS wLastYearMthEndDateTime,

						  MAX(IIF(RowNum = 3, tlty.wYearMth, '')) AS wLast3YearMth,
						  MAX(IIF(RowNum = 2, tlty.wYearMth, '')) AS wLast2YearMth,
						  MAX(IIF(RowNum = 1, tlty.wYearMth, '')) AS wLastYearMth
                       FROM     #sTmpLastThreeYearMth tlty
                       WHERE    tlty.RowNum BETWEEN 1 AND 3
                     ),
                cteData
                  AS ( SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wLast12YearMthRollingHKD ,
                                ISNULL(SUM(IIF(SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth, otds.wMutiplyPercentage
                                           / 100 * otds.wRolling * tcr.wFxRate, 0)),
                                       0) AS wRollingHKD ,
                                ISNULL(SUM(IIF(SUBSTRING(otds.wPeriodCodeIn, 4, 6) = cltym.wLastYearMth, otds.wMutiplyPercentage
                                           / 100 * otds.wRolling * tcr.wFxRate, 0)),
                                       0) AS wLastYearMthRollingHKD ,
                                ISNULL(SUM(IIF(SUBSTRING(otds.wPeriodCodeIn, 4, 6) = cltym.wLast2YearMth, otds.wMutiplyPercentage
                                           / 100 * otds.wRolling * tcr.wFxRate, 0)),
                                       0) AS wLast2YearMthRollingHKD ,
                                ISNULL(SUM(IIF(SUBSTRING(otds.wPeriodCodeIn, 4, 6) = cltym.wLast3YearMth, otds.wMutiplyPercentage
                                           / 100 * otds.wRolling * tcr.wFxRate, 0)),
                                       0) AS wLast3YearMthRollingHKD ,
                                ISNULL(SUM(IIF(otds.wDate BETWEEN @sLast30DaysDateTime
                                                          AND @sCurDateTime, otds.wMutiplyPercentage
                                           / 100 * otds.wRolling * tcr.wFxRate, 0)),
                                       0) AS wLast30DaysRollingHKD
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                INNER JOIN cteLastThreeYearMth cltym ON 1 = 1
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) >= @sLast12YearMth
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) <= @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD), 0) AS wLast12YearMthRollingHKD ,
                                ISNULL(SUM(IIF(mabrd.wYearMth = @sCurYearMth, mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD, 0)), 0) AS wRollingHKD ,
                                ISNULL(SUM(IIF(mabrd.wYearMth = cltym.wLastYearMth, mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD, 0)), 0) AS wLastYearMthRollingHKD ,
                                ISNULL(SUM(IIF(mabrd.wYearMth = cltym.wLast2YearMth, mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD, 0)), 0) AS wLast2YearMthRollingHKD ,
                                ISNULL(SUM(IIF(mabrd.wYearMth = cltym.wLast3YearMth, mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD, 0)), 0) AS wLast3YearMthRollingHKD ,
                                0 AS wLast30DaysRollingHKD
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                INNER JOIN cteLastThreeYearMth cltym ON 1 = 1
                       WHERE    mabrd.wYearMth >= @sLast12YearMth
                                AND mabrd.wYearMth <= @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tl.wLvlAgentCodeIn ,
                                0 AS wLast12YearMthRollingHKD ,
                                0 AS wRollingHKD ,
                                0 AS wLastYearMthRollingHKD ,
                                0 AS wLast2YearMthRollingHKD ,
                                0 AS wLast3YearMthRollingHKD ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD), 0) AS wLast30DaysRollingHKD
                       FROM     dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    wDate BETWEEN @sLast30DaysDateTime
                                      AND     @sCurDateTime
                       GROUP BY tl.wLvlAgentCodeIn
                     ),
                cteAgentData
                  AS ( SELECT   cd.wLvlAgentCodeIn ,
                                ISNULL(SUM(cd.wLast12YearMthRollingHKD), 0) AS wLast12YearMthRollingHKD ,
                                ISNULL(SUM(cd.wRollingHKD), 0) AS wRollingHKD ,
                                ISNULL(SUM(cd.wLastYearMthRollingHKD), 0) AS wLastYearMthRollingHKD ,
                                ISNULL(SUM(cd.wLast2YearMthRollingHKD), 0) AS wLast2YearMthRollingHKD ,
                                ISNULL(SUM(cd.wLast3YearMthRollingHKD), 0) AS wLast3YearMthRollingHKD ,
                                ISNULL(SUM(cd.wLast30DaysRollingHKD), 0) AS wLast30DaysRollingHKD
                       FROM     cteData cd
                       GROUP BY cd.wLvlAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0) ,
                    tala.wLast12YearMthRollingHKD = ad.wLast12YearMthRollingHKD ,
                    tala.wLastYearMthRollingHKD = ISNULL(ad.wLastYearMthRollingHKD,
                                                         0) ,
                    tala.wLast2YearMthRollingHKD = ISNULL(ad.wLast2YearMthRollingHKD,
                                                          0) ,
                    tala.wLast3YearMthRollingHKD = ISNULL(ad.wLast3YearMthRollingHKD,
                                                          0) ,
                    tala.wLast30DaysRollingHKD = ISNULL(ad.wLast30DaysRollingHKD,
                                                        0) ,
                    tala.wRollingRatio = IIF(ISNULL(wCreditAmt
                                                    + wCreditCapitalAmt
                                                    + wCapitalAmt
                                                    + wMasterCasinoCreditAmt, 0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                    / ( wCreditAmt + wCreditCapitalAmt + wCapitalAmt
                        + wMasterCasinoCreditAmt )) ,
                    tala.wLastYearMthRollingRatio = IIF(ISNULL(wLastYearMthCredit,
                                                              0) = 0, 0, ISNULL(ad.wLastYearMthRollingHKD,
                                                              0)
                    / wLastYearMthCredit) ,
                    tala.wLast2YearMthRollingRatio = IIF(ISNULL(wLast2YearMthCredit,
                                                              0) = 0, 0, ISNULL(ad.wLast2YearMthRollingHKD,
                                                              0)
                    / wLast2YearMthCredit) ,
                    tala.wLast3YearMthRollingRatio = IIF(ISNULL(wLast2YearMthCredit,
                                                              0) = 0, 0, ISNULL(ad.wLast3YearMthRollingHKD,
                                                              0)
                    / wLast2YearMthCredit)
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn;

	   --判斷Agent是否接觸過
	   --;
    --    WITH    cteAgentContact
    --              AS ( SELECT   ac.wAgentCodeIn ,
    --                            MAX(IIF(ac.wContactDateTime BETWEEN @sLast12MonthStartDateTime
    --                                                        AND
    --                                                          @sLast12MonthEndDateTime, 'Y', 'N')) AS wIsLast12MthsContact , --十二個月前約見
    --                            MAX(IIF(ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
    --                                                        AND
    --                                                          @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContact , --今個月約見
    --                            MAX(IIF(ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContact --之前約見
    --                   FROM     dbo.eAgentContact ac
    --                            INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
    --                                                         AND ac.wContactMethod IN ('MEETING', 'DINNER', 'ENTERTAIN', 'ENTRY')
    --                                                          AND ac.wStatus = 'A'

															  
    --                   GROUP BY ac.wAgentCodeIn
    --                   UNION ALL
    --                   SELECT   ac.wAgentCodeIn ,
    --                            MAX(IIF(ac.wContactDateTime BETWEEN @sLast12MonthStartDateTime
    --                                                        AND
    --                                                          @sLast12MonthEndDateTime, 'Y', 'N')) AS wIsLast12MthsContact , --十二個月前約見
    --                            MAX(IIF(ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
    --                                                        AND
    --                                                          @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContact , --今個月約見
    --                            MAX(IIF(ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContact --之前約見
    --                   FROM     arch.vwAgentContact ac
    --                            INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
    --                   WHERE    @sUseArch = 'Y'
    --                            AND ac.wContactMethod IN ('MEETING', 'DINNER', 'ENTERTAIN', 'ENTRY')
    --                            AND ac.wStatus = 'A'
    --                   GROUP BY ac.wAgentCodeIn
    --                 )
    --        UPDATE  tala
    --        SET     tala.wIsLast12MthsContact = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsLast12MthsContact) ,
    --                tala.wIsCurMthsContact = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsCurMthsContact) ,
    --                tala.wIsLastContact = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsLastContact)
    --        FROM    #sTmpAgentListAmt tala
    --                LEFT JOIN cteAgentContact cac ON tala.wAgentCodeIn = cac.wAgentCodeIn;


	   /****************/
	   /* Return value */
	   /****************/
	   --約會統計(完成與未完成) OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326   
	   --有轉碼超過12個月從沒約見/當月有約見
	   --批額500以上12月內或從沒約見/當月有約見
	   --連續二個月轉碼下跌沒約見/當月有約見
	   --新批額後三個月從未達5倍沒約見/當月有約見
	   --批額戶口連續三個月不達5倍沒約見/當月有約見
	   --批額戶口30天無轉碼沒約見/當月有約見
	   --60天內新增批額及佣金條件反映業績下跌或不轉碼下跌或不轉碼下跌或不轉碼沒約見/當月有約見
	   ;
        INSERT  INTO #sRtnTable
                ( wGroupType ,
                  wFirstGroupCode ,
                  wFirstGroupName ,
                  wSecondGroupCode ,
                  wSecondGroupName ,
                  wSeqNo ,
                  wGroupAgentCnt ,
                  wGroupOtherCnt ,
                  wGroupAmtHKD ,
                  wGroupOtherAmtHKD ,
                  wGroupAgentList ,
                  wGroupOtherAgentList
	           )
    --          SELECT						-- OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326					
				--		'Dating' ,
    --                    'MeetingTotalCount' ,
    --                    N'約會統計' ,
    --                    'Y' ,
    --                    N'完成' ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    '' ,
    --                    ''
				--UNION ALL
    --            SELECT  'Dating' ,				-- OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326
    --                    'MeetingTotalCount' ,
    --                    N'約會統計' ,
    --                    'N' ,
    --                    N'未完成' ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    '' ,
    --                    ''		
				--UNION ALL
                SELECT  'Dating' ,
                        'Rolling12Mths' ,
                        N'有轉碼超過12個月從沒約見' ,
                        'Y' ,
                        N'有約見' ,
                        1 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'Rolling12Mths' ,
                        N'有轉碼超過12個月從沒約見' ,
                        'N' ,
                        N'從沒約見' ,
                        1 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'Credit500M' ,
                        N'批額500以上12個月內或從沒約見' ,
                        'Y' ,
                        N'有約見' ,
                        2 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'Credit500M' ,
                        N'批額500以上12個月內或從沒約見' ,
                        'N' ,
                        N'從沒約見' ,
                        2 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'FallRolling3Mths' ,
                        N'連續二個月轉碼下跌約見' ,
                        'Y' ,
                        N'有約見' ,
                        3 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'FallRolling3Mths' ,
                        N'連續二個月轉碼下跌約見' ,
                        'N' ,
                        N'從沒約見' ,
                        3 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'NewCredit3MthsLt5' ,
                        N'新批額後三個月從未達5倍約見' ,
                        'Y' ,
                        N'有約見' ,
                        4 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'NewCredit3MthsLt5' ,
                        N'新批額後三個月從未達5倍約見' ,
                        'N' ,
                        N'從沒約見' ,
                        4 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'Credit3MthsLt5' ,
                        N'批額戶口連續三個月不達5倍約見' ,
                        'Y' ,
                        N'有約見' ,
                        5 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'Credit3MthsLt5' ,
                        N'批額戶口連續三個月不達5倍約見' ,
                        'N' ,
                        N'從沒約見' ,
                        5 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'Credit60DaysNoRolling' ,
                        N'批額戶口30天無轉碼約見' ,
                        'Y' ,
                        N'有約見' ,
                        6 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'Credit60DaysNoRolling' ,
                        N'批額戶口30天無轉碼約見' ,
                        'N' ,
                        N'從沒約見' ,
                        6 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'CurMthNewCreditNComms' ,
                        N'60天內新增批額及佣金條件反映業績下跌或不轉碼下跌或不轉碼' ,
                        'Y' ,
                        N'有約見' ,
                        7 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dating' ,
                        'CurMthNewCreditNComms' ,
                        N'60天內新增批額及佣金條件反映業績下跌或不轉碼下跌或不轉碼' ,
                        'N' ,
                        N'從沒約見' ,
                        7 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        '';

		----- OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326  begin--------------------
		--;WITH cteComMeeting AS 
		--(
		--	--SELECT COUNT(0) AS wCompTotalCount,'MeetingTotalCount' AS wGroupCode
		--	SELECT ctp.wAgentCodeIn
		--	FROM CRM.dbo.eContactTranParticipant  AS ctp
		--	INNER JOIN CRM.dbo.eContactTran AS ct ON ctp.wContactTranRid =  ct.RowID
		--	INNER JOIN #sTmpGrpLevelList AS GrpLst ON ctp.wAgentCodeIn = GrpLst.wAgentCodeIn
		--	WHERE ctp.wStatus = 'A' AND ct.wContactStatus = 'FINISHED' AND dbo.fnSearchStrIsExit('01,03,06,07,08',ct.wCategoryCd,',') > 0 
		--				AND (CAST(YEAR(ct.wDateFrom) AS VARCHAR(4)) +  RIGHT(100000 + CAST(MONTH(ct.wDateFrom) AS VARCHAR(2)),2) <= @pYearMth
		--						AND CAST(YEAR(ct.wDateTo) AS VARCHAR(4)) +  RIGHT(100000 + CAST(MONTH(ct.wDateTo) AS VARCHAR(2)),2) >= @pYearMth)
		--	GROUP BY ctp.wAgentCodeIn
		--),
		--cteComMeetingTotalCount AS (
		--	SELECT COUNT(0) AS wCompTotalCount,'MeetingTotalCount' AS wGroupCode
		--	FROM cteComMeeting
		--),
		--cteUnComMeeting AS (
		--	--SELECT COUNT(0) AS wUnCompTotalCount,'MeetingTotalCount' AS wGroupCode
		--	SELECT ctp.wAgentCodeIn
		--	FROM CRM.dbo.eContactTranParticipant  AS ctp
		--	INNER JOIN CRM.dbo.eContactTran AS ct ON ctp.wContactTranRid =  ct.RowID
		--	INNER JOIN #sTmpGrpLevelList AS GrpLst ON ctp.wAgentCodeIn = GrpLst.wAgentCodeIn
		--	WHERE ctp.wStatus = 'A' AND ct.wContactStatus IN ('INPROGRESS','PENDING') and dbo.fnSearchStrIsExit('01,03,06,07,08',ct.wCategoryCd,',') > 0 --AND ct.wCategoryCd IN ('04','05')			
		--			AND (CAST(YEAR(ct.wDateFrom) AS VARCHAR(4)) +  RIGHT(100000 + CAST(MONTH(ct.wDateFrom) AS VARCHAR(2)),2) <= @pYearMth
		--				AND CAST(YEAR(ct.wDateTo) AS VARCHAR(4)) +  RIGHT(100000 + CAST(MONTH(ct.wDateTo) AS VARCHAR(2)),2) >= @pYearMth)
		--	GROUP BY ctp.wAgentCodeIn
		--),
		--cteUnComMeetingTotalCount AS (
		--	SELECT COUNT(0) AS wUnCompTotalCount,'MeetingTotalCount' AS wGroupCode
		--	FROM cteUnComMeeting
		--)
		--UPDATE  rt
		--SET     rt.wGroupAgentCnt = CASE WHEN wSecondGroupCode = 'Y' THEN ISNULL(cmt.wCompTotalCount,0) ELSE ISNULL(ucmt.wUnCompTotalCount,0) END
		--FROM    #sRtnTable rt
		--		LEFT JOIN cteComMeetingTotalCount cmt ON rt.wFirstGroupCode = cmt.wGroupCode
		--		LEFT JOIN cteUnComMeetingTotalCount ucmt ON ucmt.wGroupCode = rt.wFirstGroupCode
		--WHERE   rt.wFirstGroupCode = 'MeetingTotalCount';

		----- OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326  end--------------------


	   --轉碼超過12個月從沒約見(有約見/從沒約見)
	   ;
        WITH    cteData
                  AS ( SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'
			   OR sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
				   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wLast12YearMthRollingHKD > 0
				   GROUP BY tala.wAgentCodeIn
                       HAVING MAX(IIF((sact.wNumOfMth > 0) AND (sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'
				   OR sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) = 'N'
                     ),
                cteResult
                  AS ( SELECT   cd.wSecondGroupCode ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                        FROM    cteData ccd
                                        WHERE   ccd.wSecondGroupCode = cd.wSecondGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList
                       FROM     cteData cd
                       GROUP BY cd.wSecondGroupCode
                     )
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( cr.wSecondGroupCode = rt.wSecondGroupCode )
            WHERE   rt.wFirstGroupCode = 'Rolling12Mths';

	   --批額500以上 12月內或從沒約見
	   ;
        WITH    cteData
                  AS ( SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'
			   OR sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
						  LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wIsCredit = 'Y'
                                AND ISNULL(wLastYearMthCredit, 0) >= 5000000
                                AND tala.wIsLast12MthsContact = 'N'
				    GROUP BY tala.wAgentCodeIn
				    HAVING MAX(IIF((sact.wNumOfMth > 0) AND (sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'
				    OR sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) = 'N'
                     ),
                cteResult
                  AS ( SELECT   cd.wSecondGroupCode ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                        FROM    cteData ccd
                                        WHERE   ccd.wSecondGroupCode = cd.wSecondGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList
                       FROM     cteData cd
                       GROUP BY cd.wSecondGroupCode
                     )
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( cr.wSecondGroupCode = rt.wSecondGroupCode )
            WHERE   rt.wFirstGroupCode = 'Credit500M';

	   --連續二個月轉碼下跌約見
	   ;
        WITH    cteData
                  AS ( SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'
			   OR sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
				   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wLast2YearMthRollingHKD > tala.wLastYearMthRollingHKD
                                AND tala.wLast3YearMthRollingHKD > tala.wLast2YearMthRollingHKD
				    GROUP BY tala.wAgentCodeIn
                     ),
                cteResult
                  AS ( SELECT   cd.wSecondGroupCode ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                        FROM    cteData ccd
                                        WHERE   ccd.wSecondGroupCode = cd.wSecondGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList
                       FROM     cteData cd
                       GROUP BY cd.wSecondGroupCode
                     )
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( cr.wSecondGroupCode = rt.wSecondGroupCode )
            WHERE   rt.wFirstGroupCode = 'FallRolling3Mths';

	   --新批額後三個月從未達5倍約見
	   ;
	   --批額戶口連續三個月不達5倍約見
	   ;
        WITH    cteNewCreditTran
                  AS ( --新批額戶口
                       SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCreateDate ) AS RN ,
                                ect.wAgentCodeIn ,
                                ect.wCreditAmtDiff
                       FROM     dbo.eCreditTran ect
                       WHERE    ect.wStatus = 'A'
                     ),
                cteData
                  AS ( SELECT DISTINCT
                                tala.wAgentCodeIn ,
                                CASE WHEN cnct.wAgentCodeIn IS NOT NULL
                                     THEN 'NewCredit3MthsLt5'
                                     ELSE 'Credit3MthsLt5'
                                END AS wFirstGroupCode , -- 是否新批額
                                MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'
						  OR sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode
                       FROM     #sTmpAgentListAmt tala
                                LEFT JOIN cteNewCreditTran cnct ON ( tala.wAgentCodeIn = cnct.wAgentCodeIn
                                                              AND cnct.RN = 1
                                                              AND cnct.wCreditAmtDiff > 0
                                                              )
				   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wIsCredit = 'Y'
                                AND tala.wLastYearMthRollingRatio < 5
                                AND tala.wLast2YearMthRollingRatio < 5
                                AND tala.wLast3YearMthRollingRatio < 5
				   GROUP BY CASE WHEN cnct.wAgentCodeIn IS NOT NULL THEN 'NewCredit3MthsLt5'
						  ELSE 'Credit3MthsLt5'
						  END,
						  tala.wAgentCodeIn
                     ),
                cteResult
                  AS ( SELECT   cd.wFirstGroupCode ,
                                cd.wSecondGroupCode ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                        FROM    cteData ccd
                                        WHERE   ccd.wFirstGroupCode = cd.wFirstGroupCode
                                                AND ccd.wSecondGroupCode = cd.wSecondGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList
                       FROM     cteData cd
                       GROUP BY cd.wFirstGroupCode ,
                                cd.wSecondGroupCode
                     )
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( cr.wFirstGroupCode = rt.wFirstGroupCode
                                                 AND cr.wSecondGroupCode = rt.wSecondGroupCode
                                               );

	   --批額戶口30天無轉碼約見
	   ;
        WITH    cteData
                  AS ( --30天無轉碼
                       SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'
				   OR sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
				   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wIsCredit = 'Y'
                                AND ISNULL(tala.wLast30DaysRollingHKD, 0) = 0
				   GROUP BY tala.wAgentCodeIn
                     ),
                cteResult
                  AS ( SELECT   cd.wSecondGroupCode ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                        FROM    cteData ccd
                                        WHERE   ccd.wSecondGroupCode = cd.wSecondGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList
                       FROM     cteData cd
                       GROUP BY cd.wSecondGroupCode
                     )
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( cr.wSecondGroupCode = rt.wSecondGroupCode )
            WHERE   rt.wFirstGroupCode = 'Credit60DaysNoRolling';

	   --60天內新增批額及佣金條件反映業績下跌或不轉碼下跌或不轉碼
	   ;
        WITH    cteBetterCommision
                  AS ( -- 給予更好佣金條件
                       SELECT DISTINCT
                                eacc.wAgentCodeIn
                       FROM     dbo.eAgentCommissionCondition eacc
                       WHERE    eacc.wCrtDt BETWEEN @sLast60DaysDateTime AND @sCurDateTime
				   --eacc.wPeriod = @sCurYearMth
                     ),
                cteData
                  AS (--(當月新增(加額)批額 OR 給予更好佣金條件) AND (戶口 轉碼下跌(和上月比) &  OR 無轉碼)
                       SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'
				   OR sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
                                LEFT JOIN cteBetterCommision cbc ON ( cbc.wAgentCodeIn = tala.wAgentCodeIn )
						  LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wIsCredit = 'Y'
                                AND (tala.wLast60daysCreditDiff > 0 --60天新增批額
                                      OR cbc.wAgentCodeIn IS NOT NULL -- 給予更好佣金條件
                                    )
                                AND ( tala.wLast2YearMthRollingHKD > tala.wLastYearMthRollingHKD
							   OR tala.wLastYearMthRollingHKD = 0
                                    )
				    GROUP BY tala.wAgentCodeIn
                     ),
                cteResult
                  AS ( SELECT   cd.wSecondGroupCode ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                        FROM    cteData ccd
                                        WHERE   ccd.wSecondGroupCode = cd.wSecondGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList
                       FROM     cteData cd
                       GROUP BY cd.wSecondGroupCode
                     )
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( cr.wSecondGroupCode = rt.wSecondGroupCode )
            WHERE   rt.wFirstGroupCode = 'CurMthNewCreditNComms';

        SELECT  wGroupType ,
                wFirstGroupCode ,
                wFirstGroupName ,
                wSecondGroupCode ,
                wSecondGroupName ,
                wSeqNo ,
                wGroupAgentCnt AS wGroupAgentCnt ,
                wGroupOtherCnt ,
                wGroupAmtHKD ,
                wGroupOtherAmtHKD ,
                wGroupAgentList ,
                wGroupOtherAgentList
        FROM    #sRtnTable
        ORDER BY wSeqNo;

        IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
            DROP TABLE #sTmpAgentList;
        IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
            DROP TABLE #sTmpGrpLevelList;
        IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
            DROP TABLE #sRtnTable;
        IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
            DROP TABLE #sTmpCurrRate;
        IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
            DROP TABLE #sTmpAgentListAmt;   
        IF OBJECT_ID('tempdb..#sTmpLastThreeYearMth') IS NOT NULL
            DROP TABLE #sTmpLastThreeYearMth;   
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;   
		  
    END;









GO
