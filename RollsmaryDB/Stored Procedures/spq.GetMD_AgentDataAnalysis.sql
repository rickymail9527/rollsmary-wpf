SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis]
    (
      /*
		EXEC [spq].[GetMD_AgentDataAnalysis] 1000000124,'201510','','top','MEMBER',99000000010023
		EXEC [spq].[GetMD_AgentDataAnalysis] 1000000124,'201510','','Achieve','MEMBER',99000000010023

		版面:市場系統-->客戶數據分析
	*/
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pTabType VARCHAR(30) , -- Top(Top總數部分),Achieve(業績),PlaceIn(入場),Marker(借貸),Contact(接觸),AccountStructure(戶口結構)
      @pRole VARCHAR(10) , -- 身份
      @pTeamRID BIGINT --組別
    )
AS
    BEGIN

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

       --DECLARE @sUseArch VARCHAR(1)
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheTeamMembers VARCHAR(1),
				@sUseArcheIOUTran VARCHAR(1),
				@sUseArcheAgentContact VARCHAR(1),
				@sUseArcheCustWinLossTran VARCHAR(1),
				@sUseArcheTeamTarget VARCHAR(1);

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
            @sGroupID NVARCHAR(100);	--AGENT / PLAYER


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

		SET @sTable = 'eTeamTarget';
		SET @sDateTime = CONCAT(@sCurYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheTeamTarget OUTPUT;
							 							
														
		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = @sCurMonthStartDate;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;
							 							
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

	--Member Count
	;
        SELECT  @sTeamMemberCnt = ISNULL(COUNT(1), 1)
        FROM    #sAllTeamMembers
        WHERE   wTeamRID = @pTeamRID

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
                GROUP BY sa.wAgentCodeIn;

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
	--,@sTeamMemberCnt				AS sTeamMemberCnt			
	--,@sTotalAgentCnt				as sTotalAgentCnt			
	--,@sTotalRollingHKD				as sTotalRollingHKD		
	--,@sDefaultMainCompNo			as sDefaultMainCompNo		
	--,@sDefaultMainCageCodeIn 		as sDefaultMainCageCodeIn 


	--入場和借貸才需要判斷是否有批額(wIsCredit = 'Y'表示有批額,否則表示無批額)
        IF ( ISNULL(@pTabType, '') IN ( '', 'PlaceIn', 'Marker', 'Top' )
             OR CHARINDEX('AccountStructure', ISNULL(@pTabType, '')) > 0
           )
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
	
		--SELECT * FROM #sTmpAgentListAmt	
            END;
		
	--接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 
        IF ( ISNULL(@pTabType, '') IN ( '', 'Contact', 'Marker' )
             OR CHARINDEX('AccountStructure', ISNULL(@pTabType, '')) > 0
           )
            BEGIN
		--判斷是否過期
		--;WITH ctemAgentIOU AS (
		--	SELECT tala.wAgentCodeIn,
		--		   (CASE WHEN DATEADD(DAY, ai.wCreditDay - 1, ISNULL(ai.wCheckOutDateTime,ai.wCurDateTime)) < @sCurDateTime AND ai.wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END) AS wIsOverdue,
		--		   (CASE WHEN ai.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(ai.wCheckOutDateTime, ai.wCurDateTime), @sCurDateTime) - ISNULL(ai.wCreditDay, 0) + 1
		--					   ELSE DATEDIFF(DAY, ai.wCurDateTime, @sCurDateTime) - ISNULL(ai.wCreditDay, 0) + 1 END) AS wDayPassed
		--	FROM #sTmpAgentListAmt tala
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

		--SELECT * FROM #sTmpAgentListAmt
            END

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

	--SELECT * FROM #sTmpAgentListAmt


	--Top和接觸才需要判斷是否 聯絡（接觸） 過,wIsContact = 'Y'表示有接觸過，否則沒接觸過
        IF ( ISNULL(@pTabType, '') IN ( '', 'Top', 'Contact' ) )
            BEGIN
		--判斷Agent是否接觸過

                --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime)

		; WITH    cteAgentContactCurrentMonth
                          AS ( SELECT   ac.wAgentCodeIn
                               FROM     dbo.eAgentContact ac
                                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                               WHERE    ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                            AND
                                                              @sCurMonthEndDateTime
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
            END;


	--Top
        IF ( ISNULL(@pTabType, '') IN ( '', 'Top' ) )
            BEGIN
		--Top-->登入系統市場部同事 (如登入者已經是TEAM LEADER, (1) & (2) 姓名會相同)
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
                                'UserName' ,
                                'UserName' ,
                                mu.wCName ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        FROM    dbo.mUsr mu WITH ( NOLOCK )
                        WHERE   mu.RowID = @pUsrRid

		--Top-->登入系統市場部同事TEAMLEADER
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
                        SELECT  'Top' ,
                                'LeaderName' ,
                                'LeaderName' ,
                                mu.wCName ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        FROM    #sAllTeamMembers etm WITH ( NOLOCK )
                                LEFT JOIN dbo.mUsr mu WITH ( NOLOCK ) ON mu.RowID = etm.wUsrRID
                        WHERE   etm.wTeamRID = @pTeamRID
                                AND etm.wStatus = 'A'
                                AND etm.wYearMth = ''
                                AND etm.wRole = 'LEADER'
                                OR etm.wRole = 'DIRECTOR'
                                OR etm.wRole = 'MANAGER'
                                OR etm.wRole = 'VP';

		--Top-->排名           (同TEAM同事之間的業績排名 (如登入者是TEAM LEADER, 不用顯示排名))
                IF @pRole = 'VP'
                    OR @pRole = 'DIRECTOR'
                    OR @pRole = 'MANAGER'
                    OR @pRole = 'LEADER'
                    BEGIN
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
                                        'TotalAchieveTeamRank' ,
                                        'TotalAchieveTeamRank' ,
                                        N'排名' ,
                                        0 ,
                                        0 ,
                                        0 ,
                                        0;
                    END;
                ELSE
                    BEGIN
			-- Leader應該是不算排名的
			;
                        WITH    cteTeamUserAgent
                                  AS ( SELECT   etm.wUsrRID ,
                                                af.wAgentCodeIn
                                       FROM     #sAllTeamMembers etm WITH ( NOLOCK )
                                                INNER JOIN #sAgentFollow af
                                                WITH ( NOLOCK ) ON ( af.wUsrRid = etm.wUsrRID
                                                              AND af.wStatus = 'A'
                                                              AND af.wDtlStatus = 'A'
                                                              )
                                       WHERE    etm.wTeamRID = @pTeamRID
                                                AND etm.wRole = 'MEMBER'
                                                AND af.wUsrRid = etm.wUsrRID
                                       GROUP BY etm.wUsrRID ,
                                                af.wAgentCodeIn
                                     ),
                                cteTeamUserAgentDownLine
                                  AS ( SELECT   mal.wAgentCodeIn ,
                                                mal.wLvlAgentCodeIn ,
                                                tua.wUsrRID
                                       FROM     dbo.mAgentLevel mal WITH ( NOLOCK )
                                                INNER JOIN cteTeamUserAgent tua ON tua.wAgentCodeIn = mal.wLvlAgentCodeIn
                                       WHERE    ISNULL(mal.wExpireYearMth, '') = ''
                                     ),
                                cteData
                                  AS ( SELECT   tuadl.wUsrRID ,
                                                ISNULL(SUM(otds.wMutiplyPercentage
                                                           / 100
                                                           * otds.wRolling
                                                           * tcr.wFxRate), 0) AS wRollingHKD
                                       FROM     opt.eOPTranDtlSection otds
                                                WITH ( NOLOCK )
                                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                                INNER JOIN cteTeamUserAgentDownLine tuadl ON tuadl.wAgentCodeIn = otds.wAgentCodeIn
                                       WHERE    otds.wStatusOperate NOT IN (
                                                '4', '9' )
                                                AND SUBSTRING(otds.wPeriodCodeIn,
                                                              4, 6) = @sCurYearMth
                                       GROUP BY tuadl.wUsrRID
                                       UNION ALL
                                       SELECT   tuadl.wUsrRID ,
                                                SUM(mabrd.wRollingAPlayHKD
                                                    + mabrd.wRollingBPlayHKD
                                                    + mabrd.wForeignTranHKD) AS wRollingHKD
                                       FROM     dbo.mAgentBalRollingMonth mabrd
                                                WITH ( NOLOCK )
                                                INNER JOIN cteTeamUserAgentDownLine tuadl ON tuadl.wAgentCodeIn = mabrd.wAgentCodeIn
                                       WHERE    mabrd.wYearMth = @sCurYearMth
                                       GROUP BY tuadl.wUsrRID
                                     ),
                                cteDataRank
                                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY SUM(cd.wRollingHKD) )
                                                + 1 AS wRank ,
                                                cd.wUsrRID
                                       FROM     cteData cd
                                       GROUP BY cd.wUsrRID
                                     ),
                                cteDataCnt
                                  AS ( SELECT   COUNT(1) + 1 AS wTotalCnt
                                       FROM     cteDataRank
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
                                    SELECT  'Top' ,
                                            'TotalAchieveTeamRank' ,
                                            'TotalAchieveTeamRank' ,
                                            N'排名' ,
                                            dr.wRank ,
                                            dc.wTotalCnt ,
                                            0 ,
                                            0
                                    FROM    cteDataRank dr ,
                                            cteDataCnt dc
                                    WHERE   dr.wUsrRID = @pUsrRid;
                    END;

		--Top-->總戶口數          (登入系統市場部同事下的戶口數量 (如登入者是TEAM LEADER, 包含所有TEAM MEMBER的所有戶口數))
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
                                'TotalAgentCnt' ,
                                'TotalAgentCnt' ,
                                N'總戶口數' ,
                                @sTotalAgentCnt ,
                                0 ,
                                0 ,
                                0;

		--Top-->新增戶口數        （新轉到登入同事跟進但同事未進行接觸）
		--;WITH cteContact AS(
		--	SELECT COUNT(DISTINCT tal.wAgentCodeIn) AS wAgentCnt
		--	FROM #sTmpAgentList tal
		--	LEFT JOIN dbo.eAgentContact ac ON ac.wAgentCodeIn = tal.wAgentCodeIn
		--	LEFT JOIN CRM.dbo.eContactTranParticipant ctp ON ctp.wAgentCodeIn = ac.wAgentCodeIn
		--	LEFT JOIN CRM.dbo.eContactTran ct ON ct.RowID = ctp.wContactTranRid
		--	WHERE ac.wStatus = 'A' AND
		--		  ac.wAgentCodeIn IS NULL AND
		--	      ac.wContactDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime AND
		--		  ct.wStatus = 'A' AND
		--		  ct.wDateFrom BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime AND
		--		  ctp.wAgentCodeIn IS NULL
		--)
		--INSERT INTO #sRtnTable(wTabType,wGroupType,wGroupCode,wGroupName,wGroupAgentCnt,wGroupOtherCnt,wGroupAmtHKD,wGroupOtherAmtHKD)
		--SELECT 'Top','NewAgentCnt',N'新增戶口數',c.wAgentCnt,0,0,0
		--FROM cteContact c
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
                                'NewAgentCnt' ,
                                'NewAgentCnt' ,
                                N'新增戶口數' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsContact = 'N'

		--Top-->調離戶口數       （新移除的戶口數量(7天; 詳情請參考Layer 2)）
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
                        SELECT  'Top' ,
                                'NewRemoveAgentCnt' ,
                                'NewRemoveAgentCnt' ,
                                N'調離戶口數' ,
                                COUNT(DISTINCT af.wAgentCodeIn) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sAllTeamMembers etm WITH ( NOLOCK )
                                INNER JOIN #sAgentFollow af WITH ( NOLOCK ) ON af.wUsrRid = etm.wUsrRID
                                INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = af.wAgentCodeIn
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
                                AND ( ( af.wStatus = 'T'
                                        AND af.wUpdDt < DATEADD(DAY, -7,
                                                              @sCurDateTime)
                                      )
                                      OR ( af.wStatus = 'T'
                                           AND af.wUpdDt < DATEADD(DAY, -7,
                                                              @sCurDateTime)
                                         )
                                    )

		--Top-->目標轉碼數
		          
		--TOTAL_ROLLING_RETURNM	 代理組 已回M轉碼數(億)		 TargetRollingReturnM
		--TOTAL_ROLLING_MARKER	 玩家組 總轉碼數(億) M+現		 TargetRollingMarker
		--CASH_ROLLING			 現金轉碼目標				 TargetRollingCash	   
		--OPERATE_ROLLING		 營運轉碼目標				 TargetRollingOperate   
		--CNY_ROLLING			 人民幣轉碼目標				 TargetRollingCNY	  
                
                --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'))
                
                ;WITH    cteAllTeamTarget
                          AS ( SELECT   ett.wType ,
                                        ett.wTarget
                               FROM     dbo.eTeamTarget ett
                               WHERE    ett.wYearMth = @sCurYearMth
                                        AND ett.wStatus = 'A'
                                        AND ett.wTeamRid = @pTeamRID
                               UNION ALL
                               SELECT   vtt.wType ,
                                        vtt.wTarget
                               FROM     arch.vwTeamTarget vtt
                               WHERE    @sUseArcheTeamTarget = 'Y'
                                        AND vtt.wYearMth = @sCurYearMth
                                        AND vtt.wStatus = 'A'
                                        AND vtt.wTeamRid = @pTeamRID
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
                            SELECT  'Top' ,
                                    CASE WHEN att.wType = 'TOTAL_ROLLING_RETURNM'
                                              OR att.wType = 'TOTAL_ROLLING_MARKER'
                                         THEN 'TargetRollingMarker'
                                         WHEN att.wType = 'CASH_ROLLING'
                                         THEN 'TargetRollingCash'
                                         WHEN att.wType = 'OPERATE_ROLLING'
                                         THEN 'TargetRollingOperate'
                                         WHEN att.wType = 'CNY_ROLLING'
                                         THEN 'TargetRollingCNY'
                                         WHEN att.wType = 'ROLLING_MULTIPLE'
                                         THEN 'TargetRollingMultiple'
                                         WHEN att.wType = 'TOTAL_OVERSEA_ROLLING'
                                         THEN 'TargetTotalOverseaRolling'
                                         WHEN att.wType = 'TOTAL_FOREIGN_TOUR_CNT'
                                         THEN 'TargetTotalForeignTourCnt'
                                         WHEN att.wType = 'NEW_AGENT_CNT'
                                         THEN 'TargetCurrentMonthNewAgentCnt'
                                         WHEN att.wType = 'NEW_AGENT_ROLLING'
                                         THEN 'TargetCurrentMonthNewAgentRolling'
                                         WHEN att.wType = 'NEW_MARKER_AGENT_CNT'
                                         THEN 'TargetCurrentMonthNewMarkerAgentCnt'
                                         WHEN att.wType = 'RETENTION_RATIO'
                                         THEN 'TargetRetentionRatio'
                                         WHEN att.wType = 'BOOKING_AGENT_RATIO'
                                         THEN 'TargetBookingAgentRatio'
								 ---  New Stuff  --
                                         WHEN att.wType = 'TOTAL_ROLLING_AGENT_CNT'
                                         THEN 'TargetRollingAgentCnt'
                                         WHEN att.wType = 'TOTAL_MARKER_AGENT_CNT'
                                         THEN 'TargetMarkerAgentCnt'
                                         WHEN att.wType = 'OPERATE_AGENT_CNT'
                                         THEN 'TargetOperateAgentCnt'
                                         WHEN att.wType = 'CNY_AGENT_CNT'
                                         THEN 'TargetCNYAgentCnt'
                                         WHEN att.wType = 'AANDB_AGENT_CNT'
                                         THEN 'TargetAandBAgentCnt'
                                         WHEN att.wType = 'TOTAL_ROLLING_TEL_AGENT_CNT'
                                         THEN 'TargetTotalRollingTelAgentCnt'
                                         WHEN att.wType = 'TOTAL_TELEBET_AGENT_CNT'
                                         THEN 'TargetTotalTelebetAgentCnt'
                                         WHEN att.wType = 'TOTAL_ROLLING'
                                         THEN 'TargetTotalRolling'
                                         WHEN att.wType = 'TOTAL_ROLLING_TEL'
                                         THEN 'TargetTotalRollingTel'
                                         WHEN att.wType = 'TOTAL_ROLLING_TELEBET'
                                         THEN 'TargetTotalRollingTelebet'
                                         WHEN att.wType = 'AREA_MACAU'
                                         THEN 'TargetAreaMacau'
                                         WHEN att.wType = 'AREA_PHILIPPINES'
                                         THEN 'TargetAreaPhilippines'
                                         WHEN att.wType = 'AREA_KOREA'
                                         THEN 'TargetAreaKorea'
                                         WHEN att.wType = 'AREA_VIETNAM'
                                         THEN 'TargetAreaVietnam'
                                         WHEN att.wType = 'AREA_AUSTRALIA'
                                         THEN 'TargetAreaAustralia'
                                    END ,
                                    CASE WHEN att.wType = 'TOTAL_ROLLING_RETURNM'
                                              OR att.wType = 'TOTAL_ROLLING_MARKER'
                                         THEN 'TargetRollingMarker'
                                         WHEN att.wType = 'CASH_ROLLING'
                                         THEN 'TargetRollingCash'
                                         WHEN att.wType = 'OPERATE_ROLLING'
                                         THEN 'TargetRollingOperate'
                                         WHEN att.wType = 'CNY_ROLLING'
                                         THEN 'TargetRollingCNY'
                                         WHEN att.wType = 'ROLLING_MULTIPLE'
                                         THEN 'TargetRollingMultiple'
                                         WHEN att.wType = 'TOTAL_OVERSEA_ROLLING'
                                         THEN 'TargetTotalOverseaRolling'
                                         WHEN att.wType = 'TOTAL_FOREIGN_TOUR_CNT'
                                         THEN 'TargetTotalForeignTourCnt'
                                         WHEN att.wType = 'NEW_AGENT_CNT'
                                         THEN 'TargetCurrentMonthNewAgentCnt'
                                         WHEN att.wType = 'NEW_AGENT_ROLLING'
                                         THEN 'TargetCurrentMonthNewAgentRolling'
                                         WHEN att.wType = 'NEW_MARKER_AGENT_CNT'
                                         THEN 'TargetCurrentMonthNewMarkerAgentCnt'
                                         WHEN att.wType = 'RETENTION_RATIO'
                                         THEN 'TargetRetentionRatio'
                                         WHEN att.wType = 'BOOKING_AGENT_RATIO'
                                         THEN 'TargetBookingAgentRatio'
								 ---  New Stuff  --
                                         WHEN att.wType = 'TOTAL_ROLLING_AGENT_CNT'
                                         THEN 'TargetRollingAgentCnt'
                                         WHEN att.wType = 'TOTAL_MARKER_AGENT_CNT'
                                         THEN 'TargetMarkerAgentCnt'
                                         WHEN att.wType = 'OPERATE_AGENT_CNT'
                                         THEN 'TargetOperateAgentCnt'
                                         WHEN att.wType = 'CNY_AGENT_CNT'
                                         THEN 'TargetCNYAgentCnt'
                                         WHEN att.wType = 'AANDB_AGENT_CNT'
                                         THEN 'TargetAandBAgentCnt'
                                         WHEN att.wType = 'TOTAL_ROLLING_TEL_AGENT_CNT'
                                         THEN 'TargetTotalRollingTelAgentCnt'
                                         WHEN att.wType = 'TOTAL_TELEBET_AGENT_CNT'
                                         THEN 'TargetTotalTelebetAgentCnt'
                                         WHEN att.wType = 'TOTAL_ROLLING'
                                         THEN 'TargetTotalRolling'
                                         WHEN att.wType = 'TOTAL_ROLLING_TEL'
                                         THEN 'TargetTotalRollingTel'
                                         WHEN att.wType = 'TOTAL_ROLLING_TELEBET'
                                         THEN 'TargetTotalRollingTelebet'
                                         WHEN att.wType = 'AREA_MACAU'
                                         THEN 'TargetAreaMacau'
                                         WHEN att.wType = 'AREA_PHILIPPINES'
                                         THEN 'TargetAreaPhilippines'
                                         WHEN att.wType = 'AREA_KOREA'
                                         THEN 'TargetAreaKorea'
                                         WHEN att.wType = 'AREA_VIETNAM'
                                         THEN 'TargetAreaVietnam'
                                         WHEN att.wType = 'AREA_AUSTRALIA'
                                         THEN 'TargetAreaAustralia'
                                    END ,
                                    CASE WHEN att.wType = 'TOTAL_ROLLING_RETURNM'
                                              OR att.wType = 'TOTAL_ROLLING_MARKER'
                                         THEN N'總M轉碼目標'
                                         WHEN att.wType = 'CASH_ROLLING'
                                         THEN N'現金轉碼目標'
                                         WHEN att.wType = 'OPERATE_ROLLING'
                                         THEN N'營運轉碼目標'
                                         WHEN att.wType = 'CNY_ROLLING'
                                         THEN N'人民幣轉碼目標'
                                         WHEN att.wType = 'ROLLING_MULTIPLE'
                                         THEN N'轉碼倍數'
                                         WHEN att.wType = 'TOTAL_OVERSEA_ROLLING'
                                         THEN N'海外廳轉碼'
                                         WHEN att.wType = 'TOTAL_FOREIGN_TOUR_CNT'
                                         THEN N'海外點團次'
                                         WHEN att.wType = 'NEW_AGENT_CNT'
                                         THEN N'新開戶'
                                         WHEN att.wType = 'NEW_AGENT_ROLLING'
                                         THEN N'新開戶轉碼'
                                         WHEN att.wType = 'NEW_MARKER_AGENT_CNT'
                                         THEN N'新批M戶口'
                                         WHEN att.wType = 'RETENTION_RATIO'
                                         THEN N'回頭率'
                                         WHEN att.wType = 'BOOKING_AGENT_RATIO'
                                         THEN N'預約戶比例'
								 ---  New Stuff  --
                                         WHEN att.wType = 'TOTAL_ROLLING_AGENT_CNT'
                                         THEN N'集團總轉碼戶口'
                                         WHEN att.wType = 'TOTAL_MARKER_AGENT_CNT'
                                         THEN N'總批M戶口'
                                         WHEN att.wType = 'OPERATE_AGENT_CNT'
                                         THEN N'營運戶口'
                                         WHEN att.wType = 'CNY_AGENT_CNT'
                                         THEN N'人民幣戶口'
                                         WHEN att.wType = 'AANDB_AGENT_CNT'
                                         THEN N'A+B數戶口'
                                         WHEN att.wType = 'TOTAL_ROLLING_TEL_AGENT_CNT'
                                         THEN N'電投戶口'
                                         WHEN att.wType = 'TOTAL_TELEBET_AGENT_CNT'
                                         THEN N'好e投戶口'
                                         WHEN att.wType = 'TOTAL_ROLLING'
                                         THEN N'集團總轉碼'
                                         WHEN att.wType = 'TOTAL_ROLLING_TEL'
                                         THEN N'電投轉碼'
                                         WHEN att.wType = 'TOTAL_ROLLING_TELEBET'
                                         THEN N'好e投轉碼'
                                         WHEN att.wType = 'AREA_MACAU'
                                         THEN N'澳門'
                                         WHEN att.wType = 'AREA_PHILIPPINES'
                                         THEN N'菲律賓'
                                         WHEN att.wType = 'AREA_KOREA'
                                         THEN N'韓國'
                                         WHEN att.wType = 'AREA_VIETNAM'
                                         THEN N'越南'
                                         WHEN att.wType = 'AREA_AUSTRALIA'
                                         THEN N'澳洲'
                                    END ,
                            --wGroupAgentCnt
                                    CASE WHEN att.wType IN ( 'NEW_AGENT_CNT',
                                                             'NEW_MARKER_AGENT_CNT',
                                                             'TOTAL_ROLLING_AGENT_CNT',
                                                             'TOTAL_MARKER_AGENT_CNT',
                                                             'OPERATE_AGENT_CNT',
                                                             'CNY_AGENT_CNT',
                                                             'AANDB_AGENT_CNT',
                                                             'TOTAL_ROLLING_TEL_AGENT_CNT',
                                                             'TOTAL_TELEBET_AGENT_CNT',
                                                             'TOTAL_ROLLING',
                                                             'AREA_MACAU',
                                                             'AREA_PHILIPPINES',
                                                             'AREA_KOREA',
                                                             'AREA_VIETNAM',
                                                             'AREA_AUSTRALIA' )
                                         THEN ROUND(wTarget
                                                    / CASE WHEN @pRole = 'MEMBER'
                                                           THEN @sTeamMemberCnt
                                                           ELSE 1
                                                      END, 0)
								 WHEN att.wType IN ( 'RETENTION_RATIO', 'BOOKING_AGENT_RATIO')
								 THEN wTarget
                                         ELSE 0
                                    END ,
                            --wGroupOtherCnt
                                    CASE WHEN att.wType IN (
                                              'TOTAL_FOREIGN_TOUR_CNT' )
                                         THEN ROUND(wTarget
                                                    / CASE WHEN @pRole = 'MEMBER'
                                                           THEN @sTeamMemberCnt
                                                           ELSE 1
                                                      END, 0)
                                         ELSE 0
                                    END ,
                            --wGroupAmtHKD
                                    CASE WHEN att.wType IN (
                                              'TOTAL_ROLLING_RETURNM',
                                              'TOTAL_ROLLING_MARKER',
                                              'CASH_ROLLING',
                                              'OPERATE_ROLLING', 'CNY_ROLLING',                                              
                                              'TOTAL_OVERSEA_ROLLING',
                                              'NEW_AGENT_ROLLING',
                                              'TOTAL_ROLLING_TEL',
                                              'TOTAL_ROLLING_TELEBET' )
                                         THEN ROUND(wTarget
                                                    / CASE WHEN @pRole = 'MEMBER'
                                                           THEN @sTeamMemberCnt
                                                           ELSE 1
                                                      END, 0)
								 WHEN att.wType = 'ROLLING_MULTIPLE'
								 THEN wTarget
                                         ELSE 0
                                    END ,
                                    0
                            FROM    cteAllTeamTarget att
                            WHERE   ( ( @sGroupID = 'PLAYER'
                                        AND att.wType != 'TOTAL_ROLLING_RETURNM'
                                      )
                                      OR ( @sGroupID = 'AGENT'
                                           AND att.wType != 'TOTAL_ROLLING_MARKER'
                                         )
                                    );


		--Top-->營運轉碼       (所有跟進戶口營運轉碼（HKD）)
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
                        SELECT  'Top' ,
                                'TotalRollingOperate' ,
                                'TotalRollingOperate' ,
                                N'營運轉碼' ,
                                ISNULL(COUNT(DISTINCT tl.wAgentCodeIn), 0) ,
                                0 ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) ,
                                0
                        FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                        WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth;

		--Top-->人民幣轉碼        (所有跟進戶口CNY轉碼（CNY）)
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
                            SELECT  'Top' ,
                                    'TotalRollingCNY' ,
                                    'TotalRollingCNY' ,
                                    N'人民幣轉碼' ,
                                    ISNULL(COUNT(DISTINCT wLvlAgentCodeIn), 0) ,
                                    0 ,
                                    ISNULL(SUM(wRollingHKD), 0) ,
                                    0
                            FROM    cteAgentData ad;

		--Top-->現金轉碼        (所有跟進戶口現金轉碼(HKD))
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
                        SELECT  'Top' ,
                                'TotalRollingCash' ,
                                'TotalRollingCash' ,
                                N'現金轉碼' ,
                                0 ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingAPlayTypeCHKD
                                           + mabrd.wRollingBPlayTypeCHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                        WHERE   mabrd.wYearMth = @sCurYearMth;

		--Top--> 總轉碼(億)
		--代理組目標: 已回M總轉碼(億)-調整計算條件,計算已全部回數的M單(由讓M單所產生的轉碼)
		--玩家組目標: 總轉碼(億)-已回M轉碼(億)+現金轉碼(億)

                DECLARE @sTotalRollingMarkerResult NUMERIC(22, 6) ,
                    @sTotalRollingMarkerRtnResult NUMERIC(22, 6) ,
                    @sCurYear AS VARCHAR(4) ,
                    @sCurMonth AS VARCHAR(2);

                SET @sCurYear = LEFT(@sCurYearMth, 4);
                SET @sCurMonth = RIGHT(@sCurYearMth, 2);

			 -- 回M轉碼
                WITH    cteAllIOUTran
                          AS ( SELECT   wRefNo
                               FROM     arch.vwIOUTran
                               WHERE    wTranType IN ( 'CIO', 'IO', 'SIO',
                                                       'SO','PO' )
                                        AND wStatus = 'C'
                                        AND wLastSettleDate >= @sCurYearMthFm
                                        AND wLastSettleDate <= @sCurYearMthTo
                               UNION ALL
                               SELECT   wRefNo
                               FROM     dbo.eIOUTran
                               WHERE    wTranType IN ( 'CIO', 'IO', 'SIO',
                                                       'SO','PO' )
                                        AND wStatus = 'C'
                                        AND wLastSettleDate >= @sCurYearMthFm
                                        AND wLastSettleDate <= @sCurYearMthTo
                             ),
                        cteAllRollTranDtl
                          AS ( SELECT   erd.RowID ,
                                        erd.wTranNo ,
                                        ertdi.wIOURefNo ,
                                        erd.wAgentCodeIn ,
                                        wRollingHKD
                               FROM     arch.vwRollTranDtl erd
							   LEFT JOIN dbo.eRollTranDtlIOU ertdi ON erd.RowID=ertdi.wReferRID
                               WHERE    erd.wYear = @sCurYear
                                        AND erd.wMonth = @sCurMonth
                                        AND ertdi.wIOURefNo IS NOT NULL
                                        AND ertdi.wIOURefNo <> ''
                               UNION ALL
                               SELECT   erd.RowID ,
                                        erd.wTranNo ,
                                        ertdi.wIOURefNo ,
                                        wAgentCodeIn ,
                                        wRollingHKD
                               FROM     dbo.eRollTranDtl erd
							   LEFT JOIN dbo.eRollTranDtlIOU ertdi ON erd.RowID=ertdi.wReferRID
                               WHERE    wYear = @sCurYear
                                        AND wMonth = @sCurMonth
                                        AND ertdi.wIOURefNo IS NOT NULL
                                        AND ertdi.wIOURefNo <> ''
                             ),
                        cteCurrentRollTranDtl
                          AS ( SELECT DISTINCT
                                        wTranNo
                               FROM     cteAllRollTranDtl crtd
                                        INNER JOIN cteAllIOUTran cait ON ( cait.wRefNo = crtd.wIOURefNo )
                             )
                    SELECT  @sTotalRollingMarkerResult = ISNULL(SUM(crtd.wRollingHKD),
                                                              0) ,
                            @sTotalRollingMarkerRtnResult = ISNULL(SUM(crtd.wRollingHKD),
                                                              0)
                    FROM    cteAllRollTranDtl crtd
                            INNER JOIN cteCurrentRollTranDtl ccrtd ON ( ccrtd.wTranNo = crtd.wTranNo )
                            INNER JOIN #sTmpGrpLevelList tl ON ( tl.wAgentCodeIn = crtd.wAgentCodeIn );

      
                SELECT  @sTotalRollingMarkerResult += ISNULL(SUM(rtn.wGroupAmtHKD),
                                                             0)
                FROM    #sRtnTable rtn
                WHERE   rtn.wTabType = 'Top'
                        AND ( rtn.wGroupType = 'TotalRollingCash'
                              AND rtn.wGroupCode = 'TotalRollingCash'
                            );		     
        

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
                VALUES  ( 'Top' ,
                          'TotalRollingMarker' ,
                          'TotalRollingMarker' ,
                          N'總轉碼' ,
                          0 ,
                          0 ,
                          CASE WHEN @sGroupID = 'PLAYER'
                               THEN @sTotalRollingMarkerResult
                               ELSE @sTotalRollingMarkerRtnResult
                          END ,
                          0
				    );

		--Top--> 轉碼倍數        (所有跟進戶口有批額的戶口總轉碼除以總批額數)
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
                        SELECT  'Top' ,
                                N'TotalRollingRatio' ,
                                'TotalRollingRatio' ,
                                N'轉碼倍數' ,
                                0 ,
                                0 ,
                                IIF(ISNULL(SUM(wCreditAmt + wCreditCapitalAmt
                                               + wCreditAmtYellow
                                               + wCreditAmtForeign), 0) = 0, 0, ( ISNULL(SUM(ISNULL(tala.wRollingHKD,
                                                              0)), 0)
                                                              / SUM(wCreditAmt
                                                              + wCreditCapitalAmt
                                                              + wCreditAmtYellow
                                                              + wCreditAmtForeign) )) ,
                                0
                        FROM    #sTmpAgentListAmt tala;

		--Top-->海外廳轉碼     (所有跟進戶口海外廳轉碼(HKD), 韓國,澳洲,越南加總3個海外廳總轉碼(不包括菲律賓及馬尼拉))

		;
                WITH    cteData
                          AS ( SELECT   ISNULL(SUM(otds.wMutiplyPercentage
                                                   / 100 * otds.wRolling
                                                   * tcr.wFxRate), 0) AS wRollingHKD
                               FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tal ON tal.wAgentCodeIn = otds.wAgentCodeIn
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                               WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                               UNION ALL
                               SELECT   SUM(mabrd.wForeignTranHKD) AS wRollingHKD
                               FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tal ON tal.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                               WHERE    c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND mabrd.wYearMth = @sCurYearMth
                                        AND ( mabrd.wRollingAPlay > 0
                                              OR mabrd.wRollingBPlay > 0
                                              OR mabrd.wForeignTran > 0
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
                            SELECT  'Top' ,
                                    'TotalOverSeaRolling' ,
                                    'TotalOverSeaRolling' ,
                                    N'海外廳轉碼(億)' ,
                                    0 ,
                                    0 ,
                                    SUM(cd.wRollingHKD) ,
                                    0
                            FROM    cteData cd;

		--Top-->海外點團次   (所有跟進戶口出海外團出團次數, 戶口在海外點開工團次(相同週期),(相同地點)(只計一團次))
                WITH    cteTour
                          AS ( SELECT   tl.wUsrRiD ,
                                        ft.wAgentCodeIn ,
                                        ft.wGameSite
                               FROM     mForeignTour ft WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = ft.wAgentCodeIn
                               WHERE    ft.wStartDate BETWEEN @sCurMonthStartDate
                                                      AND     @sCurMonthEndDate
                               GROUP BY tl.wUsrRiD ,
                                        ft.wAgentCodeIn ,
                                        ft.wGameSite
                             ),
                        cteTourCount
                          AS ( SELECT   COUNT(*) wTourCnt
                               FROM     cteTour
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
                            SELECT  'Top' ,
                                    'TotalForeignTourCnt' ,
                                    'TotalForeignTourCnt' ,
                                    N'海外點團次' ,
                                    0 ,
                                    wTourCnt ,
                                    0 ,
                                    0
                            FROM    cteTourCount;
					   
		--Top-->新開戶   (所有跟進戶口當月新開戶口數量)	

  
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
                                N'CurrentMonthNewAgentCnt' ,
                                'CurrentMonthNewAgentCnt' ,
                                N'新開戶' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpGrpLevelList tal
                                INNER JOIN mAgent ma ON tal.wAgentCodeIn = ma.wAgentCodeIn
                                                        AND ma.wCreateDate BETWEEN @sCurMonthStartDate
                                                              AND
                                                              @sCurMonthEndDate

		--Top-->新開戶轉碼(億)   (所有跟進戶口當月新開戶口總戶口的總轉碼數)	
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
                        SELECT  'Top' ,
                                N'CurrentMonthNewAgentRolling' ,
                                'CurrentMonthNewAgentRolling' ,
                                N'新開戶轉碼(億)' ,
                                0 ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingAPlayTypeSHKD
                                           + mabrd.wRollingAPlayTypeIHKD
                                           + mabrd.wRollingAPlayTypeCIHKD
                                           + mabrd.wRollingBPlayTypeSHKD
                                           + mabrd.wRollingBPlayTypeIHKD
                                           + mabrd.wRollingBPlayTypeCIHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mabrd.wAgentCodeIn
                                                            AND ma.wCreateDate >= @sCurYearMthFm
                                                            AND ma.wCreateDate <= @sCurYearMthTo
                        WHERE   mabrd.wYearMth = @sCurYearMth;

		--Top-->新批M戶口	   (當月新增首次批額總戶口數)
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
                                                              AND cct.RN = 1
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
                            SELECT  'Top' ,
                                    N'CurrentMonthNewMarkerAgentCnt' ,
                                    'CurrentMonthNewMarkerAgentCnt' ,
                                    N'新批M戶口' ,
                                    cd.wCurrentMonthNewMarkerAgentCnt ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    cteData cd;

		--Top-->回頭率   (跟進戶口/開工比例-總開工戶口/總跟進戶口)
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
                        SELECT  'Top' ,
                                N'RetentionRatio' ,
                                'RetentionRatio' ,
                                N'回頭率' ,
                                IIF(@sTotalAgentCnt = 0, 0, COUNT(1)
                                / @sTotalAgentCnt) * 100 ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wRollingHKD != 0;

		--Top-->預約戶比例	   (預約開工戶口比例-總跟進戶口*0.6/預約開工戶口數)
		;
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
                            SELECT  'Top' ,
                                    N'BookingAgentRatio' ,
                                    'BookingAgentRatio' ,
                                    N'預約戶比例 (開工戶口)' ,
                                    IIF(@sTotalAgentCnt = 0, 0, COUNT(1)
                                    / @sTotalAgentCnt) * 100 ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    #sTmpAgentList tal
                                    INNER JOIN cteBookingData cbd ON ( cbd.wReqAgentCodeIn = tal.wAgentCodeIn );

		--Top-->業績   (所有跟進戶口本月總轉碼（A數 + B數 + 營運 + 海外團）（HKD）)
                SELECT  @sTotalRollingHKD = ISNULL(ISNULL(SUM(tala.wRollingHKD),
                                                          0), 0)
                FROM    #sTmpAgentListAmt tala;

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
                                'TotalAchieve' ,
                                'TotalAchieve' ,
                                N'業績' ,
                                0 ,
                                0 ,
                                @sTotalRollingHKD ,
                                0



		--Top-->入場次數   (所有跟進戶口場面入場（客人）入場次數)  

	        --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDate)

		;WITH    cteAllCustWinLossTran
                          AS ( SELECT   RowID ,
                                        wRollTranNo
                               FROM     dbo.eCustWinLossTran AS ecwlt WITH ( NOLOCK )
                               WHERE    ecwlt.wStartTime BETWEEN @sCurMonthStartDate
                                                         AND  @sCurMonthEndDate
                               UNION ALL
                               SELECT   RowID ,
                                        wRollTranNo
                               FROM     arch.vwCustWinLossTran AS vcwlt WITH ( NOLOCK )
                               WHERE    @sUseArcheCustWinLossTran = 'Y' AND vcwlt.wStartTime BETWEEN @sCurMonthStartDate
                                                         AND  @sCurMonthEndDate
                             ),
                        cteAllRollTran
                          AS ( SELECT   wTranNo ,
                                        wAgentCodeIn
                               FROM     dbo.eRollTran ert WITH ( NOLOCK )
                               UNION ALL
                               SELECT   wTranNo ,
                                        wAgentCodeIn
                               FROM     arch.vwRollTran vert WITH ( NOLOCK )
                             ),
                        cteAgentCnt
                          AS ( SELECT   tgll.wAgentCodeIn ,
                                        ISNULL(COUNT(cwlt.RowID), 0) AS wPlaceInCnt
                               FROM     #sTmpGrpLevelList tgll
                                        INNER JOIN cteAllRollTran rt WITH ( NOLOCK ) ON rt.wAgentCodeIn = tgll.wAgentCodeIn
                                        INNER JOIN cteAllCustWinLossTran cwlt
                                        WITH ( NOLOCK ) ON cwlt.wRollTranNo = rt.wTranNo
                               GROUP BY tgll.wAgentCodeIn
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
                            SELECT  'Top' ,
                                    'PlaceInAgentCustCnt' ,
                                    'PlaceInAgentCustCnt' ,
                                    N'入場次數' ,
                                    0 ,
                                    ISNULL(SUM(ac.wPlaceInCnt), 0) ,
                                    0 ,
                                    0
                            FROM    cteAgentCnt AS ac;



		--Top-->戶口數   (所有跟進戶口場面入場獨立戶口數量)  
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
                                N'PlaceInAgentCnt' ,
                                'PlaceInAgentCnt' ,
                                N'戶口數' ,
                                COUNT(tala.wAgentCodeIn) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsPlaceIn = 'Y';



		--Top-->入場比率     (所有跟進戶口場面入場獨立戶口數量除以所有跟進戶口% )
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
                                N'PlaceInRate' ,
                                'PlaceInRate' ,
                                N'入場比率' ,
                                IIF(@sTotalAgentCnt = 0, 0, COUNT(1)
                                / @sTotalAgentCnt) * 100 ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsPlaceIn = 'Y' 



		--Top-->接觸次數
                --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime)

		;WITH    cteUniqueAgentList
                          AS ( SELECT DISTINCT
                                        tal.wAgentCodeIn
                               FROM     #sTmpAgentList tal
                             ),
                        cteAgentContactCntSource
                          AS ( SELECT   COUNT(1) AS wAgentContactCnt
                               FROM     dbo.eAgentContact ac WITH ( NOLOCK )
                                        INNER JOIN cteUniqueAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                               WHERE    ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                            AND
                                                              @sCurMonthEndDateTime
                                        AND ac.wStatus = 'A'
                               GROUP BY ac.wAgentCodeIn

                               UNION ALL
                               
                               SELECT   COUNT(1) AS wAgentContactCnt
                               FROM     arch.vwAgentContact vac WITH ( NOLOCK )
                                        INNER JOIN cteUniqueAgentList tal ON tal.wAgentCodeIn = vac.wAgentCodeIn
                               WHERE    @sUseArcheAgentContact = 'Y'
                                        AND vac.wContactDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
                                        AND vac.wStatus = 'A'
                               GROUP BY vac.wAgentCodeIn
                             ),
                        cteAgentContactCnt
                          AS ( SELECT   SUM(wAgentContactCnt) AS wAgentContactCnt
                               FROM     cteAgentContactCntSource
                             ),
                        cteContactTranCnt
                          AS (--約見部分是沒放到RollsMary.dbo.eAgentContact的,所以要單獨get
                               SELECT   COUNT(DISTINCT ct.RowID) AS wContactTranCnt
                               FROM     CRM.dbo.eContactTran ct WITH ( NOLOCK )
                                        INNER JOIN CRM.dbo.eContactTranParticipant ctp
                                        WITH ( NOLOCK ) ON ctp.wContactTranRid = ct.RowID
                                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ctp.wAgentCodeIn
								INNER JOIN CRM.dbo.eContactTranUsr ctu WITH ( NOLOCK ) ON ctu.wContactTranRid = ct.RowID  AND ctu.wUsrRid = tal.wUsrRiD
                               WHERE    ct.wDateFrom BETWEEN @sCurMonthStartDateTime
                                                     AND     @sCurMonthEndDateTime
                                        AND ct.wStatus = 'A'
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
                            SELECT  'Top' ,
                                    'ContactCnt' ,
                                    'ContactCnt' ,
                                    N'接觸次數' ,
                                    0 ,
                                    IIF(COUNT(1) = 0, 0, SUM(ISNULL(cte.wAgentContactCnt,
                                                              0)
                                                             + ISNULL(ctc.wContactTranCnt,
                                                              0))) ,
                                    0 ,
                                    0
                            FROM    cteAgentContactCnt cte
                                    INNER JOIN cteContactTranCnt ctc ON 1 = 1;



		--Top-->未聯絡戶口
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
                                'NoContactAgentCnt' ,
                                'NoContactAgentCnt' ,
                                N'未聯絡戶口' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsContact = 'N';

		--Top-->Info-->集團總轉碼戶口(A+B+營運+海外點)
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
                        SELECT  'Top' ,
                                N'GroupTotalRolling' ,
                                'GroupTotalRolling' ,
                                N'集團總轉碼' ,
                                ISNULL(COUNT(DISTINCT tala.wAgentCodeIn), 0) ,
                                0 ,
                                SUM(tala.wRollingHKD) ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wRollingHKD > 0;
				    
		--Top-->Info-->總批M戶口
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
                            SELECT  'Top' ,
                                    N'TotalMarkerAgentCnt' ,
                                    'TotalMarkerAgentCnt' ,
                                    N'總批M戶口' ,
                                    cd.wCurrentMonthNewMarkerAgentCnt ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    cteData cd;				    	

		--Top-->Info-->A+B數戶口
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
                        SELECT  'Top' ,
                                N'TotalRolling_AandBAgentCnt' ,
                                'TotalRolling_AandBAgentCnt' ,
                                N'A+B數戶口' ,
                                ISNULL(COUNT(DISTINCT tl.wLvlAgentCodeIn), 0) ,
                                0 ,
                                0 ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                        WHERE   ( mabrd.wRollingAPlayHKD > 0
                                  OR mabrd.wRollingBPlayHKD > 0
                                )
                                AND mabrd.wYearMth = @sCurYearMth;

		--Top-->Info-->好e投戶口
                WITH    cteEData
                          AS ( SELECT   tl.wLvlAgentCodeIn
                               FROM     dbo.eRollTran rt WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = rt.wAgentCodeIn
                               WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                        AND rt.wShowType = 'E'
                               UNION ALL
                               SELECT   tl.wLvlAgentCodeIn
                               FROM     arch.vwRollTran rt WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = rt.wAgentCodeIn
                               WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                        AND rt.wShowType = 'E'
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
                            SELECT  'TOP' ,
                                    N'TotalRolling_Telebet' ,
                                    'TotalRolling_Telebet' ,
                                    N'好e投' ,
                                    ISNULL(COUNT(DISTINCT tala.wAgentCodeIn),
                                           0) ,
                                    0 ,
                                    SUM(tala.wRollingHKD) ,
                                    0
                            FROM    #sTmpAgentListAmt tala
                                    INNER JOIN cteEData cd ON ( cd.wLvlAgentCodeIn = tala.wAgentCodeIn );

		--未處理需求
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
                                'TotalAdviceOpenCnt' ,
                                'TotalAdviceOpenCnt' ,
                                N'未處理需求' ,
                                0 ,
                                COUNT(1) ,
                                0 ,
                                0
                        FROM    CRM.dbo.eAdvice a WITH ( NOLOCK )
                                INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = a.wAgentCodeIn
                        WHERE   a.wDate BETWEEN @sCurMonthStartDate
                                        AND     @sCurMonthEndDate
                                AND a.wStatus = 'A'
                                AND a.wAdviceStatus NOT IN ( 'CLOSE', 'CANCEL',
                                                             'REJECT' );



		--未處理投訴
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
                                'TotalComplaintOpenCnt' ,
                                'TotalComplaintOpenCnt' ,
                                N'未處理投訴' ,
                                0 ,
                                COUNT(1) ,
                                0 ,
                                0
                        FROM    CRM.dbo.eComplaint c WITH ( NOLOCK )
                        WHERE   c.wTranDt BETWEEN @sCurMonthStartDateTime
                                          AND     @sCurMonthEndDateTime
                                AND c.wStatus = 'A'
                                AND c.wComplaintStatus NOT IN ( 'RESOLVED',
                                                              'CANCEL' );

                DECLARE @sTtlCredit DECIMAL(18, 4) = 0 ,
                    @sTtlRealOutStanding DECIMAL(18, 4) = 0 ,
                    @sTtlRealOutStanding_OD DECIMAL(18, 4) = 0;


                WITH    cteAgentList
                          AS ( SELECT DISTINCT
                                        al.wAgentCodeIn
                               FROM     #sTmpAgentList al
                                        INNER JOIN dbo.mAgent ma ON al.wAgentCodeIn = ma.wAgentCodeIn
                                                              AND ma.wIsDirectCreditAcc = 'Y'
                             )
                    SELECT  @sTtlCredit = SUM(wCreditAmt + wCapitalAmt
                                              + wMthInterestAmt
                                              + wCreditCapitalAmt
                                              + wCashLoanAmt
                                              + wMasterCasinoCreditAmt
                                              + wCreditAmtYellow
                                              + wCreditAmtForeign
											  + wPokerCreditAmt) ,
                            @sTtlRealOutStanding = SUM(wRealOutstanding_CAP
                                                       + wRealOutstanding_MTH
                                                       + wRealOutstanding_MASTER
                                                       + wRealOutstanding_CREDIT
                                                       + wRealOutstanding_IOU
                                                       + wRealOutstanding_CIO
                                                       + wOutstanding_CH
                                                       + wRealOutstanding_Y
                                                       + wRealOutstanding_F
													   + wRealOutstanding_POKER) ,
                            @sTtlRealOutStanding_OD = SUM(wRealOutstanding_CAP_OD
                                                          + wRealOutstanding_MTH_OD
                                                          + wRealOutstanding_MASTER_OD
                                                          + wRealOutstanding_CREDIT_OD
                                                          + wRealOutstanding_IOU_OD
                                                          + wRealOutstanding_CIO_OD
                                                          + wOutstanding_CH_OD
                                                          + wRealOutstanding_Y_OD
                                                          + wRealOutstanding_F_OD
														  + wRealOutstanding_POKER_OD)
                    FROM    dbo.mAgentCredit mac
                            INNER JOIN cteAgentList al ON mac.wAgentCodeIn = al.wAgentCodeIn
                                                          AND ( ( @sIsCurrent = 'Y'
                                                              AND mac.wType = 'LIVE'
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND mac.wDate = FORMAT(@sCurDateTime,
                                                              'yyyy-MM-dd')
                                                              )
                                                              );

                SET @sTtlRealOutStanding = CEILING(@sTtlRealOutStanding
                                                   / 10000) * 10000;
                SET @sTtlRealOutStanding_OD = CEILING(@sTtlRealOutStanding_OD
                                                      / 10000) * 10000;
                SET @sTtlCredit = CEILING(@sTtlCredit / 10000) * 10000;


		--總批額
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
                                'TotalCreditAmtHKD' ,
                                'TotalCreditAmtHKD' ,
                                N'總批額' ,
                                0 ,
                                0 ,
                                @sTtlCredit ,
                                0;

		--總借貸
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
                                'TotalMarkerAmtHKD' ,
                                'TotalMarkerAmtHKD' ,
                                N'總借貸' ,
                                0 ,
                                0 ,
                                @sTtlRealOutStanding ,
                                0;

		--總過期額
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
                                'TotalOverdueMarkerAmtHKD' ,
                                'TotalOverdueMarkerAmtHKD' ,
                                N'總過期額' ,
                                0 ,
                                0 ,
                                @sTtlRealOutStanding_OD ,
                                0;

		--借貸率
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
                                'TotalMarkerRatio' ,
                                'TotalMarkerRatio' ,
                                N'借貸率' ,
                                CASE WHEN @sTtlCredit = 0 THEN 100
                                     ELSE @sTtlRealOutStanding / @sTtlCredit
                                          * 100
                                END ,
                                0 ,
                                0 ,
                                0;

            END;


	--業績(Achieve)
        IF ( ISNULL(@pTabType, '') IN ( '', 'Achieve' ) )
            BEGIN
		--業績 --> 地區分佈     (跟進戶口[澳門] / [菲律賓] / [轉國] / [澳洲] / [越南] / [海外團] 分佈% (HKD) )
		;
                WITH    cteData
                          AS ( SELECT   otds.wCompNo ,
                                        tl.wLvlAgentCodeIn ,
                                        ISNULL(SUM(otds.wMutiplyPercentage
                                                   / 100 * otds.wRolling
                                                   * tcr.wFxRate), 0) AS wRollingHKD
                               FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                               WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                               GROUP BY otds.wCompNo ,
                                        tl.wLvlAgentCodeIn
                               UNION ALL
                               SELECT   mabrd.wCompNo ,
                                        tl.wLvlAgentCodeIn ,
                                        SUM(mabrd.wRollingAPlayHKD
                                            + mabrd.wRollingBPlayHKD
                                            + mabrd.wForeignTranHKD) AS wRollingHKD
                               FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                               WHERE    mabrd.wYearMth = @sCurYearMth
                               GROUP BY mabrd.wCompNo ,
                                        tl.wLvlAgentCodeIn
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
                            SELECT  'Achieve' ,
                                    'Area' ,
                                    CASE WHEN c.wLocationGrp IN ( 'aust01',
                                                              'aust02' )
                                         THEN 'Area_Australia'
                                         WHEN c.wLocationGrp = 'kor01'
                                         THEN 'Area_Korea'
                                         WHEN c.wLocationGrp = 'mac01'
                                         THEN 'Area_Macau'
                                         WHEN c.wLocationGrp IN ( 'philip01',
                                                              'philip02' )
                                         THEN 'Area_Philippines'
                                         WHEN c.wLocationGrp = 'viet01'
                                         THEN 'Area_Vietnam'
                                    END ,
                                    IIF(c.wLocationGrp IN ( 'philip01',
                                                            'philip02' ), N'菲律賓', IIF(c.wLocationGrp IN (
                                    'aust01', 'aust02' ), N'澳洲', mlu.wTitle)) ,
                                    COUNT(DISTINCT cd.wLvlAgentCodeIn) ,
                                    0 ,
                                    ISNULL(SUM(cd.wRollingHKD), 0) ,
                                    0
                            FROM    cteData cd
                                    LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = cd.wCompNo
                                    LEFT JOIN dbo.mLookUp mlu WITH ( NOLOCK ) ON mlu.wType = 'COUNTRY'
                                                              AND mlu.wCode = c.wLocation
                            GROUP BY CASE WHEN c.wLocationGrp IN ( 'aust01',
                                                              'aust02' )
                                          THEN 'Area_Australia'
                                          WHEN c.wLocationGrp = 'kor01'
                                          THEN 'Area_Korea'
                                          WHEN c.wLocationGrp = 'mac01'
                                          THEN 'Area_Macau'
                                          WHEN c.wLocationGrp IN ( 'philip01',
                                                              'philip02' )
                                          THEN 'Area_Philippines'
                                          WHEN c.wLocationGrp = 'viet01'
                                          THEN 'Area_Vietnam'
                                     END ,
                                    IIF(c.wLocationGrp IN ( 'philip01',
                                                            'philip02' ), N'菲律賓', IIF(c.wLocationGrp IN (
                                    'aust01', 'aust02' ), N'澳洲', mlu.wTitle));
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
                        SELECT  'Achieve' ,
                                'Area' ,
                                'Area_Foreign' ,
                                N'海外團' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wForeignTranHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                        WHERE   mabrd.wForeignTranHKD > 0
                                AND mabrd.wYearMth = @sCurYearMth;



		--業績 --> 產品分佈    (跟進戶口[A數] / [B數] / [人民幣] / [營運] / [電投] 分佈% (HKD)  (A為單純A數, B為單純B數, 電投包含電投A & B))   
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
                        SELECT  'Achieve' ,
                                'Product' ,
                                'Product_Rolling_A' ,
                                N'A數' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                        WHERE   mabrd.wRollingAPlayHKD > 0
                                AND mabrd.wYearMth = @sCurYearMth;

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
                        SELECT  'Achieve' ,
                                'Product' ,
                                'Product_Rolling_B' ,
                                N'B數' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingBPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                        WHERE   mabrd.wRollingBPlayHKD > 0
                                AND mabrd.wYearMth = @sCurYearMth;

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
                        SELECT  'Achieve' ,
                                'Product' ,
                                'Product_Rolling_Tel' ,
                                N'電投' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wTelAPlayHKD
                                           + mabrd.wTelBPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                        WHERE   ( mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD ) > 0
                                AND mabrd.wYearMth = @sCurYearMth;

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
                        SELECT  'Achieve' ,
                                'Product' ,
                                'Product_Rolling_Op' ,
                                N'營運' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) ,
                                0
                        FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                        WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth;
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
                            SELECT  'Achieve' ,
                                    'Product' ,
                                    'Product_Rolling_CNY' ,
                                    N'人民幣' ,
                                    COUNT(DISTINCT ad.wLvlAgentCodeIn) ,
                                    0 ,
                                    ISNULL(SUM(ad.wRollingHKD), 0) ,
                                    0
                            FROM    cteAgentData ad;



		--業績 --> 現金及借貸業績比例     (跟進戶口現金轉碼 及 MARKER轉碼比例 (股本, 月息, HOLD佣出M 視為現金) (HKD))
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
                        SELECT  'Achieve' ,
                                'RollingCashAndMarker' ,
                                'RollingCashAndMarker_Cash' ,
                                N'現金' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingAPlayTypeCHKD
                                           + mabrd.wRollingAPlayTypeMIHKD
                                           + mabrd.wRollingBPlayTypeCHKD
                                           + mabrd.wRollingBPlayTypeMIHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                        WHERE   ( mabrd.wRollingAPlayTypeCHKD
                                  + mabrd.wRollingAPlayTypeMIHKD
                                  + mabrd.wRollingBPlayTypeCHKD
                                  + mabrd.wRollingBPlayTypeMIHKD ) > 0
                                AND mabrd.wYearMth = @sCurYearMth;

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
                        SELECT  'Achieve' ,
                                'RollingCashAndMarker' ,
                                'RollingCashAndMarker_Marker' ,
                                N'借貸' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingAPlayTypeSHKD
                                           + mabrd.wRollingAPlayTypeIHKD
                                           + mabrd.wRollingAPlayTypeCIHKD
                                           + mabrd.wRollingBPlayTypeSHKD
                                           + mabrd.wRollingBPlayTypeIHKD
                                           + mabrd.wRollingBPlayTypeCIHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                        WHERE   ( mabrd.wRollingAPlayTypeSHKD
                                  + mabrd.wRollingAPlayTypeIHKD
                                  + mabrd.wRollingAPlayTypeCIHKD
                                  + mabrd.wRollingBPlayTypeSHKD
                                  + mabrd.wRollingBPlayTypeIHKD
                                  + mabrd.wRollingBPlayTypeCIHKD ) > 0
                                AND mabrd.wYearMth = @sCurYearMth


	
		--業績 --> 海外團出團次數       (跟進戶口本年度每月出團次數及獨立戶口數)
		;
                WITH    cteData
                          AS ( SELECT   CAST(sp.wMonth AS INT) AS wMonth ,
                                        COUNT(DISTINCT tl.wLvlAgentCodeIn) AS wAgentCnt ,
                                        COUNT(DISTINCT ft.wForeignTourNo) AS wTourCnt
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN mForeignTour ft WITH ( NOLOCK ) ON DATEPART(MONTH,
                                                              ft.wStartDate) = sp.wMonth
                                                              AND DATEPART(YEAR,
                                                              ft.wStartDate) = SUBSTRING(@sCurYearMth,
                                                              1, 4)
                                        LEFT JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = ft.wAgentCodeIn
                               GROUP BY CAST(sp.wMonth AS INT)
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
                              wGroupOtherAmtHKD
                            )
                            SELECT  'Achieve' ,
                                    'ForeignTourCnt' ,
                                    CONCAT('ForeignTourCnt_', cd.wMonth) ,
                                    CONCAT(cd.wMonth, N'月') ,
                                    cd.wMonth AS wSeqNo ,
                                    cd.wAgentCnt ,
                                    cd.wTourCnt ,
                                    0 ,
                                    0
                            FROM    cteData cd;


		--業績 --> 澳門產品分佈  和  馬尼拉產品分佈      跟進戶口澳門區  和  馬尼拉區[A數] / [B數] / [人民幣] / [營運] / [電投] 分佈% (HKD)  (A為單純A數, B為單純B數, 電投包含電投A & B)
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
                        SELECT  'Achieve' ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A') ,
                                N'A數' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                        WHERE   mabrd.wRollingAPlayHKD > 0
                                AND c.wLocationGrp IN ( 'mac01', 'philip01',
                                                        'philip02' )
                                AND mabrd.wYearMth = @sCurYearMth
                        GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A');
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
                        SELECT  'Achieve' ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_B', 'AreaManilaProduct_Rolling_B') ,
                                N'B數' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingBPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                        WHERE   mabrd.wRollingBPlayHKD > 0
                                AND c.wLocationGrp IN ( 'mac01', 'philip01',
                                                        'philip02' )
                                AND mabrd.wYearMth = @sCurYearMth
                        GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_B', 'AreaManilaProduct_Rolling_B');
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
                        SELECT  'Achieve' ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Tel', 'AreaManilaProduct_Tel') ,
                                N'電投' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wTelAPlayHKD
                                           + mabrd.wTelBPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                        WHERE   ( mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD ) > 0
                                AND c.wLocationGrp IN ( 'mac01', 'philip01',
                                                        'philip02' )
                                AND mabrd.wYearMth = @sCurYearMth
                        GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Tel', 'AreaManilaProduct_Tel');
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
                        SELECT  'Achieve' ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_Op', 'AreaManilaProduct_Rolling_Op') ,
                                N'營運' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) ,
                                0
                        FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                        WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                AND c.wLocationGrp IN ( 'mac01', 'philip01',
                                                        'philip02' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                        GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') ,
                                IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_Op', 'AreaManilaProduct_Rolling_Op');
                WITH    cteData
                          AS ( SELECT   tl.wLvlAgentCodeIn ,
                                        IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wLocation ,
                                        ISNULL(SUM(otds.wMutiplyPercentage
                                                   / 100 * otds.wRolling
                                                   * tcr.wFxRate), 0) AS wRollingHKD
                               FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                               WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                        AND otds.wSettleCurrCode = 'CNY'
                                        AND c.wLocationGrp IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                               GROUP BY tl.wLvlAgentCodeIn ,
                                        IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct')
                               UNION ALL
                               SELECT   tl.wLvlAgentCodeIn ,
                                        IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wLocation ,
                                        ISNULL(SUM(mabrd.wRollingAPlayHKD
                                                   + mabrd.wRollingBPlayHKD
                                                   + mabrd.wForeignTranHKD), 0) AS wRollingHKD
                               FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                               WHERE    mabrd.wYearMth = @sCurYearMth
                                        AND mabrd.wCurrCode = 'CNY'
                                        AND c.wLocationGrp IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                               GROUP BY tl.wLvlAgentCodeIn ,
                                        IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct')
                             ),
                        cteAgentData
                          AS ( SELECT   cd.wLocation ,
                                        cd.wLvlAgentCodeIn ,
                                        ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD
                               FROM     cteData cd
                               GROUP BY cd.wLocation ,
                                        cd.wLvlAgentCodeIn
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
                            SELECT  'Achieve' ,
                                    ad.wLocation ,
                                    CONCAT(ad.wLocation, '_Rolling_CNY') ,
                                    N'人民幣' ,
                                    COUNT(DISTINCT ad.wLvlAgentCodeIn) ,
                                    0 ,
                                    ISNULL(SUM(ad.wRollingHKD), 0) ,
                                    0
                            FROM    cteAgentData ad
                            GROUP BY ad.wLocation ,
                                    CONCAT(ad.wLocation, '_Rolling_CNY')



		--業績 --> 海外廳轉碼分佈  除了澳門和菲律賓 之外的都是海外廳  其中 澳洲包括（澳洲和澳洲HKD），菲律賓包括 菲律賓和馬尼拉
		;
                WITH    cteData
                          AS ( SELECT   otds.wCompNo ,
                                        tl.wLvlAgentCodeIn ,
                                        ISNULL(SUM(otds.wMutiplyPercentage
                                                   / 100 * otds.wRolling
                                                   * tcr.wFxRate), 0) AS wRollingHKD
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
                                        tl.wLvlAgentCodeIn ,
                                        SUM(mabrd.wRollingAPlayHKD
                                            + mabrd.wRollingBPlayHKD
                                            + mabrd.wForeignTranHKD) AS wRollingHKD
                               FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                               WHERE    c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                                        AND mabrd.wYearMth = @sCurYearMth
                               GROUP BY mabrd.wCompNo ,
                                        tl.wLvlAgentCodeIn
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
                            SELECT  'Achieve' ,
                                    'AreaOversea' ,
                                    CASE WHEN c.wLocationGrp IN ( 'aust01',
                                                              'aust02' )
                                         THEN 'AreaOversea_Aust'
                                         WHEN c.wLocationGrp = 'kor01'
                                         THEN 'AreaOversea_Korea'
                                         WHEN c.wLocationGrp = 'viet01'
                                         THEN 'AreaOversea_Vietnam'
                                    END ,
                                    IIF(c.wLocationGrp IN ( 'aust01', 'aust02' ), N'澳洲', mlu.wTitle) ,
                                    COUNT(DISTINCT cd.wLvlAgentCodeIn) ,
                                    0 ,
                                    ISNULL(SUM(cd.wRollingHKD), 0) ,
                                    0
                            FROM    cteData cd
                                    LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = cd.wCompNo
                                    LEFT JOIN dbo.mLookUp mlu WITH ( NOLOCK ) ON mlu.wType = 'COUNTRY'
                                                              AND mlu.wCode = c.wLocation
                            GROUP BY CASE WHEN c.wLocationGrp IN ( 'aust01',
                                                              'aust02' )
                                          THEN 'AreaOversea_Aust'
                                          WHEN c.wLocationGrp = 'kor01'
                                          THEN 'AreaOversea_Korea'
                                          WHEN c.wLocationGrp = 'viet01'
                                          THEN 'AreaOversea_Vietnam'
                                     END ,
                                    IIF(c.wLocationGrp IN ( 'aust01', 'aust02' ), N'澳洲', mlu.wTitle);--業績 --> 海外廳產品分佈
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
                        SELECT  'Achieve' ,
                                'AreaOverseaProduct' ,
                                'AreaOverseaProduct_Rolling_A' ,
                                N'A數' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                        WHERE   mabrd.wRollingAPlayHKD > 0
                                AND c.wLocationGrp NOT IN ( 'mac01',
                                                            'philip01',
                                                            'philip02' )
                                AND mabrd.wYearMth = @sCurYearMth;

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
                        SELECT  'Achieve' ,
                                'AreaOverseaProduct' ,
                                'AreaOverseaProduct_Rolling_B' ,
                                N'B數' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wRollingBPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                        WHERE   mabrd.wRollingBPlayHKD > 0
                                AND c.wLocationGrp NOT IN ( 'mac01',
                                                            'philip01',
                                                            'philip02' )
                                AND mabrd.wYearMth = @sCurYearMth;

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
                        SELECT  'Achieve' ,
                                'AreaOverseaProduct' ,
                                'AreaOverseaProduct_Rolling_Tel' ,
                                N'電投' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(mabrd.wTelAPlayHKD
                                           + mabrd.wTelBPlayHKD), 0) ,
                                0
                        FROM    dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                        WHERE   ( mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD ) > 0
                                AND c.wLocationGrp NOT IN ( 'mac01',
                                                            'philip01',
                                                            'philip02' )
                                AND mabrd.wYearMth = @sCurYearMth;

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
                        SELECT  'Achieve' ,
                                'AreaOverseaProduct' ,
                                'AreaOverseaProduct_Rolling_Op' ,
                                N'營運' ,
                                COUNT(DISTINCT tl.wLvlAgentCodeIn) ,
                                0 ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) ,
                                0
                        FROM    opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                        WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                                AND c.wLocationGrp NOT IN ( 'mac01',
                                                            'philip01',
                                                            'philip02' )
                                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth;
                WITH    cteData
                          AS ( SELECT   tl.wLvlAgentCodeIn ,
                                        ISNULL(SUM(otds.wMutiplyPercentage
                                                   / 100 * otds.wRolling
                                                   * tcr.wFxRate), 0) AS wRollingHKD
                               FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = otds.wCompNo
                               WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
                                        AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
                                        AND otds.wSettleCurrCode = 'CNY'
                                        AND c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
                               GROUP BY tl.wLvlAgentCodeIn
                               UNION ALL
                               SELECT   tl.wLvlAgentCodeIn ,
                                        ISNULL(SUM(mabrd.wRollingAPlayHKD
                                                   + mabrd.wRollingBPlayHKD
                                                   + mabrd.wForeignTranHKD), 0) AS wRollingHKD
                               FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = mabrd.wCompNo
                               WHERE    mabrd.wYearMth = @sCurYearMth
                                        AND mabrd.wCurrCode = 'CNY'
                                        AND c.wLocationGrp NOT IN ( 'mac01',
                                                              'philip01',
                                                              'philip02' )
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
                            SELECT  'Achieve' ,
                                    'AreaOverseaProduct' ,
                                    'AreaOverseaProduct_Rolling_CNY' ,
                                    N'人民幣' ,
                                    COUNT(DISTINCT ad.wLvlAgentCodeIn) ,
                                    0 ,
                                    ISNULL(SUM(ad.wRollingHKD), 0) ,
                                    0
                            FROM    cteAgentData ad;
            END;


	--入場(PlaceIn)
        IF ( ISNULL(@pTabType, '') IN ( '', 'PlaceIn' ) )
            BEGIN
		--入場-->本月入場     (跟進戶口本月已入場(帳房轉碼卡)及未入場獨立戶口%)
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
                        SELECT  'PlaceIn' ,
                                N'CurYearMthPlaceIn' ,
                                IIF(tala.wIsPlaceIn = 'N', 'CurYearMthPlaceIn_NoPlaceIn', N'CurYearMthPlaceIn_YesPlaceIn') ,
                                IIF(tala.wIsPlaceIn = 'N', N'未入場', N'已入場') ,
                                COUNT(tala.wAgentCodeIn) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        GROUP BY IIF(tala.wIsPlaceIn = 'N', 'CurYearMthPlaceIn_NoPlaceIn', N'CurYearMthPlaceIn_YesPlaceIn') ,
                                IIF(tala.wIsPlaceIn = 'N', N'未入場', N'已入場');--入場-->批額入場      (跟進戶口有批額本月已入場及未入場獨立戶口%)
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
                        SELECT  'PlaceIn' ,
                                N'CreditPlaceIn' ,
                                IIF(tala.wIsPlaceIn = 'N', 'CreditPlaceIn_NoPlaceIn', N'CreditPlaceIn_YesPlaceIn') ,
                                IIF(tala.wIsPlaceIn = 'N', N'未入場', N'已入場') ,
                                COUNT(tala.wAgentCodeIn) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                        GROUP BY IIF(tala.wIsPlaceIn = 'N', 'CreditPlaceIn_NoPlaceIn', N'CreditPlaceIn_YesPlaceIn') ,
                                IIF(tala.wIsPlaceIn = 'N', N'未入場', N'已入場');--入場-->現金及借貸入場       (跟進戶口已入場有批額及無批額戶口獨立戶口%)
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
                        SELECT  'PlaceIn' ,
                                N'CashAndMarkerPlaceIn' ,
                                IIF(tala.wIsCredit = 'N', 'CashAndMarkerPlaceIn_Cash', 'CashAndMarkerPlaceIn_Marker') ,
                                IIF(tala.wIsCredit = 'N', N'現金', N'批額') ,
                                COUNT(tala.wAgentCodeIn) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsPlaceIn = 'Y'
                        GROUP BY IIF(tala.wIsCredit = 'N', 'CashAndMarkerPlaceIn_Cash', 'CashAndMarkerPlaceIn_Marker') ,
                                IIF(tala.wIsCredit = 'N', N'現金', N'批額')--入場-->類別       (跟進戶口已入場[WALKIN] 及 [預約] 次數入場%      已經有trip的接觸是預約，在接觸的時候新增的trip是WALKIN)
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
                                        rt.RowID ,
                                        rt.wTranNo
                               FROM     dbo.eRollTran rt WITH ( NOLOCK )
                                        INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                               WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                               UNION ALL
                               SELECT   tgll.wAgentCodeIn ,
                                        tgll.wLvlAgentCodeIn ,
                                        vrt.RowID ,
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
                          AS ( SELECT   t.wType ,
                                        COUNT(DISTINCT rta.wLvlAgentCodeIn) AS wAgentCnt
                               FROM     cteAllTrip t WITH ( NOLOCK )
                                        INNER JOIN cteAllTripDtl td WITH ( NOLOCK ) ON td.wTripRid = t.RowID
                                        INNER JOIN cteWinLossTran wlt ON wlt.RowID = td.wTableRid
                                        INNER JOIN cteRollTranAgent rta ON rta.wTranNo = wlt.wRollTranNo
                               WHERE    t.wStatus = 'A'
                                        AND td.wTableName = 'eCustWinLossTran'
                                        AND td.wStatus = 'A'
                               GROUP BY t.wType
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
                            SELECT  'PlaceIn' ,
                                    N'TripType' ,
                                    IIF(tac.wType = 'WALKIN', 'TripType_Walkin', 'TripType_Booking') ,
                                    IIF(tac.wType = 'WALKIN', 'Walkin', N'预约') ,
                                    wAgentCnt ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    cteTripAgentCnt tac



		--入場-->入場禮遇     (跟進戶口已入場有CRM禮遇及無禮遇的獨立戶口%)
		;
                WITH    cteCRMGift
                          AS ( SELECT   tala.wAgentCodeIn ,
                                        SUM(gf.wAmount * tcr.wFxRate) AS wRollingHKD
                               FROM     #sTmpAgentListAmt tala
                                        INNER JOIN #sTmpGrpLevelList tgll ON tgll.wLvlAgentCodeIn = tala.wAgentCodeIn
                                        INNER JOIN CRM.dbo.eGift gf WITH ( NOLOCK ) ON gf.wReqAgentCodeIn = tgll.wAgentCodeIn
                                        INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = gf.wCurrCode
                               WHERE    CONVERT(VARCHAR(6), CAST(gf.wDate AS DATETIME2), 112) = @sCurYearMth
                                        AND tala.wIsPlaceIn = 'Y'
                               GROUP BY tala.wAgentCodeIn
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
                            SELECT  'PlaceIn' ,
                                    N'PlaceInGift' ,
                                    IIF(cg.wAgentCodeIn IS NULL, 'PlaceInGift_NoGift', N'PlaceInGift_YesGift') ,
                                    IIF(cg.wAgentCodeIn IS NULL, N'未禮遇', N'已禮遇') ,
                                    COUNT(tala.wAgentCodeIn) ,
                                    SUM(ISNULL(cg.wRollingHKD, 0)) ,
                                    0 ,
                                    0
                            FROM    #sTmpAgentListAmt tala
                                    LEFT JOIN cteCRMGift cg ON cg.wAgentCodeIn = tala.wAgentCodeIn
                            WHERE   tala.wIsPlaceIn = 'Y'
                            GROUP BY IIF(cg.wAgentCodeIn IS NULL, 'PlaceInGift_NoGift', N'PlaceInGift_YesGift') ,
                                    IIF(cg.wAgentCodeIn IS NULL, N'未禮遇', N'已禮遇')--入場-->入場記錄      (跟進戶口[本月有入場] / [31-60天前有入場] / [61-90天前有入場] / [流失(90天以上無入場)] 獨立戶口%)
		
                --SELECT @sUseArch = dbo.fnGetUseArch(DATEADD(DAY, -90, @sCurDateTime))
				SET @sTable = 'eCustWinLossTran';
				SET @sDateTime = DATEADD(DAY, -90, @sCurDateTime);
				EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
									@pDateTime = @sDateTime,  -- varchar(20)
									@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;          
									      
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
                            SELECT  'PlaceIn' ,
                                    N'PlaceInRecord' ,
                                    ( CASE WHEN rta.wLvlAgentCodeIn IS NULL
                                           THEN 'PlaceInRecord_Flow'
                                           WHEN rta.wInDateTime >= DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                           THEN 'PlaceInRecord_MoreSixtyOne_LessNinety'
                                           WHEN rta.wInDateTime >= DATEADD(DAY,
                                                              -31,
                                                              @sCurDateTime)
                                                AND rta.wInDateTime < DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                           THEN 'PlaceInRecord_MoreThirtyOne_LessSixty'
                                           WHEN rta.wInDateTime <= DATEADD(DAY,
                                                              -30,
                                                              @sCurDateTime)
                                           THEN 'PlaceInRecord_CurMth'
                                      END ) ,
                                    ( CASE WHEN rta.wLvlAgentCodeIn IS NULL
                                           THEN N'流失'
                                           WHEN rta.wInDateTime >= DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                           THEN N'61-90天前'
                                           WHEN rta.wInDateTime >= DATEADD(DAY,
                                                              -31,
                                                              @sCurDateTime)
                                                AND rta.wInDateTime < DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                           THEN N'31-60天前'
                                           WHEN rta.wInDateTime <= DATEADD(DAY,
                                                              -30,
                                                              @sCurDateTime)
                                           THEN N'本月'
                                      END ) ,
                                    COUNT(DISTINCT tal.wAgentCodeIn) ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    #sTmpAgentList tal
                                    LEFT JOIN cteRollTranAgent rta ON rta.wLvlAgentCodeIn = tal.wAgentCodeIn
                            GROUP BY ( CASE WHEN rta.wLvlAgentCodeIn IS NULL
                                            THEN 'PlaceInRecord_Flow'
                                            WHEN rta.wInDateTime >= DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                            THEN 'PlaceInRecord_MoreSixtyOne_LessNinety'
                                            WHEN rta.wInDateTime >= DATEADD(DAY,
                                                              -31,
                                                              @sCurDateTime)
                                                 AND rta.wInDateTime < DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                            THEN 'PlaceInRecord_MoreThirtyOne_LessSixty'
                                            WHEN rta.wInDateTime <= DATEADD(DAY,
                                                              -30,
                                                              @sCurDateTime)
                                            THEN 'PlaceInRecord_CurMth'
                                       END ) ,
                                    ( CASE WHEN rta.wLvlAgentCodeIn IS NULL
                                           THEN N'流失'
                                           WHEN rta.wInDateTime >= DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                           THEN N'61-90天前'
                                           WHEN rta.wInDateTime >= DATEADD(DAY,
                                                              -31,
                                                              @sCurDateTime)
                                                AND rta.wInDateTime < DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                           THEN N'31-60天前'
                                           WHEN rta.wInDateTime <= DATEADD(DAY,
                                                              -30,
                                                              @sCurDateTime)
                                           THEN N'本月'
                                      END );
            END;


	--接觸
        IF ( ISNULL(@pTabType, '') IN ( '', 'Contact' ) )
            BEGIN
		--接觸-->本月戶口接觸
		--未入場,沒接觸(本月)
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
                        SELECT  'Contact' ,
                                'ContactAgentCnt' ,
                                'ContactAgentCnt_NoPlaceIn_NoContact' ,
                                N'未入場,沒接觸' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tal
                        WHERE   tal.wIsPlaceIn = 'N'
                                AND tal.wIsContact = 'N';

		--已接觸(本月)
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
                        SELECT  'Contact' ,
                                'ContactAgentCnt' ,
                                'ContactAgentCnt_YesContact' ,
                                N'已接觸' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tal
                        WHERE   tal.wIsContact = 'Y';
		
		--過期30天，沒接觸(本月)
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
                        SELECT  'Contact' ,
                                'ContactAgentCnt' ,
                                'ContactAgentCnt_OverdueThirty_NoContact' ,
                                N'過期30天,沒接觸' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wDayPassed > 30
                                AND tala.wIsContact = 'N';

		--已入場，沒接觸(本月)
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
                        SELECT  'Contact' ,
                                'ContactAgentCnt' ,
                                'ContactAgentCnt_YesPlaceIn_NoContact' ,
                                N'已入場,沒接觸' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsPlaceIn = 'Y'
                                AND tala.wIsContact = 'N';



		--接觸-->本月接觸類型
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
                        SELECT  'Contact' ,
                                'ContactTypeAgentCnt' ,
                                CONCAT('ContactTypeAgentCnt_',
                                       ac.wContactMethod) ,
                                lu.wTitle ,
                                COUNT(DISTINCT tal.wAgentCodeIn) ,
                                0 ,
                                0 ,
                                0
                        FROM    dbo.eAgentContact ac WITH ( NOLOCK )
                                INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
                                LEFT JOIN dbo.mLookUp lu ON lu.wCode = ac.wContactMethod
                                                            AND lu.wType = 'AG_CON_METH'
                        WHERE   ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                    AND     @sCurMonthEndDateTime
                                AND ac.wStatus = 'A'
                        GROUP BY CONCAT('ContactTypeAgentCnt_',
                                        ac.wContactMethod) ,
                                lu.wTitle;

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
                        SELECT  'Contact' ,
                                'ContactTypeAgentCnt' ,
                                'ContactTypeAgentCnt_Participant' ,
                                N'約見' ,
                                COUNT(DISTINCT tala.wAgentCodeIn) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                                INNER JOIN CRM.dbo.eContactTranParticipant ctp
                                WITH ( NOLOCK ) ON ctp.wAgentCodeIn = tala.wAgentCodeIn
                                INNER JOIN CRM.dbo.eContactTran ct WITH ( NOLOCK ) ON ct.RowID = ctp.wContactTranRid
                        WHERE   tala.wIsContact = 'Y'
                                AND ct.wStatus = 'A'
                                AND ct.wDateFrom BETWEEN @sCurMonthStartDateTime
                                                 AND     @sCurMonthEndDateTime 



		--接觸-->累計約見/需求/投訴
		--需求
		;
                WITH    cteAdvice
                          AS ( SELECT   ISNULL(SUM(IIF(a.wAdviceStatus IN (
                                                   'CLOSE', 'CANCEL', 'REJECT' ), 0, 1)),
                                               0) AS wOpenCnt ,
                                        ISNULL(SUM(IIF(a.wAdviceStatus IN (
                                                   'CLOSE', 'CANCEL', 'REJECT' ), 1, 0)),
                                               0) AS wCloseCnt
                               FROM     CRM.dbo.eAdvice a WITH ( NOLOCK )
                                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = a.wAgentCodeIn
                               WHERE    a.wDate BETWEEN @sCurMonthStartDate
                                                AND     @sCurMonthEndDate
                                        AND a.wStatus = 'A'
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
                              wGroupOtherAmtHKD
                            )
                            SELECT  'Contact' ,
                                    'ContactTypeCnt' ,
                                    'ContactTypeCnt_Advice' ,
                                    N'需求' ,
                                    '1' ,
                                    a.wOpenCnt ,
                                    a.wOpenCnt ,
                                    0 ,
                                    0
                            FROM    cteAdvice a

		--投訴
		;
                WITH    cteComplaint
                          AS ( SELECT   ISNULL(SUM(IIF(c.wComplaintStatus IN (
                                                   'RESOLVED', 'CANCEL' ), 0, 1)),
                                               0) AS wOpenCnt ,
                                        ISNULL(SUM(IIF(c.wComplaintStatus IN (
                                                   'RESOLVED', 'CANCEL' ), 1, 0)),
                                               0) AS wCloseCnt
                               FROM     CRM.dbo.eComplaint c WITH ( NOLOCK )
                                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = c.wAgentCodeIn
                               WHERE    c.wTranDt BETWEEN @sCurMonthStartDateTime
                                                  AND     @sCurMonthEndDateTime
                                        AND c.wStatus = 'A'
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
                              wGroupOtherAmtHKD
                            )
                            SELECT  'Contact' ,
                                    'ContactTypeCnt' ,
                                    'ContactTypeCnt_Complaint' ,
                                    N'投訴' ,
                                    '2' ,
                                    c.wOpenCnt ,
                                    c.wCloseCnt ,
                                    0 ,
                                    0
                            FROM    cteComplaint c

		--約見
		;
                WITH    cteMeeting
                          AS ( SELECT   ct.RowID ,
                                        ct.wContactStatus
                               FROM     CRM.dbo.eContactTran ct WITH ( NOLOCK )
                                        INNER JOIN CRM.dbo.eContactTranParticipant ctp
                                        WITH ( NOLOCK ) ON ctp.wContactTranRid = ct.RowID
                                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ctp.wAgentCodeIn
                               WHERE    ct.wDateFrom BETWEEN @sCurMonthStartDateTime
                                                     AND     @sCurMonthEndDateTime
                                        AND ct.wStatus = 'A'
                               GROUP BY ct.RowID ,
                                        ct.wContactStatus
                             ),
                        cteMeetingCnt
                          AS ( SELECT   ISNULL(SUM(IIF(m.wContactStatus IN (
                                                   'FINISHED', 'CANCELLED' ), 0, 1)),
                                               0) AS wOpenCnt ,
                                        ISNULL(SUM(IIF(m.wContactStatus IN (
                                                   'FINISHED', 'CANCELLED' ), 1, 0)),
                                               0) AS wCloseCnt
                               FROM     cteMeeting m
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
                              wGroupOtherAmtHKD
                            )
                            SELECT  'Contact' ,
                                    'ContactTypeCnt' ,
                                    'ContactTypeCnt_Participant' ,
                                    N'約見' ,
                                    '3' ,
                                    cte.wOpenCnt ,
                                    cte.wCloseCnt ,
                                    0 ,
                                    0
                            FROM    cteMeetingCnt cte;

		--飯局
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wSeqNo ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD
                        )
                        SELECT  'Contact' ,
                                'ContactTypeCnt' ,
                                'ContactTypeCnt_DinnerParty' ,
                                N'飯局' ,
                                '4' ,
                                0 ,
                                0 ,
                                0 ,
                                0;


		--過期M
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wSeqNo ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD
                        )
                        SELECT  'Contact' ,
                                'ContactTypeCnt' ,
                                'ContactTypeCnt_Overdue_Marker' ,
                                N'過期M' ,
                                '5' ,
                                ISNULL(SUM(IIF(tala.wIsContact = 'Y', 0, 1)),
                                       0) ,
                                ISNULL(SUM(IIF(tala.wIsContact = 'Y', 1, 0)),
                                       0) ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wDayPassed > 30;

		--突破記錄
                INSERT  INTO #sRtnTable
                        ( wTabType ,
                          wGroupType ,
                          wGroupCode ,
                          wGroupName ,
                          wSeqNo ,
                          wGroupAgentCnt ,
                          wGroupOtherCnt ,
                          wGroupAmtHKD ,
                          wGroupOtherAmtHKD
                        )
                        SELECT  'Contact' ,
                                'ContactTypeCnt' ,
                                'ContactTypeCnt_BreakRecord' ,
                                N'突破記錄' ,
                                '6' ,
                                0 ,
                                0 ,
                                0 ,
                                0
	
		--接觸-->需求及投訴個案
		;
                WITH    cteData
                          AS ( SELECT   sp.wYear ,
                                        sp.wMonth ,
                                        COUNT(DISTINCT a.RowID) AS wAdviceCnt ,
                                        COUNT(DISTINCT c.RowID) AS wComplaint
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN CRM.dbo.eAdvice a WITH ( NOLOCK ) ON a.wDate BETWEEN sp.wStartDate AND sp.wEndDate
                                        LEFT JOIN CRM.dbo.eComplaint c WITH ( NOLOCK ) ON c.wTranDt BETWEEN sp.wStartDateTime
                                                              AND
                                                              sp.wEndDateTime
                                        LEFT JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = a.wAgentCodeIn
                                        LEFT JOIN #sTmpAgentListAmt ntala ON ntala.wAgentCodeIn = c.wAgentCodeIn
                               GROUP BY sp.wYear ,
                                        sp.wMonth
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
                              wGroupOtherAmtHKD
                            )
                            SELECT  'Contact' ,
                                    'AgentComplaintCnt' ,
                                    CONCAT('AgentComplaintCnt_', cd.wMonth) ,
                                    CONCAT(CAST(cd.wMonth AS INT), N'月') ,
                                    cd.wMonth ,
                                    cd.wComplaint ,
                                    cd.wAdviceCnt ,
                                    0 ,
                                    0
                            FROM    cteData cd
                            ORDER BY cd.wYear ,
                                    cd.wMonth;
            END;


	--借貸
        IF ( ISNULL(@pTabType, '') IN ( '', 'Marker' ) )
            BEGIN
		--借貸-->批額戶口
		--無批額		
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
                        SELECT  'Marker' ,
                                'Credit' ,
                                'Credit_NoCredit' ,
                                N'無批額' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'N';  

		--有批額,已使用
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
                        SELECT  'Marker' ,
                                'Credit' ,
                                'Credit_YesCredit_YesUse' ,
                                N'有批額,已使用' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND ISNULL(tala.wIsOverdue, '') <> '';

		--有批額,未使用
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
                        SELECT  'Marker' ,
                                'Credit' ,
                                'Credit_YesCredit_NoUse' ,
                                N'有批額,未使用' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND ISNULL(tala.wIsOverdue, '') = '';



		--借貸-->過期額
		--已過期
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
                        SELECT  'Marker' ,
                                'Overdue' ,
                                'Overdue_YesOverdue' ,
                                N'已過期' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wIsOverdue = 'Y';

		--未過期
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
                        SELECT  'Marker' ,
                                'Overdue' ,
                                'Overdue_NoOverdue' ,
                                N'未過期' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wIsOverdue = 'N';
	


		--借貸-->最長過期天期
		--無過期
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
                        SELECT  'Marker' ,
                                'DayPass' ,
                                'DayPass_NoOverdue' ,
                                N'無過期' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wIsOverdue = 'N';

		--1-30天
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
                        SELECT  'Marker' ,
                                'DayPass' ,
                                'DayPass_MoreOne_LessThirty' ,
                                N'1-30天' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wIsOverdue = 'Y'
                                AND tala.wDayPassed >= 1
                                AND tala.wDayPassed <= 30;

		--31-60天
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
                        SELECT  'Marker' ,
                                'DayPass' ,
                                'DayPass_MoreThirtyOne_LessSixty' ,
                                N'31-60天' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wIsOverdue = 'Y'
                                AND tala.wDayPassed >= 31
                                AND tala.wDayPassed <= 60;

		--61-100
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
                        SELECT  'Marker' ,
                                'DayPass' ,
                                'DayPass_MoreSixtyOne_LessHundred' ,
                                N'61-100天' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wIsOverdue = 'Y'
                                AND tala.wDayPassed >= 61
                                AND tala.wDayPassed <= 100;

		--100天+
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
                        SELECT  'Marker' ,
                                'DayPass' ,
                                'DayPass_MoreHundred' ,
                                N'100天+' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wIsOverdue = 'Y'
                                AND tala.wDayPassed > 100; 



		--借貸-->本月批額轉碼倍數
		---0-3 倍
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
                        SELECT  'Marker' ,
                                'RollingRatio' ,
                                'RollingRatio_MoreZero_LessThree' ,
                                N'0-3倍' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wRollingRatio <= 3;
		 
		---3-6 倍	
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
                        SELECT  'Marker' ,
                                'RollingRatio' ,
                                'RollingRatio_MoreThree_LessSix' ,
                                N'3-6倍' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wRollingRatio > 3
                                AND tala.wRollingRatio <= 6;

		---6-10 倍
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
                        SELECT  'Marker' ,
                                'RollingRatio' ,
                                'RollingRatio_MoreSix_LessTen' ,
                                N'6-10倍' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wRollingRatio > 6
                                AND tala.wRollingRatio <= 10;

		---6-10 倍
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
                        SELECT  'Marker' ,
                                'RollingRatio' ,
                                'RollingRatio_MoreTen' ,
                                N'10倍+' ,
                                COUNT(1) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentListAmt tala
                        WHERE   tala.wIsCredit = 'Y'
                                AND tala.wRollingRatio > 10



		--借貸-->新增批額戶口   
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
                                        INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = lct.wAgentCodeIn
                               WHERE    ct.wCurDateTime = lct.wMaxCurDateTime
                             ),
                        cteCurCreditTran
                          AS ( --獲取每個月最開始的信貸時間
                               SELECT   sp.wYear ,
                                        sp.wMonth ,
                                        ct.wAgentCodeIn ,
                                        MIN(ct.wCurDateTime) AS wMinCurDateTime
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN cteAllCreditTran ct ON 1 = 1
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
                                        INNER JOIN cteAllCreditTran ct ON ct.wAgentCodeIn = cct.wAgentCodeIn
                               WHERE    ct.wCurDateTime = cct.wMinCurDateTime
                             ),
                        cteAgentCnt
                          AS ( --如果這個月之前的信貸額為0,這個月又有信貸，即為新增。   如果這個月之前一直有信貸額，這個這個月也算有信貸額
                               SELECT   sp.wYear ,
                                        sp.wMonth ,
                                        ISNULL(SUM(IIF(lcta.wLastCreditAmt > 0
                                                   OR ( lcta.wLastCreditAmt = 0
                                                        AND ccta.wCurCreditAmt > 0
                                                      ), 1, 0)), 0) AS wTotalAgentCnt ,
                                        ISNULL(SUM(IIF(lcta.wLastCreditAmt = 0
                                                   AND ccta.wCurCreditAmt > 0, 1, 0)),
                                               0) AS wNewAgentCnt
                               FROM     #sSettlePeriod sp
                                        LEFT JOIN #sTmpAgentListAmt tala ON 1 = 1
                                        LEFT JOIN cteLastCreditTranAmt lcta ON lcta.wAgentCodeIn = tala.wAgentCodeIn
                                                              AND lcta.wYear = sp.wYear
                                                              AND lcta.wMonth = sp.wMonth
                                        LEFT JOIN cteCurCreditTranAmt ccta ON ccta.wAgentCodeIn = tala.wAgentCodeIn
                                                              AND ccta.wYear = sp.wYear
                                                              AND ccta.wMonth = sp.wMonth
                               GROUP BY sp.wYear ,
                                        sp.wMonth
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
                              wGroupOtherAmtHKD
                            )
                            SELECT  'Marker' ,
                                    'NewCreditAgentCnt' ,
                                    CONCAT('NewCreditAgentCnt', ct.wMonth) ,
                                    CONCAT(CAST(ct.wMonth AS INT), N'月') ,
                                    ct.wMonth ,
                                    ct.wNewAgentCnt ,
                                    ct.wTotalAgentCnt ,
                                    0 ,
                                    0
                            FROM    cteAgentCnt ct
                            ORDER BY ct.wYear ,
                                    ct.wMonth;
            END;

     --戶口結構
        --IF ( ISNULL(@pTabType, '') IN ( '', 'AccountStructure' ) )
        IF ( ISNULL(@pTabType, '') = ''
             OR CHARINDEX('AccountStructure', @pTabType) > 0
           )
            BEGIN
                DECLARE @sAccountStructureType AS VARCHAR(30);

                SET @sAccountStructureType = SUBSTRING(@pTabType,
                                                       LEN('AccountStructure_')
                                                       + 1, LEN(@pTabType));
                SET @pTabType = N'AccountStructure';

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

	   --戶口結構-->戶口主結構,有效/有批額/特批/壞賬/不活躍/不活躍-欠M/不活躍-停M;戶口主結構(總結),有效/壞賬/不活躍
	   --戶口結構-->總客戶,計流量/不計流量
	   --戶口結構-->代理總客戶,代理計流量/代理不計流量
	   --戶口結構-->玩家總客戶,玩家計流量/玩家不計流量
	   --戶口結構-->總批額戶,計流量批額/不計流量批額
	   --戶口結構-->代理有批額戶,有批額計流量/有批額不計流量
	   --戶口結構-->玩家有批額戶,有批額計流量/有批額不計流量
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
                        SELECT  'AccountStructure' ,
                                'AccountMainStructure' ,
                                'Account_Main_Structure_Active' ,
                                N'有效' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AccountMainStructure' ,
                                'Account_Main_Structure_Credit' ,
                                N'有批額' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AccountMainStructure' ,
                                'Account_Main_Structure_Boss_Special' ,
                                N'特批' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AccountMainStructure' ,
                                'Account_Main_Structure_BlackList' ,
                                N'壞賬' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AccountMainStructure' ,
                                'Account_Main_Structure_Inactive' ,
                                N'不活躍' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AccountMainStructure' ,
                                'Account_Main_Structure_Inactive_NoReturn' ,
                                N'不活躍-欠M' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AccountMainStructure' ,
                                'Account_Main_Structure_Inactive_StopM' ,
                                N'不活躍-停M' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AccountMainStructure' ,
                                'Account_Main_Structure_NOGROUP' ,
                                N'NO GORUP' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AllCountHead' ,
                                'All_Count_Head_Count' ,
                                N'計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AllCountHead' ,
                                'All_Count_Head_NotCount' ,
                                N'不計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AllAgent' ,
                                'All_Agent_Count' ,
                                N'代理計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AllAgent' ,
                                'All_Agent_NotCount' ,
                                N'代理不計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AllGamblers' ,
                                'All_Gamblers_Count' ,
                                N'玩家計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AllGamblers' ,
                                'All_Gamblers_NotCount' ,
                                N'玩家不計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,--NoGroup is only used for tentative calculation
                                'AllNoGroup' ,
                                'All_NoGroup_Count' ,
                                N'NoGroup計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,--NoGroup is only used for tentative calculation
                                'AllNoGroup' ,
                                'All_NoGroup_NotCount' ,
                                N'NoGroup不計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AllCreditAccount' ,
                                'All_Credit_Count' ,
                                N'計流量批額' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AllCreditAccount' ,
                                'All_Credit_NotCount' ,
                                N'不計流量批額' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AgentCredit' ,
                                'Agent_Credit_Count' ,
                                N'有批額計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'AgentCredit' ,
                                'Agent_Credit_NotCount' ,
                                N'有批額不計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'GamblersCredit' ,
                                'Gamblers_Credit_Count' ,
                                N'有批額計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,
                                'GamblersCredit' ,
                                'Gamblers_Credit_NotCount' ,
                                N'有批額不計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,--NoGroup is only used for tentative calculation
                                'NoGroupCredit' ,
                                'NoGroup_Credit_Count' ,
                                N'有批額計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0
                        UNION ALL
                        SELECT  'AccountStructure' ,--NoGroup is only used for tentative calculation
                                'NoGroupCredit' ,
                                'NoGroup_Credit_NotCount' ,
                                N'有批額不計流量' ,
                                0 ,
                                0 ,
                                0 ,
                                0;	   
	  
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
												   + wRealOutstanding_POKER), 0) AS wTTLOutstanding_OD　-- 總過期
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
				    -- Raw Data of conditions
                        cteRtnGroupData
                          AS ( SELECT   tala.wAgentCodeIn ,
                                        mae.wCreditBlackList ,
                                        ISNULL(cbs.wAgentCodeIn, 'N') AS wBoss_Special ,
                                        mae.wStopM ,
                                        tala.wIsCredit ,
                                        tala.wCapitalAmt ,
                                        tala.wRollingHKD ,
                                        ISNULL(casc.wTTLOutstanding_OD, 0) AS wTTLOutstanding_OD ,
                                        ISNULL(NULLIF(ma.wAgentType, ''), '') AS wAgentType
                               FROM     #sTmpAgentListAmt tala
                                        LEFT JOIN dbo.mAgentExt mae ON ( mae.wAgentCodeIn = tala.wAgentCodeIn )
                                        LEFT JOIN cteBossSpecial cbs ON ( cbs.wAgentCodeIn = tala.wAgentCodeIn )
                                        LEFT JOIN cteAgentSummaryCredit casc ON ( casc.wAgentCodeIn = tala.wAgentCodeIn )
                                        LEFT JOIN dbo.mAgent ma ON ( ma.wAgentCodeIn = tala.wAgentCodeIn )
                             ),
				    --Records are categorized
                        cteRtnGroupDetail
                          AS ( SELECT   rt.wGroupCode AS wOriGroupCode ,
                                        CASE WHEN rt.wGroupType = 'AccountMainStructure'
                                             THEN CASE WHEN crgd.wCreditBlackList = 'Y'
                                                       THEN 'Account_Main_Structure_BlackList'
                                                       WHEN crgd.wBoss_Special = 'Y'
                                                       THEN 'Account_Main_Structure_Boss_Special'
                                                       WHEN crgd.wStopM = 'Y'
                                                       THEN 'Account_Main_Structure_Inactive_StopM'
                                                       WHEN ( crgd.wIsCredit = 'Y'
                                                              OR crgd.wCapitalAmt > 0
                                                            )
                                                       THEN 'Account_Main_Structure_Credit'
                                                       WHEN crgd.wRollingHKD > 0
                                                       THEN 'Account_Main_Structure_Active'
                                                       WHEN crgd.wTTLOutstanding_OD > 0
                                                       THEN 'Account_Main_Structure_Inactive_NoReturn'
                                                       WHEN crgd.wRollingHKD = 0
                                                       THEN 'Account_Main_Structure_Inactive'
                                                       ELSE 'Account_Main_Structure_NOGROUP'
                                                  END
                                             ELSE CASE WHEN @sAccountStructureType = 'ROLLTRAN'
                                                            AND ( crgd.wIsCredit = 'Y'
                                                              OR crgd.wCapitalAmt > 0
                                                              )
                                                            AND ( crgd.wCreditBlackList = 'Y'
                                                              OR crgd.wStopM = 'Y'
                                                              OR crgd.wRollingHKD = 0
                                                              OR crgd.wTTLOutstanding_OD > 0
                                                              AND crgd.wBoss_Special = 'Y'
                                                              )
                                                       THEN IIF(crgd.wAgentType = 'GAMBLERS', 'Gamblers_Credit_NotCount', IIF(crgd.wAgentType = 'AGENT', 'Agent_Credit_NotCount', 'NoGroup_Credit_NotCount'))
                                                       WHEN ( ( crgd.wIsCredit = 'Y'
                                                              OR crgd.wCapitalAmt > 0
                                                              )
                                                              AND crgd.wCreditBlackList = 'N'
                                                              AND crgd.wStopM = 'N'
                                                              AND crgd.wBoss_Special = 'N'
                                                            )
                                                       THEN IIF(crgd.wAgentType = 'GAMBLERS', 'Gamblers_Credit_Count', IIF(crgd.wAgentType = 'AGENT', 'Agent_Credit_Count', 'NoGroup_Credit_Count'))
                                                       WHEN @sAccountStructureType = 'AGENT'
                                                            OR ( (crgd.wRollingHKD > 0
                                                              AND crgd.wCreditBlackList = 'N'
                                                              AND crgd.wStopM = 'N'
                                                              AND crgd.wBoss_Special = 'N')
                                                              )
                                                       THEN IIF(crgd.wAgentType = 'GAMBLERS', 'All_Gamblers_Count', IIF(crgd.wAgentType = 'AGENT', 'All_Agent_Count', 'All_NoGroup_Count'))
                                                       WHEN @sAccountStructureType = 'ROLLTRAN'
                                                       THEN IIF(crgd.wAgentType = 'GAMBLERS', 'All_Gamblers_NotCount', IIF(crgd.wAgentType = 'AGENT', 'All_Agent_NotCount', 'All_NoGroup_NotCount'))
                                                  END
                                        END AS wGroupCode ,
                                        COUNT(DISTINCT crgd.wAgentCodeIn) AS wGroupCnt
                               FROM     #sRtnTable rt
                                        CROSS JOIN cteRtnGroupData crgd
                               GROUP BY rt.wGroupType ,
                                        rt.wGroupCode ,
                                        crgd.wCreditBlackList ,
                                        crgd.wBoss_Special ,
                                        crgd.wStopM ,
                                        crgd.wIsCredit ,
                                        crgd.wCapitalAmt ,
                                        crgd.wRollingHKD ,
                                        crgd.wTTLOutstanding_OD ,
                                        crgd.wAgentType
                             ),
				    --Keep record of identical group code only
                        cteRtnGroupSummary
                          AS ( SELECT   wGroupCode ,
                                        SUM(wGroupCnt) AS wGroupCnt
                               FROM     cteRtnGroupDetail
                               WHERE    wGroupCode = wOriGroupCode
                               GROUP BY wGroupCode
                             ),
				    --Sum up all records
                        cteRtnResult
                          AS ( SELECT   rt.wGroupCode ,
                                        SUM(CASE rt.wGroupCode
                                              WHEN 'All_Count_Head_Count'
                                              THEN IIF(gs.wGroupCode NOT IN (
                                                   'All_Agent_Count',
                                                   'Agent_Credit_Count',
                                                   'All_NoGroup_Count',
                                                   'NoGroup_Credit_Count',
                                                   'Gamblers_Credit_Count',
                                                   'All_Gamblers_Count' ), 0, gs.wGroupCnt)
                                              WHEN 'All_Count_Head_NotCount'
                                              THEN IIF(gs.wGroupCode NOT IN (
                                                   'All_Agent_NotCount',
                                                   'Agent_Credit_NotCount',
                                                   'All_NoGroup_NotCount',
                                                   'NoGroup_Credit_NotCount',
                                                   'Gamblers_Credit_NotCount',
                                                   'All_Gamblers_NotCount' ), 0, gs.wGroupCnt)
                                              WHEN 'All_Credit_Count'
                                              THEN IIF(gs.wGroupCode NOT IN (
                                                   'Agent_Credit_Count',
                                                   'NoGroup_Credit_Count',
                                                   'Gamblers_Credit_Count' ), 0, gs.wGroupCnt)
                                              WHEN 'All_Credit_NotCount'
                                              THEN IIF(gs.wGroupCode NOT IN (
                                                   'Agent_Credit_NotCount',
                                                   'Gamblers_Credit_NotCount',
                                                   'NoGroup_Credit_NotCount' ), 0, gs.wGroupCnt)
                                              WHEN 'All_Agent_Count'
                                              THEN IIF(gs.wGroupCode NOT IN (
                                                   'All_Agent_Count',
                                                   'Agent_Credit_Count' ), 0, gs.wGroupCnt)
                                              WHEN 'All_Agent_NotCount'
                                              THEN IIF(gs.wGroupCode NOT IN (
                                                   'All_Agent_NotCount',
                                                   'Agent_Credit_NotCount' ), 0, gs.wGroupCnt)
                                              WHEN 'All_Gamblers_Count'
                                              THEN IIF(gs.wGroupCode NOT IN (
                                                   'All_Gamblers_Count',
                                                   'Gamblers_Credit_Count' ), 0, gs.wGroupCnt)
                                              WHEN 'All_Gamblers_NotCount'
                                              THEN IIF(gs.wGroupCode NOT IN (
                                                   'All_Gamblers_NotCount',
                                                   'Gamblers_Credit_NotCount' ), 0, gs.wGroupCnt)
                                              ELSE IIF(gs.wGroupCode = rt.wGroupCode, gs.wGroupCnt, 0)
                                            END) AS wGroupAgentCnt
                               FROM     cteRtnGroupSummary gs
                                        CROSS JOIN #sRtnTable rt
                               GROUP BY rt.wGroupCode
                             )
                    UPDATE  tbl
                    SET     tbl.wGroupAgentCnt = crr.wGroupAgentCnt ,
                            tbl.wGroupCode = IIF(tbl.wGroupType NOT IN (
                            'AccountMainStructure', 'AllAccount' ), @sAccountStructureType
                            + '_' + tbl.wGroupCode, tbl.wGroupCode)-- Remember to exclude group code if they are not AllCountHead, AllAgent, AllGamblers, AllCreditAccount,  AgentCredit, , GamblersCredit
                    FROM    #sRtnTable tbl
                            INNER JOIN cteRtnResult crr ON ( tbl.wGroupCode = crr.wGroupCode );	    

				--NoGroup is only used for tentative calculation
                DELETE  FROM #sRtnTable
                WHERE   wGroupCode IN (
                        @sAccountStructureType + '_' + 'All_NoGroup_Count',
                        @sAccountStructureType + '_' + 'All_NoGroup_NotCount',
                        @sAccountStructureType + '_' + 'NoGroup_Credit_Count',
                        @sAccountStructureType + '_'
                        + 'NoGroup_Credit_NotCount' );

	   --戶口結構-->總戶口,玩家/代理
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
                        SELECT  'AccountStructure' ,
                                'AllAccount' ,
                                CONCAT('All_Account_',
                                       ISNULL(NULLIF(ma.wAgentType, ''),
                                              'NOGROUP')) ,
                                ISNULL(NULLIF(ml.wTitle, ''), 'NO GROUP') ,
                                COUNT(DISTINCT tal.wAgentCodeIn) ,
                                0 ,
                                0 ,
                                0
                        FROM    #sTmpAgentList tal
                                INNER JOIN mAgent ma ON ma.wAgentCodeIn = tal.wAgentCodeIn
                                LEFT JOIN dbo.mLookUp ml ON ml.wType = 'AGENTTYPE'
                                                            AND ml.wCode = ma.wAgentType
                        GROUP BY ISNULL(NULLIF(ma.wAgentType, ''), 'NOGROUP') ,
                                ISNULL(NULLIF(ml.wTitle, ''), 'NO GROUP');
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
