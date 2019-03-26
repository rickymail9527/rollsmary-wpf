SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Manage_Dinner]
    (
      --EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_Dinner] 10000000010060, 201510, '', 'LEADER', 0
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pRole VARCHAR(30), -- 身份
	 @pTeamRID BIGINT
    )
AS
--DECLARE @pUsrRid BIGINT = 0,
--	   @pYearMth VARCHAR(6) = '201801',
--	   @pLineGrp NVARCHAR(10) = '',
--	   @pRole VARCHAR(30) = 'LEADER', -- 身份
--	   @pTeamRID BIGINT = 0
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sCurMonthStartDate DATE ,
            @sCurMonthEndDate DATE ,
            @sUseArch VARCHAR(1) ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sLast6YearMth VARCHAR(6) ,
			@sLast6YearMthStartDate DATE,
			@sLast6YearMthEndDate DATE,
            @sLast3MonthStartDateTime DATETIME2(7) ,
            @sLast60DaysDateTime DATETIME2(7) ,
            @sCnt INT ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';
	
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

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
        SELECT  @sCurYearMth = wCurYearMth ,
                @sCurDateTime = wCurDateTime ,
                @sCurMonthStartDate = wCurMonthStartDate ,
                @sCurMonthEndDate = wCurMonthEndDate ,
                @sCurMonthStartDateTime = wCurMonthStartDateTime ,
                @sCurMonthEndDateTime = wCurMonthEndDateTime ,
                @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth);

        SET @sLast6YearMth = FORMAT(DATEADD(MONTH, -6,
                                            DATEFROMPARTS(LEFT(@sCurYearMth, 4),
                                                          RIGHT(@sCurYearMth,
                                                              2), 1)),
                                    'yyyyMM');

		SELECT  @sLast6YearMthStartDate = wCurMonthStartDateTime ,
                @sLast6YearMthEndDate = wCurMonthEndDateTime
        FROM    [dbo].[fnGetMD_MthPeriod](@sLast6YearMth);

        SET @sLast3MonthStartDateTime = DATEADD(MONTH, -3,
                                                @sCurMonthStartDateTime);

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
              [wRole] VARCHAR(10) ,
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
              wSixMthW10MRolling VARCHAR(1) , --6個月內每個月轉碼過億
              wLastYearMthRollingHKD NUMERIC(18, 4) ,--上個月轉碼
              wLast2YearMthRollingHKD NUMERIC(18, 4) ,--上兩個轉碼
              wLast3YearMthRollingHKD NUMERIC(18, 4) ,--上三個轉碼
              wLastYearMthWinLossHKD NUMERIC(18, 4) , --上個月殺數
              wLast2YearMthWinLossHKD NUMERIC(18, 4) ,--上兩個月殺數
              wLast3YearMthWinLossHKD NUMERIC(18, 4) ,--上三個月殺數		    
              wCreditAmt NUMERIC(18, 4) ,  --批額戶口
              wCreditCapitalAmt NUMERIC(18, 4) ,	--U可簽額
              wCreditAmtYellow NUMERIC(18, 4) ,	--營運
              wCreditAmtForeign NUMERIC(18, 4) ,	--海外
              wRollingRatio NUMERIC(18, 4) ,--轉碼倍數
              wLineGroup NVARCHAR(10) , --線組
              wIsOverdue VARCHAR(1) , --是否過期
              wDayPassed INT ,  --過期天數
              wIsPlaceIn VARCHAR(1) ,--Y表示已入場，N表示未入場
              wIsCredit VARCHAR(1) ,--Y表示批額戶口，N表示不是批額戶口
              wIsLast3MthsContact VARCHAR(1) , --Y表示已經接觸,N表示沒接觸過
              wIsCurMthsContact VARCHAR(1) , --Y表示已經接觸,N表示沒接觸過
              wIsLastContact VARCHAR(1) , --Y表示已經接觸,N表示沒接觸過
              wCapitalAmt NUMERIC(18, 4),
		    wLast4YearMthRollingHKD NUMERIC(18, 4) ,--上四個轉碼
		    wLast4YearMthWinLossHKD NUMERIC(18, 4),  --上四個月殺數	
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

	   --之前六個月
	   ;
        CREATE TABLE #sTmpLastSixYearMth
            (
              RowNum INT ,
              wYearMth VARCHAR(6),
			  wStartDate DATE,
              wEndDate DATE,
			  wStartDateTime DATETIME2,
			  wEndDateTime DATETIME2
            );

	   --所有戶口
	   ;
	   CREATE TABLE #sTmpAllMDAgent (
		  wAgentCodeIn	VARCHAR(14)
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

	   --最近前六個月
	   ;
        --SET @sCnt = 0;
        --WHILE @sCnt < 7
        --    BEGIN
        --        INSERT  INTO #sTmpLastSixYearMth
        --                ( RowNum ,
        --                  wYearMth,
						  --wStartDate,
        --        		  wEndDate,
        --        		  wStartDateTime,
        --        		  wEndDateTime 
        --                )
        --                SELECT  @sCnt ,
        --                        wCurYearMth,
						  --wCurMonthStartDate,
						  --wCurMonthEndDate,
						  --wCurMonthStartDateTime,
						  --wCurMonthEndDateTime
				    --FROM    [dbo].[fnGetMD_MthPeriod](FORMAT(DATEADD(MONTH, -@sCnt,
								--				   DATEFROMPARTS(LEFT(@sCurYearMth,
								--							   4),
								--							  RIGHT(@sCurYearMth,
								--							   2), 1)),
        --                               'yyyyMM'));
        --        SET @sCnt = @sCnt + 1;
        --    END;

	   INSERT INTO #sTmpLastSixYearMth
	   	   ( RowNum,
	   		wYearMth,
	   		wStartDate,
	   		wEndDate,
	   		wStartDateTime,
	   		wEndDateTime )
	   SELECT ssp.RowNum,
			ssp.wYear + ssp.wMonth,
			ssp.wStartDate,
			ssp.wEndDate,
			ssp.wStartDateTime,
			ssp.wEndDateTime 
	   FROM #sSettlePeriod AS ssp
	   WHERE ssp.RowNum <= 6;

	   --SELECT * FROM #sTmpLastSixYearMth;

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
                  wSixMthW10MRolling ,
                  wLastYearMthRollingHKD ,
                  wLast2YearMthRollingHKD ,
                  wLast3YearMthRollingHKD ,
                  wLastYearMthWinLossHKD ,
                  wLast2YearMthWinLossHKD ,
                  wLast3YearMthWinLossHKD ,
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
                  wIsLast3MthsContact ,
                  wIsCurMthsContact ,
                  wIsLastContact ,
                  wCapitalAmt,
			   wLast4YearMthRollingHKD,
			   wLast4YearMthWinLossHKD,
			   wMasterCasinoCreditAmt
                )
                SELECT  sa.wAgentCodeIn ,
                        0 ,
                        '' ,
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
                                ect.wStatus ,
                                ect.wCurrCode ,
                                ect.wCreateDate ,
                                ect.wCapitalAmt,
						  ect.wUpdDt,
						  ect.wMasterCasinoCreditAmt
                       FROM     dbo.eCreditTran AS ect WITH ( NOLOCK )
                       WHERE    ect.wCreateDate < @sCurMonthEndDate
                       UNION ALL
                       SELECT   vct.RowID ,
                                vct.wAgentCodeIn ,
                                vct.wCreditAmt ,
                                vct.wCreditCapitalAmt ,
                                vct.wCreditAmtYellow ,
                                vct.wCreditAmtForeign ,
                                vct.wStatus ,
                                vct.wCurrCode ,
                                vct.wCreateDate ,
                                vct.wCapitalAmt,
						  vct.wUpdDt,
						  vct.wMasterCasinoCreditAmt
                       FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                       WHERE    vct.wCreateDate < @sCurMonthEndDate
                     ),
                cteAllCreditTran
                  AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn,
                                                    wCurrCode ORDER BY ect.wCreateDate DESC, ect.wUpdDt DESC ) RN ,
                                ect.RowID ,
                                ect.wAgentCodeIn ,
                                ect.wCreditAmt ,
                                ect.wCreditCapitalAmt ,
                                ect.wCreditAmtYellow ,
                                ect.wCreditAmtForeign ,
                                ect.wStatus ,
                                ect.wCurrCode ,
                                ect.wCapitalAmt,
						  ect.wMasterCasinoCreditAmt
                       FROM     cteAllCreditTranSource ect
                     ),
                cteAgentCredit
                  AS ( --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
                       SELECT   a.wAgentCodeIn ,
                                wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0)
                                                 * ISNULL(mcp.wFxRate, 1)) ,
                                wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt,
                                                              0)
                                                        * ISNULL(mcp.wFxRate,
                                                              1)) ,
                                wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow,
                                                              0)
                                                       * ISNULL(mcp.wFxRate, 1)) ,
                                wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign,
                                                              0)
                                                        * ISNULL(mcp.wFxRate,
                                                              1)) ,
                                wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0)
                                                  * ISNULL(mcp.wFxRate, 1)),
						  wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0)
                                                  * ISNULL(mcp.wFxRate, 1))
                       FROM     #sTmpAgentListAmt a
                                LEFT JOIN cteAllCreditTran ct WITH ( NOLOCK ) ON a.wAgentCodeIn = ct.wAgentCodeIn
                                                              AND RN = 1
                                LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
                       GROUP BY a.wAgentCodeIn
                     ),
                cteCreditRtn
                  AS ( SELECT   wAgentCodeIn ,
                                wType ,
                                wAmount
                       FROM     cteAgentCredit UNPIVOT( wAmount FOR wType IN ( [wCreditAmt],
                                                              [wCreditCapitalAmt],
                                                              [wCreditAmtYellow],
                                                              [wCreditAmtForeign],
                                                              [wCapitalAmt],
												  [wMasterCasinoCreditAmt] ) ) pv
                     ),
                cteAgentSum
                  AS ( SELECT   rt.wAgentCodeIn ,
                                wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt'
                                                      THEN rt.wAmount
                                                      ELSE 0
                                                 END) ,			--信貸額
                                wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt'
                                                             THEN rt.wAmount
                                                             ELSE 0
                                                        END) ,	--可簽額
                                wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow'
                                                            THEN rt.wAmount
                                                            ELSE 0
                                                       END) ,     --營運額
                                wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign'
                                                             THEN rt.wAmount
                                                             ELSE 0
                                                        END) ,	--海外額	
                                wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt'
                                                       THEN rt.wAmount
                                                       ELSE 0
                                                  END),	     --股本
						  wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt'
                                                       THEN rt.wAmount
                                                       ELSE 0
                                                  END)
                       FROM     cteCreditRtn rt
                       GROUP BY rt.wAgentCodeIn
                     )
            UPDATE  sa
            SET     sa.wCreditAmt = rt.wCreditAmt ,			--信貸額
                    sa.wCreditCapitalAmt = rt.wCreditCapitalAmt ,	--可簽額
                    sa.wCreditAmtYellow = rt.wCreditAmtYellow ,     --營運額
                    sa.wCreditAmtForeign = rt.wCreditAmtForeign ,	--海外額	
                    sa.wIsCredit = IIF(rt.wCreditAmt > 0
                    OR rt.wCreditCapitalAmt > 0
                    OR rt.wCapitalAmt > 0
                    OR rt.wMasterCasinoCreditAmt > 0, 'Y', 'N') ,
                    sa.wCapitalAmt = rt.wCapitalAmt,
				sa.wMasterCasinoCreditAmt = rt.wMasterCasinoCreditAmt
            FROM    #sTmpAgentListAmt sa
                    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;     

	--轉碼數和轉碼倍數   轉碼倍數 = 轉碼數/批額數
	;
        WITH    
		cteRollingData
                  AS ( SELECT   tl.wLvlAgentCodeIn ,
                                tlsym.wYearMth ,
                                ISNULL(SUM(CASE WHEN SUBSTRING(otds.wPeriodCodeIn, 4, 6) = tlsym.wYearMth THEN otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate ELSE 0 END), 0) AS wRollingHKD ,
                                0 AS wWinLossHKD
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                INNER JOIN #sTmpLastSixYearMth tlsym ON 1 = 1
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) >= @sLast6YearMth
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) <= @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn ,
                                tlsym.wYearMth
                       UNION ALL
                       SELECT   tl.wLvlAgentCodeIn ,
                                tlsym.wYearMth ,
                                ISNULL(SUM(CASE WHEN mabrd.wYearMth = tlsym.wYearMth THEN mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD ELSE 0 END), 0) AS wRollingHKD ,
                                ISNULL(SUM(CASE WHEN mabrd.wYearMth = tlsym.wYearMth THEN mabrd.wWinLossAPlayHKD
                                           + mabrd.wWinLossBPlayHKD
                                           + mabrd.wWinLossForeignHKD ELSE 0 END), 0) AS wWinLossHKD
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                INNER JOIN #sTmpLastSixYearMth tlsym ON 1 = 1
                       WHERE    mabrd.wYearMth >= @sLast6YearMth
                                AND mabrd.wYearMth <= @sCurYearMth

                       GROUP BY tl.wLvlAgentCodeIn ,
                                tlsym.wYearMth
                     ),
                cteAgentData
                  AS ( SELECT   cd.wLvlAgentCodeIn ,
                                cd.wYearMth ,
                                ISNULL(SUM(cd.wRollingHKD), 0) AS wRollingHKD ,
                                ISNULL(SUM(cd.wWinLossHKD), 0) AS wWinLossHKD
                       FROM     cteRollingData cd
                       GROUP BY cd.wLvlAgentCodeIn ,
                                cd.wYearMth
                     ),
                cteLastThreeYearMth
                  AS ( SELECT   MAX(IIF(tlsym.RowNum = 1, tlsym.wYearMth, '')) AS wLastYearMth ,
                                MAX(IIF(tlsym.RowNum = 2, tlsym.wYearMth, '')) AS wLast2YearMth,
						  MAX(IIF(tlsym.RowNum = 3, tlsym.wYearMth, '')) AS wLast3YearMth ,
                                MAX(IIF(tlsym.RowNum = 4, tlsym.wYearMth, '')) AS wLast4YearMth
                       FROM     #sTmpLastSixYearMth tlsym
                       WHERE    tlsym.RowNum BETWEEN 1 AND 4
                     ),
                cteData
                  AS ( SELECT   cd.wLvlAgentCodeIn ,
                                MIN(IIF(cd.wYearMth <> @sCurYearMth, ISNULL(cd.wRollingHKD, 0), 100000000)) AS wSixMthW10MRolling , --如果六個月內有一次不達1億, 會N
                                SUM(IIF(cd.wYearMth = @sCurYearMth, cd.wRollingHKD, 0)) AS wRollingHKD ,
                                SUM(IIF(cd.wYearMth = cltym.wLastYearMth, cd.wRollingHKD, 0)) AS wLastYearMthRollingHKD ,
                                SUM(IIF(cd.wYearMth = cltym.wLast2YearMth, cd.wRollingHKD, 0)) AS wLast2YearMthRollingHKD ,
                                SUM(IIF(cd.wYearMth = cltym.wLast3YearMth, cd.wRollingHKD, 0)) AS wLast3YearMthRollingHKD ,
						  SUM(IIF(cd.wYearMth = cltym.wLast4YearMth, cd.wRollingHKD, 0)) AS wLast4YearMthRollingHKD ,
                                SUM(IIF(cd.wYearMth = cltym.wLastYearMth, cd.wWinLossHKD, 0)) AS wLastYearMthWinLossHKD ,
                                SUM(IIF(cd.wYearMth = cltym.wLast2YearMth, cd.wWinLossHKD, 0)) AS wLast2YearMthWinLossHKD ,
                                SUM(IIF(cd.wYearMth = cltym.wLast3YearMth, cd.wWinLossHKD, 0)) AS wLast3YearMthWinLossHKD ,
						  SUM(IIF(cd.wYearMth = cltym.wLast4YearMth, cd.wWinLossHKD, 0)) AS wLast4YearMthWinLossHKD
                       FROM     cteAgentData cd
                                INNER JOIN cteLastThreeYearMth cltym ON 1 = 1
                       GROUP BY cd.wLvlAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0) ,
                    tala.wSixMthW10MRolling = IIF(ISNULL(ad.wSixMthW10MRolling, 0) >= 100000000, 'Y', 'N'),
                    tala.wLastYearMthRollingHKD = ISNULL(ad.wLastYearMthRollingHKD,
                                                         0) ,
                    tala.wLast2YearMthRollingHKD = ISNULL(ad.wLast2YearMthRollingHKD,
                                                          0) ,
                    tala.wLast3YearMthRollingHKD = ISNULL(ad.wLast3YearMthRollingHKD,
                                                          0) ,
				tala.wLast4YearMthRollingHKD = ISNULL(ad.wLast4YearMthRollingHKD,
                                                          0) ,
                    tala.wLastYearMthWinLossHKD = ISNULL(ad.wLastYearMthWinLossHKD,
                                                         0) ,
                    tala.wLast2YearMthWinLossHKD = ISNULL(ad.wLast2YearMthWinLossHKD,
                                                          0) ,
                    tala.wLast3YearMthWinLossHKD = ISNULL(ad.wLast3YearMthWinLossHKD,
                                                          0) ,
				tala.wLast4YearMthWinLossHKD = ISNULL(ad.wLast4YearMthWinLossHKD,
                                                          0) ,
                    tala.wRollingRatio = IIF(ISNULL(wCreditAmt
                                                    + wCreditCapitalAmt
                                                    + wCapitalAmt
                                                    + wMasterCasinoCreditAmt, 0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                    / ( wCreditAmt + wCreditCapitalAmt + wCapitalAmt
                        + wMasterCasinoCreditAmt ))
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn; 


	   --SELECT stala.wAgentCodeIn FROM #sTmpAgentListAmt AS stala WHERE stala.wSixMthW10MRolling = 'Y' ORDER BY stala.wAgentCodeIn;

	   --判斷Agent是否接觸過
	   ;
        --WITH    cteAgentContact
        --          AS ( SELECT   ac.wAgentCodeIn ,
        --                        MAX(IIF(ac.wContactDateTime BETWEEN @sLast3MonthStartDateTime
        --                                                    AND
        --                                                      @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLast3MthsContact , --近三個月飯局
        --                        MAX(IIF(ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
        --                                                    AND
        --                                                      @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContact , --今個月飯局
        --                        MAX(IIF(ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContact --之前飯局
        --               FROM     dbo.eAgentContact ac
        --                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
        --                                                      AND ac.wContactMethod = 'DINNER'
        --                                                      AND ac.wStatus = 'A'
        --               GROUP BY ac.wAgentCodeIn
        --               UNION ALL
        --               SELECT   ac.wAgentCodeIn ,
        --                        MAX(IIF(ac.wContactDateTime BETWEEN @sLast3MonthStartDateTime
        --                                                    AND
        --                                                      @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLast3MthsContact , --近三個月飯局
        --                        MAX(IIF(ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
        --                                                    AND
        --                                                      @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContact , --今個月飯局
        --                        MAX(IIF(ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContact --之前飯局
        --               FROM     arch.vwAgentContact ac
        --                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
        --               WHERE    @sUseArch = 'Y'
        --                        AND ac.wContactMethod = 'DINNER'
        --                        AND ac.wStatus = 'A'
        --               GROUP BY ac.wAgentCodeIn
        --             )
        --    UPDATE  tala
        --    SET     tala.wIsLast3MthsContact = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsLast3MthsContact) ,
        --            tala.wIsCurMthsContact = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsCurMthsContact) ,
        --            tala.wIsLastContact = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsLastContact)
        --    FROM    #sTmpAgentListAmt tala
        --            LEFT JOIN cteAgentContact cac ON tala.wAgentCodeIn = cac.wAgentCodeIn;

	   /****************/
	   /* Return value */
	   /****************/
	   --約會統計(完成與未完成) OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326
	   --超過6個月轉碼過億從沒有飯局
	   --超過2000萬批額從沒飯局	   	   
	   --過2億轉碼連升三個月飯局
	   --過千萬殺數連升三個月飯局
	   --當月殺數及轉碼排名名股東/代理/玩家飯局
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
				--SELECT  'Dinner' ,
    --                    'DinnerTotalCount' ,
    --                    N'飯局統計' ,
    --                    'Y' ,
    --                    N'完成' ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    '' ,
    --                    ''
    --            UNION ALL
    --            SELECT  'Dinner' ,
    --                    'DinnerTotalCount' ,
    --                    N'飯局統計' ,
    --                    'N' ,
    --                    N'未完成' ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    0 ,
    --                    '' ,
    --                    ''
    --            UNION ALL     
                SELECT  'Dinner' ,
                        'Rolling100M' ,
                        N'超過6個月轉碼過從沒飯局' ,
                        'Y' ,
                        N'有飯局' ,
                        1 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'Rolling100M' ,
                        N'超過6個月轉碼過從沒飯局' ,
                        'N' ,
                        N'從沒飯局' ,
                        1 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'CreditOver20M' ,
                        N'超過2000萬批額從沒飯局' ,
                        'Y' ,
                        N'有飯局' ,
                        2 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'CreditOver20M' ,
                        N'超過2000萬批額從沒飯局' ,
                        'N' ,
                        N'從沒飯局' ,
                        2 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'RiseRolling200M' ,
                        N'過2億轉碼連升三個月飯局' ,
                        'Y' ,
                        N'有飯局' ,
                        3 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'RiseRolling200M' ,
                        N'過2億轉碼連升三個月飯局' ,
                        'N' ,
                        N'從沒飯局' ,
                        3 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'RiseWinLoss10M' ,
                        N'過千萬殺數連升三個月飯局' ,
                        'Y' ,
                        N'有飯局' ,
                        4 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'RiseWinLoss10M' ,
                        N'過千萬殺數連升三個月飯局' ,
                        'N' ,
                        N'從沒飯局' ,
                        4 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'CurMthWinLossNRollingRank' ,
                        N'當月殺數及轉碼排名股東/代理/玩家飯局' ,
                        'Y' ,
                        N'有飯局' ,
                        5 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'Dinner' ,
                        'CurMthWinLossNRollingRank' ,
                        N'當月殺數及轉碼排名股東/代理/玩家飯局' ,
                        'N' ,
                        N'從沒飯局' ,
                        5 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        '';
		-- OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 Branch 20180326 
		--;WITH cteComDinner AS 
		--(
		--	SELECT ctp.wAgentCodeIn
		--	FROM CRM.dbo.eContactTranParticipant  AS ctp
		--	INNER JOIN CRM.dbo.eContactTran AS ct ON ctp.wContactTranRid =  ct.RowID
		--	INNER JOIN #sTmpGrpLevelList AS GrpLst ON ctp.wAgentCodeIn = GrpLst.wAgentCodeIn
		--	WHERE ctp.wStatus = 'A' AND ct.wContactStatus = 'FINISHED' AND dbo.fnSearchStrIsExit('04,05',ct.wCategoryCd,',') > 0 
		--			AND (CAST(YEAR(ct.wDateFrom) AS VARCHAR(4)) +  RIGHT(100000 + CAST(MONTH(ct.wDateFrom) AS VARCHAR(2)),2) <= @pYearMth
		--				AND CAST(YEAR(ct.wDateTo) AS VARCHAR(4)) +  RIGHT(100000 + CAST(MONTH(ct.wDateTo) AS VARCHAR(2)),2) >= @pYearMth)
		--	GROUP BY ctp.wAgentCodeIn
		--),
		--cteComDinnerTotalCount AS (
		--	SELECT  COUNT(0) AS wCompTotalCount,'DinnerTotalCount' AS wGroupCode
		--	FROM cteComDinner
		--),
		--cteUnCompDinner AS (
		--	SELECT ctp.wAgentCodeIn
		--	FROM CRM.dbo.eContactTranParticipant  AS ctp
		--	INNER JOIN CRM.dbo.eContactTran AS ct ON ctp.wContactTranRid =  ct.RowID
		--	INNER JOIN #sTmpGrpLevelList AS GrpLst ON ctp.wAgentCodeIn = GrpLst.wAgentCodeIn
		--	WHERE ctp.wStatus = 'A' AND ct.wContactStatus IN ('INPROGRESS','PENDING') AND dbo.fnSearchStrIsExit('04,05',ct.wCategoryCd,',') > 0 
		--			AND (CAST(YEAR(ct.wDateFrom) AS VARCHAR(4)) +  RIGHT(100000 + CAST(MONTH(ct.wDateFrom) AS VARCHAR(2)),2) <= @pYearMth
		--				AND CAST(YEAR(ct.wDateTo) AS VARCHAR(4)) +  RIGHT(100000 + CAST(MONTH(ct.wDateTo) AS VARCHAR(2)),2) >= @pYearMth)
		--	GROUP BY ctp.wAgentCodeIn
		--),
		--cteUnCompDinnerTotalCount AS (
		--	SELECT COUNT(0) AS wUnCompTotalCount,'DinnerTotalCount' AS wGroupCode
		--	FROM cteUnCompDinner
		--)
		--UPDATE  rt
		--SET     rt.wGroupAgentCnt = CASE WHEN wSecondGroupCode = 'Y' THEN ISNULL(cmt.wCompTotalCount,0) ELSE ISNULL(ucmt.wUnCompTotalCount,0) END
		--FROM    #sRtnTable rt
		--		LEFT JOIN cteComDinnerTotalCount cmt ON rt.wFirstGroupCode = cmt.wGroupCode
		--		LEFT JOIN cteUnCompDinnerTotalCount ucmt ON ucmt.wGroupCode = rt.wFirstGroupCode
		--WHERE   rt.wFirstGroupCode = 'DinnerTotalCount';

	   --超過6個月轉碼過億從沒有飯局
	   ;
        WITH    cteData
                  AS ( SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
				   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wSixMthW10MRolling = 'Y'
                        GROUP BY tala.wAgentCodeIn
				    HAVING MAX(IIF((sact.wNumOfMth > 0) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) = 'N'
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
            WHERE   rt.wFirstGroupCode = 'Rolling100M';

	   --超過2000萬批額從沒飯局
	   ;
        WITH    cteData
                  AS ( --2000萬批額, 無飯局戶口
                       SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
				   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    ISNULL(tala.wCreditAmt
                                       + tala.wCreditCapitalAmt
                                       + tala.wCreditAmtForeign, 0) > 20000000
                        GROUP BY tala.wAgentCodeIn
				    HAVING MAX(IIF((sact.wNumOfMth > 0) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) = 'N'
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
            WHERE   rt.wFirstGroupCode = 'CreditOver20M';

	   --過2億轉碼連升三個月飯局
	   ;
        WITH    cteData
                  AS ( SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
				   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wLastYearMthRollingHKD > tala.wLast2YearMthRollingHKD
                                AND tala.wLast2YearMthRollingHKD > tala.wLast3YearMthRollingHKD
						  AND tala.wLast3YearMthRollingHKD > tala.wLast4YearMthRollingHKD
                                AND tala.wLastYearMthRollingHKD > 200000000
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
            WHERE   rt.wFirstGroupCode = 'RiseRolling200M';

	   --過千萬殺數連升三個月飯局
	   ;
        WITH    cteData
                  AS ( SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
				   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wLastYearMthWinLossHKD > tala.wLast2YearMthWinLossHKD
                                AND tala.wLast2YearMthWinLossHKD > tala.wLast3YearMthWinLossHKD
						  AND tala.wLast3YearMthWinLossHKD > tala.wLast4YearMthWinLossHKD
                                AND tala.wLastYearMthWinLossHKD > 10000000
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
            WHERE   rt.wFirstGroupCode = 'RiseWinLoss10M';

	   --所有MD Agent
	   INSERT INTO #sTmpAllMDAgent (wAgentCodeIn)
	   SELECT mda.wAgentCodeIn
	   FROM dbo.fnGetMDAgentLst() AS mda;

	   -- All Follow Agent
	   SELECT fgmaf.wTeamRID,
			fgmaf.wGroupID,
			fgmaf.wUsrRiD,
			fgmaf.wRole,
			fgmaf.wLvlAgentCodeIn,
			fgmaf.wAgentCodeIn,
			fgmaf.wIsFollow 
	   INTO #sAllAgentFollowLst FROM dbo.fnGetMD_AgentFollow(0, @pYearMth, '', 'LEADER', 'N', 0) AS fgmaf;

	   SELECT DISTINCT saafl.wAgentCodeIn INTO #sAllAgentLst FROM #sAllAgentFollowLst AS saafl;

	   --SELECT * FROM #sAllAgentFollowLst AS saal;

	   --當月殺數及轉碼排名名股東/代理/玩家飯局
	   --PRINT @sCurMonthStartDate PRINT @sCurMonthEndDate
	   ;
        WITH    cteCreditMaxDate AS (
				SELECT mac.wAgentCodeIn, MAX(mac.wDate) AS wDate 
				FROM dbo.mAgentCredit AS mac 
				WHERE mac.wDate >= @sCurMonthStartDate AND mac.wDate < @sCurMonthEndDate
				GROUP BY mac.wAgentCodeIn
			 ),			 
			 cteShareAgent AS (
				SELECT mac.wAgentCodeIn
				FROM dbo.mAgentCredit AS mac
				INNER JOIN cteCreditMaxDate AS cmd ON cmd.wAgentCodeIn = mac.wAgentCodeIn
											   AND mac.wDate = cmd.wDate
				WHERE mac.wCapitalAmt > 0
			 )
			 SELECT * INTO #sShareAgent FROM cteShareAgent;

			 WITH cteAllMDAgent
                  AS ( SELECT  DISTINCT CASE WHEN mac.wAgentCodeIn IS NOT NULL THEN 'SHARE'
                                     ELSE ISNULL(ma.wAgentType, '')
                                END AS wType ,
						  tama.wAgentCodeIn
                       FROM     #sTmpAllMDAgent tama
                                INNER JOIN dbo.mAgent ma ON ( ma.wAgentCodeIn = tama.wAgentCodeIn )
                                LEFT JOIN #sShareAgent mac ON ( mac.wAgentCodeIn = ma.wAgentCodeIn )
                     ),
                cteRollingNWinLossData
                  AS ( SELECT   cama.wAgentCodeIn,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD ,
                                0 AS wWinLossHKD
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sAllAgentLst cama ON cama.wAgentCodeIn = otds.wAgentCodeIn
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY cama.wAgentCodeIn
                       UNION ALL
                       SELECT   cama.wAgentCodeIn,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD), 0) AS wRollingHKD ,
                                ISNULL(SUM(mabrd.wWinLossAPlayHKD
                                           + mabrd.wWinLossBPlayHKD
                                           + mabrd.wWinLossForeignHKD), 0) AS wWinLossHKD
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sAllAgentLst cama ON cama.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    mabrd.wYearMth = @sCurYearMth
                       GROUP BY cama.wAgentCodeIn
                     ),
			 ctecteRollingNWinLossSum AS (
				SELECT d.wAgentCodeIn,
					  SUM(d.wRollingHKD) AS wRollingHKD,
					  SUM(d.wWinLossHKD) AS wWinLossHKD 
				FROM cteRollingNWinLossData AS d
				GROUP BY d.wAgentCodeIn
			 ),
			 cteDataWithFollowAgent AS (
				SELECT DISTINCT
					  mda.wLvlAgentCodeIn,
					  mda.wAgentCodeIn,
					  s.wRollingHKD,
					  s.wWinLossHKD 
				FROM #sAllAgentFollowLst AS mda
				INNER JOIN ctecteRollingNWinLossSum AS s ON s.wAgentCodeIn = mda.wAgentCodeIn
			 ),
                cteAgentData
                  AS ( SELECT   crwld.wLvlAgentCodeIn AS wAgentCodeIn,
                                ISNULL(SUM(crwld.wRollingHKD), 0) AS wRollingHKD ,
                                ISNULL(SUM(crwld.wWinLossHKD), 0) AS wWinLossHKD
                       FROM     cteDataWithFollowAgent crwld
                       GROUP BY crwld.wLvlAgentCodeIn
                     ),
                cteRank
                  AS ( SELECT   crwld.wAgentCodeIn ,
                                mda.wType ,
						  crwld.wRollingHKD,
                                ROW_NUMBER() OVER ( PARTITION BY mda.wType ORDER BY crwld.wRollingHKD DESC, crwld.wAgentCodeIn ) AS wRollingRank ,
                                ROW_NUMBER() OVER ( PARTITION BY mda.wType ORDER BY crwld.wWinLossHKD DESC, crwld.wAgentCodeIn ) AS wWinLossRank
                       FROM     cteAgentData crwld
				   INNER JOIN cteAllMDAgent AS mda ON mda.wAgentCodeIn = crwld.wAgentCodeIn
                     ),
                cteData
                  AS ( SELECT   MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode ,
                                cr.wAgentCodeIn
                       FROM     cteRank cr
                                INNER JOIN #sTmpAgentListAmt tala ON ( tala.wAgentCodeIn = cr.wAgentCodeIn )
						  LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    cr.wRollingRank <= 20
                                OR cr.wWinLossRank <= 0
				    GROUP BY cr.wAgentCodeIn
                     ),
                cteResult
                  AS ( SELECT   cd.wSecondGroupCode ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  DISTINCT
                                                ',' + ccd.wAgentCodeIn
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
            WHERE   rt.wFirstGroupCode = 'CurMthWinLossNRollingRank';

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
        IF OBJECT_ID('tempdb..#sTmpLastSixYearMth') IS NOT NULL
            DROP TABLE #sTmpLastSixYearMth; 
        IF OBJECT_ID('tempdb..#sTmpAllMDAgent') IS NOT NULL
            DROP TABLE #sTmpAllMDAgent; 		 		    
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow; 		 		    
	   IF OBJECT_ID('tempdb..#sShareAgent') IS NOT NULL
            DROP TABLE #sShareAgent;
	   IF OBJECT_ID('tempdb..#sAllAgentFollowLst') IS NOT NULL
            DROP TABLE #sAllAgentFollowLst;
	   IF OBJECT_ID('tempdb..#sAllAgentLst') IS NOT NULL
            DROP TABLE #sAllAgentLst;
    END;







GO
