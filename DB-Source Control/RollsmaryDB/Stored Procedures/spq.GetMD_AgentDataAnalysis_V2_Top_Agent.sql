SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Top_Agent]
    (
      /*
    EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_Agent] 10000000010060, 201510, '', 'LEADER', 10000000010039
    */@pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pRole VARCHAR(30) , -- 身份
      @pTeamRID BIGINT --組別
    )
AS
    BEGIN
        SET NOCOUNT ON;

        --DECLARE @sUseArch VARCHAR(1);

		----返回table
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
  --          wGroupOtherAgentList VARCHAR(MAX)
		--)
		--SELECT *  FROM @sRtnTable;
		--RETURN;

		DECLARE @sCurYearMth VARCHAR(6),
				@sCurDateTime DATETIME2(7),
				@sCurMonthStartDateTime DATETIME2(7),
				@sCurMonthEndDateTime DATETIME2(7),
				@sIsCurrent VARCHAR(1) = 'Y',
				@sTeamList VARCHAR(1000),
				@sDefaultMainCompNo INT = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
				@sDefaultMainCageCodeIn VARCHAR(14) = '9500000001',
				@sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheAgentContact VARCHAR(1),
				@sUseArcheTeamMembers VARCHAR(1),
				@sUseArcheCustWinLossTran VARCHAR(1);

	   SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
        SELECT  @sCurYearMth = wCurYearMth ,
                @sCurDateTime = wCurDateTime ,
                @sCurMonthStartDateTime = wCurMonthStartDateTime ,
                @sCurMonthEndDateTime = wCurMonthEndDateTime ,
                @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth)


		SET @sTable = 'eAgentContact';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheAgentContact OUTPUT;

		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@sCurYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheTeamMembers OUTPUT;

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = DATEADD(DAY, -90, @sCurDateTime);
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	    --返回的table
	    ;       	           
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
        CREATE TABLE #sTmpGrpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wUsrRiD BIGINT ,
              wRole VARCHAR(30),
	       );

	   -- 跟進戶口(轉碼數)
	   ;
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
                                                @sTeamList);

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

        --SELECT  @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
        WITH    cteAgentContactCurrentMonth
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
                                AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                        AND   @sCurMonthEndDateTime
                                AND ac.wStatus = 'A'
                       GROUP BY ac.wAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wIsContact = IIF(accm.wAgentCodeIn IS NULL, 'N', 'Y')
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteAgentContactCurrentMonth accm ON accm.wAgentCodeIn = tala.wAgentCodeIn;

	   /****************/
	   /* Return value */
	   /****************/

	   --Top-->新增戶口數        （新轉到登入同事跟進但同事未進行接觸）
	   ;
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
                        'NewAgentCnt' ,
                        'NewAgentCnt' ,
                        N'新增戶口' ,
                        COUNT(1) ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                FROM    #sTmpAgentListAmt tala
                WHERE   tala.wIsContact = 'N';

		--Top-->調離戶口數       （新移除的戶口數量(7天; 詳情請參考Layer 2)）
        --SELECT  @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'));
            WITH    cteAllTeamMember
                      AS ( SELECT   RowID ,
                                    wRole ,
                                    wTeamRID ,
                                    wStatus ,
                                    wYearMth ,
                                    wUsrRID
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
                           SELECT   RowID ,
                                    wRole ,
                                    wTeamRID ,
                                    wStatus ,
                                    wYearMth ,
                                    wUsrRID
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
                         ),
                    cteAgentFollow
                      AS ( SELECT   maf.wAgentCodeIn ,
                                    maf.wStatus ,
                                    mafd.wStatus AS wDtlStatus ,
                                    mafd.wUsrRid ,
                                    maf.wUpdDt ,
                                    mafd.wUpdDt AS wDtlUpdDt
                           FROM     cteAllAgentFollowDtl mafd
                                    INNER JOIN cteAllAgentFollow maf WITH ( NOLOCK ) ON maf.wOrgRID = mafd.wAgentFollowRid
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
                            'NewRemoveAgentCnt' ,
                            'NewRemoveAgentCnt' ,
                            N'調離戶口' ,
                            COUNT(DISTINCT af.wAgentCodeIn) ,
                            0 ,
                            0 ,
                            0 ,
                            '' ,
                            ''
                    FROM    cteAllTeamMember etm WITH ( NOLOCK )
                            INNER JOIN cteAgentFollow af WITH ( NOLOCK ) ON af.wUsrRid = etm.wUsrRID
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
                                );

	   --Top-->流失戶口數
        
        --SELECT  @sUseArch = dbo.fnGetUseArch(DATEADD(DAY, -90, @sCurDateTime));
        WITH    cteAllCustWinLossTran
                  AS ( SELECT   RowID ,
                                wRollTranNo ,
                                wStartTime
                       FROM     dbo.eCustWinLossTran AS ecwlt WITH ( NOLOCK )
                       WHERE    ecwlt.wStartTime BETWEEN DATEADD(DAY, -90,
                                                              @sCurDateTime)
                                                 AND     @sCurDateTime
                       UNION ALL
                       SELECT   RowID ,
                                wRollTranNo ,
                                wStartTime
                       FROM     arch.vwCustWinLossTran AS vcwlt WITH ( NOLOCK )
                       WHERE    @sUseArcheCustWinLossTran = 'Y'
                                AND vcwlt.wStartTime BETWEEN DATEADD(DAY, -90,
                                                              @sCurDateTime)
                                                     AND     @sCurDateTime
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
                                INNER JOIN cteAllCustWinLossTran cwlt WITH ( NOLOCK ) ON cwlt.wRollTranNo = rt.wTranNo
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
                      wGroupOtherAmtHKD ,
                      wGroupAgentList ,
                      wGroupOtherAgentList
                    )
                    SELECT  'Top' ,
                            'FlowAgentCnt' ,
                            'FlowAgentCnt' ,
                            N'流失戶口' ,
                            COUNT(DISTINCT tal.wAgentCodeIn) ,
                            0 ,
                            0 ,
                            0 ,
                            '' ,
                            ''
                    FROM    #sTmpAgentList tal
                            LEFT JOIN cteRollTranAgent rta ON rta.wLvlAgentCodeIn = tal.wAgentCodeIn
                    WHERE   rta.wLvlAgentCodeIn IS NULL;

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
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;
    END;
GO
