SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Manage_AgentChange]
    (
      --EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_AgentChange] 10000000010060, 201510, '', 'LEADER'
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pRole VARCHAR(30) -- 身份
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

	----返回table
	--DECLARE  @sRtnTable AS TABLE (
  --            wGroupType VARCHAR(30) ,
  --            wFirstGroupCode VARCHAR(50) ,
  --            wFirstGroupName NVARCHAR(50) ,
  --            wSecondGroupCode VARCHAR(50) ,
  --            wSecondGroupName NVARCHAR(50) ,
  --            wSeqNo INT ,--用于排序 
  --            wGroupAgentCnt INT ,
  --            wGroupOtherCnt INT ,
  --            wGroupAmtHKD NUMERIC(18, 4) ,
  --            wGroupOtherAmtHKD NUMERIC(18, 4),
  --			wGroupAgentList VARCHAR(MAX) ,
  --			wGroupOtherAgentList VARCHAR(MAX)
  --          );
		--SELECT *  FROM @sRtnTable;
		--RETURN;
	

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            --@sUseArch VARCHAR(1) ,
			@sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheAgentContact VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1),
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

        SELECT  @sCurYearMth = wCurYearMth ,
                @sCurDateTime = wCurDateTime ,
                @sCurMonthStartDateTime = wCurMonthStartDate ,
                @sCurMonthEndDateTime = wCurMonthEndDate ,
                @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth)

	SET @sTable = 'eAgentContact';
	SET @sDateTime = @sCurMonthStartDateTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	SET @sTable = 'eCustWinLossTran';
	SET @sDateTime = DATEADD(DAY, -90, @sCurDateTime);
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheAgentContact OUTPUT;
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
	   ;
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

        CREATE TABLE #sTmpAgentListAmt
            (
              wAgentCodeIn VARCHAR(14) ,
              wRollingHKD NUMERIC(18, 4) , --轉碼數，包括下線
              wCreditAmt NUMERIC(18, 4) , --批額戶口
              wCreditCapitalAmt NUMERIC(18, 4) , --U可簽額
              wCreditAmtYellow NUMERIC(18, 4) , --營運
              wCreditAmtForeign NUMERIC(18, 4) , --海外
              wRollingRatio NUMERIC(18, 4) , --轉碼倍數
              wLineGroup NVARCHAR(10) , --線組
              wIsOverdue VARCHAR(1) , --是否過期
              wDayPassed INT , --過期天數
              wIsPlaceIn VARCHAR(1) , --Y表示已入場，N表示未入場
              wIsCredit VARCHAR(1) , --Y表示批額戶口，N表示不是批額戶口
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
                                                '');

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

	--------------------------------------------------------------------------------------------------------------------------------------------
        --SELECT  @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
	--------------------------------------------------------------------------------------------------------------------------------------------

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

	--------------------------------------------------------------------------------------------------------------------------------------------

	/****************/
	/* Return value */
	/****************/

        --SELECT  @sUseArch = dbo.fnGetUseArch(DATEADD(DAY, -90, @sCurDateTime));

	--MANAGE_AgentChangeV2-->現有戶口
	--UNION ALL	   
	--MANAGE_AgentChangeV2-->新增戶口        （新轉到登入同事跟進但同事未進行接觸）
	--UNION ALL
	--MANAGE_AgentChangeV2-->流失戶口
	;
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
                                ci.wStartTime AS wInDateTime --用eCustWinLossTran算入場記錄會好點
                       FROM     cteAllCheckIn ci
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = ci.wAgentCodeIn
                     ),
                cteData
                  AS ( SELECT DISTINCT
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroup'
                                  WHEN 'PLAYER' THEN 'PlayerGroup'
                                  ELSE 'NoGroup'
                                END AS wGroupType ,
                                'FlowAgent' AS wFirstGroupCode ,
                                N'流失' AS wFirstGroupName ,
                                tal.wTeamRID AS wSecondGroupCode ,
                                mt.wName AS wSecondGroupName ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
                                INNER JOIN #sTmpAgentList tal ON ( tal.wAgentCodeIn = tala.wAgentCodeIn )
                                INNER JOIN dbo.mTeam mt ON ( tal.wTeamRID = mt.wOrgRID
                                                             AND ( ( @sIsCurrent = 'Y'
                                                              AND mt.wYearMth = ''
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND mt.wYearMth = @sCurYearMth
                                                              )
                                                              )
                                                           )
                                LEFT JOIN cteRollTranAgent rta ON rta.wLvlAgentCodeIn = tala.wAgentCodeIn
                       WHERE    rta.wLvlAgentCodeIn IS NULL
                       UNION ALL
                       SELECT DISTINCT
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroup'
                                  WHEN 'PLAYER' THEN 'PlayerGroup'
                                  ELSE 'NoGroup'
                                END AS wGroupType ,
                                'NewAgent' AS wGroupCode ,
                                N'新增' ,
                                tal.wTeamRID AS wSecondGroupCode ,
                                mt.wName AS wSecondGroupName ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
                                INNER JOIN #sTmpAgentList tal ON ( tal.wAgentCodeIn = tala.wAgentCodeIn )
                                INNER JOIN dbo.mTeam mt ON ( tal.wTeamRID = mt.wOrgRID
                                                             AND ( ( @sIsCurrent = 'Y'
                                                              AND mt.wYearMth = ''
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND mt.wYearMth = @sCurYearMth
                                                              )
                                                              )
                                                           )
                       WHERE    tala.wIsContact = 'N'
                       UNION ALL
                       SELECT DISTINCT
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroup'
                                  WHEN 'PLAYER' THEN 'PlayerGroup'
                                  ELSE 'NoGroup'
                                END AS wGroupType ,
                                'CurrentAgent' AS wGroupCode ,
                                N'現有' ,
                                tal.wTeamRID AS wSecondGroupCode ,
                                mt.wName AS wSecondGroupName ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
                                INNER JOIN cteRollTranAgent rta ON rta.wLvlAgentCodeIn = tala.wAgentCodeIn
                                INNER JOIN #sTmpAgentList tal ON ( tal.wAgentCodeIn = tala.wAgentCodeIn )
                                INNER JOIN dbo.mTeam mt ON ( tal.wTeamRID = mt.wOrgRID
                                                             AND ( ( @sIsCurrent = 'Y'
                                                              AND mt.wYearMth = ''
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND mt.wYearMth = @sCurYearMth
                                                              )
                                                              )
                                                           )
                       WHERE    tala.wIsContact = 'Y'
                     ),
                cteResult
                  AS ( SELECT   cd.wGroupType ,
                                cd.wFirstGroupCode ,
                                cd.wFirstGroupName ,
                                cd.wSecondGroupCode ,
                                cd.wSecondGroupName ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                        FROM    cteData ccd
                                        WHERE   ccd.wGroupType = cd.wGroupType
                                                AND ccd.wFirstGroupCode = cd.wFirstGroupCode
                                                AND ccd.wSecondGroupCode = cd.wSecondGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList
                       FROM     cteData cd
                       GROUP BY cd.wGroupType ,
                                cd.wFirstGroupCode ,
                                cd.wFirstGroupName ,
                                cd.wSecondGroupCode ,
                                cd.wSecondGroupName
                     )
            INSERT  INTO #sRtnTable
                    ( wGroupType ,
                      wFirstGroupCode ,
                      wFirstGroupName ,
                      wSecondGroupCode ,
                      wSecondGroupName ,
                      wGroupAgentCnt ,
                      wGroupOtherCnt ,
                      wGroupAmtHKD ,
                      wGroupOtherAmtHKD ,
                      wGroupAgentList ,
                      wGroupOtherAgentList
	               )
                    SELECT  cr.wGroupType ,
                            cr.wFirstGroupCode ,
                            cr.wFirstGroupName ,
                            cr.wSecondGroupCode ,
                            cr.wSecondGroupName ,
                            cr.wGroupAgentCnt ,
                            0 ,
                            0 ,
                            0 ,
                            cr.wGroupAgentList ,
                            ''
                    FROM    cteResult cr;

        SELECT  wGroupType ,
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
