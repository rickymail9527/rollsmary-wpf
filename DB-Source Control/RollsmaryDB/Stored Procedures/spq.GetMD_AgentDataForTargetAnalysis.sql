SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataForTargetAnalysis]
      /*
		EXEC [spq].[GetMD_AgentDataForTargetAnalysis] 1000000124,'201510','','top','MEMBER',99000000010023
		EXEC [spq].[GetMD_AgentDataForTargetAnalysis] 1000000124,'201510','','Achieve','MEMBER',99000000010023

		版面:市場系統-->客戶數據分析
	*/
    @pUsrRid BIGINT ,
    @pYearMth VARCHAR(6) ,
    @pLineGrp NVARCHAR(10) ,
    @pTabType VARCHAR(30) , -- Top(Top總數部分),Achieve(業績),PlaceIn(入場),Marker(借貸),Contact(接觸),AccountStructure(戶口結構)
    @pRole VARCHAR(10) , -- 身份
    @pTeamRID BIGINT --組別
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        --DECLARE @sUseArch VARCHAR(1)

	/*--返回的table
	DECLARE  @sRtnTable AS TABLE (
		wTabType VARCHAR(30),
		wGroupType VARCHAR(30),
		wGroupCode VARCHAR(50),
		wGroupName NVARCHAR(20),
		wSeqNo   INT,--用于排序 
		wGroupAgentCnt INT,
		wGroupOtherCnt INT,
		wGroupAmtHKD NUMERIC(18,4),
		wGroupOtherAmtHKD NUMERIC(18,4)
	)
	SELECT *  FROM @sRtnTable;
	RETURN;*/

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sCurMonthStartDate DATE ,
            @sCurMonthEndDate DATE ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sTeamMemberCnt INT ,
            @sTotalAgentCnt INT ,
            @sTotalRollingHKD NUMERIC(18, 4) ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001' ,
            @sCurYearMthBeforeSixMth VARCHAR(6) ,
            @sCurYearMthFm DATETIME2 ,
            @sCurYearMthTo DATETIME2 ,
            @sGroupID NVARCHAR(100),	--AGENT / PLAYER
			@sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheAgentContact VARCHAR(1),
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

     --所有組員
        CREATE TABLE #sAllTeamMembers
            (
              RowID BIGINT ,
              wRole VARCHAR(10) ,
              wTeamRID BIGINT ,
              wStatus CHAR(1) ,
              wYearMth VARCHAR(6) ,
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
              wTabType VARCHAR(30) ,
              wGroupType VARCHAR(30) ,
              wGroupCode VARCHAR(50) ,
              wGroupName NVARCHAR(20) ,
              wSeqNo INT ,--用于排序 
              wGroupAgentCnt INT ,
              wGroupOtherCnt INT ,
              wGroupAmtHKD NUMERIC(18, 4) ,
              wGroupOtherAmtHKD NUMERIC(18, 4)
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

       --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'))
		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@sCurYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheTeamMembers OUTPUT;

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheAgentContact OUTPUT;

     --獲取所有組員
        INSERT  INTO #sAllTeamMembers
                ( RowID ,
                  wRole ,
                  wTeamRID ,
                  wStatus ,
                  wYearMth ,
                  wUsrRID
	           )
                SELECT  RowID ,
                        wRole ,
                        wTeamRID ,
                        wStatus ,
                        wYearMth ,
                        wUsrRID
                FROM    dbo.eTeamMembers AS etm WITH ( NOLOCK )
                WHERE   ( ( @sIsCurrent = 'Y'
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
                SELECT  RowID ,
                        wRole ,
                        wTeamRID ,
                        wStatus ,
                        wYearMth ,
                        wUsrRID
                FROM    arch.vwTeamMembers AS vtm WITH ( NOLOCK )
                WHERE   @sUseArcheTeamMembers = 'Y'
                        AND @sIsCurrent = 'N'
                        AND vtm.wYearMth = @sCurYearMth
                        AND vtm.wStatus = 'A'
                        AND vtm.wTeamRID = @pTeamRID
                        AND vtm.wRole = 'MEMBER'
						

	--獲取所有跟進的戶口
        ;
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
                                AND maf.wStatus = 'A'
                                AND maf.wTeamRid = @pTeamRID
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
                                AND mafd.wStatus = 'A'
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

        INSERT  INTO #sRtnTable
                ( wTabType ,
                  wGroupType ,
                  wGroupCode ,
                  wGroupName ,
                  wGroupAgentCnt ,
                  wGroupOtherCnt ,
                  wGroupAmtHKD ,
                  wGroupOtherAmtHKD
                )
                SELECT  'Top' ,
                        'Role' ,
                        @pRole ,
                        N'身份' ,
                        0 ,
                        0 ,
                        0 ,
                        0

	--獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
	;
        INSERT  INTO #sTmpAgentList
                ( wUsrRiD ,
                  wRole ,
                  wAgentCodeIn
                )
                SELECT  etm.wUsrRID ,
                        etm.wRole ,
                        af.wAgentCodeIn
                FROM    #sAllTeamMembers etm WITH ( NOLOCK )
                        INNER JOIN #sAgentFollow af WITH ( NOLOCK ) ON ( af.wUsrRid = etm.wUsrRID
                                                              AND af.wStatus = 'A'
                                                              AND af.wDtlStatus = 'A'
                                                              )
                        INNER JOIN dbo.mAgent ma WITH ( NOLOCK ) ON ma.wAgentCodeIn = af.wAgentCodeIn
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
                        af.wAgentCodeIn;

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
                        INNER JOIN mAgent ma ON mal.wAgentCodeIn = ma.wAgentCodeIn
                WHERE   mal.wEffectYearMth <= @sCurYearMth
                        AND ( mal.wExpireYearMth IS NULL
                              OR mal.wExpireYearMth = ''
                              OR mal.wExpireYearMth >= @sCurYearMth
                            );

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
                    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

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
                                                    + wCreditAmtYellow
                                                    + wCreditAmtForeign, 0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                    / ( wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow
                        + wCreditAmtForeign ))
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn;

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

	   --Except these new items, others will be transfered from spq.GetMD_AgentDataAnalysis
	   --Product 產品使用戶口
        IF ( ISNULL(@pTabType, '') IN ( '', 'Product' ) )
            BEGIN
		  --Product-->集團總轉碼戶口(A+B+營運+海外點)
		  ;
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD
                        )
                        SELECT  'Product' ,
                                N'TotalRollingAgentCnt' ,
                                'TotalRollingAgentCnt' ,
                                N'集團總轉碼戶口' ,
                                ISNULL(COUNT(DISTINCT tala.wAgentCodeIn), 0) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wRollingHKD > 0;						   		    					   		

		  --Product-->總批M戶口
		  ;
                WITH    cteCreditTran
                          AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCreateDate ) AS RN ,
                                        ect.wAgentCodeIn ,
                                        ect.wCreditAmtDiff
                               FROM     dbo.eCreditTran ect
                               WHERE    ect.wStatus = 'A'
                             ),
                        cteData
                          AS ( SELECT   COUNT(1) AS wCurrentMonthNewMarkerAgentCnt
                               FROM     #sTmpAgentList tal
                                        INNER JOIN cteCreditTran cct ON ( cct.wAgentCodeIn = tal.wAgentCodeIn
                                                              AND cct.wCreditAmtDiff > 0
                                                              )
                             )
                    INSERT  INTO #sRtnTable
                            ( wTabType ,
                              wGroupType ,
                              wGroupCode ,
                              wGroupName ,
                              wGroupAgentCnt ,
                              wGroupOtherCnt ,
                              wGroupAmtHKD ,
                              wGroupOtherAmtHKD
                            )
                            SELECT  'Product' ,
                                    N'TotalMarkerAgentCnt' ,
                                    'TotalMarkerAgentCnt' ,
                                    N'總批M戶口' ,
                                    cd.wCurrentMonthNewMarkerAgentCnt ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    cteData cd;

		  --Prodcut-->新批M戶口, ref spq.GetMD_AgentDataAnalysis(Top, CurrentMonthNewMarkerAgentCnt)
		  ;

		  --Product-->營運轉戶口
		  ;
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD
                        )
                        SELECT  'Product' ,
                                'TotalRollingOperateAgentCnt' ,
                                'TotalRollingOperateAgentCnt' ,
                                N'營運戶口' ,
                                ISNULL(COUNT(DISTINCT tl.wAgentCodeIn), 0) ,
                                0 ,
                                0 ,
                                0
                        FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                        WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth;		

		  --Product-->人民幣戶口
		  ;
                WITH    cteData
                          AS ( SELECT   tl.wLvlAgentCodeIn ,
                                        ISNULL(SUM(otds.wMutiplyPercentage
                                                   / 100 * otds.wRolling
                                                   * tcr.wFxRate), 0) AS wRollingHKD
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
                             )
                    INSERT  INTO #sRtnTable
                            ( wTabType ,
                              wGroupType ,
                              wGroupCode ,
                              wGroupName ,
                              wGroupAgentCnt ,
                              wGroupOtherCnt ,
                              wGroupAmtHKD ,
                              wGroupOtherAmtHKD
                            )
                            SELECT  'Product' ,
                                    'TotalRollingCNYAgentCnt' ,
                                    'TotalRollingCNYAgentCnt' ,
                                    N'人民幣戶口' ,
                                    ISNULL(COUNT(DISTINCT ad.wLvlAgentCodeIn),
                                           0) ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    cteAgentData ad;

		  --Product-->A+B數戶口
		  ;
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD
                        )
                        SELECT  'Product' ,
                                'TotalRollingRolling_AandBAgentCnt' ,
                                'TotalRollingRolling_AandBAgentCnt' ,
                                N'A+B數戶口' ,
                                ISNULL(COUNT(DISTINCT tl.wAgentCodeIn), 0) ,
                                0 ,
                                0 ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                        WHERE   ( mabrd.wRollingAPlayHKD > 0
                                  OR mabrd.wRollingBPlayHKD > 0
                                )
                                AND mabrd.wYearMth = @sCurYearMth;

		  --Product-->電投戶口, ref spq.GetMD_AgentDataAnalysis(Achieve, Product_Rolling_Tel)
		  ;
            END;

	   --Rolling 轉碼項目
        IF ( ISNULL(@pTabType, '') IN ( '', 'Rolling' ) )
            BEGIN		
		--Rolling-->集團總轉碼(A+B+營運+海外點)
		;
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD
                        )
                        SELECT  'Rolling' ,
                                N'TotalRolling' ,
                                'TotalRolling' ,
                                N'集團總轉碼戶(億)' ,
                                0 ,
                                0 ,
                                SUM(tala.wRollingHKD) ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wRollingHKD > 0;						   		    					   		
		  
	     --Rolling-->已回M總轉碼, ref spq.GetMD_AgentDataAnalysis(Top, TotalRollingMarker)
		;

		--Rolling-->轉碼倍數, ref spq.GetMD_AgentDataAnalysis(Top, TotalRollingRatio)
		;

		--Rolling-->轉碼倍數, ref spq.GetMD_AgentDataAnalysis(Top, TotalRollingOperate)
		;

		--Rolling-->人民幣轉碼, ref spq.GetMD_AgentDataAnalysis(Top, TotalRollingCNY)
		;

		--Rolling-->現金轉碼, ref spq.GetMD_AgentDataAnalysis(Top, TotalRollingCash)
		;

		--Rolling-->海外廳轉碼(億), ref spq.GetMD_AgentDataAnalysis(Top, TotalOverSeaRolling)
		;

		--Rolling-->電投轉碼, ref spq.GetMD_AgentDataAnalysis(Achieve, Product_Rolling_Tel)
		;

		--Rolling-->好e投轉碼
            END;

	   --Region 地區使用戶口
        IF ( ISNULL(@pTabType, '') IN ( '', 'Region' ) )
            BEGIN
			 --Region-->澳門, ref spq.GetMD_AgentDataAnalysis(Achieve, Area_Macau)
			 ;

			 --Region-->菲律賓, ref spq.GetMD_AgentDataAnalysis(Achieve, Area_Philippines)
			 ;

			 --Region-->韓國, ref spq.GetMD_AgentDataAnalysis(Achieve, Area_Korea)
			 ;

			 --Region-->越南, ref spq.GetMD_AgentDataAnalysis(Achieve, Area_Vietnam)
			 ;

			 --Region-->澳洲, ref spq.GetMD_AgentDataAnalysis(Achieve, Area_Australia)
			 ;

			 --Region-->海外點團次, ref spq.GetMD_AgentDataAnalysis(Top, TotalForeignTourCnt)
			 ;			

                SET @pTabType = @pTabType;
            END;

        SELECT  wTabType ,
                wGroupType ,
                wGroupCode ,
                wGroupName ,
                wSeqNo ,
                wGroupAgentCnt ,
                wGroupOtherCnt ,
                wGroupAmtHKD ,
                wGroupOtherAmtHKD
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
