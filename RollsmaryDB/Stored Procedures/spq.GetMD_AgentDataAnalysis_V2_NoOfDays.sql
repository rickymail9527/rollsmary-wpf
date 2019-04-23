SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_NoOfDays]
    (
      --EXEC [spq].[GetMD_AgentDataAnalysis_V2_NoOfDays] 10000000010060, 201510, '', 'LEADER', 10000000010039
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

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sTargetKPIInPlace INT ,
            @sTargetKPIDayTrend INT ,
            @pAgentListXML XML ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
		  @sTeamList VARCHAR(1000) ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

	   SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
        SELECT  @sCurYearMth = wCurYearMth ,
                @sCurDateTime = wCurDateTime ,
                @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth);

	    --返回的table
	    ;       	           
        CREATE TABLE #sRtnTable
            (
              wTabType VARCHAR(30) ,
              wGroupType VARCHAR(30) ,
              wGroupCode VARCHAR(50) ,
              wGroupName NVARCHAR(30) ,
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

	   --天數戶口
	   ;
        CREATE TABLE #sTmpNoOfDays
            (
              wAgentCodeIn VARCHAR(14) ,
              wMaxCnt INT ,
              wMinMeetTarget INT ,
              cd1 INT ,
              cd2 INT ,
              cd3 INT ,
              cd4 INT ,
              cd5 INT ,
              cd6 INT ,
              cd7 INT ,
              cd8 INT ,
              cd9 INT ,
              cd10 INT ,
              cd11 INT ,
              cd12 INT ,
              cd13 INT ,
              cd14 INT ,
              cd15 INT ,
              cd16 INT ,
              cd17 INT ,
              cd18 INT ,
              cd19 INT ,
              cd20 INT ,
              cd21 INT ,
              cd22 INT ,
              cd23 INT ,
              cd24 INT ,
              cd25 INT ,
              cd26 INT ,
              cd27 INT ,
              cd28 INT ,
              cd29 INT ,
              cd30 INT ,
              cd31 INT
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


	   --Get Target KPI In Place
        SELECT  @sTargetKPIInPlace = CAST(MAX(IIF(et.wType = 'KPI_AVG_AGENT_INPLACE', et.wTarget, 0)) AS INT) ,
                @sTargetKPIDayTrend = CAST(MAX(IIF(et.wType = 'KPI_DAY_TREND_TARGET', et.wTarget, 0)) AS INT)
        FROM    dbo.eTeamTarget et
        WHERE   ( et.wType = 'KPI_AVG_AGENT_INPLACE'
                  OR et.wType = 'KPI_DAY_TREND_TARGET'
                )
                AND et.wTeamRid = 0 --@pTeamRID
                AND et.wYearMth = @sCurYearMth
                AND wStatus = 'A';
        SET @sTargetKPIInPlace = ISNULL(@sTargetKPIInPlace, 0);
        SET @sTargetKPIDayTrend = ISNULL(@sTargetKPIDayTrend, 0);

        IF @sTargetKPIInPlace > 0
            BEGIN
			 --KPI_AVG_AGENT_INPLACE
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
                        SELECT  'NoOfDays' ,
                                'KPI_AVG_AGENT_INPLACE' ,
                                'KPI_AVG_AGENT_INPLACE' ,
                                'KPI_AVG_AGENT_INPLACE' ,
                                0 ,
                                @sTargetKPIInPlace ,
                                0 ,
                                0 ,
                                '' ,
                                '';

			 --KPI_DAY_TREND_TARGET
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
                        SELECT  'NoOfDays' ,
                                'KPI_DAY_TREND_TARGET' ,
                                'KPI_DAY_TREND_TARGET' ,
                                'KPI_DAY_TREND_TARGET' ,
                                0 ,
                                @sTargetKPIDayTrend ,
                                0 ,
                                0 ,
                                '' ,
                                '';

                SET @pAgentListXML = ( SELECT   wAgentCodeIn
                                       FROM     #sTmpAgentList
                                     FOR
                                       XML RAW('Record') ,
                                           ROOT('DataSet')
                                     );

                INSERT  INTO #sTmpNoOfDays
                        ( wAgentCodeIn ,
                          wMaxCnt ,
                          wMinMeetTarget ,
                          cd1 ,
                          cd2 ,
                          cd3 ,
                          cd4 ,
                          cd5 ,
                          cd6 ,
                          cd7 ,
                          cd8 ,
                          cd9 ,
                          cd10 ,
                          cd11 ,
                          cd12 ,
                          cd13 ,
                          cd14 ,
                          cd15 ,
                          cd16 ,
                          cd17 ,
                          cd18 ,
                          cd19 ,
                          cd20 ,
                          cd21 ,
                          cd22 ,
                          cd23 ,
                          cd24 ,
                          cd25 ,
                          cd26 ,
                          cd27 ,
                          cd28 ,
                          cd29 ,
                          cd30 ,
                          cd31
                        )
                        EXEC spq.GetMDInDay @pYearMth = @sCurYearMth,
                            @pMinMeetTarget = @sTargetKPIInPlace,
                            @pAgentListXML = @pAgentListXML


			 --入場天數分佈
			 ;
                WITH    cteData
                          AS ( SELECT   CASE WHEN tnd.wMaxCnt >= @sTargetKPIInPlace
                                             THEN CAST(@sTargetKPIInPlace AS VARCHAR(10)) + '_DaysOrAbove'
                                             WHEN tnd.wMaxCnt = 0
                                             THEN 'NotInPlace'
                                             ELSE CAST(tnd.wMaxCnt AS VARCHAR(10)) + '_Days'
                                        END AS wGroupCode ,
                                        CASE WHEN tnd.wMaxCnt >= @sTargetKPIInPlace
                                             THEN @sTargetKPIInPlace + N'天或以上'
                                             WHEN tnd.wMaxCnt = 0 THEN N'未入場'
                                             ELSE tnd.wMaxCnt + '天'
                                        END AS wGroupName ,
                                        tal.wAgentCodeIn
                               FROM     #sTmpAgentList tal
                                        INNER JOIN #sTmpNoOfDays tnd ON ( tal.wAgentCodeIn = tnd.wAgentCodeIn )
                             ),
                        cteResult
                          AS ( SELECT   cd.wGroupCode ,
                                        COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                        STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                                FROM    cteData ccd
                                                WHERE   ccd.wGroupCode = cd.wGroupCode
                                              FOR
                                                XML PATH('')
                                              ), 1, 1, '') AS wGroupAgentList
                               FROM     cteData cd
                               GROUP BY cd.wGroupCode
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
                            SELECT  'NoOfDays' ,
                                    'NoOfDays' ,
                                    cr.wGroupCode ,
                                    '' ,
                                    cr.wGroupAgentCnt ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    cr.wGroupAgentList ,
                                    ''
                            FROM    cteResult cr;

			 --戶口入場天數走勢
			 ;
                WITH    cteDaysTrend
                          AS ( SELECT   tnd.wMinMeetTarget AS wGroupCode ,
                                        COUNT(tal.wAgentCodeIn) AS wGroupAgentCnt
                               FROM     #sTmpAgentList tal
                                        INNER JOIN #sTmpNoOfDays tnd ON ( tal.wAgentCodeIn = tnd.wAgentCodeIn
                                                              AND tnd.wMinMeetTarget <> 99999
                                                              )
                               GROUP BY tnd.wMinMeetTarget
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
                SELECT  'NoOfDays' ,
                        'DaysTrend' ,
                        cdt.wGroupCode ,
                        '' ,
                        SUM(cdt.wGroupAgentCnt) OVER(PARTITION BY 'DaysTrend' ORDER BY cdt.wGroupCode) AS wGroupAgentCnt,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                FROM    cteDaysTrend cdt;	

				DECLARE @sMaxGroupCode INT , @sMaxDay INT = DATEPART(DAY,(EOMONTH(@pYearMth + '01')))
				SELECT TOP 1 @sMaxGroupCode = wGroupCode FROM #sRtnTable WHERE wGroupType = 'DaysTrend' ORDER BY CONVERT(INT,wGroupCode) DESC
                	
				WHILE @sMaxGroupCode < @sMaxDay
				BEGIN
					INSERT INTO #sRtnTable
					        ( wTabType ,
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
					        )
					SELECT wTabType ,
					          wGroupType ,
					          wGroupCode + 1 AS wGroupCode,
					          wGroupName ,
					          wSeqNo ,
					          wGroupAgentCnt ,
					          wGroupOtherCnt ,
					          wGroupAmtHKD ,
					          wGroupOtherAmtHKD ,
					          wGroupAgentList ,
					          wGroupOtherAgentList 
					FROM #sRtnTable WHERE wGroupType = 'DaysTrend'	AND wGroupCode = @sMaxGroupCode

					SET @sMaxGroupCode = @sMaxGroupCode +1
				END
				       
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
        IF OBJECT_ID('tempdb..#sTmpNoOfDays') IS NOT NULL
            DROP TABLE #sTmpNoOfDays;
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;
    END;

GO
