SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Manage_TeamGroup]
    (
      -- EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_TeamGroup] 10000000010060, 201510, '', 'LEADER'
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
  --            wGroupOtherAmtHKD NUMERIC(18, 4)
  --          );
		--SELECT *  FROM @sRtnTable;
		--RETURN;

    -- Insert statements for procedure here
        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
        SELECT  @sCurYearMth = wCurYearMth ,
                @sCurDateTime = wCurDateTime ,
                @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth)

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


        WITH    cteResult
                  AS ( SELECT   CASE mt.wGroupID
                                  WHEN 'AGENT' THEN 'AgentGroup'
                                  WHEN 'PLAYER' THEN 'PlayerGroup'
                                  ELSE 'NoGroup'
                                END AS wGroupType ,
                                tal.wTeamRID AS wFirstGroupCode ,
                                mt.wName AS wFirstGroupName ,
                                COUNT(DISTINCT tal.wUsrRiD) AS wGroupAgentCnt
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
                                tal.wTeamRID ,
                                mt.wName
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
                            cr.wFirstGroupCode ,
                            cr.wFirstGroupName ,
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

        IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
            DROP TABLE #sTmpAgentList;
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;		  
        IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
            DROP TABLE #sRtnTable;
    END;
GO
