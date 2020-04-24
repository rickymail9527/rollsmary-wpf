SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Top_UserInfo]
    /*
    EXEC [spq].[GetMD_AgentDataAnalysis_V2_Top_UserInfo] 1000001669, 201704, '', 'LEADER', 0
    */
	-- Add the parameters for the stored procedure here
    @pUsrRid BIGINT ,
    @pYearMth VARCHAR(6) ,
    @pLineGrp NVARCHAR(10) ,
    @pRole VARCHAR(30) , -- 身份
    @pTeamRID BIGINT --組別
AS
    BEGIN
	    -- SET NOCOUNT ON added to prevent extra result sets from
	    -- interfering with SELECT statements.
        SET NOCOUNT ON;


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

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sTeamList VARCHAR(1000) ,
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001' ,
            @sDocHandle INT ,
            @sAccountStructureXML XML;

        SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
        SELECT  @sCurYearMth = wCurYearMth ,
                @sCurDateTime = wCurDateTime ,
                @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth);

	   -- Get TeamRid from mUsr if TeamRid = 0
	   IF (ISNULL(@pTeamRID, 0) = 0)
	   BEGIN
		  SELECT @pTeamRID = mt.RowId
		  FROM dbo.mTeam mt
		  INNER JOIN dbo.eTeamMembers AS etm ON etm.wTeamRID = mt.RowId
		  WHERE (	  etm.wUsrRID = @pUsrRid
					AND etm.wStatus = 'A'
					AND etm.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN '' ELSE @pYearMth END
				 );
	   END
	    	    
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
                WHERE   wIsFollow = 'Y'

	   --Get Account Structure Active/Inactive/Blacklist data
	   ;
        EXEC [spq].[GetMD_AgentDataAnalysis_V2_AccountStructure] @pUsrRid,
            @pYearMth, @pLineGrp, @pRole, @pTeamRID, 'N',
            @sAccountStructureXML OUTPUT;
	   
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sAccountStructureXML;	

        SELECT  *
        INTO    #sAccountStructure
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	   WITH (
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

	   /****************/
	   /* Return value */
	   /****************/

	   --Top-->登入系統市場部同事 (如登入者已經是TEAM LEADER, (1) & (2) 姓名會相同)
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
                        'UserName' ,
                        'UserName' ,
                        mu.wCName ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                FROM    dbo.mUsr mu WITH ( NOLOCK )
                WHERE   mu.RowID = @pUsrRid;

	   --Top-->登入系統市場部同事TEAMLEADER
        --DECLARE @sUseArch VARCHAR(1);
        --SELECT  @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'));
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheTeamMembers VARCHAR(1);

		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@sCurYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheTeamMembers OUTPUT;

        WITH    cteAllTeamMembers
                  AS ( SELECT   wUsrRID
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
                                AND (etm.wRole = 'LEADER')
                       UNION ALL
                       SELECT   wUsrRID
                       FROM     arch.vwTeamMembers AS vtm WITH ( NOLOCK )
                       WHERE    @sUseArcheTeamMembers = 'Y'
                                AND @sIsCurrent = 'N'
                                AND vtm.wYearMth = @sCurYearMth
                                AND vtm.wStatus = 'A'
                                AND vtm.wTeamRID = @pTeamRID
                                AND (vtm.wRole ='LEADER')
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
                    SELECT  TOP 1
					   'Top' ,
                            'LeaderName' ,
                            'LeaderName' ,
                            mu.wCName ,
                            0 ,
                            0 ,
                            0 ,
                            0 ,
                            '' ,
                            ''
                    FROM    cteAllTeamMembers etm WITH ( NOLOCK )
                            INNER JOIN dbo.mUsr mu WITH ( NOLOCK ) ON mu.RowID = etm.wUsrRID;

		--Top-->總戶口數          (登入系統市場部同事下的戶口數量 (如登入者是TEAM LEADER, 包含所有TEAM MEMBER的所有戶口數))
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
                        'TotalAgentCnt' ,
                        'TotalAgentCnt' ,
                        N'總戶口數' ,
                        ISNULL(COUNT(DISTINCT tal.wAgentCodeIn), 0) ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                FROM    #sTmpAgentList tal;

	   --Top-->組別名稱
	   WITH cteTeamName AS
	   (
		  SELECT mt.wName AS wTeamName
		  FROM dbo.mTeam mt
		  INNER JOIN dbo.eTeamMembers AS etm ON etm.wTeamRID = mt.RowId
		  WHERE (   mt.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN '' ELSE @pYearMth END
				  AND mt.wOrgRID = @pTeamRID
				  AND mt.wStatus = 'A'
			   )
			   OR (	  etm.wUsrRID = @pUsrRid
					AND etm.wStatus = 'A'
					AND etm.wYearMth = CASE WHEN @sIsCurrent = 'Y' THEN '' ELSE @pYearMth END
				 )
	   )
	   INSERT INTO #sRtnTable (	  wTabType,
							wGroupType,
							wGroupCode,
							wGroupName,
							wGroupAgentCnt,
							wGroupOtherCnt,
							wGroupAmtHKD,
							wGroupOtherAmtHKD,
							wGroupAgentList,
							wGroupOtherAgentList
						 )
	   SELECT 'Top', 'TeamName', 'TeamName', tn.wTeamName, 0, 0, 0, 0, '', '' FROM cteTeamName AS tn;

	   --有效, 不活躍, 壞帳, 詳情ref戶口主結構chart, GetMD_AgentDataAnalysis_V2_AccountStructure	   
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
                        CASE WHEN ast.wGroupCode IN ( 'Active_NoCredit',
                                                      'Credit_Active',
                                                      'Credit_InActive',
                                                      'Boss_Special_Credit_Active',
                                                      'Boss_Special_Credit_InActive',
                                                      'Boss_Special_NoCredit_Active',
                                                      'Boss_Special_NoCredit_InActive' )
                             THEN 'ActiveCnt'
                             WHEN ast.wGroupCode = 'BlackList'
                             THEN 'BlackListCnt'
                             WHEN ast.wGroupCode IN ( 'Inactive',
                                                      'Inactive_NoReturn' )
                             THEN 'InactiveCnt'
                             ELSE 'NoGroupCnt'
                        END ,
                        CASE WHEN ast.wGroupCode IN ( 'Active_NoCredit',
                                                      'Credit_Active',
                                                      'Credit_InActive',
                                                      'Boss_Special_Credit_Active',
                                                      'Boss_Special_Credit_InActive',
                                                      'Boss_Special_NoCredit_Active',
                                                      'Boss_Special_NoCredit_InActive' )
                             THEN 'ActiveCnt'
                             WHEN ast.wGroupCode = 'BlackList'
                             THEN 'BlackListCnt'
                             WHEN ast.wGroupCode IN ( 'Inactive',
                                                      'Inactive_NoReturn' )
                             THEN 'InactiveCnt'
                             ELSE 'NoGroupCnt'
                        END ,
                        CASE WHEN ast.wGroupCode IN ( 'Active_NoCredit',
                                                      'Credit_Active',
                                                      'Credit_InActive',
                                                      'Boss_Special_Credit_Active',
                                                      'Boss_Special_Credit_InActive',
                                                      'Boss_Special_NoCredit_Active',
                                                      'Boss_Special_NoCredit_InActive' )
                             THEN N'有效'
                             WHEN ast.wGroupCode = 'BlackList' THEN N'壞帳'
                             WHEN ast.wGroupCode IN ( 'Inactive',
                                                      'Inactive_NoReturn' )
                             THEN N'不活躍'
                             ELSE N'NoGroupCnt'
                        END ,
                        SUM(ast.wGroupAgentCnt) ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                FROM    #sAccountStructure ast
                GROUP BY CASE WHEN ast.wGroupCode IN ( 'Active_NoCredit',
                                                       'Credit_Active',
                                                       'Credit_InActive',
                                                       'Boss_Special_Credit_Active',
                                                       'Boss_Special_Credit_InActive',
                                                       'Boss_Special_NoCredit_Active',
                                                       'Boss_Special_NoCredit_InActive' )
                              THEN 'ActiveCnt'
                              WHEN ast.wGroupCode = 'BlackList'
                              THEN 'BlackListCnt'
                              WHEN ast.wGroupCode IN ( 'Inactive',
                                                       'Inactive_NoReturn' )
                              THEN 'InactiveCnt'
                              ELSE 'NoGroupCnt'
                         END ,
                        CASE WHEN ast.wGroupCode IN ( 'Active_NoCredit',
                                                      'Credit_Active',
                                                      'Credit_InActive',
                                                      'Boss_Special_Credit_Active',
                                                      'Boss_Special_Credit_InActive',
                                                      'Boss_Special_NoCredit_Active',
                                                      'Boss_Special_NoCredit_InActive' )
                             THEN 'ActiveCnt'
                             WHEN ast.wGroupCode = 'BlackList'
                             THEN 'BlackListCnt'
                             WHEN ast.wGroupType IN ( 'Inactive',
                                                      'Inactive_NoReturn' )
                             THEN 'InactiveCnt'
                             ELSE 'NoGroupCnt'
                        END ,
                        CASE WHEN ast.wGroupCode IN ( 'Active_NoCredit',
                                                      'Credit_Active',
                                                      'Credit_InActive',
                                                      'Boss_Special_Credit_Active',
                                                      'Boss_Special_Credit_InActive',
                                                      'Boss_Special_NoCredit_Active',
                                                      'Boss_Special_NoCredit_InActive' )
                             THEN N'有效'
                             WHEN ast.wGroupCode = 'BlackList' THEN N'壞帳'
                             WHEN ast.wGroupCode IN ( 'Inactive',
                                                      'Inactive_NoReturn' )
                             THEN N'不活躍'
                             ELSE N'NoGroupCnt'
                        END;		   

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
        IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
            DROP TABLE #sRtnTable;
        IF OBJECT_ID('tempdb..#sAccountStructure') IS NOT NULL
            DROP TABLE #sAccountStructure;
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;
		  
    END;


GO
