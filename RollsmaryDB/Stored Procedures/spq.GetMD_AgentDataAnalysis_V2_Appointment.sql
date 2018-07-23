SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec [spq].[GetMD_AgentDataAnalysis_V2_Appointment] 1000000124, '201510', '', 'LEADER', 99000000010023
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Appointment]
    (
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pRole VARCHAR(30) , -- 身份
      @pTeamRID BIGINT --組別
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

  --     --返回的table
		--DECLARE  @sRtnTable AS TABLE (
  --  		wTabType VARCHAR(30),
  --  		wGroupType VARCHAR(30),
  --  		wGroupCode VARCHAR(50),
  --  		wGroupName NVARCHAR(20),
  --  		wSeqNo   INT,--用于排序 
  --  		wGroupAgentCnt INT,
  --  		wGroupOtherCnt INT,
  --  		wGroupAmtHKD NUMERIC(18,4),
  --  		wGroupOtherAmtHKD NUMERIC(18,4),
  --  		wGroupAgentList VARCHAR(MAX),
		--	wGroupOtherAgentList VARCHAR(MAX)
		--)
		--SELECT *  FROM @sRtnTable;
		--RETURN;

        DECLARE @sCurYearMth		  VARCHAR(6),
		  @sCurDateTime		  DATETIME2(7),
		  @sCurMonthStartDateTime DATETIME2(7),
		  @sCurMonthEndDateTime	  DATETIME2(7),
		  @sCurMonthStartDate	  DATE,
		  @sCurMonthEndDate	  DATE,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sTeamList VARCHAR(1000) ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

        SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
        SELECT
		   @sCurYearMth = wCurYearMth,
		   @sCurDateTime = wCurDateTime,
		   @sCurMonthStartDate = wCurMonthStartDate,
		   @sCurMonthStartDateTime = wCurMonthStartDateTime,
		   @sCurMonthEndDate = wCurMonthEndDate,
		   @sCurMonthEndDateTime = wCurMonthEndDateTime,
		   @sIsCurrent = wIsCurrent
	   FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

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

		;
        WITH    cteDetail
                  AS ( SELECT   stal.wAgentCodeIn ,
                                rt.wTranNo
                       FROM     #sTmpAgentList stal
                                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON stal.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       UNION ALL
                       SELECT   stal.wAgentCodeIn ,
                                rt.wTranNo
                       FROM     #sTmpAgentList stal
                                INNER JOIN arch.vwRollTran rt WITH ( NOLOCK ) ON stal.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                     ),
                cteMDContactNote
                  AS ( SELECT   cd.wAgentCodeIn ,
                                cd.wTranNo ,
                                ISNULL(emn.wIsValid, 'N') AS wIsValid
                       FROM     cteDetail cd
                                LEFT JOIN dbo.eMDContactNotes emn WITH ( NOLOCK ) ON cd.wTranNo = emn.wRollTranNo
			--WHERE emn.wIsValid = 'Y'
                       UNION ALL
                       SELECT   cd.wAgentCodeIn ,
                                cd.wTranNo ,
                                ISNULL(emn.wIsValid, 'N') AS wIsValid
                       FROM     cteDetail cd
                                LEFT JOIN arch.vwMDContactNotes emn WITH ( NOLOCK ) ON cd.wTranNo = emn.wRollTranNo
			--WHERE emn.wIsValid = 'Y'
                     ),
                cteAgentValidCount
                  AS ( SELECT   cmn.wAgentCodeIn ,
                                SUM(CASE WHEN wIsValid = 'Y' THEN 1
                                         ELSE 0
                                    END) AS wCountValid ,
                                SUM(CASE WHEN wIsValid = 'N' THEN 1
                                         ELSE 0
                                    END) AS wCountInValid,
								'Appiontment' AS wGroup
                       FROM     cteMDContactNote cmn
			--WHERE cmn.wIsValid = 'Y'
                       GROUP BY cmn.wAgentCodeIn
                     ),
                cteResultValid
                  AS ( 
					SELECT   'Valid' AS wGroupCode ,
                                N'有效預約次數' AS wGroupName ,
                                ISNULL(SUM(CASE WHEN ISNULL(wCountValid, 0) > 0
                                         THEN 1
                                         ELSE 0
                                    END),0) AS wCount ,
                                ISNULL(SUM(wCountValid),0) AS wAppiontmentCount,
                                ISNULL(STUFF(( SELECT  DISTINCT
                                                        ','
                                                        + ccd.wAgentCodeIn
                                               FROM     cteAgentValidCount ccd
                                               WHERE    wCountValid > 0 AND ccd.wGroup = cavc.wGroup
                                             FOR
                                               XML PATH('')
                                             ), 1, 1, ''), '') AS wGroupAgentList
                       FROM     --#sTmpAgentList stal
                                --LEFT JOIN 
								cteAgentValidCount cavc --ON stal.wAgentCodeIn = cavc.wAgentCodeIn
                       GROUP BY cavc.wGroup--, cavc.wAgentCodeIn
                       UNION ALL
                       SELECT   'InValid' AS wGroupCode ,
                                N'無效預約次數' AS wGroupName ,
                                SUM(CASE WHEN ISNULL(wCountValid, 0) > 0
                                         THEN 0
                                         ELSE 1
                                    END) AS wCount ,
                                SUM(CASE WHEN cavc.wCountValid > 0 THEN 0
                                         ELSE wCountInValid
                                    END) AS wAppiontmentCount ,
                                ISNULL(STUFF(( SELECT  DISTINCT
                                                        ','
                                                        + ccd.wAgentCodeIn
                                               FROM     cteAgentValidCount ccd
                                               WHERE    wCountValid = 0 AND ccd.wGroup = cavc.wGroup
                                             FOR
                                               XML PATH('')
                                             ), 1, 1, ''), '') AS wGroupAgentList
                       FROM     --#sTmpAgentList stal
                                --LEFT JOIN 
								cteAgentValidCount cavc --ON stal.wAgentCodeIn = cavc.wAgentCodeIn
                       GROUP BY cavc.wGroup--, cavc.wAgentCodeIn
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
                    SELECT  'Appiontment' ,
                            'Appiontment' ,
                            cr.wGroupCode ,
                            cr.wGroupName ,
                            cr.wCount ,
                            cr.wAppiontmentCount ,
                            0 ,
                            0 ,
                            cr.wGroupAgentList ,
                            ''
                    FROM    cteResultValid cr;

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
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;
    END;
GO
