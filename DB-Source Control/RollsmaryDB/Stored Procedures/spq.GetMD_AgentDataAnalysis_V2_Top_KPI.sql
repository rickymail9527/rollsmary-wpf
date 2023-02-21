SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Top_KPI]
    (
      /*
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_KPI] 1000000124,'201510','','LEADER',99000000010023
		EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_KPI] 1000000124, '201510', '', 'MEMBER', 99000000010023, 'Y', ''

		版面:市場系統-->客戶數據分析-->TOP KPI
		2019-09-05 修改臨時表名，和其他sp衝突
	*/
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pRole VARCHAR(30) , -- 身份
      @pTeamRID BIGINT ,	   --組別
      @pIsRtn CHAR(1) = 'Y' ,
      @pRtnTable XML OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;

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


        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sCurMonthStartDate DATE ,
            @sCurMonthEndDate DATE ,
            @sIsCurrent VARCHAR(1)	  = 'Y' ,
            @sTotalAgentCnt INT ,
            @sTotalRollingHKD NUMERIC(18, 4) ,
            @sDefaultMainCompNo INT		  = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14)	  = '9500000001' ,
            @sCurYearMthBeforeSixMth VARCHAR(6) ,
            @sCurYearMthFm DATETIME2 ,
            @sCurYearMthTo DATETIME2 ,
            @sGroupID NVARCHAR(100), --AGENT / PLAYER
			@sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheAgentContact VARCHAR(1),
			@sUseArcheIOUTran VARCHAR(1);


	   -- 跟進戶口
	   ;
        CREATE TABLE #sTmpAgentList_KPI
            (
              wUsrRiD BIGINT ,
              wRole VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wTeamRID BIGINT
            );	

    -- 跟進戶口
        CREATE TABLE #sTmpAgentListAmt_KPI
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
              wCapitalAmt NUMERIC(18, 4)
            );

    --跟進戶口的下線
        CREATE TABLE #sTmpGrpLevelList_KPI
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wUsrRiD BIGINT ,
              wRole VARCHAR(30),
            );

    --當前港幣的匯率
        CREATE TABLE #sTmpCurrRate_KPI
            (
              wCurrCode VARCHAR(3) ,
              wFxRate DECIMAL(18, 6)
            );

    --當前整年的時間
        CREATE TABLE #sSettlePeriod_KPI
            (
              wYear VARCHAR(4) ,
              wMonth VARCHAR(2) ,
              wStartDate DATE ,
              wEndDate DATE ,
              wStartDateTime DATETIME2(7) ,
              wEndDateTime DATETIME2(7)
            );

        CREATE TABLE #sTmpRtnTable_KPI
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

    --Team Target
        CREATE TABLE #sTeamTarget_KPI
            (
              RowID BIGINT ,
              wDeptRid BIGINT ,
              wDeptCode VARCHAR(30) ,
              wUserLineGrp NVARCHAR(10) ,
              wDeptName NVARCHAR(50) ,
              wCurDateTime DATETIME2(7) ,
              wTeamRid BIGINT ,
              wTeamName NVARCHAR(40) ,
              wYearMth VARCHAR(6) ,
              wType VARCHAR(30) ,
              wTarget DECIMAL(18, 4) ,
              wPoint INT ,
              wStatus CHAR(1) ,
              wUpdBy BIGINT ,
              wUpdByCName NVARCHAR(30) ,
              wUpdDt DATETIME2(7)
            );


    --返回的table
        CREATE TABLE #sRtnTable_KPI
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
        IF ISNULL(@pYearMth, '') = ''
            OR ( @pYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM') )
            BEGIN
                SET @sCurDateTime = FORMAT(dbo.fnUTC8Now(), 'yyyy-MM-dd 00:00');

                SELECT  @sCurYearMth = CONCAT(sp.wYear, sp.wMonth) ,
                        @sCurMonthStartDate = sp.wStartDate ,
                        @sCurMonthEndDate = sp.wEndDate ,
                        @sCurMonthStartDateTime = sp.wStartDateTime ,
                        @sCurMonthEndDateTime = sp.wEndDateTime
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND @sCurDateTime BETWEEN sp.wStartDateTime
                                          AND     sp.wEndDateTime;
            END;
        ELSE
            BEGIN
                SET @sCurYearMth = @pYearMth;

                SELECT  @sCurDateTime = sp.wEndDateTime ,
                        @sCurMonthStartDate = sp.wStartDate ,
                        @sCurMonthEndDate = sp.wEndDate ,
                        @sCurMonthStartDateTime = sp.wStartDateTime ,
                        @sCurMonthEndDateTime = sp.wEndDateTime
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND sp.wYear + sp.wMonth = @sCurYearMth;

                IF @sCurDateTime <= dbo.fnUTC8Now()
                    BEGIN
                        SET @sIsCurrent = 'N';
                    END;
            END;

		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate,'1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheIOUTran OUTPUT;

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheAgentContact OUTPUT;

        SET @sCurYearMthBeforeSixMth = FORMAT(DATEADD(MONTH, -6,
                                                      DATEFROMPARTS(LEFT(@sCurYearMth,
                                                              4),
                                                              RIGHT(@sCurYearMth,
                                                              2), 1)),
                                              'yyyyMM');
        SET @sCurYearMthFm = DATEFROMPARTS(LEFT(@sCurYearMth, 4),
                                           RIGHT(@sCurYearMth, 2), 1);
        SET @sCurYearMthTo = DATEADD(DAY, -1,
                                     DATEADD(MONTH, 1,
                                             DATEFROMPARTS(LEFT(@sCurYearMth,
                                                              4),
                                                           RIGHT(@sCurYearMth,
                                                              2), 1)));


        SELECT  @sGroupID = wGroupID
        FROM    dbo.mTeam mt
        WHERE   mt.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN ''
                                   ELSE @pYearMth
                              END
                AND mt.wOrgRID = @pTeamRID;

        INSERT  INTO #sSettlePeriod_KPI
                ( wYear ,
                  wMonth ,
                  wStartDate ,
                  wEndDate ,
                  wStartDateTime ,
                  wEndDateTime
						
                )
                SELECT  sp.wYear ,
                        sp.wMonth ,
                        sp.wStartDate ,
                        sp.wEndDate ,
                        sp.wStartDateTime ,
                        sp.wEndDateTime
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND sp.wYear = LEFT(@sCurYearMth, 4);


    --當前所有貨幣換成港幣的匯率
        INSERT  INTO #sTmpCurrRate_KPI
                ( wCurrCode ,
                  wFxRate
						
                )
                SELECT  wCurrCode ,
                        wFxRate
                FROM    dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

        INSERT  INTO #sRtnTable_KPI
                ( wTabType ,
                  wGroupType ,
                  wGroupCode ,
                  wGroupName ,
                  wGroupAgentCnt ,
                  wGroupOtherCnt ,
                  wGroupAmtHKD ,
                  wGroupOtherAmtHKD ,
                  wGroupAgentList
					
                )
                SELECT  'Top' ,
                        'Role' ,
                        @pRole ,
                        N'身份' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        ''

    --獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
    ;
        INSERT  INTO #sTmpAgentList_KPI
                ( wUsrRiD ,
                  wRole ,
                  wAgentCodeIn ,
                  wTeamRID
                )
                SELECT  wUsrRiD ,
                        wRole ,
                        wAgentCodeIn ,
                        wTeamRID
                FROM    dbo.fnGetMD_AgentDataAnalysis_V2_AgentList(@pUsrRid,
                                                              @sCurYearMth,
                                                              @pLineGrp,
                                                              @pRole,
                                                              @sIsCurrent);

    --獲取戶口的所有下線
        INSERT  INTO #sTmpGrpLevelList_KPI
                ( wAgentCodeIn ,
                  wLvlAgentCodeIn ,
                  wUsrRiD ,
                  wRole
						
                )
                SELECT  mal.wAgentCodeIn ,
                        mal.wLvlAgentCodeIn ,
                        tal.wUsrRiD ,
                        tal.wRole
                FROM    dbo.mAgentLevel mal WITH ( NOLOCK )
                        INNER JOIN #sTmpAgentList_KPI tal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
                        INNER JOIN mAgent ma ON mal.wAgentCodeIn = ma.wAgentCodeIn
                WHERE   mal.wEffectYearMth <= @sCurYearMth
                        AND ( mal.wExpireYearMth IS NULL
                              OR mal.wExpireYearMth = ''
                              OR mal.wExpireYearMth >= @sCurYearMth
                            );


    --總戶口數
        SELECT  @sTotalAgentCnt = ISNULL(COUNT(DISTINCT wAgentCodeIn), 0)
        FROM    #sTmpAgentList_KPI tal;

        INSERT  INTO #sTmpAgentListAmt_KPI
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
                  wCapitalAmt
						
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
                        0
                FROM    #sTmpAgentList_KPI sa
                GROUP BY sa.wAgentCodeIn;


    --入場和借貸才需要判斷是否有批額(wIsCredit = 'Y'表示有批額,否則表示無批額)

        BEGIN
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
                                    ect.wCapitalAmt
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
                                    vct.wCapitalAmt
                           FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                           WHERE    vct.wCreateDate < @sCurMonthEndDate
                         ),
                    cteAllCreditTran
                      AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn,
                                                        wCurrCode ORDER BY ect.wCreateDate DESC ) RN ,
                                    ect.RowID ,
                                    ect.wAgentCodeIn ,
                                    ect.wCreditAmt ,
                                    ect.wCreditCapitalAmt ,
                                    ect.wCreditAmtYellow ,
                                    ect.wCreditAmtForeign ,
                                    ect.wStatus ,
                                    ect.wCurrCode ,
                                    ect.wCapitalAmt
                           FROM     cteAllCreditTranSource ect
                         ),
                    cteAgentCredit
                      AS (	   --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
                           SELECT   a.wAgentCodeIn ,
                                    wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0)
                                                     * ISNULL(mcp.wFxRate, 1)) ,
                                    wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt,
                                                              0)
                                                            * ISNULL(mcp.wFxRate,
                                                              1)) ,
                                    wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow,
                                                              0)
                                                           * ISNULL(mcp.wFxRate,
                                                              1)) ,
                                    wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign,
                                                              0)
                                                            * ISNULL(mcp.wFxRate,
                                                              1)) ,
                                    wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0)
                                                      * ISNULL(mcp.wFxRate, 1))
                           FROM     #sTmpAgentListAmt_KPI a
                                    LEFT JOIN cteAllCreditTran ct WITH ( NOLOCK ) ON a.wAgentCodeIn = ct.wAgentCodeIn
                                                              AND RN = 1
                                    LEFT JOIN #sTmpCurrRate_KPI mcp ON ct.wCurrCode = mcp.wCurrCode
                           GROUP BY a.wAgentCodeIn
                         ),
                    cteCreditRtn
                      AS ( SELECT   wAgentCodeIn ,
                                    wType ,
                                    wAmount
                           FROM     cteAgentCredit UNPIVOT( wAmount FOR wType IN ( wCreditAmt,
                                                              wCreditCapitalAmt,
                                                              wCreditAmtYellow,
                                                              wCreditAmtForeign,
                                                              wCapitalAmt ) ) pv
                         ),
                    cteAgentSum
                      AS ( SELECT   rt.wAgentCodeIn ,
                                    wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt'
                                                          THEN rt.wAmount
                                                          ELSE 0
                                                     END) ,			--信貸額
                                    wCreditCapitalAmt = SUM(CASE
                                                              WHEN rt.wType = 'wCreditCapitalAmt'
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                            END) , --可簽額
                                    wCreditAmtYellow = SUM(CASE
                                                              WHEN rt.wType = 'wCreditAmtYellow'
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                           END) ,	--營運額
                                    wCreditAmtForeign = SUM(CASE
                                                              WHEN rt.wType = 'wCreditAmtForeign'
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                            END) , --海外額	
                                    wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt'
                                                           THEN rt.wAmount
                                                           ELSE 0
                                                      END)			--股本
                           FROM     cteCreditRtn rt
                           GROUP BY rt.wAgentCodeIn
                         )
                UPDATE  sa
                SET     sa.wCreditAmt = rt.wCreditAmt ,			  --信貸額
                        sa.wCreditCapitalAmt = rt.wCreditCapitalAmt , --可簽額
                        sa.wCreditAmtYellow = rt.wCreditAmtYellow ,	  --營運額
                        sa.wCreditAmtForeign = rt.wCreditAmtForeign , --海外額	
                        sa.wIsCredit = IIF(rt.wCreditAmt > 0
                        OR rt.wCreditCapitalAmt > 0
                        OR rt.wCreditAmtYellow > 0
                        OR rt.wCreditAmtForeign > 0, 'Y', 'N') ,
                        sa.wCapitalAmt = rt.wCapitalAmt
                FROM    #sTmpAgentListAmt_KPI sa
                        LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

    --SELECT * FROM #sTmpAgentListAmt_KPI	
        END;

    --接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 

        BEGIN
	   --判斷是否過期
	   --;WITH ctemAgentIOU AS (
	   --	SELECT tala.wAgentCodeIn,
	   --		   (CASE WHEN DATEADD(DAY, ai.wCreditDay - 1, ISNULL(ai.wCheckOutDateTime,ai.wCurDateTime)) < @sCurDateTime AND ai.wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END) AS wIsOverdue,
	   --		   (CASE WHEN ai.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(ai.wCheckOutDateTime, ai.wCurDateTime), @sCurDateTime) - ISNULL(ai.wCreditDay, 0) + 1
	   --					   ELSE DATEDIFF(DAY, ai.wCurDateTime, @sCurDateTime) - ISNULL(ai.wCreditDay, 0) + 1 END) AS wDayPassed
	   --	FROM #sTmpAgentListAmt_KPI tala
	   --	LEFT JOIN dbo.mAgentIOU ai WITH(NOLOCK) ON ai.wAgentCodeIn = tala.wAgentCodeIn
	   --)

	   ;
            WITH    ctemAgentIOU
                      AS ( SELECT   tala.wAgentCodeIn ,
                                    ( CASE WHEN DATEADD(DAY,
                                                        iou.wCreditDay - 1,
                                                        ISNULL(iou.wCheckOutDateTime,
                                                              iou.wCurDateTime)) < @sCurMonthEndDate
                                                AND iou.wCheckOutDateTime IS NOT NULL
                                           THEN 'Y'
                                           ELSE 'N'
                                      END ) AS wIsOverdue ,
                                    ( DATEDIFF(DAY, iou.wCurDateTime,
                                               @sCurMonthEndDate)
                                      - ISNULL(iou.wCreditDay, 0) + 1 ) AS wDayPassed
                           FROM     #sTmpAgentListAmt_KPI tala
                                    INNER JOIN dbo.eIOUTran iou WITH ( NOLOCK ) ON tala.wAgentCodeIn = iou.wAgentCodeIn
                                                              AND iou.wTranType IN (
                                                              'SO', 'IO',
                                                              'CIO','PO' )
                                                              AND ( iou.wLastSettleDate > @sCurMonthEndDate
                                                              OR iou.wStatus = 'O'
                                                              )
                                                              AND ISNULL(iou.wCheckOutDateTime,
                                                              iou.wCurDateTime) < @sCurMonthEndDate
                           UNION ALL
                           SELECT   tala.wAgentCodeIn ,
                                    ( CASE WHEN DATEADD(DAY,
                                                        aiou.wCreditDay - 1,
                                                        ISNULL(aiou.wCheckOutDateTime,
                                                              aiou.wCurDateTime)) < @sCurMonthEndDate
                                                AND aiou.wCheckOutDateTime IS NOT NULL
                                           THEN 'Y'
                                           ELSE 'N'
                                      END ) AS wIsOverdue ,
                                    ( DATEDIFF(DAY, aiou.wCurDateTime,
                                               @sCurMonthEndDate)
                                      - ISNULL(aiou.wCreditDay, 0) + 1 ) AS wDayPassed
                           FROM     #sTmpAgentListAmt_KPI tala
                                    INNER JOIN arch.vwIOUTran aiou WITH ( NOLOCK ) ON @sUseArcheIOUTran = 'Y'
                                                              AND tala.wAgentCodeIn = aiou.wAgentCodeIn
                                                              AND aiou.wTranType IN (
                                                              'SO', 'IO',
                                                              'CIO','PO' )
                                                              AND ( aiou.wLastSettleDate > @sCurMonthEndDate
                                                              OR aiou.wStatus = 'O'
                                                              )
                                                              AND ISNULL(aiou.wCheckOutDateTime,
                                                              aiou.wCurDateTime) < @sCurMonthEndDate
                           UNION ALL
                           SELECT   tala.wAgentCodeIn ,
                                    ( CASE WHEN DATEADD(DAY,
                                                        iousp.wCreditDay - 1,
                                                        ISNULL(iousp.wCheckOutDateTime,
                                                              iousp.wCurDateTime)) < @sCurMonthEndDate
                                                AND iousp.wCheckOutDateTime IS NOT NULL
                                           THEN 'Y'
                                           ELSE 'N'
                                      END ) AS wIsOverdue ,
                                    ( DATEDIFF(DAY,
                                               ISNULL(iousp.wCheckOutDateTime,
                                                      iousp.wCurDateTime),
                                               @sCurMonthEndDate)
                                      - ISNULL(iousp.wCreditDay, 0) + 1 ) AS wDayPassed
                           FROM     #sTmpAgentListAmt_KPI tala
                                    INNER JOIN dbo.eSpecialIOUTran iousp WITH ( NOLOCK ) ON tala.wAgentCodeIn = iousp.wAgentCodeIn
                                                              AND iousp.wTranType IN (
                                                              'SO', 'IO',
                                                              'CIO' )
                                                              AND ( iousp.wLastSettleDate > @sCurMonthEndDate
                                                              OR iousp.wStatus = 'O'
                                                              )
                                                              AND ISNULL(iousp.wCheckOutDateTime,
                                                              @sCurMonthEndDate) < @sCurMonthEndDate
                           UNION ALL
                           SELECT   tala.wAgentCodeIn ,
                                    ( CASE WHEN DATEADD(DAY,
                                                        aiousp.wCreditDay - 1,
                                                        ISNULL(aiousp.wCheckOutDateTime,
                                                              aiousp.wCurDateTime)) < @sCurMonthEndDate
                                                AND aiousp.wCheckOutDateTime IS NOT NULL
                                           THEN 'Y'
                                           ELSE 'N'
                                      END ) AS wIsOverdue ,
                                    ( DATEDIFF(DAY,
                                               ISNULL(aiousp.wCheckOutDateTime,
                                                      aiousp.wCurDateTime),
                                               @sCurMonthEndDate)
                                      - ISNULL(aiousp.wCreditDay, 0) + 1 ) AS wDayPassed
                           FROM     #sTmpAgentListAmt_KPI tala
                                    INNER JOIN arch.vwSpecialIOUTran aiousp
                                    WITH ( NOLOCK ) ON tala.wAgentCodeIn = aiousp.wAgentCodeIn
                                                       AND aiousp.wTranType IN (
                                                       'SO', 'IO', 'CIO' )
                                                       AND ( aiousp.wLastSettleDate > @sCurMonthEndDate
                                                             OR aiousp.wStatus = 'O'
                                                           )
                                                       AND ISNULL(aiousp.wCheckOutDateTime,
                                                              @sCurMonthEndDate) < @sCurMonthEndDate
                         ),
                    cteAgentIOUGroup
                      AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY iou.wAgentCodeIn ORDER BY iou.wDayPassed DESC ) RN ,
                                    iou.wAgentCodeIn ,
                                    iou.wIsOverdue ,
                                    iou.wDayPassed
                           FROM     ctemAgentIOU iou
                         )
                UPDATE  tala
                SET     tala.wIsOverdue = ISNULL(ai.wIsOverdue, '') ,
                        tala.wDayPassed = ISNULL(ai.wDayPassed, 0)
                FROM    #sTmpAgentListAmt_KPI tala
                        LEFT JOIN cteAgentIOUGroup ai ON ai.wAgentCodeIn = tala.wAgentCodeIn
                                                         AND RN = 1;

    --SELECT * FROM #sTmpAgentListAmt_KPI
        END

    --轉碼數和轉碼倍數   轉碼倍數 = 轉碼數/批額數
    ;
        WITH    cteData
                  AS ( SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate_KPI tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList_KPI tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD), 0) AS wRollingHKD
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList_KPI tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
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
                                                    + wCreditAmtYellow
                                                    + wCreditAmtForeign, 0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                    / ( wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow
                        + wCreditAmtForeign ))
            FROM    #sTmpAgentListAmt_KPI tala
                    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn


    --判斷Agent是否入場
    ;
        WITH    cteHaveRollTranAgent
                  AS ( SELECT   tgll.wLvlAgentCodeIn
                       FROM     dbo.eRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList_KPI tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tgll.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tgll.wLvlAgentCodeIn
                       FROM     arch.vwRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList_KPI tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tgll.wLvlAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wIsPlaceIn = IIF(hrta.wLvlAgentCodeIn IS NULL, 'N', 'Y')
            FROM    #sTmpAgentListAmt_KPI tala
                    LEFT JOIN cteHaveRollTranAgent hrta ON hrta.wLvlAgentCodeIn = tala.wAgentCodeIn;

    --SELECT * FROM #sTmpAgentListAmt_KPI


    --Top和接觸才需要判斷是否 聯絡（接觸） 過,wIsContact = 'Y'表示有接觸過，否則沒接觸過
        BEGIN
	   --判斷Agent是否接觸過

            --DECLARE @sUseArch VARCHAR(1);
            --SELECT  @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
            WITH    cteAgentContactCurrentMonth
                      AS ( SELECT   ac.wAgentCodeIn
                           FROM     dbo.eAgentContact ac
                                    INNER JOIN #sTmpAgentList_KPI tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                           WHERE    ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                        AND   @sCurMonthEndDateTime
                                    AND ac.wStatus = 'A'
                           GROUP BY ac.wAgentCodeIn
                           UNION ALL
                           SELECT   ac.wAgentCodeIn
                           FROM     arch.vwAgentContact ac
                                    INNER JOIN #sTmpAgentList_KPI tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                           WHERE    @sUseArcheAgentContact = 'Y'
                                    AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                            AND
                                                              @sCurMonthEndDateTime
                                    AND ac.wStatus = 'A'
                           GROUP BY ac.wAgentCodeIn
                         )
                UPDATE  tala
                SET     tala.wIsContact = IIF(accm.wAgentCodeIn IS NULL, 'N', 'Y')
                FROM    #sTmpAgentListAmt_KPI tala
                        LEFT JOIN cteAgentContactCurrentMonth accm ON accm.wAgentCodeIn = tala.wAgentCodeIn;
        END;

    -- Get Target
        INSERT  INTO #sTeamTarget_KPI
                EXEC spq.GetTeamTargetSet @pTeamName = N'', -- nvarchar(30)
                    @pDeptRid = 0, -- bigint
                    @pDeptCode = '', -- varchar(20)
                    @pLineGrp = @pLineGrp, -- nvarchar(10)
                    @pTeamRid = @pTeamRID, -- bigint
                    @pYearMth = @pYearMth; -- varchar(6)

    -- Get Data From other TOP SP for calculation
        INSERT  INTO #sTmpRtnTable_KPI
                EXEC spq.GetMD_AgentDataAnalysis_V2_Top_Achieve @pUsrRid,
                    @pYearMth, @pLineGrp, @pRole, @pTeamRID;
       --EXEC spq.GetMD_AgentDataAnalysis_V2_Top_Achieve 1000000124, '201510', '', 'MEMBER', 99000000010023
    --INSERT INTO #sTmpRtnTable_KPI
    --EXEC spq.GetMD_AgentDataAnalysis_V2_Top_Agent @pUsrRid, @pYearMth, @pLineGrp, @pRole, @pTeamRID;

        INSERT  INTO #sTmpRtnTable_KPI
                EXEC spq.GetMD_AgentDataAnalysis_V2_Top_Contact @pUsrRid,@pYearMth, @pLineGrp, @pRole, @pTeamRID;

        INSERT  INTO #sTmpRtnTable_KPI
                EXEC spq.GetMD_AgentDataAnalysis_V2_Top_Marker @pUsrRid,
                    @pYearMth, @pLineGrp, @pRole, @pTeamRID;

        INSERT  INTO #sTmpRtnTable_KPI
                EXEC spq.GetMD_AgentDataAnalysis_V2_Top_PlaceIn @pUsrRid,
                    @pYearMth, @pLineGrp, @pRole, @pTeamRID;

        DECLARE @sTeamGroupID NVARCHAR(50);

        SELECT  @sTeamGroupID = mt.wGroupID
        FROM    dbo.mTeam AS mt
        WHERE   mt.RowID = @pTeamRID;

        DECLARE @sKPI_AREA NUMERIC(18, 4) = 0 ,
            @sKPI_PRODUCT NUMERIC(18, 4) = 0 ,
            @sKPI_ONDUTY NUMERIC(18, 4) = 0 ,
            @sKPI_INPLACE NUMERIC(18, 4) = 0 ,
            @sKPI_CREDIT NUMERIC(18, 4) = 0 ,
            @sKPI_TOTAL NUMERIC(18, 4) = 0;

        DECLARE @sKPI_AREA_MACAU NUMERIC(18, 4) = 0 , -- Point
            @sKPI_AREA_PHILIPPINES NUMERIC(18, 4) = 0 , -- Meet Target
            @sKPI_AREA_KOREA NUMERIC(18, 4) = 0 , -- Meet Target
            @sKPI_AREA_VIETNAM NUMERIC(18, 4) = 0 , -- Meet Target
            @sKPI_AREA_AUSTRALIA NUMERIC(18, 4) = 0 , -- Meet Target
            @sKPI_AREA_FOREIGNAREA NUMERIC(18, 4) = 0 , -- Point
            @sKPI_AREA_FOREIGNTOUR NUMERIC(18, 4) = 0; -- Point

        DECLARE @sKPI_NEW_MARKER_AGENT NUMERIC(18, 4) = 0 , -- Meet Target
            @sKPI_BOOKING_AGENT_RATIO NUMERIC(18, 4) = 0 , -- Meet Target
            @sKPI_ROLLIG_RATIO NUMERIC(18, 4) = 0; -- Meet Target

    --Top
        BEGIN

	   --SELECT * FROM #sTmpAgentList_KPI AS stal;
	   --SELECT * FROM #sTmpAgentListAmt_KPI AS stala;
	   --SELECT * FROM #sTmpRtnTable_KPI AS strt;

	   -- KPI 地區
            SELECT  @sKPI_AREA_MACAU = ISNULL(MAX(stt.wPoint), 0)
            FROM    #sTmpRtnTable_KPI AS strt
                    INNER JOIN #sTeamTarget_KPI AS stt ON stt.wType LIKE 'KPI_AREA_MACAU_%'
            WHERE   strt.wGroupCode = 'Area_Macau'
                    AND ( CAST(strt.wGroupAgentCnt AS NUMERIC(3, 2))
                          / CAST(@sTotalAgentCnt AS NUMERIC(3, 2)) ) * 100.0 >= stt.wTarget;

            SELECT  @sKPI_AREA_PHILIPPINES = 1
            FROM    #sTmpRtnTable_KPI AS strt
                    INNER JOIN #sTeamTarget_KPI AS stt ON stt.wType = 'KPI_AREA_PHILIPPINES'
            WHERE   strt.wGroupCode = 'Area_Philippines'
                    AND ( CAST(strt.wGroupAgentCnt AS NUMERIC(3, 2))
                          / CAST(@sTotalAgentCnt AS NUMERIC(3, 2)) ) * 100.0 >= stt.wTarget;

            SELECT  @sKPI_AREA_KOREA = 1
            FROM    #sTmpRtnTable_KPI AS strt
                    INNER JOIN #sTeamTarget_KPI AS stt ON stt.wType = 'KPI_AREA_KOREA'
            WHERE   strt.wGroupCode = 'Area_Korea'
                    AND ( CAST(strt.wGroupAgentCnt AS NUMERIC(3, 2))
                          / CAST(@sTotalAgentCnt AS NUMERIC(3, 2)) ) * 100.0 >= stt.wTarget;

            SELECT  @sKPI_AREA_VIETNAM = 1
            FROM    #sTmpRtnTable_KPI AS strt
                    INNER JOIN #sTeamTarget_KPI AS stt ON stt.wType = 'KPI_AREA_VIETNAM'
            WHERE   strt.wGroupCode = 'Area_Vietnam'
                    AND ( CAST(strt.wGroupAgentCnt AS NUMERIC(3, 2))
                          / CAST(@sTotalAgentCnt AS NUMERIC(3, 2)) ) * 100.0 >= stt.wTarget;

            SELECT  @sKPI_AREA_AUSTRALIA = 1
            FROM    #sTmpRtnTable_KPI AS strt
                    INNER JOIN #sTeamTarget_KPI AS stt ON stt.wType = 'KPI_AREA_AUSTRALIA'
            WHERE   strt.wGroupCode = 'Area_Australia'
                    AND ( CAST(strt.wGroupAgentCnt AS NUMERIC(3, 2))
                          / CAST(@sTotalAgentCnt AS NUMERIC(3, 2)) ) * 100.0 >= stt.wTarget;

            SELECT  @sKPI_AREA_FOREIGNAREA = ISNULL(MAX(stt.wPoint), 0)
            FROM    #sTeamTarget_KPI AS stt
            WHERE   stt.wType LIKE 'KPI_AREA_FOREIGNAREA_%'
                    AND ( @sKPI_AREA_PHILIPPINES + @sKPI_AREA_KOREA
                          + @sKPI_AREA_VIETNAM + @sKPI_AREA_AUSTRALIA ) >= stt.wTarget;

            SELECT  @sKPI_AREA_FOREIGNTOUR = ISNULL(MAX(stt.wPoint), 0)
            FROM    #sTmpRtnTable_KPI AS strt
                    INNER JOIN #sTeamTarget_KPI AS stt ON stt.wType = 'KPI_AREA_FOREIGNTOUR'
            WHERE   strt.wGroupCode = 'Area_Foreign'
                    AND ( CAST(strt.wGroupAgentCnt AS NUMERIC(3, 2))
                          / CAST(@sTotalAgentCnt AS NUMERIC(3, 2)) ) * 100.0 >= stt.wTarget;

            SET @sKPI_AREA = @sKPI_AREA_MACAU * 0.6 + @sKPI_AREA_FOREIGNAREA
                * 0.3 + @sKPI_AREA_FOREIGNTOUR * 0.1;

	   -- KPI 產品
            WITH    cteProductCnt
                      AS ( SELECT   ISNULL(COUNT(1), 0) AS wCnt
                           FROM     #sTmpRtnTable_KPI AS strt
                           WHERE    strt.wGroupCode IN ( 'TotalRollingOperate',
                                                         'TotalRollingCNY',
                                                         'TotalRollingCash',
                                                         'TotalRollingMarker',
                                                         'TotalRollingTel' )
                                    AND strt.wGroupAmtHKD <> 0
                         )
                SELECT  @sKPI_PRODUCT = ISNULL(MAX(stt.wPoint), 0)
                FROM    #sTeamTarget_KPI AS stt
                        JOIN cteProductCnt ON 1 = 1
                WHERE   stt.wType LIKE 'KPI_PRODUCT_%'
                        AND wCnt >= stt.wTarget;

	   -- KPI 比例
            SELECT  @sKPI_ONDUTY = ISNULL(MAX(stt.wPoint), 0)
            FROM    #sTmpRtnTable_KPI AS strt
                    INNER JOIN #sTeamTarget_KPI AS stt ON stt.wType LIKE 'KPI_ONDUTY_RATIO_%'
            WHERE   strt.wGroupCode = 'Active'
                    AND ( CAST(strt.wGroupAgentCnt AS NUMERIC(3, 2))
                          / CAST(@sTotalAgentCnt AS NUMERIC(3, 2)) ) * 100.0 >= stt.wTarget;

	   -- KPI 場次
            WITH    cteAllRollTran
                      AS ( SELECT   wTranNo ,
                                    wAgentCodeIn
                           FROM     dbo.eRollTran ert WITH ( NOLOCK )
                           WHERE    SUBSTRING(ert.wPeriodCodeIn, 4, 6) = @sCurYearMth
                           UNION ALL
                           SELECT   wTranNo ,
                                    wAgentCodeIn
                           FROM     arch.vwRollTran vert WITH ( NOLOCK )
                           WHERE    SUBSTRING(vert.wPeriodCodeIn, 4, 6) = @sCurYearMth
                         ),
                    cteAgentList
                      AS ( SELECT DISTINCT
                                    stgll.wAgentCodeIn
                           FROM     #sTmpGrpLevelList_KPI AS stgll
                         ),
                    cteAgentCnt
                      AS ( SELECT
			 --tgll.wAgentCodeIn,
                                    tgll.wLvlAgentCodeIn ,
                                    ISNULL(COUNT(rt.wTranNo), 0) AS wPlaceInCnt
                           FROM     #sTmpGrpLevelList_KPI tgll
                                    INNER JOIN cteAllRollTran rt WITH ( NOLOCK ) ON rt.wAgentCodeIn = tgll.wAgentCodeIn
                           GROUP BY tgll.wLvlAgentCodeIn
                         ),
                    cteTargetCnt
                      AS ( SELECT   ( CAST(COUNT(1) AS NUMERIC(18, 4))
                                      / CAST(@sTotalAgentCnt AS NUMERIC(18, 4)) )
                                    * 100.0 AS wRatio
                           FROM     cteAgentCnt AS cac
                                    INNER JOIN #sTeamTarget_KPI AS avgt ON avgt.wType = 'KPI_AVG_AGENT_INPLACE'
                           WHERE    wPlaceInCnt >= avgt.wTarget
                         )
                SELECT  @sKPI_INPLACE = ISNULL(MAX(stt.wPoint), 0)
                FROM    cteTargetCnt AS strt
                        INNER JOIN #sTeamTarget_KPI AS stt ON stt.wType LIKE 'KPI_INPLACE_RATIO__%'
                WHERE   strt.wRatio >= stt.wTarget;

	   -- KPI 新批額
            WITH    cteCreditTran
                      AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCreateDate ) AS RN ,
                                    ect.wAgentCodeIn ,
                                    ect.wCreditAmtDiff
                           FROM     dbo.eCreditTran ect
                           WHERE    ect.wStatus = 'A'
                         ),
                    cteData
                      AS ( SELECT   COUNT(1) AS wCurrentMonthNewMarkerAgentCnt
                           FROM     #sTmpAgentList_KPI tal
                                    INNER JOIN cteCreditTran cct ON ( cct.wAgentCodeIn = tal.wAgentCodeIn
                                                              AND cct.RN = 1
                                                              AND cct.wCreditAmtDiff > 0
                                                              )
                         )
                SELECT  @sKPI_NEW_MARKER_AGENT = ISNULL(MAX(stt.wPoint), 0)
                FROM    #sTeamTarget_KPI AS stt
                        JOIN cteData ON 1 = 1
                WHERE   stt.wType = 'KPI_NEW_MARKER_AGENT'
                        AND wCurrentMonthNewMarkerAgentCnt >= stt.wTarget
                        AND @sTeamGroupID = 'AGENT';

	   -- KPI 預約比例
            WITH    cteBookingDetail
                      AS ( SELECT   ae.wBookingRefRid AS wBookingRid
                           FROM     CRM.dbo.eAdditionalExpense ae
                           WHERE    ae.wBookingStatus = 'C'
                           UNION
                           SELECT   ebr.wBookingRid
                           FROM     CRM.dbo.eBookingRoom ebr
                           WHERE    ebr.wBookingStatus = 'C'
                           UNION
                           SELECT   ebf.wBookingRid
                           FROM     CRM.dbo.eBookingFerry ebf
                           WHERE    ebf.wBookingStatus = 'C'
                           UNION
                           SELECT   ebat.wBookingRid
                           FROM     CRM.dbo.eBookingAirTicket ebat
                           WHERE    ebat.wBookingStatus = 'C'
                           UNION
                           SELECT   ebh.wBookingRid
                           FROM     CRM.dbo.eBookingHeli ebh
                           WHERE    ebh.wBookingStatus = 'C'
                           UNION
                           SELECT   ebs.wBookingRid
                           FROM     CRM.dbo.eBookingShow ebs
                           WHERE    ebs.wBookingStatus = 'C'
                           UNION
                           SELECT   ebr.wBookingRid
                           FROM     CRM.dbo.eBookingRestaurant ebr
                           WHERE    ebr.wBookingStatus = 'C'
                           UNION
                           SELECT   ebpp.wBookingRid
                           FROM     CRM.dbo.eBookingPrivatePlane ebpp
                           WHERE    ebpp.wBookingStatus = 'C'
                           UNION
                           SELECT   ebcis.wBookingRid
                           FROM     CRM.dbo.eBookingCheckInService ebcis
                           WHERE    ebcis.wBookingStatus = 'C'
                           UNION
                           SELECT   ebv.wBookingRid
                           FROM     CRM.dbo.eBookingVisa ebv
                           WHERE    ebv.wBookingStatus = 'C'
                           UNION
                           SELECT   ebpus.wBookingRid
                           FROM     CRM.dbo.eBookingPickUpService ebpus
                           WHERE    ebpus.wBookingStatus = 'C'
                           UNION
                           SELECT   ebl.wBookingRid
                           FROM     CRM.dbo.eBookingLeading ebl
                           WHERE    ebl.wBookingStatus = 'C'
                           UNION
                           SELECT   ebtg.wBookingRid
                           FROM     CRM.dbo.eBookingTourGuide ebtg
                           WHERE    ebtg.wBookingStatus = 'C'
                           UNION
                           SELECT   ebtp.wBookingRid
                           FROM     CRM.dbo.eBookingTravelPackage ebtp
                           WHERE    ebtp.wBookingStatus = 'C'
                         ),
                    cteBookingData
                      AS ( SELECT DISTINCT
                                    wReqAgentCodeIn
                           FROM     CRM.dbo.eBooking eb
                                    INNER JOIN cteBookingDetail cbd ON ( eb.RowID = cbd.wBookingRid )
                           WHERE    wCrtDt >= @sCurYearMthFm
                                    AND wCrtDt <= @sCurYearMthTo
                         ),
                    cteRatioFactor
                      AS ( SELECT   ISNULL(stt.wTarget, 0.0) / 100.0 AS wFactor
                           FROM     #sTeamTarget_KPI AS stt
                           WHERE    stt.wType = 'KPI_BOOKING_AGENT_RATIO_FACTOR'
                         ),
                    cteRatio
                      AS ( SELECT   IIF(@sTotalAgentCnt = 0, 0, CAST(COUNT(1) AS NUMERIC(18,
                                                              4))
                                    / CAST(@sTotalAgentCnt AS NUMERIC(18, 4))
                                    * MAX(wFactor)) * 100 AS BookingAgentRatio
                           FROM     #sTmpAgentList_KPI tal
                                    INNER JOIN cteBookingData cbd ON ( cbd.wReqAgentCodeIn = tal.wAgentCodeIn )
                                    JOIN cteRatioFactor ON 1 = 1
                         )
                SELECT  @sKPI_BOOKING_AGENT_RATIO = ISNULL(MAX(stt.wPoint), 0)
                FROM    #sTeamTarget_KPI AS stt
                        JOIN cteRatio ON 1 = 1
                WHERE   stt.wType = 'KPI_BOOKING_AGENT_RATIO'
                        AND BookingAgentRatio >= stt.wTarget
                        AND @sTeamGroupID = 'PLAYER';

	   -- KPI 轉碼倍數
            WITH    cteRollingRatio
                      AS ( SELECT   IIF(ISNULL(SUM(wCreditAmt
                                                   + wCreditCapitalAmt
                                                   + wCreditAmtYellow
                                                   + wCreditAmtForeign), 0) = 0, 0, ( ISNULL(SUM(ISNULL(tala.wRollingHKD,
                                                              0)), 0)
                                                              / SUM(wCreditAmt
                                                              + wCreditCapitalAmt
                                                              + wCreditAmtYellow
                                                              + wCreditAmtForeign) ))
                                    * 100 AS RollingRatio
                           FROM     #sTmpAgentListAmt_KPI tala
                         )
                SELECT  @sKPI_ROLLIG_RATIO = ISNULL(MAX(stt.wPoint), 0)
                FROM    #sTeamTarget_KPI AS stt
                        JOIN cteRollingRatio ON 1 = 1
                WHERE   stt.wType = 'KPI_ROLLIG_RATIO'
                        AND RollingRatio >= stt.wTarget;

            SET @sKPI_CREDIT = @sKPI_NEW_MARKER_AGENT * 0.5
                + @sKPI_BOOKING_AGENT_RATIO * 0.5 + @sKPI_ROLLIG_RATIO * 0.5;

            SET @sKPI_TOTAL = @sKPI_AREA * 0.2 + @sKPI_PRODUCT * 0.2
                + @sKPI_ONDUTY * 0.25 + @sKPI_INPLACE * 0.25 + @sKPI_CREDIT
                * 0.1;

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_AREA' ,
                            'KPI_AREA' ,
                            N'地區' ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_AREA ,
                            '';

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_PRODUCT' ,
                            'KPI_PRODUCT' ,
                            N'產品' ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_PRODUCT ,
                            '';

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_ONDUTY' ,
                            'KPI_ONDUTY' ,
                            N'比例' ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_ONDUTY ,
                            '';

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_INPLACE' ,
                            'KPI_INPLACE' ,
                            N'場次' ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_INPLACE ,
                            '';

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_CREDIT_BOOKING' ,
                            CASE WHEN @sTeamGroupID = 'AGENT'
                                 THEN 'KPI_CREDIT'
                                 ELSE 'KPI_BOOKING'
                            END ,
                            CASE WHEN @sTeamGroupID = 'AGENT' THEN N'新批額'
                                 ELSE N'預約'
                            END ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_CREDIT ,
                            '';

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_TOTAL' ,
                            'KPI_TOTAL' ,
                            N'工作總分' ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_TOTAL ,
                            '';

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_NEW_MARKER_AGENT' ,
                            'KPI_NEW_MARKER_AGENT' ,
                            N'新批額' ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_NEW_MARKER_AGENT ,
                            '';

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_BOOKING_AGENT_RATIO' ,
                            'KPI_BOOKING_AGENT_RATIO' ,
                            N'預約比例' ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_BOOKING_AGENT_RATIO ,
                            '';

            INSERT  INTO #sRtnTable_KPI
                    ( wTabType ,
                      wGroupType ,
                      wGroupCode ,
                      wGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList
						
                    )
                    SELECT  'Top' ,
                            'KPI_ROLLIG_RATIO' ,
                            'KPI_ROLLIG_RATIO' ,
                            N'轉碼倍數' ,
                            0 ,
                            0 ,
                            0 ,
                            @sKPI_ROLLIG_RATIO ,
                            '';
        END;

        SET @pRtnTable = ( SELECT   wTabType ,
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
                           FROM     #sRtnTable_KPI
                         FOR
                           XML RAW('Record') ,
                               ROOT('DataSet')
                         );

        IF @pIsRtn = 'Y'
            BEGIN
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
                FROM    #sRtnTable_KPI;
            END;

        IF OBJECT_ID('tempdb..#sTmpAgentList_KPI') IS NOT NULL
            DROP TABLE #sTmpAgentList_KPI;
        IF OBJECT_ID('tempdb..#sTmpGrpLevelList_KPI') IS NOT NULL
            DROP TABLE #sTmpGrpLevelList_KPI;
        IF OBJECT_ID('tempdb..#sRtnTable_KPI') IS NOT NULL
            DROP TABLE #sRtnTable_KPI;
        IF OBJECT_ID('tempdb..#sTmpAgentListAmt_KPI') IS NOT NULL
            DROP TABLE #sTmpAgentListAmt_KPI;
        IF OBJECT_ID('tempdb..#sTmpCurrRate_KPI') IS NOT NULL
            DROP TABLE #sTmpCurrRate_KPI;
        IF OBJECT_ID('tempdb..#sSettlePeriod_KPI') IS NOT NULL
            DROP TABLE #sSettlePeriod_KPI;
        IF OBJECT_ID('tempdb..#sTmpRtnTable_KPI') IS NOT NULL
            DROP TABLE #sTmpRtnTable_KPI;
        IF OBJECT_ID('tempdb..#sTeamTarget_KPI') IS NOT NULL
            DROP TABLE #sTeamTarget_KPI;
    END;

















GO
