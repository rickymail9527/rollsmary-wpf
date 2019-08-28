SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo]
    (
      --EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo] 1000002691, 201510, '', 'LEADER', 0
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pRole VARCHAR(30), -- 身份
	 @pTeamRID BIGINT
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
  --            wGroupOtherAmtHKD NUMERIC(18, 4)
  --          );
		--SELECT *  FROM @sRtnTable;
		--RETURN;

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
		  @sCurMonthStartDate	  DATE,
		  @sCurMonthEndDate	  DATE,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            --@sUseArch VARCHAR(1) ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';
	   
        --SELECT  @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'));
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheAgentContact VARCHAR(1),
				@sUseArcheTeamMembers VARCHAR(1),
				@sUseArcheCustWinLossTran VARCHAR(1);

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
        SELECT  @sCurYearMth = wCurYearMth,
			 @sCurDateTime = wCurDateTime,
			 @sCurMonthStartDate = wCurMonthStartDate,
			 @sCurMonthStartDateTime = wCurMonthStartDateTime,
			 @sCurMonthEndDate = wCurMonthEndDate,
			 @sCurMonthEndDateTime = wCurMonthEndDateTime,
			 @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth);

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheAgentContact OUTPUT;

		SET @sTable = 'eTeamMembers';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheTeamMembers OUTPUT;

		SET @sTable = 'eCustWinLossTran';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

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
              wGroupOtherAmtHKD NUMERIC(18, 4)
            );
	           
        CREATE TABLE #sAccountStructure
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
              wGroupOtherAmtHKD NUMERIC(18, 4)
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

	   --當前港幣的匯率
	   CREATE TABLE #sTmpCurrRate (
		  wCurrCode VARCHAR(3),
		  wFxRate   DECIMAL(18, 6)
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
              wCapitalAmt NUMERIC(18, 4),
		    wMasterCasinoCreditAmt NUMERIC(18, 4)
            );

	--------------------------------------------------------------------------------------------------------------------------------------------

	--當前所有貨幣換成港幣的匯率

    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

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

	   SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniLevelAgentLst FROM #sTmpGrpLevelList AS stgll;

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
                  wCapitalAmt ,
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
                        0 , 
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

	   --批額
	   WITH cteAllCreditTranSource AS
	   (
		  SELECT
			 ect.RowID,
			 ect.wAgentCodeIn,
			 ect.wCreditAmt,
			 ect.wCreditCapitalAmt,
			 ect.wCreditAmtYellow,
			 ect.wCreditAmtForeign,
			 ect.wStatus,
			 ect.wCurrCode,
			 ect.wCreateDate,
			 ect.wCapitalAmt,
			 ect.wMasterCasinoCreditAmt
		  FROM dbo.eCreditTran AS ect WITH (NOLOCK)
		  WHERE ect.wCreateDate < @sCurMonthEndDate
		  UNION ALL
		  SELECT
			 vct.RowID,
			 vct.wAgentCodeIn,
			 vct.wCreditAmt,
			 vct.wCreditCapitalAmt,
			 vct.wCreditAmtYellow,
			 vct.wCreditAmtForeign,
			 vct.wStatus,
			 vct.wCurrCode,
			 vct.wCreateDate,
			 vct.wCapitalAmt,
			 vct.wMasterCasinoCreditAmt
		  FROM arch.vwCreditTran AS vct WITH (NOLOCK)
		  WHERE vct.wCreateDate < @sCurMonthEndDate
	   ),
		   cteAllCreditTran AS
	   (
		  SELECT
			 ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, wCurrCode ORDER BY ect.wCreateDate DESC) RN,
			 ect.RowID,
			 ect.wAgentCodeIn,
			 ect.wCreditAmt,
			 ect.wCreditCapitalAmt,
			 ect.wCreditAmtYellow,
			 ect.wCreditAmtForeign,
			 ect.wStatus,
			 ect.wCurrCode,
			 ect.wCapitalAmt,
			 ect.wMasterCasinoCreditAmt
		  FROM cteAllCreditTranSource ect
	   ),
		   cteAgentCredit AS
	   (    --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
		  SELECT
			 a.wAgentCodeIn,
			 wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
		  FROM #sUniLevelAgentLst a
		  LEFT JOIN cteAllCreditTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
											    AND RN = 1
		  LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
		  GROUP BY a.wAgentCodeIn
	   ),
		   cteCreditRtn AS
	   (
		  SELECT
			 wAgentCodeIn,
			 wType,
			 wAmount
		  FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN(wCreditAmt, wCreditCapitalAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt, wMasterCasinoCreditAmt))pv
	   ),
		   cteAgentSum AS
	   (
		  SELECT
			 a.wLvlAgentCodeIn AS wAgentCodeIn,
			 wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),			 --信貸額
			 wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END), --可簽額
			 wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),	 --營運額
			 wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END), --海外額	
			 wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END),			 --股本
			 wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt' THEN rt.wAmount ELSE 0 END)
		  FROM #sTmpGrpLevelList a
		  LEFT JOIN cteCreditRtn rt ON rt.wAgentCodeIn = a.wAgentCodeIn
		  GROUP BY a.wLvlAgentCodeIn
	   )
	   UPDATE sa
	   SET
		  sa.wCreditAmt = rt.wCreditAmt,			   --信貸額
		  sa.wCreditCapitalAmt = rt.wCreditCapitalAmt, --可簽額
		  sa.wCreditAmtYellow = rt.wCreditAmtYellow,   --營運額
		  sa.wCreditAmtForeign = rt.wCreditAmtForeign, --海外額	
		  sa.wIsCredit = IIF(rt.wCreditAmt > 0 OR rt.wCreditCapitalAmt > 0 OR rt.wCapitalAmt > 0 OR rt.wMasterCasinoCreditAmt > 0,
						 'Y',
						 'N'),
		  sa.wCapitalAmt = rt.wCapitalAmt,
		  sa.wMasterCasinoCreditAmt = rt.wMasterCasinoCreditAmt
	   FROM #sTmpAgentListAmt sa
	   LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

        INSERT  INTO #sAccountStructure
        (   wGroupType ,
            wFirstGroupCode ,
            wFirstGroupName ,
            wSecondGroupCode ,
            wSecondGroupName ,
            wSeqNo ,
            wGroupAgentCnt ,
            wGroupOtherCnt ,
            wGroupAmtHKD ,
            wGroupOtherAmtHKD
	   )
        EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_AccountStructure] @pUsrRid,
            @pYearMth, @pLineGrp, @pRole, @pTeamRID;

	   /****************/
	   /* Return value */
	   /****************/

	   --經理數
	   ;
        WITH    cteUniqueTeam
                  AS ( SELECT DISTINCT
                                tal.wTeamRID
                       FROM     #sTmpAgentList tal
                     ),
                cteAllNonMember
                  AS ( SELECT   COUNT(etm.wUsrRID) AS wUsrCnt
                       FROM     dbo.eTeamMembers AS etm WITH ( NOLOCK )
                                INNER JOIN cteUniqueTeam t ON etm.wTeamRID = t.wTeamRID
                       WHERE    ( ( @sIsCurrent = 'Y'
                                    AND etm.wYearMth = ''
                                  )
                                  OR ( @sIsCurrent = 'N'
                                       AND etm.wYearMth = @sCurYearMth
                                     )
                                )
                                AND etm.wStatus = 'A'
                                AND etm.wRole IN ( 'SR_MANAGER1',
                                                   'SR_MANAGER2' )
                       UNION ALL
                       SELECT   COUNT(vtm.wUsrRID) AS wUsrCnt
                       FROM     arch.vwTeamMembers AS vtm WITH ( NOLOCK )
                                INNER JOIN cteUniqueTeam t ON vtm.wTeamRID = t.wTeamRID
                       WHERE    @sUseArcheTeamMembers = 'Y'
                                AND @sIsCurrent = 'N'
                                AND vtm.wYearMth = @sCurYearMth
                                AND vtm.wStatus = 'A'
                                AND vtm.wRole IN ( 'SR_MANAGER1',
                                                   'SR_MANAGER2' )
                     ),
                cteResult
                  AS ( SELECT   SUM(ISNULL(can.wUsrCnt, 0)) AS wGroupOtherCnt
                       FROM     cteAllNonMember can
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
                      wGroupOtherAmtHKD
	               )
                    SELECT  'ManagerCnt' ,
                            'ManagerCnt' ,
                            N'經理數' ,
                            '' ,
                            '' ,
                            0 ,
                            cr.wGroupOtherCnt ,
                            0 ,
                            0
                    FROM    cteResult cr;				 

	   --總組別數
	   ;
        WITH    cteResult
                  AS ( SELECT   COUNT(DISTINCT tal.wTeamRID) AS wGroupOtherCnt
                       FROM     #sTmpAgentList tal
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
                      wGroupOtherAmtHKD
	               )
                    SELECT  'TeamCnt' ,
                            'TeamCnt' ,
                            N'總組別數' ,
                            '' ,
                            '' ,
                            0 ,
                            cr.wGroupOtherCnt ,
                            0 ,
                            0
                    FROM    cteResult cr;

	   --總戶口數
	   ;
        WITH    cteResult
                  AS ( SELECT   COUNT(DISTINCT tal.wAgentCodeIn) AS wGroupAgentCnt
                       FROM     #sTmpAgentList tal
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
                      wGroupOtherAmtHKD
	               )
                    SELECT  'TotalAgentCnt' ,
                            'TotalAgentCnt' ,
                            N'總戶口數' ,
                            '' ,
                            '' ,
                            cr.wGroupAgentCnt ,
                            0 ,
                            0 ,
                            0
                    FROM    cteResult cr;

	   --有效, 不活躍, 壞帳, 詳情ref戶口主結構chart, GetMD_AgentDataAnalysis_V2_Manage_AccountStructure	   
	   ;
        INSERT  INTO #sRtnTable
                ( wGroupType ,
                  wFirstGroupCode ,
                  wFirstGroupName ,
                  wSecondGroupCode ,
                  wSecondGroupName ,
                  wGroupAgentCnt ,
                  wGroupOtherCnt ,
                  wGroupAmtHKD ,
                  wGroupOtherAmtHKD
                )
                SELECT  CASE WHEN ast.wFirstGroupCode IN ( 'Active_NoCredit',
                                                           'Credit_Active',
                                                           'Credit_InActive',
                                                           'Boss_Special_Credit_Active',
                                                           'Boss_Special_Credit_InActive',
                                                           'Boss_Special_NoCredit_Active',
                                                           'Boss_Special_NoCredit_InActive' )
                             THEN 'ActiveCnt'
                             WHEN ast.wFirstGroupCode = 'BlackList'
                             THEN 'BlackListCnt'
                             WHEN ast.wFirstGroupCode IN ( 'Inactive',
                                                           'Inactive_NoReturn' )
                             THEN 'InactiveCnt'
                             ELSE 'NoGroupCnt'
                        END ,
                        CASE WHEN ast.wFirstGroupCode IN ( 'Active_NoCredit',
                                                           'Credit_Active',
                                                           'Credit_InActive',
                                                           'Boss_Special_Credit_Active',
                                                           'Boss_Special_Credit_InActive',
                                                           'Boss_Special_NoCredit_Active',
                                                           'Boss_Special_NoCredit_InActive' )
                             THEN 'ActiveCnt'
                             WHEN ast.wFirstGroupCode = 'BlackList'
                             THEN 'BlackListCnt'
                             WHEN ast.wFirstGroupCode IN ( 'Inactive',
                                                           'Inactive_NoReturn' )
                             THEN 'InactiveCnt'
                             ELSE 'NoGroupCnt'
                        END ,
                        CASE WHEN ast.wFirstGroupCode IN ( 'Active_NoCredit',
                                                           'Credit_Active',
                                                           'Credit_InActive',
                                                           'Boss_Special_Credit_Active',
                                                           'Boss_Special_Credit_InActive',
                                                           'Boss_Special_NoCredit_Active',
                                                           'Boss_Special_NoCredit_InActive' )
                             THEN N'有效'
                             WHEN ast.wFirstGroupCode = 'BlackList' THEN N'壞帳'
                             WHEN ast.wFirstGroupCode IN ( 'Inactive',
                                                           'Inactive_NoReturn' )
                             THEN N'不活躍'
                             ELSE N'NoGroupCnt'
                        END ,
                        '' ,
                        '' ,
                        SUM(ast.wGroupAgentCnt) ,
                        0 ,
                        0 ,
                        0
                FROM    #sAccountStructure ast
                GROUP BY CASE WHEN ast.wFirstGroupCode IN ( 'Active_NoCredit',
                                                            'Credit_Active',
                                                            'Credit_InActive',
                                                            'Boss_Special_Credit_Active',
                                                            'Boss_Special_Credit_InActive',
                                                            'Boss_Special_NoCredit_Active',
                                                            'Boss_Special_NoCredit_InActive' )
                              THEN 'ActiveCnt'
                              WHEN ast.wFirstGroupCode = 'BlackList'
                              THEN 'BlackListCnt'
                              WHEN ast.wFirstGroupCode IN ( 'Inactive',
                                                            'Inactive_NoReturn' )
                              THEN 'InactiveCnt'
                              ELSE 'NoGroupCnt'
                         END ,
                        CASE WHEN ast.wFirstGroupCode IN ( 'Active_NoCredit',
                                                           'Credit_Active',
                                                           'Credit_InActive',
                                                           'Boss_Special_Credit_Active',
                                                           'Boss_Special_Credit_InActive',
                                                           'Boss_Special_NoCredit_Active',
                                                           'Boss_Special_NoCredit_InActive' )
                             THEN 'ActiveCnt'
                             WHEN ast.wFirstGroupCode = 'BlackList'
                             THEN 'BlackListCnt'
                             WHEN ast.wGroupType IN ( 'Inactive',
                                                      'Inactive_NoReturn' )
                             THEN 'InactiveCnt'
                             ELSE 'NoGroupCnt'
                        END ,
                        CASE WHEN ast.wFirstGroupCode IN ( 'Active_NoCredit',
                                                           'Credit_Active',
                                                           'Credit_InActive',
                                                           'Boss_Special_Credit_Active',
                                                           'Boss_Special_Credit_InActive',
                                                           'Boss_Special_NoCredit_Active',
                                                           'Boss_Special_NoCredit_InActive' )
                             THEN N'有效'
                             WHEN ast.wFirstGroupCode = 'BlackList' THEN N'壞帳'
                             WHEN ast.wFirstGroupCode IN ( 'Inactive',
                                                           'Inactive_NoReturn' )
                             THEN N'不活躍'
                             ELSE N'NoGroupCnt'
                        END;

	   --玩家/代理, 戶口/組, 組員/組, 新增
	   ;
        WITH    cteResult
                  AS ( SELECT   CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroup'
                                  WHEN 'PLAYER' THEN 'PlayerGroup'
                                  ELSE 'NoGroup'
                                END AS wGroupType ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理組'
                                  WHEN 'PLAYER' THEN N'玩家組'
                                  ELSE 'NoGroup'
                                END AS wGroupName ,
                                COUNT(DISTINCT tal.wTeamRID) AS wGroupAgentCnt
                       FROM     #sTmpAgentList tal
                                INNER JOIN dbo.mTeam mt ON ( tal.wTeamRID = mt.wOrgRID
                                                             AND ( ( @sIsCurrent = 'Y'
                                                              AND mt.wYearMth = ''
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND mt.wYearMth = @sCurYearMth
                                                              )
                                                              )
                                                           )
                       GROUP BY CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroup'
                                  WHEN 'PLAYER' THEN 'PlayerGroup'
                                  ELSE 'NoGroup'
                                END ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理組'
                                  WHEN 'PLAYER' THEN N'玩家組'
                                  ELSE 'NoGroup'
                                END
                       UNION ALL
                       SELECT   CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroupWithAgentCnt'
                                  WHEN 'PLAYER' THEN 'PlayerGroupWithAgentCnt'
                                  ELSE 'NoGroupWithAgentCnt'
                                END AS wGroupType ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理-戶口/組'
                                  WHEN 'PLAYER' THEN N'玩家-戶口/組'
                                  ELSE 'NoGroup'
                                END AS wGroupName ,
                                IIF(COUNT(DISTINCT tal.wTeamRID) = 0, 0, COUNT(DISTINCT tal.wAgentCodeIn)
                                / COUNT(DISTINCT tal.wTeamRID)) AS wGroupAgentCnt
                       FROM     #sTmpAgentList tal
                                INNER JOIN dbo.mTeam mt ON ( tal.wTeamRID = mt.wOrgRID
                                                             AND ( ( @sIsCurrent = 'Y'
                                                              AND mt.wYearMth = ''
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND mt.wYearMth = @sCurYearMth
                                                              )
                                                              )
                                                           )
                       GROUP BY CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroupWithAgentCnt'
                                  WHEN 'PLAYER' THEN 'PlayerGroupWithAgentCnt'
                                  ELSE 'NoGroupWithAgentCnt'
                                END ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理-戶口/組'
                                  WHEN 'PLAYER' THEN N'玩家-戶口/組'
                                  ELSE 'NoGroup'
                                END
                       UNION ALL
                       SELECT   CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroupWithMemberCnt'
                                  WHEN 'PLAYER'
                                  THEN 'PlayerGroupWithMemberCnt'
                                  ELSE 'NoGroupWithMemberCnt'
                                END AS wGroupType ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理-組員/組'
                                  WHEN 'PLAYER' THEN N'玩家-組員/組'
                                  ELSE 'NoGroup'
                                END AS wGroupName ,
                                IIF(COUNT(DISTINCT tal.wUsrRiD) = 0, 0, COUNT(DISTINCT tal.wUsrRiD)
                                / COUNT(DISTINCT tal.wTeamRID)) AS wGroupAgentCnt
                       FROM     #sTmpAgentList tal
                                INNER JOIN dbo.mTeam mt ON ( tal.wTeamRID = mt.wOrgRID
                                                             AND ( ( @sIsCurrent = 'Y'
                                                              AND mt.wYearMth = ''
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND mt.wYearMth = @sCurYearMth
                                                              )
                                                              )
                                                           )
                       GROUP BY CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroupWithMemberCnt'
                                  WHEN 'PLAYER'
                                  THEN 'PlayerGroupWithMemberCnt'
                                  ELSE 'NoGroupWithMemberCnt'
                                END ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理-組員/組'
                                  WHEN 'PLAYER' THEN N'玩家-組員/組'
                                  ELSE 'NoGroup'
                                END
                       UNION ALL
                       SELECT   CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroupNewAgentCnt'
                                  WHEN 'PLAYER' THEN 'PlayerGroupNewAgentCnt'
                                  ELSE 'NoGroupNewAgentCnt'
                                END AS wGroupType ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理-新增戶口'
                                  WHEN 'PLAYER' THEN N'玩家-新增戶口'
                                  ELSE 'NoGroup'
                                END AS wGroupName ,
                                COUNT(DISTINCT tal.wAgentCodeIn) AS wGroupAgentCnt
                       FROM     #sTmpAgentList tal
                                INNER JOIN #sTmpAgentListAmt tala ON ( tal.wAgentCodeIn = tala.wAgentCodeIn )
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
                       GROUP BY CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroupNewAgentCnt'
                                  WHEN 'PLAYER' THEN 'PlayerGroupNewAgentCnt'
                                  ELSE 'NoGroupNewAgentCnt'
                                END ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理-新增戶口'
                                  WHEN 'PLAYER' THEN N'玩家-新增戶口'
                                  ELSE 'NoGroup'
                                END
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
                      wGroupOtherAmtHKD
                    )
                    SELECT  cr.wGroupType ,
                            cr.wGroupType ,
                            cr.wGroupName ,
                            '' ,
                            '' ,
                            cr.wGroupAgentCnt ,
                            0 ,
                            0 ,
                            0
                    FROM    cteResult cr;
	   
	   --流失戶口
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
                                ci.wStartTime AS wInDateTime  --用eCustWinLossTran算入場記錄會好點
                       FROM     cteAllCheckIn ci
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = ci.wAgentCodeIn
						  INNER JOIN #sTmpAgentListAmt AS stala ON stala.wAgentCodeIn = tgll.wLvlAgentCodeIn
						  WHERE (ci.wStartTime BETWEEN DATEADD(DAY, -180, @sCurDateTime) AND @sCurDateTime AND stala.wIsCredit = 'Y')
						  OR (ci.wStartTime BETWEEN DATEADD(DAY, -90, @sCurDateTime) AND @sCurDateTime AND stala.wIsCredit = 'N')
                     ),
                cteResult
                  AS ( SELECT   CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroupFlowAgentCnt'
                                  WHEN 'PLAYER' THEN 'PlayerGroupFlowAgentCnt'
                                  ELSE 'NoGroupNewAgentCnt'
                                END AS wGroupType ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理-流失戶口'
                                  WHEN 'PLAYER' THEN N'玩家-流失戶口'
                                  ELSE 'NoGroup'
                                END AS wGroupName ,
                                COUNT(DISTINCT tal.wAgentCodeIn) AS wGroupAgentCnt
                       FROM     #sTmpAgentList tal
                                LEFT JOIN cteRollTranAgent crta ON tal.wAgentCodeIn = crta.wLvlAgentCodeIn
                                INNER JOIN dbo.mTeam mt ON ( tal.wTeamRID = mt.wOrgRID
                                                             AND ( ( @sIsCurrent = 'Y'
                                                              AND mt.wYearMth = ''
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND mt.wYearMth = @sCurYearMth
                                                              )
                                                              )
                                                           )
                       WHERE    crta.wLvlAgentCodeIn IS NULL
                       GROUP BY CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroupFlowAgentCnt'
                                  WHEN 'PLAYER' THEN 'PlayerGroupFlowAgentCnt'
                                  ELSE 'NoGroupNewAgentCnt'
                                END ,
                                CASE mt.wGroupID
                                  WHEN 'AGENT' THEN N'代理-流失戶口'
                                  WHEN 'PLAYER' THEN N'玩家-流失戶口'
                                  ELSE 'NoGroup'
                                END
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
                      wGroupOtherAmtHKD
                    )
                    SELECT  cr.wGroupType ,
                            cr.wGroupType ,
                            cr.wGroupName ,
                            '' ,
                            '' ,
                            cr.wGroupAgentCnt ,
                            0 ,
                            0 ,
                            0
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
                wGroupOtherAmtHKD
        FROM    #sRtnTable;

        IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
            DROP TABLE #sTmpAgentListAmt;
        IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
            DROP TABLE #sTmpGrpLevelList;
        IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
            DROP TABLE #sTmpAgentList;
        IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
            DROP TABLE #sRtnTable;
        IF OBJECT_ID('tempdb..#sAccountStructure') IS NOT NULL
            DROP TABLE #sAccountStructure;		  
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;
	   IF OBJECT_ID('tempdb..#sUniLevelAgentLst') IS NOT NULL
            DROP TABLE #sUniLevelAgentLst;		  
		  
    END;
GO
