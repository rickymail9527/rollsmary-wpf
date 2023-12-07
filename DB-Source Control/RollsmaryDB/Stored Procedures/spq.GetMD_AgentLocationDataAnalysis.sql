SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentLocationDataAnalysis]
	-- Add the parameters for the stored procedure here
    @pGroupType VARCHAR(50) ,
    @pYearMth VARCHAR(6)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        --DECLARE @sRtnTable AS TABLE
        --    (
        --      wGroupType VARCHAR(30) ,
        --      wGroupCode VARCHAR(50) ,
        --      wGroupName NVARCHAR(20) ,
        --      wGroupAgentCnt INT ,
        --      wGroupOtherCnt INT
        --    );
        --SELECT  *
        --FROM    @sRtnTable;
        --RETURN;

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sCurMonthStartDate DATE ,
            @sCurMonthEndDate DATE ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001' ,
            @sCurYearMthBeforeSixMth VARCHAR(6);

        CREATE TABLE #sTmpAgentList
            (
              wUsrRiD BIGINT ,
              wAgentCodeIn VARCHAR(14) ,
              wTeamRID BIGINT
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
              wLvlAgentCodeIn VARCHAR(14)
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

     --所有組員
        CREATE TABLE #sAllTeamMembers
            (
              RowID BIGINT ,
              wTeamRID BIGINT ,
              wStatus CHAR(1) ,
              wUsrRID BIGINT
            );

	 --所有跟進的戶口
        CREATE TABLE #sAgentFollow
            (
              wAgentCodeIn VARCHAR(14) ,
              wStatus CHAR(1) ,
              wDtlStatus CHAR(1) ,
              wUsrRid BIGINT ,
              wUpdDt DATETIME2 ,
              wDtlUpdDt DATETIME2
            );

	--返回的table
        CREATE TABLE #sRtnTable
            (
              wGroupType VARCHAR(30) ,
              wGroupCode VARCHAR(50) ,
              wGroupName NVARCHAR(20) ,
              wGroupAgentCnt INT ,
              wGroupOtherCnt INT ,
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

        SET @sCurYearMthBeforeSixMth = FORMAT(DATEADD(MONTH, -6,
                                                      DATEFROMPARTS(LEFT(@sCurYearMth,
                                                              4),
                                                              RIGHT(@sCurYearMth,
                                                              2), 1)),
                                              'yyyyMM');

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

      --DECLARE @sUseArch VARCHAR(1)
      --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheIOUTran VARCHAR(1),
				@sUseArcheTeamMembers VARCHAR(1);			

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

     --獲取所有組員
        ;WITH    cteTeam
                  AS ( SELECT   wOrgRID ,
                                wName ,
                                wLocation
                       FROM     dbo.mTeam
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND wYearMth = @sCurYearMth
                                     )
                                )
                                AND wStatus = 'A'
                                AND wDeptRID = 28
                     )
            INSERT  INTO #sAllTeamMembers
                    ( RowID ,
                      wTeamRID ,
                      wStatus ,
                      wUsrRID
	               )
                    SELECT  RowID ,
                            wTeamRID ,
                            wStatus ,
                            wUsrRID
                    FROM    dbo.eTeamMembers AS etm WITH ( NOLOCK )
                            INNER JOIN cteTeam mt ON ( mt.wOrgRID = etm.wTeamRID )
                    WHERE   ( ( @sIsCurrent = 'Y'
                                AND etm.wYearMth = ''
                              )
                              OR ( @sIsCurrent = 'N'
                                   AND etm.wYearMth = @sCurYearMth
                                 )
                            )
                            AND etm.wStatus = 'A'
                    UNION ALL
                    SELECT  RowID ,
                            wTeamRID ,
                            wStatus ,
                            wUsrRID
                    FROM    arch.vwTeamMembers AS vtm WITH ( NOLOCK )
                            INNER JOIN cteTeam mt ON ( mt.wOrgRID = vtm.wTeamRID )
                    WHERE   @sUseArcheTeamMembers = 'Y'
                            AND ( ( @sIsCurrent = 'Y'
                                AND vtm.wYearMth = ''
                              )
                              OR ( @sIsCurrent = 'N'
                                   AND vtm.wYearMth = @sCurYearMth
                                 )
                            )
                            AND vtm.wStatus = 'A';

	--獲取所有跟進的戶口
        WITH    cteAllAgentFollow
                  AS ( SELECT   maf.wAgentCodeIn ,
                                maf.wStatus ,
                                maf.wOrgRID ,
                                maf.wUpdDt
                       FROM     mAgentFollow AS maf WITH ( NOLOCK )
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND maf.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND maf.wYearMth = @sCurYearMth
                                     )
                                )
                     ),
                cteAllAgentFollowDtl
                  AS ( SELECT   mafd.wAgentFollowRid ,
                                mafd.wUsrRid ,
                                mafd.wStatus ,
                                mafd.wUpdDt
                       FROM     mAgentFollowDtl AS mafd WITH ( NOLOCK )
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND mafd.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND mafd.wYearMth = @sCurYearMth
                                     )
                                )
                     )
            INSERT  INTO #sAgentFollow
                    ( wAgentCodeIn ,
                      wStatus ,
                      wDtlStatus ,
                      wUsrRid ,
                      wUpdDt ,
                      wDtlUpdDt
	               )
                    SELECT  maf.wAgentCodeIn ,
                            maf.wStatus ,
                            mafd.wStatus ,
                            mafd.wUsrRid ,
                            maf.wUpdDt ,
                            mafd.wUpdDt
                    FROM    cteAllAgentFollowDtl mafd
                            INNER JOIN cteAllAgentFollow maf WITH ( NOLOCK ) ON maf.wOrgRID = mafd.wAgentFollowRid;



	--當前所有貨幣換成港幣的匯率
        INSERT  INTO #sTmpCurrRate
                ( wCurrCode ,
                  wFxRate
                )
                SELECT  wCurrCode ,
                        wFxRate
                FROM    dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

	--獲取User跟進的戶口
	;
        INSERT  INTO #sTmpAgentList
                ( wUsrRiD ,
                  wAgentCodeIn ,
                  wTeamRID
                )
                SELECT  etm.wUsrRID ,
                        af.wAgentCodeIn ,
                        etm.wTeamRID
                FROM    #sAllTeamMembers etm WITH ( NOLOCK )
                        INNER JOIN #sAgentFollow af WITH ( NOLOCK ) ON ( af.wUsrRid = etm.wUsrRID
                                                              AND af.wStatus = 'A'
                                                              AND af.wDtlStatus = 'A'
                                                              )
                        INNER JOIN dbo.mAgent ma WITH ( NOLOCK ) ON ma.wAgentCodeIn = af.wAgentCodeIn
                GROUP BY etm.wUsrRID ,
                        af.wAgentCodeIn ,
                        etm.wTeamRID;

	--獲取戶口的所有下線
        INSERT  INTO #sTmpGrpLevelList
                ( wAgentCodeIn ,
                  wLvlAgentCodeIn
                )
                SELECT  mal.wAgentCodeIn ,
                        mal.wLvlAgentCodeIn
                FROM    dbo.mAgentLevel mal WITH ( NOLOCK )
                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
                WHERE   mal.wEffectYearMth <= @sCurYearMth
                        AND ( mal.wExpireYearMth IS NULL
                              OR mal.wExpireYearMth = ''
                              OR mal.wExpireYearMth >= @sCurYearMth
                            );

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
                GROUP BY sa.wAgentCodeIn ,
                        sa.wTeamRID;
	   
        IF @pGroupType = 'Location'
            BEGIN
                WITH    cteTeam
                          AS ( SELECT   wOrgRID ,
                                        wLocation
                               FROM     dbo.mTeam
                               WHERE    ( ( @sIsCurrent = 'Y'
                                            AND wYearMth = ''
                                          )
                                          OR ( @sIsCurrent = 'N'
                                               AND wYearMth = @sCurYearMth
                                             )
                                        )
                                        AND wStatus = 'A'
                             )
                    INSERT  INTO #sRtnTable
                            ( wGroupType ,
                              wGroupCode ,
                              wGroupName ,
                              wGroupAgentCnt ,
                              wGroupOtherCnt
                            )
                            SELECT  'Location' ,
                                    ISNULL(t.wLocation, 'NOGROUP') ,
                                    ISNULL(mlu.wTitle, 'NOGROUP') ,
                                    COUNT(DISTINCT tal.wAgentCodeIn) ,
                                    0
                            FROM    #sTmpAgentList tal
                                    LEFT JOIN cteTeam t WITH ( NOLOCK ) ON t.wOrgRID = tal.wTeamRID
                                    LEFT JOIN dbo.mLookUp mlu WITH ( NOLOCK ) ON mlu.wType = 'COUNTRY'
                                                              AND mlu.wCode = t.wLocation
                            GROUP BY t.wLocation ,
                                    mlu.wTitle;
            END;

        IF @pGroupType = 'Team'
            BEGIN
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
                                        wCreditAmt = SUM(ISNULL(ct.wCreditAmt,
                                                              0)
                                                         * ISNULL(mcp.wFxRate,
                                                              1)) ,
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
                                        wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt,
                                                              0)
                                                          * ISNULL(mcp.wFxRate,
                                                              1))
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
                                        wCreditCapitalAmt = SUM(CASE
                                                              WHEN rt.wType = 'wCreditCapitalAmt'
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                              END) ,	--可簽額
                                        wCreditAmtYellow = SUM(CASE
                                                              WHEN rt.wType = 'wCreditAmtYellow'
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                              END) ,     --營運額
                                        wCreditAmtForeign = SUM(CASE
                                                              WHEN rt.wType = 'wCreditAmtForeign'
                                                              THEN rt.wAmount
                                                              ELSE 0
                                                              END) ,	--海外額	
                                        wCapitalAmt = SUM(CASE
                                                              WHEN rt.wType = 'wCapitalAmt'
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
                            LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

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
                               FROM     #sTmpAgentListAmt tala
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
                                                            aiou.wCreditDay
                                                            - 1,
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
                                                              'CIO','PO' )
                                                              AND ( aiou.wLastSettleDate > @sCurMonthEndDate
                                                              OR aiou.wStatus = 'O'
                                                              )
                                                              AND ISNULL(aiou.wCheckOutDateTime,
                                                              aiou.wCurDateTime) < @sCurMonthEndDate
                               UNION ALL
                               SELECT   tala.wAgentCodeIn ,
                                        ( CASE WHEN DATEADD(DAY,
                                                            iousp.wCreditDay
                                                            - 1,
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
                                        INNER JOIN dbo.eSpecialIOUTran iousp
                                        WITH ( NOLOCK ) ON tala.wAgentCodeIn = iousp.wAgentCodeIn
                                                           AND iousp.wTranType IN (
                                                           'SO', 'IO', 'CIO' )
                                                           AND ( iousp.wLastSettleDate > @sCurMonthEndDate
                                                              OR iousp.wStatus = 'O'
                                                              )
                                                           AND ISNULL(iousp.wCheckOutDateTime,
                                                              @sCurMonthEndDate) < @sCurMonthEndDate
                               UNION ALL
                               SELECT   tala.wAgentCodeIn ,
                                        ( CASE WHEN DATEADD(DAY,
                                                            aiousp.wCreditDay
                                                            - 1,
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
                    FROM    #sTmpAgentListAmt tala
                            LEFT JOIN cteAgentIOUGroup ai ON ai.wAgentCodeIn = tala.wAgentCodeIn
                                                             AND RN = 1;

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
                               FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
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
                             ),
                        cteTeam
                          AS ( SELECT   wOrgRID ,
                                        wName
                               FROM     dbo.mTeam
                               WHERE    ( ( @sIsCurrent = 'Y'
                                            AND wYearMth = ''
                                          )
                                          OR ( @sIsCurrent = 'N'
                                               AND wYearMth = @sCurYearMth
                                             )
                                        )
                                        AND wStatus = 'A'
                             ),
                        cteData
                          AS ( SELECT DISTINCT
                                        tala.wAgentCodeIn ,
                                        CAST(tal.wTeamRID AS VARCHAR(50)) AS wGroupCode ,
                                        ct.wName AS wGroupName ,
                                        CASE WHEN ( ( tala.wIsCredit = 'Y'
                                                      OR tala.wCapitalAmt > 0
                                                    )
                                                    AND ISNULL(mae.wCreditBlackList,
                                                              'N') = 'N'
                                                    AND ISNULL(mae.wStopM, 'N') = 'N'
                                                    AND ISNULL(cbs.wAgentCodeIn,
                                                              'N') = 'N'
                                                  ) THEN 1
                                             ELSE 0
                                        END AS wGroupAgentCnt ,
                                        CASE WHEN ( tala.wIsCredit = 'Y'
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
                                                      ) THEN 1
                                             ELSE 0
                                        END AS wGroupOtherCnt
                               FROM     #sTmpAgentListAmt tala
                                        INNER JOIN #sTmpAgentList tal ON ( tal.wAgentCodeIn = tala.wAgentCodeIn )
                                        LEFT JOIN cteTeam ct ON ( ct.wOrgRID = tal.wTeamRID )
                                        LEFT JOIN dbo.mAgentExt mae ON ( mae.wAgentCodeIn = tala.wAgentCodeIn )
                                        LEFT JOIN cteBossSpecial cbs ON ( cbs.wAgentCodeIn = tala.wAgentCodeIn )
                                        LEFT JOIN cteAgentSummaryCredit casc ON ( casc.wAgentCodeIn = tala.wAgentCodeIn )
                             )
                    INSERT  INTO #sRtnTable
                            ( wGroupType ,
                              wGroupCode ,
                              wGroupName ,
                              wGroupAgentCnt ,
                              wGroupOtherCnt
                            )
                            SELECT  'Team' ,
                                    ISNULL(cd.wGroupCode, 'NOGROUP') ,
                                    ISNULL(cd.wGroupName, 'NOGROUP') ,
                                    SUM(cd.wGroupAgentCnt) ,
                                    SUM(cd.wGroupOtherCnt)
                            FROM    cteData cd
                            GROUP BY cd.wGroupCode ,
                                    cd.wGroupName;
	       
            END;

        SELECT  wGroupType ,
                wGroupCode ,
                wGroupName ,
                wGroupAgentCnt ,
                wGroupOtherCnt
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
        IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
            DROP TABLE #sSettlePeriod;
        IF OBJECT_ID('tempdb..#sAllTeamMembers') IS NOT NULL
            DROP TABLE #sAllTeamMembers;
        IF OBJECT_ID('tempdb..#sAgentFollow') IS NOT NULL
            DROP TABLE #sAgentFollow;

    END;




GO
