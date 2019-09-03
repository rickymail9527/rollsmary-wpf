SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentList_DataAnalysisDtl]
    (
      /*
		EXEC [spq].[GetMD_AgentList_DataAnalysisDtl] 1000000124,'201510','','Area_Foreign'

		版面:市場系統-->客戶數據分析-->餅狀圖點擊獲取戶口列表
	*/
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pGroupCode VARCHAR(50) ,
      @pRole VARCHAR(10) ,
      @pTeamRID BIGINT
    )
AS
    BEGIN
        --DECLARE @sUseArch VARCHAR(1)

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sCurMonthStartDate DATE ,
            @sCurMonthEndDate DATE ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sTotalAgentCnt INT ,
            @sTotalRollingHKD NUMERIC(18, 4) ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001' ,
            @sCurYearMthBeforeSixMth VARCHAR(6),
			@sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheAgentContact VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1),
			@sUseArcheIOUTran VARCHAR(1),
			@sUseArcheTeamMembers VARCHAR(1);

        CREATE TABLE #sTmpAgentList
            (
              wUsrRiD BIGINT ,
              wRole VARCHAR(10) ,
              wAgentCodeIn VARCHAR(14)
            );

	-- 跟進戶口
        CREATE TABLE #sTmpAgentListAmt
            (
              wAgentCodeIn VARCHAR(14) ,
              wRollingHKD NUMERIC(18, 4) ,--轉碼數，包括下線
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
              wIsContact VARCHAR(1) , --Y表示已經接觸,N表示沒接觸過
              wCapitalAmt NUMERIC(18, 4)
            );

	--跟進戶口的下線
        CREATE TABLE #sTmpGrpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wUsrRiD BIGINT ,
              wRole VARCHAR(10),
	       );

	--當前港幣的匯率
        CREATE TABLE #sTmpCurrRate
            (
              wCurrCode VARCHAR(3) ,
              wFxRate DECIMAL(18, 6)
            );

	--當前整年的時間
        CREATE TABLE #sSettlePeriod
            (
              wYear VARCHAR(4) ,
              wMonth VARCHAR(2) ,
              wStartDate DATE ,
              wEndDate DATE ,
              wStartDateTime DATETIME2(7) ,
              wEndDateTime DATETIME2(7)
            );

	--返回的table
        DECLARE @sRtnAgentList TABLE
            (
              wAgentCodeIn VARCHAR(14)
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

        INSERT  INTO #sSettlePeriod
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
		
		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@sCurYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheTeamMembers OUTPUT;

		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheIOUTran OUTPUT;

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheAgentContact OUTPUT;

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;							

	--當前所有貨幣換成港幣的匯率
        INSERT  INTO #sTmpCurrRate
                ( wCurrCode ,
                  wFxRate
                )
                SELECT  wCurrCode ,
                        wFxRate
                FROM    dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '')

	--獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)

        --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'))

	; WITH    cteAllTeamMembers
                  AS ( SELECT   wUsrRID ,
                                wRole ,
                                wTeamRID ,
                                wStatus ,
                                wYearMth
                       FROM     dbo.eTeamMembers AS etm WITH ( NOLOCK )
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND etm.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND etm.wYearMth = @sCurYearMth
                                     )
                                )
                                AND etm.wStatus = 'A'
                                AND etm.wTeamRID = @pTeamRID
                                AND etm.wRole = 'MEMBER'
                       UNION ALL
                       SELECT   wUsrRID ,
                                wRole ,
                                wTeamRID ,
                                wStatus ,
                                wYearMth
                       FROM     arch.vwTeamMembers AS vtm WITH ( NOLOCK )
                       WHERE    @sUseArcheTeamMembers = 'Y'
                                AND @sIsCurrent = 'N'
                                AND vtm.wYearMth = @sCurYearMth
                                AND vtm.wStatus = 'A'
                                AND vtm.wTeamRID = @pTeamRID
                                AND vtm.wRole = 'MEMBER'
                     ),
                cteAllAgentFollow
                  AS ( SELECT   maf.wAgentCodeIn ,
                                maf.wStatus ,
                                maf.wOrgRID
                       FROM     mAgentFollow AS maf WITH ( NOLOCK )
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND maf.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND maf.wYearMth = @sCurYearMth
                                     )
                                )
                                AND maf.wStatus = 'A'
                                AND maf.wTeamRid = @pTeamRID
                     ),
                cteAllAgentFollowDtl
                  AS ( SELECT   mafd.wAgentFollowRid ,
                                mafd.wUsrRid
                       FROM     mAgentFollowDtl AS mafd WITH ( NOLOCK )
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND mafd.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND mafd.wYearMth = @sCurYearMth
                                     )
                                )
                                AND mafd.wStatus = 'A'
                     )
            INSERT  INTO #sTmpAgentList
                    ( wUsrRiD ,
                      wRole ,
                      wAgentCodeIn
                    )
                    SELECT  etm.wUsrRID ,
                            etm.wRole ,
                            maf.wAgentCodeIn
                    FROM    cteAllTeamMembers etm WITH ( NOLOCK )
                            INNER JOIN cteAllAgentFollowDtl mafd WITH ( NOLOCK ) ON mafd.wUsrRid = etm.wUsrRID
                            INNER JOIN cteAllAgentFollow maf WITH ( NOLOCK ) ON maf.wOrgRID = mafd.wAgentFollowRid
                            INNER JOIN dbo.mAgent ma WITH ( NOLOCK ) ON ma.wAgentCodeIn = maf.wAgentCodeIn
                    WHERE   etm.wTeamRID = @pTeamRID
                            AND ( ( @pRole = 'MEMBER'
                                    AND etm.wUsrRID = @pUsrRid
                                  )
                                  OR ( @pRole = 'VP'
                                       OR @pRole = 'DIRECTOR'
                                       OR @pRole = 'MANAGER'
                                       OR @pRole = 'LEADER'
                                     )
                                )
                            AND ( @pLineGrp = ''
                                  OR ma.wLineGrp = @pLineGrp
                                  OR ma.wViewGrp = @pLineGrp
                                )
                    GROUP BY etm.wUsrRID ,
                            etm.wRole ,
                            maf.wAgentCodeIn;

	--獲取戶口的所有下線
        INSERT  INTO #sTmpGrpLevelList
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
                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
                WHERE   mal.wEffectYearMth <= @sCurYearMth
                        AND ( ISNULL(mal.wExpireYearMth, '') >= @sCurYearMth
                              OR ISNULL(mal.wExpireYearMth, '') = ''
                            );

	--總戶口數
        SELECT  @sTotalAgentCnt = ISNULL(COUNT(DISTINCT wAgentCodeIn), 0)
        FROM    #sTmpAgentList tal;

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
                FROM    #sTmpAgentList sa
                GROUP BY sa.wAgentCodeIn

	--入場和借貸才需要判斷是否有批額(wIsCredit = 'Y'表示有批額,否則表示無批額)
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
                                                              [wCapitalAmt] ) ) pv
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
                                                  END)	     --股本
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
                    OR rt.wCreditAmtYellow > 0
                    OR rt.wCreditAmtForeign > 0, 'Y', 'N') ,
                    sa.wCapitalAmt = rt.wCapitalAmt
            FROM    #sTmpAgentListAmt sa
                    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn
	
	--接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 
	--判斷是否過期
	
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@sCurMonthEndDate, '1900-01-01'))
	
	;
        WITH    ctemAgentIOU
                  AS ( SELECT   tala.wAgentCodeIn ,
                                ( CASE WHEN DATEADD(DAY, iou.wCreditDay - 1,
                                                    ISNULL(iou.wCheckOutDateTime,
                                                           iou.wCurDateTime)) < @sCurMonthEndDate
                                            AND iou.wCheckOutDateTime IS NOT NULL
                                       THEN 'Y'
                                       ELSE 'N'
                                  END ) AS wIsOverdue ,
                                ( DATEDIFF(DAY, iou.wCurDateTime,
                                           @sCurMonthEndDate)
                                  - ISNULL(iou.wCreditDay, 0) + 1 ) AS wDayPassed
                       FROM     #sTmpAgentListAmt tala
                                INNER JOIN dbo.eIOUTran iou WITH ( NOLOCK ) ON tala.wAgentCodeIn = iou.wAgentCodeIn
                                                              AND iou.wTranType IN (
                                                              'SO', 'IO',
                                                              'CIO' ,'PO')
                                                              AND ( iou.wLastSettleDate > @sCurMonthEndDate
                                                              OR iou.wStatus = 'O'
                                                              )
                                                              AND ISNULL(iou.wCheckOutDateTime,
                                                              iou.wCurDateTime) < @sCurMonthEndDate
                       UNION ALL
                       SELECT   tala.wAgentCodeIn ,
                                ( CASE WHEN DATEADD(DAY, aiou.wCreditDay - 1,
                                                    ISNULL(aiou.wCheckOutDateTime,
                                                           aiou.wCurDateTime)) < @sCurMonthEndDate
                                            AND aiou.wCheckOutDateTime IS NOT NULL
                                       THEN 'Y'
                                       ELSE 'N'
                                  END ) AS wIsOverdue ,
                                ( DATEDIFF(DAY, aiou.wCurDateTime,
                                           @sCurMonthEndDate)
                                  - ISNULL(aiou.wCreditDay, 0) + 1 ) AS wDayPassed
                       FROM     #sTmpAgentListAmt tala
                                INNER JOIN arch.vwIOUTran aiou WITH ( NOLOCK ) ON @sUseArcheIOUTran = 'Y'
														      AND tala.wAgentCodeIn = aiou.wAgentCodeIn
                                                              AND aiou.wTranType IN (
                                                              'SO', 'IO',
                                                              'CIO' ,'PO')
                                                              AND ( aiou.wLastSettleDate > @sCurMonthEndDate
                                                              OR aiou.wStatus = 'O'
                                                              )
                                                              AND ISNULL(aiou.wCheckOutDateTime,
                                                              aiou.wCurDateTime) < @sCurMonthEndDate
                       UNION ALL
                       SELECT   tala.wAgentCodeIn ,
                                ( CASE WHEN DATEADD(DAY, iousp.wCreditDay - 1,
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
                       FROM     #sTmpAgentListAmt tala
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
                                ( CASE WHEN DATEADD(DAY, aiousp.wCreditDay - 1,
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
                       FROM     #sTmpAgentListAmt tala
                                INNER JOIN arch.vwSpecialIOUTran aiousp WITH ( NOLOCK ) ON tala.wAgentCodeIn = aiousp.wAgentCodeIn
                                                              AND aiousp.wTranType IN (
                                                              'SO', 'IO',
                                                              'CIO' )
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
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteAgentIOUGroup ai ON ai.wAgentCodeIn = tala.wAgentCodeIn
                                                     AND RN = 1


	--轉碼數和轉碼倍數   轉碼倍數 = 轉碼數/批額數
	;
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
                       FROM     dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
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
                                                    + wCreditAmtYellow
                                                    + wCreditAmtForeign, 0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                    / ( wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow
                        + wCreditAmtForeign ))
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
                    LEFT JOIN cteHaveRollTranAgent hrta ON hrta.wLvlAgentCodeIn = tala.wAgentCodeIn

	--Top和接觸才需要判斷是否 聯絡（接觸） 過,wIsContact = 'Y'表示有接觸過，否則沒接觸過
	--判斷Agent是否接觸過

	--SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime)

	;WITH    cteAgentContactCurrentMonth
                  AS ( SELECT   ac.wAgentCodeIn
                       FROM     dbo.eAgentContact ac
                                INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                       WHERE    ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                    AND     @sCurMonthEndDateTime
                                AND ac.wStatus = 'A'
                       GROUP BY ac.wAgentCodeIn

                       UNION ALL

                       SELECT   ac.wAgentCodeIn
                       FROM     arch.vwAgentContact ac
                                INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                       WHERE    @sUseArcheAgentContact = 'Y'
                                AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
                                AND ac.wStatus = 'A'
                       GROUP BY ac.wAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wIsContact = IIF(accm.wAgentCodeIn IS NULL, 'N', 'Y')
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteAgentContactCurrentMonth accm ON accm.wAgentCodeIn = tala.wAgentCodeIn;
	


	--業績(Achieve)
	--業績 --> 地區分佈     (跟進戶口[澳門] / [菲律賓] / [轉國] / [澳洲] / [越南] / [海外團] 分佈% (HKD) )
        IF @pGroupCode LIKE 'Area_%'
            BEGIN
                IF @pGroupCode <> 'Area_Foreign'
                    BEGIN
			;
                        WITH    cteData
                                  AS ( SELECT   otds.wCompNo ,
                                                tl.wLvlAgentCodeIn
                                       FROM     opt.eOPTranDtlSection otds
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                       WHERE    otds.wStatusOperate NOT IN (
                                                '4', '9' )
                                                AND SUBSTRING(otds.wPeriodCodeIn,
                                                              4, 6) = @sCurYearMth
                                       GROUP BY otds.wCompNo ,
                                                tl.wLvlAgentCodeIn
                                       UNION ALL
                                       SELECT   mabrd.wCompNo ,
                                                tl.wLvlAgentCodeIn
                                       FROM     dbo.mAgentBalRollingDay mabrd
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                       WHERE    mabrd.wYearMth = @sCurYearMth
                                       GROUP BY mabrd.wCompNo ,
                                                tl.wLvlAgentCodeIn
                                     )
                            INSERT  INTO @sRtnAgentList
                                    ( wAgentCodeIn
                                    )
                                    SELECT  cd.wLvlAgentCodeIn
                                    FROM    cteData cd
                                            LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = cd.wCompNo
                                            LEFT JOIN dbo.mLookUp mlu WITH ( NOLOCK ) ON mlu.wType = 'COUNTRY'
                                                              AND mlu.wCode = c.wLocation
                                    WHERE   ( c.wLocationGrp IN ( 'aust01',
                                                              'aust02' )
                                              AND @pGroupCode = 'Area_Australia'
                                            )
                                            OR --澳洲
                                            ( c.wLocationGrp = 'kor01'
                                              AND @pGroupCode = 'Area_Korea'
                                            )
                                            OR --轉國
                                            ( c.wLocationGrp = 'mac01'
                                              AND @pGroupCode = 'Area_Macau'
                                            )
                                            OR --澳門
                                            ( c.wLocationGrp IN ( 'philip01',
                                                              'philip02' )
                                              AND @pGroupCode = 'Area_Philippines'
                                            )
                                            OR --菲律賓
                                            ( c.wLocationGrp = 'viet01'
                                              AND @pGroupCode = 'Area_Vietnam'
                                            ) --越南
                                    GROUP BY cd.wLvlAgentCodeIn;
                    END;


		--業績 --> 地區分佈 --> 海外團
                IF @pGroupCode = 'Area_Foreign'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                WHERE   mabrd.wForeignTranHKD > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;
            END;


	--業績 --> 產品分佈    (跟進戶口[A數] / [B數] / [人民幣] / [營運] / [電投] 分佈% (HKD)  (A為單純A數, B為單純B數, 電投包含電投A & B))   
        IF @pGroupCode LIKE 'Product_%'
            BEGIN
		--A數
                IF @pGroupCode = 'Product_Rolling_A'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                WHERE   mabrd.wRollingAPlayHKD > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

		--B數
                IF @pGroupCode = 'Product_Rolling_B'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                WHERE   mabrd.wRollingBPlayHKD > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

		--電投
                IF @pGroupCode = 'Product_Rolling_Tel'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                WHERE   ( mabrd.wTelAPlayHKD
                                          + mabrd.wTelBPlayHKD ) > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

		--營運
                IF @pGroupCode = 'Product_Rolling_Op'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;
	
		--人民幣
                IF @pGroupCode = 'Product_Rolling_CNY'
                    BEGIN
			;
                        WITH    cteData
                                  AS ( SELECT   tl.wLvlAgentCodeIn
                                       FROM     opt.eOPTranDtlSection otds
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                       WHERE    otds.wStatusOperate NOT IN (
                                                '4', '9' )
                                                AND SUBSTRING(otds.wPeriodCodeIn,
                                                              4, 6) = @sCurYearMth
                                                AND otds.wSettleCurrCode = 'CNY'
                                       GROUP BY tl.wLvlAgentCodeIn
                                       UNION ALL
                                       SELECT   tl.wLvlAgentCodeIn
                                       FROM     dbo.mAgentBalRollingDay mabrd
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                       WHERE    mabrd.wYearMth = @sCurYearMth
                                                AND mabrd.wCurrCode = 'CNY'
                                       GROUP BY tl.wLvlAgentCodeIn
                                     )
                            INSERT  INTO @sRtnAgentList
                                    ( wAgentCodeIn
                                    )
                                    SELECT  d.wLvlAgentCodeIn
                                    FROM    cteData d
                                    WHERE   @pGroupCode = 'Product_Rolling_CNY'
                                    GROUP BY d.wLvlAgentCodeIn;
                    END;
            END;



	--業績 --> 現金及借貸業績比例     (跟進戶口現金轉碼 及 MARKER轉碼比例 (股本, 月息, HOLD佣出M 視為現金) (HKD))
        IF @pGroupCode LIKE 'RollingCashAndMarker_%'
            BEGIN
                IF @pGroupCode = 'RollingCashAndMarker_Cash'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                WHERE   ( mabrd.wRollingAPlayTypeCHKD
                                          + mabrd.wRollingAPlayTypeMIHKD
                                          + mabrd.wRollingBPlayTypeCHKD
                                          + mabrd.wRollingBPlayTypeMIHKD ) > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode = 'RollingCashAndMarker_Marker'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                WHERE   ( mabrd.wRollingAPlayTypeSHKD
                                          + mabrd.wRollingAPlayTypeIHKD
                                          + mabrd.wRollingAPlayTypeCIHKD
                                          + mabrd.wRollingBPlayTypeSHKD
                                          + mabrd.wRollingBPlayTypeIHKD
                                          + mabrd.wRollingBPlayTypeCIHKD ) > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;
            END;

	
	--業績 --> 海外團出團次數       (跟進戶口本年度每月出團次數及獨立戶口數)
        IF @pGroupCode LIKE 'ForeignTourCnt_%'
            BEGIN
		;
                WITH    cteData
                          AS ( SELECT   CAST(sp.wMonth AS INT) AS wMonth ,
                                        tl.wLvlAgentCodeIn
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN mForeignTour ft WITH ( NOLOCK ) ON DATEPART(MONTH,
                                                              ft.wStartDate) = sp.wMonth
                                                              AND DATEPART(YEAR,
                                                              ft.wStartDate) = SUBSTRING(@sCurYearMth,
                                                              1, 4)
                                        LEFT JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = ft.wAgentCodeIn
                               GROUP BY CAST(sp.wMonth AS INT) ,
                                        tl.wLvlAgentCodeIn
                             )
                    INSERT  INTO @sRtnAgentList
                            ( wAgentCodeIn
                            )
                            SELECT  cd.wLvlAgentCodeIn
                            FROM    cteData cd
                            WHERE   CONCAT('ForeignTourCnt_', cd.wMonth) = @pGroupCode;
            END;
		
	--業績 --> 澳門產品分佈  和  馬尼拉產品分佈      跟進戶口澳門區  和  馬尼拉區[A數] / [B數] / [人民幣] / [營運] / [電投] 分佈% (HKD)  (A為單純A數, B為單純B數, 電投包含電投A & B)
        IF @pGroupCode LIKE 'AreaMacauProduct_%'
            OR @pGroupCode LIKE 'AreaManilaProduct_%'
            BEGIN
                IF @pGroupCode IN ( 'AreaMacauProduct_Rolling_A',
                                    'AreaManilaProduct_Rolling_A' )
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                WHERE   mabrd.wRollingAPlayHKD > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                        AND ( ( c.wLocationGrp = 'mac01'
                                                AND @pGroupCode = 'AreaMacauProduct_Rolling_A'
                                              )
                                              OR --澳門 A數
                                              ( c.wLocationGrp IN ( 'philip01',
                                                              'philip02' )
                                                AND @pGroupCode = 'AreaManilaProduct_Rolling_A'
                                              )
                                            ) --馬尼拉 A數
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode IN ( 'AreaMacauProduct_Rolling_B',
                                    'AreaManilaProduct_Rolling_B' )
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                WHERE   mabrd.wRollingBPlayHKD > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                        AND ( ( c.wLocationGrp = 'mac01'
                                                AND @pGroupCode = 'AreaMacauProduct_Rolling_B'
                                              )
                                              OR --澳門 B數
                                              ( c.wLocationGrp IN ( 'philip01',
                                                              'philip02' )
                                                AND @pGroupCode = 'AreaManilaProduct_Rolling_B'
                                              )
                                            ) --馬尼拉 B數
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode IN ( 'AreaMacauProduct_Tel',
                                    'AreaManilaProduct_Tel' )
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                WHERE   ( mabrd.wTelAPlayHKD
                                          + mabrd.wTelBPlayHKD ) > 0
                                        AND mabrd.wYearMth = @sCurYearMth
                                        AND ( ( c.wLocationGrp = 'mac01'
                                                AND @pGroupCode = 'AreaMacauProduct_Tel'
                                              )
                                              OR --澳門 營運
                                              ( c.wLocationGrp IN ( 'philip01',
                                                              'philip02' )
                                                AND @pGroupCode = 'AreaManilaProduct_Tel'
                                              )
                                            ) --馬尼拉 營運
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode IN ( 'AreaMacauProduct_Rolling_Op',
                                    'AreaManilaProduct_Rolling_Op' )
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                                WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                        AND ( ( c.wLocationGrp = 'mac01'
                                                AND @pGroupCode = 'AreaMacauProduct_Rolling_Op'
                                              )
                                              OR --澳門 營運
                                              ( c.wLocationGrp IN ( 'philip01',
                                                              'philip02' )
                                                AND @pGroupCode = 'AreaManilaProduct_Rolling_Op'
                                              )
                                            ) --馬尼拉 營運
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode IN ( 'AreaMacauProduct_Rolling_CNY',
                                    'AreaManilaProduct_Rolling_CNY' )
                    BEGIN 
			;
                        WITH    cteData
                                  AS ( SELECT   tl.wLvlAgentCodeIn
                                       FROM     opt.eOPTranDtlSection otds
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                                       WHERE    otds.wStatusOperate NOT IN (
                                                '4', '9' )
                                                AND SUBSTRING(otds.wPeriodCodeIn,
                                                              4, 6) = @sCurYearMth
                                                AND otds.wSettleCurrCode = 'CNY'
                                                AND ( ( c.wLocationGrp = 'mac01'
                                                        AND @pGroupCode = 'AreaMacauProduct_Rolling_CNY'
                                                      )
                                                      OR --澳門 人民幣
                                                      ( c.wLocationGrp IN (
                                                        'philip01', 'philip02' )
                                                        AND @pGroupCode = 'AreaManilaProduct_Rolling_CNY'
                                                      )
                                                    ) --馬尼拉 人民幣
                                       GROUP BY tl.wLvlAgentCodeIn
                                       UNION ALL
                                       SELECT   tl.wLvlAgentCodeIn
                                       FROM     dbo.mAgentBalRollingDay mabrd
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                       WHERE    mabrd.wYearMth = @sCurYearMth
                                                AND mabrd.wCurrCode = 'CNY'
                                                AND ( ( c.wLocationGrp = 'mac01'
                                                        AND @pGroupCode = 'AreaMacauProduct_Rolling_CNY'
                                                      )
                                                      OR --澳門 人民幣
                                                      ( c.wLocationGrp IN (
                                                        'philip01', 'philip02' )
                                                        AND @pGroupCode = 'AreaManilaProduct_Rolling_CNY'
                                                      )
                                                    ) --馬尼拉 人民幣
                                       GROUP BY tl.wLvlAgentCodeIn
                                     )
                            INSERT  INTO @sRtnAgentList
                                    ( wAgentCodeIn
                                    )
                                    SELECT  d.wLvlAgentCodeIn
                                    FROM    cteData d
                                    GROUP BY d.wLvlAgentCodeIn;
                    END;
            END;



	--業績 --> 海外廳轉碼分佈  除了澳門和菲律賓 之外的都是海外廳  其中 澳洲包括（澳洲和澳洲HKD），菲律賓包括 菲律賓和馬尼拉
        IF @pGroupCode LIKE 'AreaOversea_%'
            BEGIN
		;
                WITH    cteData
                          AS ( SELECT   otds.wCompNo ,
                                        tl.wLvlAgentCodeIn
                               FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                               WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                               GROUP BY otds.wCompNo ,
                                        tl.wLvlAgentCodeIn
                               UNION ALL
                               SELECT   mabrd.wCompNo ,
                                        tl.wLvlAgentCodeIn
                               FROM     dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                               WHERE    c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND mabrd.wYearMth = @sCurYearMth
                               GROUP BY mabrd.wCompNo ,
                                        tl.wLvlAgentCodeIn
                             )
                    INSERT  INTO @sRtnAgentList
                            ( wAgentCodeIn
                            )
                            SELECT  cd.wLvlAgentCodeIn
                            FROM    cteData cd
                                    LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = cd.wCompNo
                                    LEFT JOIN dbo.mLookUp mlu WITH ( NOLOCK ) ON mlu.wType = 'COUNTRY'
                                                              AND mlu.wCode = c.wLocation
                            WHERE   ( c.wLocationGrp IN ( 'aust01', 'aust02' )
                                      AND @pGroupCode = 'AreaOversea_Aust'
                                    )
                                    OR  --澳洲
                                    ( c.wLocationGrp = 'kor01'
                                      AND @pGroupCode = 'AreaOversea_Korea'
                                    )
                                    OR --韓國
                                    ( c.wLocationGrp = 'viet01'
                                      AND @pGroupCode = 'AreaOversea_Vietnam'
                                    ) --越南
                            GROUP BY cd.wLvlAgentCodeIn;
            END;



	--業績 --> 海外廳產品分佈
        IF @pGroupCode LIKE 'AreaOverseaProduct_%'
            BEGIN
                IF @pGroupCode = 'AreaOverseaProduct_Rolling_A'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                WHERE   mabrd.wRollingAPlayHKD > 0
                                        AND c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode = 'AreaOverseaProduct_Rolling_B'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                WHERE   mabrd.wRollingBPlayHKD > 0
                                        AND c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode = 'AreaOverseaProduct_Rolling_Tel'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                WHERE   ( mabrd.wTelAPlayHKD
                                          + mabrd.wTelBPlayHKD ) > 0
                                        AND c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND mabrd.wYearMth = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode = 'AreaOverseaProduct_Rolling_Op'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tl.wLvlAgentCodeIn
                                FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                                WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                GROUP BY tl.wLvlAgentCodeIn;
                    END;

                IF @pGroupCode = 'AreaOverseaProduct_Rolling_CNY'
                    BEGIN
			;
                        WITH    cteData
                                  AS ( SELECT   tl.wLvlAgentCodeIn
                                       FROM     opt.eOPTranDtlSection otds
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                                       WHERE    otds.wStatusOperate NOT IN (
                                                '4', '9' )
                                                AND SUBSTRING(otds.wPeriodCodeIn,
                                                              4, 6) = @sCurYearMth
                                                AND otds.wSettleCurrCode = 'CNY'
                                                AND c.wLocationGrp NOT IN (
                                                'mac01', 'philip01',
                                                'philip02' )
                                       GROUP BY tl.wLvlAgentCodeIn
                                       UNION ALL
                                       SELECT   tl.wLvlAgentCodeIn
                                       FROM     dbo.mAgentBalRollingDay mabrd
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                                       WHERE    mabrd.wYearMth = @sCurYearMth
                                                AND mabrd.wCurrCode = 'CNY'
                                                AND c.wLocationGrp NOT IN (
                                                'mac01', 'philip01',
                                                'philip02' )
                                       GROUP BY tl.wLvlAgentCodeIn
                                     )
                            INSERT  INTO @sRtnAgentList
                                    ( wAgentCodeIn
                                    )
                                    SELECT  d.wLvlAgentCodeIn
                                    FROM    cteData d
                                    GROUP BY d.wLvlAgentCodeIn;
                    END;
            END;



	--入場(PlaceIn)
	--入場-->本月入場     (跟進戶口本月已入場(帳房轉碼卡)及未入場獨立戶口%)
        IF @pGroupCode LIKE 'CurYearMthPlaceIn_%'
            BEGIN
                INSERT  INTO @sRtnAgentList
                        ( wAgentCodeIn
                        )
                        SELECT  tala.wAgentCodeIn
                        FROM    #sTmpAgentListAmt tala
                        WHERE   ( tala.wIsPlaceIn = 'N'
                                  AND @pGroupCode = 'CurYearMthPlaceIn_NoPlaceIn'
                                )
                                OR --未入場
                                ( tala.wIsPlaceIn = 'Y'
                                  AND @pGroupCode = 'CurYearMthPlaceIn_YesPlaceIn'
                                ) --已入場
                        GROUP BY tala.wAgentCodeIn;
            END;



	--入場-->批額入場      (跟進戶口有批額本月已入場及未入場獨立戶口%)
        IF @pGroupCode LIKE 'CreditPlaceIn_NoPlaceIn_%'
            BEGIN
                INSERT  INTO @sRtnAgentList
                        ( wAgentCodeIn
                        )
                        SELECT  tala.wAgentCodeIn
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND ( ( tala.wIsPlaceIn = 'N'
                                        AND @pGroupCode = 'CreditPlaceIn_NoPlaceIn'
                                      )
                                      OR --未入場
                                      ( tala.wIsPlaceIn = 'Y'
                                        AND @pGroupCode = 'CreditPlaceIn_YesPlaceIn'
                                      )
                                    ) --已入場
                        GROUP BY tala.wAgentCodeIn;
            END;



	--入場-->現金及借貸入場       (跟進戶口已入場有批額及無批額戶口獨立戶口%)
        IF @pGroupCode LIKE 'CashAndMarkerPlaceIn_%'
            BEGIN
                INSERT  INTO @sRtnAgentList
                        ( wAgentCodeIn
                        )
                        SELECT  tala.wAgentCodeIn
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsPlaceIn = 'Y'
                                AND ( ( tala.wIsCredit = 'N'
                                        AND @pGroupCode = 'CashAndMarkerPlaceIn_Cash'
                                      )
                                      OR --現金
                                      ( tala.wIsCredit = 'Y'
                                        AND @pGroupCode = 'CashAndMarkerPlaceIn_Marker'
                                      )
                                    ) --借貸
                        GROUP BY tala.wAgentCodeIn;
            END;



	--入場-->類別       (跟進戶口已入場[WALKIN] 及 [預約] 次數入場%      已經有trip的接觸是預約，在接觸的時候新增的trip是WALKIN)
        IF @pGroupCode LIKE 'TripType_%'
            BEGIN
		;
                WITH    cteAllTripDtl
                          AS ( SELECT   RowID ,
                                        wTripRid ,
                                        wTableRid ,
                                        wTableName ,
                                        wStatus
                               FROM     dbo.eTripDtl AS etd WITH ( NOLOCK )
                               UNION ALL
                               SELECT   RowID ,
                                        wTripRid ,
                                        wTableRid ,
                                        wTableName ,
                                        wStatus
                               FROM     arch.vwTripDtl AS vtd WITH ( NOLOCK )
                             ),
                        cteAllTrip
                          AS ( SELECT   RowID ,
                                        wType ,
                                        wStatus
                               FROM     dbo.eTrip AS etd WITH ( NOLOCK )
                               UNION ALL
                               SELECT   RowID ,
                                        wType ,
                                        wStatus
                               FROM     arch.vwTrip AS vtd WITH ( NOLOCK )
                             ),
                        cteRollTranAgent
                          AS ( SELECT   tgll.wAgentCodeIn ,
                                        tgll.wLvlAgentCodeIn ,
                                        rt.RowID, 
										rt.wTranNo
                               FROM     dbo.eRollTran rt WITH ( NOLOCK ) --因為是即時的，所以不需要算vwRollTran
                                        INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                               WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                               UNION ALL
                               SELECT   tgll.wAgentCodeIn ,
                                        tgll.wLvlAgentCodeIn ,
                                        vrt.RowID,
										vrt.wTranNo
                               FROM     arch.vwRollTran vrt WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = vrt.wAgentCodeIn
                               WHERE    SUBSTRING(vrt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                             ),
                        cteWinLossTran
                          AS ( SELECT   cwlt.wRollTranNo ,
                                        cwlt.RowID
                               FROM     dbo.eCustWinLossTran cwlt WITH ( NOLOCK )
                               UNION ALL
                               SELECT   vcwlt.wRollTranNo ,
                                        vcwlt.RowID
                               FROM     arch.vwCustWinLossTran vcwlt WITH ( NOLOCK )
                             ),
                        cteTripAgentCnt
                          AS ( SELECT DISTINCT
                                        t.wType ,
                                        rta.wLvlAgentCodeIn
                               FROM     cteAllTrip t WITH ( NOLOCK )
                                        INNER JOIN cteAllTripDtl td WITH ( NOLOCK ) ON td.wTripRid = t.RowID
                                        INNER JOIN cteWinLossTran wlt ON wlt.RowID = td.wTableRid
                                        INNER JOIN cteRollTranAgent rta ON rta.wTranNo = wlt.wRollTranNo
                               WHERE    t.wStatus = 'A'
                                        AND td.wTableName = 'eCustWinLossTran'
                                        AND td.wStatus = 'A'
                               GROUP BY t.wType, rta.wLvlAgentCodeIn
                             )
                    INSERT  INTO @sRtnAgentList
                            ( wAgentCodeIn
                            )
                            SELECT  tac.wLvlAgentCodeIn
                            FROM    cteTripAgentCnt tac
                            WHERE   ( tac.wType = 'WALKIN'
                                      AND @pGroupCode = 'TripType_Walkin'
                                    )
                                    OR --Walkin
                                    ( tac.wType = 'BOOKING'
                                      AND @pGroupCode = 'TripType_Booking'
                                    ) --預約
                            GROUP BY tac.wLvlAgentCodeIn;
            END;



	--入場-->入場禮遇     (跟進戶口已入場有CRM禮遇及無禮遇的獨立戶口%)
        IF @pGroupCode LIKE 'PlaceInGift_%'
            BEGIN
		;
                WITH    cteCRMGift
                          AS ( SELECT   tala.wAgentCodeIn
                               FROM     #sTmpAgentListAmt tala
                                        INNER JOIN #sTmpGrpLevelList tgll ON tgll.wLvlAgentCodeIn = tala.wAgentCodeIn
                                        INNER JOIN CRM.dbo.eGift gf WITH ( NOLOCK ) ON gf.wReqAgentCodeIn = tgll.wAgentCodeIn
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = gf.wCurrCode
                               WHERE    CONVERT(VARCHAR(6), CAST(gf.wDate AS DATETIME2), 112) = @sCurYearMth
                                        AND tala.wIsPlaceIn = 'Y'
                               GROUP BY tala.wAgentCodeIn
                             )
                    INSERT  INTO @sRtnAgentList
                            ( wAgentCodeIn
                            )
                            SELECT  tala.wAgentCodeIn
                            FROM    #sTmpAgentListAmt tala
                                    LEFT JOIN cteCRMGift cg ON cg.wAgentCodeIn = tala.wAgentCodeIn
                            WHERE   ( ( cg.wAgentCodeIn IS NULL
                                        AND @pGroupCode = 'PlaceInGift_NoGift'
                                      )
                                      OR --未禮遇
                                      ( cg.wAgentCodeIn IS NOT NULL
                                        AND @pGroupCode = 'PlaceInGift_YesGift'
                                      )
                                    ) --已禮遇
                                    AND tala.wIsPlaceIn = 'Y'
                            GROUP BY tala.wAgentCodeIn;
            END;



	--入場-->入場記錄      (跟進戶口[本月有入場] / [31-60天前有入場] / [61-90天前有入場] / [流失(90天以上無入場)] 獨立戶口%)
        IF @pGroupCode LIKE 'PlaceInRecord_%'
            BEGIN

	        --SELECT @sUseArch = dbo.fnGetUseArch(DATEADD(DAY, -90, @sCurDateTime))
                
                ;WITH    cteAllCustWinLossTran
                          AS ( SELECT   RowID ,
                                        wRollTranNo ,
                                        wStartTime
                               FROM     dbo.eCustWinLossTran AS ecwlt WITH ( NOLOCK )
                               WHERE    ecwlt.wStartTime BETWEEN DATEADD(DAY,
                                                              -90,
                                                              @sCurDateTime)
                                                         AND  @sCurDateTime
                               UNION ALL
                               SELECT   RowID ,
                                        wRollTranNo ,
                                        wStartTime
                               FROM     arch.vwCustWinLossTran AS vcwlt WITH ( NOLOCK )
                               WHERE    @sUseArcheCustWinLossTran = 'Y' AND vcwlt.wStartTime BETWEEN DATEADD(DAY,
                                                              -90,
                                                              @sCurDateTime)
                                                         AND  @sCurDateTime
                             ),
                        cteAllRollTran
                          AS ( SELECT   wAgentCodeIn ,
                                        wTranNo
                               FROM     dbo.eRollTran rt
                               UNION ALL
                               SELECT   wAgentCodeIn ,
                                        wTranNo
                               FROM     arch.vwRollTran vrt
                             ),
                        cteAllCheckIn
                          AS ( SELECT   rt.wAgentCodeIn ,
                                        MAX(cwlt.wStartTime) AS wStartTime
                               FROM     cteAllRollTran rt WITH ( NOLOCK )
                                        INNER JOIN cteAllCustWinLossTran cwlt
                                        WITH ( NOLOCK ) ON cwlt.wRollTranNo = rt.wTranNo
                               GROUP BY rt.wAgentCodeIn
                             ),
                        cteRollTranAgent
                          AS ( SELECT   tgll.wLvlAgentCodeIn ,
                                        ci.wStartTime AS wInDateTime  --用eCustWinLossTran算入場記錄會好點
                               FROM     cteAllCheckIn ci
                                        INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = ci.wAgentCodeIn
                             )
                    INSERT  INTO @sRtnAgentList
                            ( wAgentCodeIn
                            )
                            SELECT  tal.wAgentCodeIn
                            FROM    #sTmpAgentList tal
                                    LEFT JOIN cteRollTranAgent rta ON rta.wLvlAgentCodeIn = tal.wAgentCodeIn
                            WHERE   ( rta.wLvlAgentCodeIn IS NULL
                                      AND @pGroupCode = 'PlaceInRecord_Flow'
                                    )
                                    OR --流失
                                    ( rta.wInDateTime >= DATEADD(DAY, -61,
                                                              @sCurDateTime)
                                      AND @pGroupCode = 'PlaceInRecord_MoreSixtyOne_LessNinety'
                                    )
                                    OR --61-90前
                                    ( rta.wInDateTime >= DATEADD(DAY, -31,
                                                              @sCurDateTime)
                                      AND rta.wInDateTime < DATEADD(DAY, -61,
                                                              @sCurDateTime)
                                      AND @pGroupCode = 'PlaceInRecord_MoreThirtyOne_LessSixty'
                                    )
                                    OR --31-60天前
                                    ( rta.wInDateTime <= DATEADD(DAY, -30,
                                                              @sCurDateTime)
                                      AND @pGroupCode = N'PlaceInRecord_CurMth'
                                    ) --本月
                            GROUP BY tal.wAgentCodeIn;
            END;


	--接觸
	--接觸-->本月戶口接觸
        IF @pGroupCode LIKE 'ContactAgentCnt_%'
            BEGIN
		--未入場,沒接觸(本月)
                IF @pGroupCode = 'ContactAgentCnt_NoPlaceIn_NoContact'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsPlaceIn = 'N'
                                        AND tala.wIsContact = 'N'
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--已接觸(本月)
                IF @pGroupCode = 'ContactAgentCnt_YesContact'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsContact = 'Y'
                                GROUP BY tala.wAgentCodeIn;
                    END;
		
		--過期30天，沒接觸(本月)
                IF @pGroupCode = 'ContactAgentCnt_OverdueThirty_NoContact'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wDayPassed > 30
                                        AND tala.wIsContact = 'N'
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--已入場，沒接觸(本月)
                IF @pGroupCode = 'ContactAgentCnt_YesPlaceIn_NoContact'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsPlaceIn = 'Y'
                                        AND tala.wIsContact = 'N'
                                GROUP BY tala.wAgentCodeIn;
                    END;
            END;


	--接觸-->本月接觸類型
        IF @pGroupCode LIKE 'ContactTypeAgentCnt_%'
            BEGIN
                IF @pGroupCode <> 'ContactTypeAgentCnt_Participant'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tal.wAgentCodeIn
                                FROM    dbo.eAgentContact ac WITH ( NOLOCK )
                                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                                        LEFT JOIN dbo.mLookUp lu ON lu.wCode = ac.wContactMethod
                                                              AND lu.wType = 'AG_CON_METH'
                                WHERE   ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                            AND
                                                              @sCurMonthEndDateTime
                                        AND ac.wStatus = 'A'
                                        AND CONCAT('ContactTypeAgentCnt_',
                                                   ac.wContactMethod) = @pGroupCode
                                GROUP BY tal.wAgentCodeIn;
                    END;

                IF @pGroupCode = 'ContactTypeAgentCnt_Participant'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                        INNER JOIN CRM.dbo.eContactTranParticipant ctp
                                        WITH ( NOLOCK ) ON ctp.wAgentCodeIn = tala.wAgentCodeIn
                                        LEFT JOIN CRM.dbo.eContactTran ct WITH ( NOLOCK ) ON ct.RowID = ctp.wContactTranRid
                                WHERE   tala.wIsContact = 'Y'
                                        AND ct.wStatus = 'A'
                                        AND ct.wDateFrom BETWEEN @sCurMonthStartDateTime
                                                         AND  @sCurMonthEndDateTime
                                GROUP BY tala.wAgentCodeIn;
                    END;
            END;

	--接觸-->累計約見/需求/投訴
        IF @pGroupCode LIKE 'ContactTypeCnt_%'
            BEGIN
		--需求
                IF @pGroupCode = 'ContactTypeCnt_Advice'
                    BEGIN
			;
                        WITH    cteAdvice
                                  AS ( SELECT   a.wAgentCodeIn
                                       FROM     CRM.dbo.eAdvice a WITH ( NOLOCK )
                                                INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = a.wAgentCodeIn
                                       WHERE    a.wDate BETWEEN @sCurMonthStartDate
                                                        AND   @sCurMonthEndDate
                                                AND a.wStatus = 'A'
                                       GROUP BY a.wAgentCodeIn
                                     )
                            INSERT  INTO @sRtnAgentList
                                    ( wAgentCodeIn
                                    )
                                    SELECT  a.wAgentCodeIn
                                    FROM    cteAdvice a;
                    END;

		--投訴
                IF @pGroupCode = 'ContactTypeCnt_Complaint'
                    BEGIN
			;
                        WITH    cteComplaint
                                  AS ( SELECT   c.wAgentCodeIn
                                       FROM     CRM.dbo.eComplaint c WITH ( NOLOCK )
                                                INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = c.wAgentCodeIn
                                       WHERE    c.wTranDt BETWEEN @sCurMonthStartDateTime
                                                          AND @sCurMonthEndDateTime
                                                AND c.wStatus = 'A'
                                       GROUP BY c.wAgentCodeIn
                                     )
                            INSERT  INTO @sRtnAgentList
                                    ( wAgentCodeIn
                                    )
                                    SELECT  c.wAgentCodeIn
                                    FROM    cteComplaint c;
                    END;

		--約見
                IF @pGroupCode = 'ContactTypeCnt_Participant'
                    BEGIN
			;
                        WITH    cteMeeting
                                  AS ( SELECT   ctp.wAgentCodeIn
                                       FROM     CRM.dbo.eContactTran ct WITH ( NOLOCK )
                                                INNER JOIN CRM.dbo.eContactTranParticipant ctp
                                                WITH ( NOLOCK ) ON ctp.wContactTranRid = ct.RowID
                                                INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ctp.wAgentCodeIn
                                       WHERE    ct.wDateFrom BETWEEN @sCurMonthStartDateTime
                                                             AND
                                                              @sCurMonthEndDateTime
                                                AND ct.wStatus = 'A'
                                       GROUP BY ctp.wAgentCodeIn
                                     )
                            INSERT  INTO @sRtnAgentList
                                    ( wAgentCodeIn
                                    )
                                    SELECT  c.wAgentCodeIn
                                    FROM    cteMeeting c;
                    END;

		--飯局
                IF @pGroupCode = 'ContactTypeCnt_DinnerParty'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn )
                                SELECT  '';
                    END;

		--過期M
                IF @pGroupCode = 'ContactTypeCnt_Overdue_Marker'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wDayPassed > 30
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--突破記錄
                IF @pGroupCode = 'ContactTypeCnt_BreakRecord'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn )
                                SELECT  '';
                    END;
            END;


	--接觸-->需求及投訴個案
        IF @pGroupCode LIKE 'AgentComplaintCnt_%'
            BEGIN
		;
                WITH    cteAdvice
                          AS ( SELECT   sp.wYear ,
                                        sp.wMonth ,
                                        a.wAgentCodeIn
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN CRM.dbo.eAdvice a WITH ( NOLOCK ) ON a.wDate BETWEEN sp.wStartDate AND sp.wEndDate
                                        LEFT JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = a.wAgentCodeIn
                               GROUP BY sp.wYear ,
                                        sp.wMonth ,
                                        a.wAgentCodeIn
                             ),
                        cteComplaint
                          AS ( SELECT   sp.wYear ,
                                        sp.wMonth ,
                                        c.wAgentCodeIn
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN CRM.dbo.eComplaint c WITH ( NOLOCK ) ON c.wTranDt BETWEEN sp.wStartDateTime
                                                              AND
                                                              sp.wEndDateTime
                               GROUP BY sp.wYear ,
                                        sp.wMonth ,
                                        c.wAgentCodeIn
                             ),
                        cteData
                          AS ( SELECT   a.wYear ,
                                        a.wMonth ,
                                        a.wAgentCodeIn
                               FROM     cteAdvice a
                               UNION ALL
                               SELECT   c.wYear ,
                                        c.wMonth ,
                                        c.wAgentCodeIn
                               FROM     cteComplaint c
                             )
                    INSERT  INTO @sRtnAgentList
                            ( wAgentCodeIn
                            )
                            SELECT  cd.wAgentCodeIn
                            FROM    cteData cd
                            WHERE   CONCAT('AgentComplaintCnt_', cd.wMonth) = @pGroupCode
                            GROUP BY cd.wAgentCodeIn;
            END;

	--借貸
	--借貸-->批額戶口
        IF @pGroupCode LIKE 'Credit_%'
            BEGIN
		--無批額
                IF @pGroupCode = 'Credit_NoCredit'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'N'
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--有批額,已使用
                IF @pGroupCode = 'Credit_YesCredit_YesUse'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND ISNULL(tala.wIsOverdue, '') <> ''
                                GROUP BY tala.wAgentCodeIn;
                    END;
			
		--有批額,未使用
                IF @pGroupCode = 'Credit_YesCredit_NoUse'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND ISNULL(tala.wIsOverdue, '') = ''
                                GROUP BY tala.wAgentCodeIn;
                    END;
            END;



	--借貸-->過期額
        IF @pGroupCode LIKE 'Overdue_%'
            BEGIN
		--已過期
                IF @pGroupCode = 'Overdue_YesOverdue'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wIsOverdue = 'Y'
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--未過期
                IF @pGroupCode = 'Overdue_NoOverdue'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wIsOverdue = 'N'
                                GROUP BY tala.wAgentCodeIn;
                    END;
            END;



	--借貸-->最長過期天期
        IF @pGroupCode LIKE 'DayPass_%'
            BEGIN
		--無過期
                IF @pGroupCode = 'DayPass_NoOverdue'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wIsOverdue = 'N'
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--1-30天
                IF @pGroupCode = 'DayPass_MoreOne_LessThirty'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wIsOverdue = 'Y'
                                        AND tala.wDayPassed >= 1
                                        AND tala.wDayPassed <= 30
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--31-60天
                IF @pGroupCode = 'DayPass_MoreThirtyOne_LessSixty'
                    BEGIN 
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wIsOverdue = 'Y'
                                        AND tala.wDayPassed >= 31
                                        AND tala.wDayPassed <= 60
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--61-100
                IF @pGroupCode = 'DayPass_MoreSixtyOne_LessHundred'
                    BEGIN 
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wIsOverdue = 'Y'
                                        AND tala.wDayPassed >= 61
                                        AND tala.wDayPassed <= 100
                                GROUP BY tala.wAgentCodeIn;
                    END;

		--100天+
                IF @pGroupCode = 'DayPass_MoreHundred'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wIsOverdue = 'Y'
                                        AND tala.wDayPassed > 100
                                GROUP BY tala.wAgentCodeIn;
                    END;
            END;



	--借貸-->本月批額轉碼倍數
        IF @pGroupCode LIKE 'RollingRatio_%'
            BEGIN
		---0-3 倍
                IF @pGroupCode = 'RollingRatio_MoreZero_LessThree'
                    BEGIN 
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wRollingRatio <= 3
                                GROUP BY tala.wAgentCodeIn;
                    END;
		 
		---3-6 倍
                IF @pGroupCode = 'RollingRatio_MoreThree_LessSix'
                    BEGIN	
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wRollingRatio > 3
                                        AND tala.wRollingRatio <= 6
                                GROUP BY tala.wAgentCodeIn;
                    END;

		---6-10 倍
                IF @pGroupCode = 'RollingRatio_MoreSix_LessTen'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wRollingRatio > 6
                                        AND tala.wRollingRatio <= 10
                                GROUP BY tala.wAgentCodeIn;
                    END;

		---6-10 倍
                IF @pGroupCode = 'RollingRatio_MoreTen'
                    BEGIN
                        INSERT  INTO @sRtnAgentList
                                ( wAgentCodeIn
                                )
                                SELECT  tala.wAgentCodeIn
                                FROM    #sTmpAgentListAmt tala
                                WHERE   tala.wIsCredit = 'Y'
                                        AND tala.wRollingRatio > 10
                                GROUP BY tala.wAgentCodeIn;
                    END;
            END;

     --借貸-->新增批額戶口 
        IF @pGroupCode LIKE 'NewCreditAgentCnt_%'
            BEGIN
		  
		;
                WITH    cteAllCreditTran
                          AS ( SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wCurDateTime ,
                                        wCreditAmt ,
                                        wCreditCapitalAmt ,
                                        wCreditAmtYellow ,
                                        wCreditAmtForeign
                               FROM     dbo.eCreditTran AS ect WITH ( NOLOCK )
                               UNION ALL
                               SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wCurDateTime ,
                                        wCreditAmt ,
                                        wCreditCapitalAmt ,
                                        wCreditAmtYellow ,
                                        wCreditAmtForeign
                               FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                             ),
                        cteLastCreditTran
                          AS ( --獲取每個月之前最後一次信貸的時間
                               SELECT   sp.wYear ,
                                        sp.wMonth ,
                                        ct.wAgentCodeIn ,
                                        MAX(ct.wCurDateTime) AS wMaxCurDateTime
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN cteAllCreditTran ct ON 1 = 1
                                        INNER JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
                               WHERE    ct.wCurDateTime < sp.wStartDateTime
                               GROUP BY sp.wYear ,
                                        sp.wMonth ,
                                        ct.wAgentCodeIn
                             ),
                        cteLastCreditTranAmt
                          AS ( --獲取每個月之前最後一次額度
                               SELECT   lct.wYear ,
                                        lct.wMonth ,
                                        lct.wAgentCodeIn ,
                                        ( ISNULL(ct.wCreditAmt, 0)
                                          + ISNULL(ct.wCreditCapitalAmt, 0)
                                          + ISNULL(ct.wCreditAmtYellow, 0)
                                          + ISNULL(ct.wCreditAmtForeign, 0) ) AS wLastCreditAmt
                               FROM     cteLastCreditTran lct
                                        INNER JOIN dbo.eCreditTran ct WITH ( NOLOCK ) ON ct.wAgentCodeIn = lct.wAgentCodeIn
                               WHERE    ct.wCurDateTime = lct.wMaxCurDateTime
                             ),
                        cteCurCreditTran
                          AS ( --獲取每個月最開始的信貸時間
                               SELECT   sp.wYear ,
                                        sp.wMonth ,
                                        ct.wAgentCodeIn ,
                                        MIN(ct.wCurDateTime) AS wMinCurDateTime
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN dbo.eCreditTran ct WITH ( NOLOCK ) ON 1 = 1
                                        INNER JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = ct.wAgentCodeIn
                               WHERE    ( ct.wCurDateTime BETWEEN sp.wStartDateTime
                                                          AND sp.wEndDateTime )
                                        AND ( ct.wCreditAmt > 0
                                              OR ct.wCreditCapitalAmt > 0
                                              OR ct.wCreditAmtYellow > 0
                                              OR ct.wCreditAmtForeign > 0
                                            )
                               GROUP BY sp.wYear ,
                                        sp.wMonth ,
                                        ct.wAgentCodeIn
                             ),
                        cteCurCreditTranAmt
                          AS ( --獲取每個月最開始的信貸金額
                               SELECT   cct.wYear ,
                                        cct.wMonth ,
                                        cct.wAgentCodeIn ,
                                        ( ISNULL(ct.wCreditAmt, 0)
                                          + ISNULL(ct.wCreditCapitalAmt, 0)
                                          + ISNULL(ct.wCreditAmtYellow, 0)
                                          + ISNULL(ct.wCreditAmtForeign, 0) ) AS wCurCreditAmt
                               FROM     cteCurCreditTran cct
                                        INNER JOIN dbo.eCreditTran ct WITH ( NOLOCK ) ON ct.wAgentCodeIn = cct.wAgentCodeIn
                               WHERE    ct.wCurDateTime = cct.wMinCurDateTime
                             ),
                        cteAgentCnt
                          AS ( --如果這個月之前的信貸額為0,這個月又有信貸，即為新增。   如果這個月之前一直有信貸額，這個這個月也算有信貸額
                               SELECT   sp.wYear ,
                                        sp.wMonth ,
                                        tala.wAgentCodeIn
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN #sTmpAgentListAmt tala ON 1 = 1
                                        LEFT JOIN cteLastCreditTranAmt lcta ON lcta.wAgentCodeIn = tala.wAgentCodeIn
                                                              AND lcta.wYear = sp.wYear
                                                              AND lcta.wMonth = sp.wMonth
                                        LEFT JOIN cteCurCreditTranAmt ccta ON ccta.wAgentCodeIn = tala.wAgentCodeIn
                                                              AND ccta.wYear = sp.wYear
                                                              AND ccta.wMonth = sp.wMonth
                               WHERE    lcta.wLastCreditAmt > 0
                                        OR ( lcta.wLastCreditAmt = 0
                                             AND ccta.wCurCreditAmt > 0
                                           )
                               GROUP BY sp.wYear ,
                                        sp.wMonth ,
                                        tala.wAgentCodeIn
                             )
                    INSERT  INTO @sRtnAgentList
                            ( wAgentCodeIn
                            )
                            SELECT  ac.wAgentCodeIn
                            FROM    cteAgentCnt ac
                            WHERE   CONCAT('NewCreditAgentCnt_', ac.wMonth) = @pGroupCode
                            GROUP BY ac.wAgentCodeIn;
            END;

	--戶口結構-->戶口主結構
        IF @pGroupCode LIKE 'Account_Main_Structure_%'
            OR @pGroupCode LIKE '%All_Count_Head_%'
            OR @pGroupCode LIKE '%All_Agent_%'
            OR @pGroupCode LIKE '%All_Gamblers_%'
            OR @pGroupCode LIKE '%All_Credit_%'
            OR @pGroupCode LIKE '%Agent_Credit_%'
            OR @pGroupCode LIKE '%Gamblers_Credit_%'
            BEGIN
                SET @sCurYearMthBeforeSixMth = FORMAT(DATEADD(MONTH, -6,
                                                              DATEFROMPARTS(LEFT(@sCurYearMth,
                                                              4),
                                                              RIGHT(@sCurYearMth,
                                                              2), 1)),
                                                      'yyyyMM');

                DECLARE @sAccountStructureType AS VARCHAR(30);
                DECLARE @sTypeIndex AS INT;

                IF ( @pGroupCode LIKE '%All_Count_Head_%'
                     OR @pGroupCode LIKE '%All_Agent_%'
                     OR @pGroupCode LIKE '%All_Gamblers_%'
                     OR @pGroupCode LIKE '%All_Credit_%'
                     OR @pGroupCode LIKE '%Agent_Credit_%'
                     OR @pGroupCode LIKE '%Gamblers_Credit_%'
                   )
                    BEGIN
                        SET @sTypeIndex = COALESCE(NULLIF(CHARINDEX('All_Count_Head',
                                                              @pGroupCode), 0),
                                                   NULLIF(CHARINDEX('All_Agent',
                                                              @pGroupCode), 0),
                                                   NULLIF(CHARINDEX('All_Gamblers',
                                                              @pGroupCode), 0),
                                                   NULLIF(CHARINDEX('All_Credit',
                                                              @pGroupCode), 0),
                                                   NULLIF(CHARINDEX('Agent_Credit',
                                                              @pGroupCode), 0),
                                                   NULLIF(CHARINDEX('Gamblers_Credit',
                                                              @pGroupCode), 0),
                                                   0);

                        IF ( @sTypeIndex > 0 )
                            BEGIN				        
                                SET @sAccountStructureType = SUBSTRING(@pGroupCode,
                                                              0,
                                                              @sTypeIndex - 1);
                                SET @pGroupCode = SUBSTRING(@pGroupCode,
                                                            @sTypeIndex,
                                                            LEN(@pGroupCode));
                            END;
                    END;
                WITH    cteData
                          AS ( SELECT   tl.wLvlAgentCodeIn ,
                                        ISNULL(SUM(otds.wMutiplyPercentage
                                                   / 100 * otds.wRolling
                                                   * tcr.wFxRate), 0) AS wRollingHKD
                               FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                               WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) BETWEEN @sCurYearMthBeforeSixMth
                                                              AND
                                                              @sCurYearMth
                               GROUP BY tl.wLvlAgentCodeIn
                               UNION ALL
                               SELECT   tl.wLvlAgentCodeIn ,
                                        ISNULL(SUM(mabrd.wRollingAPlayHKD
                                                   + mabrd.wRollingBPlayHKD
                                                   + mabrd.wForeignTranHKD), 0) AS wRollingHKD
                               FROM     dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                               WHERE    mabrd.wYearMth BETWEEN @sCurYearMthBeforeSixMth
                                                       AND    @sCurYearMth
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
                                                            + wCreditAmtForeign,
                                                            0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                            / ( wCreditAmt + wCreditCapitalAmt
                                + wCreditAmtYellow + wCreditAmtForeign ))
                    FROM    #sTmpAgentListAmt tala
                            LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn;

	   --戶口結構-->戶口主結構,有效/有批額/特批/壞賬/不活躍/不活躍-欠M/不活躍-停M
	   --戶口結構-->總客戶,計流量/不計流量
	   --戶口結構-->代理總客戶,代理計流量/代理不計流量
	   --戶口結構-->玩家總客戶,玩家計流量/玩家不計流量
	   --戶口結構-->總批額戶,計流量批額/不計流量批額
	   --戶口結構-->代理有批額戶,有批額計流量/有批額不計流量
	   --戶口結構-->玩家有批額戶,有批額計流量/有批額不計流量
                WITH    cteBossSpecial
                          AS ( SELECT   mai.wAgentCodeIn
                               FROM     dbo.mAgentIdentity mai
                               WHERE    mai.wType = 'BOSS_SPECIAL'
                             ),
                        cteAgentSummaryCredit
                          AS ( SELECT   mac.wAgentCodeIn ,
                                        ISNULL(SUM(wRealOutstanding_CAP_OD
                                                   + wRealOutstanding_MTH_OD
                                                   + wRealOutstanding_MASTER_OD
                                                   + wRealOutstanding_CREDIT_OD
                                                   + wRealOutstanding_IOU_OD
                                                   + wRealOutstanding_CIO_OD
                                                   + wOutstanding_CH_OD
                                                   + wRealOutstanding_Y_OD
                                                   + wRealOutstanding_F_OD
												   + wRealOutstanding_POKER_OD), 0) AS wTTLOutstanding_OD　-- 總過期
                               FROM     dbo.mAgentCredit mac
                               WHERE    ( ( @sIsCurrent = 'Y'
                                            AND mac.wType = 'LIVE'
                                          )
                                          OR ( @sIsCurrent = 'N'
                                               AND mac.wDate = FORMAT(@sCurDateTime,
                                                              'yyyy-MM-dd')
                                             )
                                        )
                               GROUP BY mac.wAgentCodeIn
                             )
                    INSERT  INTO @sRtnAgentList
                            ( wAgentCodeIn
                            )
                            SELECT  tala.wAgentCodeIn
                            FROM    #sTmpAgentListAmt tala
                                    LEFT JOIN dbo.mAgentExt mae ON ( mae.wAgentCodeIn = tala.wAgentCodeIn )
                                    LEFT JOIN cteBossSpecial cbs ON ( cbs.wAgentCodeIn = tala.wAgentCodeIn )
                                    LEFT JOIN cteAgentSummaryCredit casc ON ( casc.wAgentCodeIn = tala.wAgentCodeIn )
                                    LEFT JOIN dbo.mAgent ma ON ( ma.wAgentCodeIn = tala.wAgentCodeIn )
                            WHERE   ( @pGroupCode NOT LIKE 'Account_Main_Structure_Summary%'
                                      AND @pGroupCode = CASE WHEN mae.wCreditBlackList = 'Y'
                                                             THEN 'Account_Main_Structure_BlackList'
                                                             WHEN ISNULL(cbs.wAgentCodeIn,
                                                              'N') = 'Y'
                                                             THEN 'Account_Main_Structure_Boss_Special'
                                                             WHEN mae.wStopM = 'Y'
                                                             THEN 'Account_Main_Structure_Inactive_StopM'
                                                             WHEN ( tala.wIsCredit = 'Y'
                                                              OR tala.wCapitalAmt > 0
                                                              )
                                                             THEN 'Account_Main_Structure_Credit'
                                                             WHEN tala.wRollingHKD > 0
                                                             THEN 'Account_Main_Structure_Active'
                                                             WHEN ISNULL(casc.wTTLOutstanding_OD,
                                                              0) > 0
                                                             THEN 'Account_Main_Structure_Inactive_NoReturn'
                                                             WHEN tala.wRollingHKD = 0
                                                             THEN 'Account_Main_Structure_Inactive'
                                                             ELSE 'Account_Main_Structure_NOGROUP'
                                                        END
                                    )
                                    OR ( @pGroupCode LIKE 'Account_Main_Structure_Summary%'
                                         AND @pGroupCode = CASE
                                                              WHEN mae.wCreditBlackList = 'Y'
                                                              THEN 'Account_Main_Structure_Summary_BlackList'
                                                              WHEN ISNULL(cbs.wAgentCodeIn,
                                                              'N') = 'Y'
                                                              THEN 'Account_Main_Structure_Summary_Active'
                                                              WHEN mae.wStopM = 'Y'
                                                              THEN 'Account_Main_Structure_Summary_Inactive'
                                                              WHEN ( tala.wIsCredit = 'Y'
                                                              OR tala.wCapitalAmt > 0
                                                              )
                                                              THEN 'Account_Main_Structure_Summary_Active'
                                                              WHEN tala.wRollingHKD > 0
                                                              THEN 'Account_Main_Structure_Summary_Active'
                                                              WHEN ISNULL(casc.wTTLOutstanding_OD,
                                                              0) > 0
                                                              THEN 'Account_Main_Structure_Summary_Inactive'
                                                              WHEN tala.wRollingHKD = 0
                                                              THEN 'Account_Main_Structure_Summary_Inactive'
                                                              ELSE 'Account_Main_Structure_Summary_NOGROUP'
                                                           END
                                       )
                                    OR ( ( @pGroupCode LIKE '%All_Count_Head_%'
                                           OR @pGroupCode LIKE '%All_Agent_%'
                                           OR @pGroupCode LIKE '%All_Gamblers_%'
                                           OR @pGroupCode LIKE '%All_Credit_%'
                                           OR @pGroupCode LIKE '%Agent_Credit_%'
                                           OR @pGroupCode LIKE '%Gamblers_Credit_%'
                                         )
                                         AND @pGroupCode = CASE
                                                              WHEN @sAccountStructureType = 'ROLLTRAN'
                                                              AND ( tala.wIsCredit = 'Y'
                                                              OR tala.wCapitalAmt > 0
                                                              )
                                                              AND ( ISNULL(mae.wCreditBlackList,
                                                              'N') = 'Y'
                                                              OR ISNULL(mae.wStopM,
                                                              'N') = 'Y'
                                                              OR tala.wRollingHKD = 0
                                                              OR ISNULL(casc.wTTLOutstanding_OD,
                                                              0) > 0
                                                              AND ISNULL(cbs.wAgentCodeIn,
                                                              'N') = 'Y'
                                                              )
                                                              THEN CASE
                                                              WHEN @pGroupCode = 'All_Gamblers_NotCount'
                                                              AND ma.wAgentType = 'GAMBLERS'
                                                              THEN 'All_Gamblers_NotCount'
                                                              WHEN @pGroupCode = 'All_Agent_NotCount'
                                                              AND ma.wAgentType = 'AGENT'
                                                              THEN 'All_Agent_NotCount'
                                                              WHEN @pGroupCode IN (
                                                              'All_Count_Head_NotCount',
                                                              'All_Credit_NotCount' )
                                                              THEN @pGroupCode
                                                              WHEN ma.wAgentType = 'GAMBLERS'
                                                              THEN 'Gamblers_Credit_NotCount'
                                                              WHEN ma.wAgentType = 'AGENT'
                                                              THEN 'Agent_Credit_NotCount'
                                                              END
                                                              WHEN ( ( tala.wIsCredit = 'Y'
                                                              OR tala.wCapitalAmt > 0
                                                              )
                                                              AND ISNULL(mae.wCreditBlackList,
                                                              'N') = 'N'
                                                              AND ISNULL(mae.wStopM,
                                                              'N') = 'N'
                                                              AND ISNULL(cbs.wAgentCodeIn,
                                                              'N') = 'N'
                                                              )
                                                              THEN CASE
                                                              WHEN @pGroupCode = 'All_Gamblers_Count'
                                                              AND ma.wAgentType = 'GAMBLERS'
                                                              THEN 'All_Gamblers_Count'
                                                              WHEN @pGroupCode = 'All_Agent_Count'
                                                              AND ma.wAgentType = 'AGENT'
                                                              THEN 'All_Agent_Count'
                                                              WHEN @pGroupCode IN (
                                                              'All_Count_Head_Count',
                                                              'All_Credit_Count' )
                                                              THEN @pGroupCode
                                                              WHEN ma.wAgentType = 'GAMBLERS'
                                                              THEN 'Gamblers_Credit_NotCount'
                                                              WHEN ma.wAgentType = 'AGENT'
                                                              THEN 'Agent_Credit_Count'
                                                              END
                                                              WHEN @sAccountStructureType = 'AGENT'
                                                              OR ( (tala.wRollingHKD > 0
                                                              AND ISNULL(mae.wCreditBlackList,
                                                              'N') = 'N'
                                                              AND ISNULL(mae.wStopM,
                                                              'N') = 'N'
                                                              AND ISNULL(cbs.wAgentCodeIn,
                                                              'N') = 'N')
                                                              )
                                                              THEN CASE
                                                              WHEN @pGroupCode = 'All_Gamblers_Count'
                                                              AND ma.wAgentType = 'GAMBLERS'
                                                              THEN 'All_Gamblers_Count'
                                                              WHEN @pGroupCode = 'All_Agent_Count'
                                                              AND ma.wAgentType = 'AGENT'
                                                              THEN 'All_Agent_Count'
                                                              WHEN @pGroupCode = 'All_Count_Head_Count'
                                                              THEN @pGroupCode
                                                              END
                                                              WHEN @sAccountStructureType = 'ROLLTRAN'
                                                              THEN CASE
                                                              WHEN @pGroupCode = 'All_Gamblers_NotCount'
                                                              AND ma.wAgentType = 'GAMBLERS'
                                                              THEN 'All_Gamblers_NotCount'
                                                              WHEN @pGroupCode = 'All_Agent_NotCount'
                                                              AND ma.wAgentType = 'AGENT'
                                                              THEN 'All_Agent_NotCount'
                                                              WHEN @pGroupCode = 'All_Count_Head_NotCount'
                                                              THEN @pGroupCode
                                                              END
                                                           END
                                       );
            END;

     --戶口結構-->總客戶
        IF @pGroupCode LIKE 'All_Account_%'
            BEGIN
                DECLARE @sAgentType VARCHAR(15);
                SET @sAgentType = REPLACE(@pGroupCode, 'All_Account_', '');

	       --戶口結構-->總客戶,玩家/代理
                INSERT  INTO @sRtnAgentList
                        ( wAgentCodeIn
                        )
                        SELECT  tal.wAgentCodeIn
                        FROM    #sTmpAgentList tal
                                INNER JOIN dbo.mAgent ma ON ( ma.wAgentCodeIn = tal.wAgentCodeIn )
                        WHERE   ma.wAgentType = @sAgentType;
            END;

        SELECT  wAgentCodeIn
        FROM    @sRtnAgentList;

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
    END;







GO
