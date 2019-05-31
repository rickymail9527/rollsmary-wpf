SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_AppointDinner]
    (
      /*
	   EXEC [spq].[GetMD_AgentDataAnalysis_V2_AppointDinner] 1000002276, '201802', '', 'MEMBER', 10000000010000	
	 */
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

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
		  @sCurMonthStartDate DATE ,
            @sCurMonthEndDate DATE ,
		  @sCurMonthStartDateTime DATETIME2 ,
            @sCurMonthEndDateTime DATETIME2 ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

		----返回table
		DECLARE  @sRtnTable AS TABLE (
			wTabType VARCHAR(30),
			wGroupType VARCHAR(30),
			wGroupCode VARCHAR(50),
			wGroupName NVARCHAR(20),
			wSeqNo   INT,--用于排序 
			wGroupAgentCnt INT,
			wGroupOtherCnt INT,
			wGroupAmtHKD NUMERIC(18,4),
			wGroupOtherAmtHKD NUMERIC(18,4) ,
              wGroupAgentList VARCHAR(MAX) ,
              wGroupOtherAgentList VARCHAR(MAX)
		)

		-- testing data
		INSERT INTO @sRtnTable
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
		VALUES  ( 'APPOINTDINNER' , -- wTabType - varchar(30)
		          'APPOINTDINNER' , -- wGroupType - varchar(30)
		          'FINISHED' , -- wGroupCode - varchar(50)
		          N'完成' , -- wGroupName - nvarchar(20)
		          1 , -- wSeqNo - int
		          60 , -- wGroupAgentCnt - int
		          0 , -- wGroupOtherCnt - int
		          NULL , -- wGroupAmtHKD - numeric
		          NULL , -- wGroupOtherAmtHKD - numeric
		          '' , -- wGroupAgentList - varchar(max)
		          ''  -- wGroupOtherAgentList - varchar(max)
		        )


		INSERT INTO @sRtnTable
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
		VALUES  ( 'APPOINTDINNER' , -- wTabType - varchar(30)
		          'APPOINTDINNER' , -- wGroupType - varchar(30)
		          'UNFINISHED' , -- wGroupCode - varchar(50)
		          N'未完成' , -- wGroupName - nvarchar(20)
		          0 , -- wSeqNo - int
		          40 , -- wGroupAgentCnt - int
		          0 , -- wGroupOtherCnt - int
		          NULL , -- wGroupAmtHKD - numeric
		          NULL , -- wGroupOtherAmtHKD - numeric
		          '' , -- wGroupAgentList - varchar(max)
		          ''  -- wGroupOtherAgentList - varchar(max)
		        )
		--end testing data

		SELECT *  FROM @sRtnTable;
		RETURN;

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
	--	SELECT *  FROM #sRtnTable; RETURN;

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
            )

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

	   --當前港幣的匯率
	   ;
        CREATE TABLE #sTmpCurrRate
            (
              wCurrCode VARCHAR(3) ,
              wFxRate DECIMAL(18, 6)
            );

	   --當前所有貨幣換成港幣的匯率
	   ;
        INSERT  INTO #sTmpCurrRate
                ( wCurrCode ,
                  wFxRate
                )
                SELECT  wCurrCode ,
                        wFxRate
                FROM    dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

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
                FROM    #sTmpAgentFollow

	   --地區 --> 地區分佈     (跟進戶口[澳門] / [菲律賓] / [轉國] / [澳洲] / [越南] / [海外團] 分佈% (HKD) )
	   ;
        WITH    cteDetail
                  AS ( SELECT   otds.wCompNo ,
                                tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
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
                                    + mabrd.wRollingBPlayHKD) AS wRollingHKD
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    mabrd.wYearMth = @sCurYearMth
                       GROUP BY mabrd.wCompNo ,
                                tl.wLvlAgentCodeIn
                     ),
                cteDetailSummary
                  AS ( SELECT   c.wLocationGrp,
								c.wLocation,
                                cd.wLvlAgentCodeIn ,
                                SUM(cd.wRollingHKD) AS wRollingHKD
                       FROM     cteDetail cd
					   LEFT JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = cd.wCompNo
                       GROUP BY c.wLocationGrp,
								c.wLocation,
                                cd.wLvlAgentCodeIn
                     ),
                cteData
                  AS ( SELECT	 DISTINCT
                                cds.wLvlAgentCodeIn ,
                                cds.wRollingHKD ,
                                CASE WHEN cds.wLocationGrp IN ( 'aust01',
                                                              'aust02' )
                                     THEN 'Location_Australia'
                                     WHEN cds.wLocationGrp = 'kor01'
                                     THEN 'Location_Korea'
                                     WHEN cds.wLocationGrp = 'mac01'
                                     THEN 'Location_Macau'
                                     WHEN cds.wLocationGrp IN ( 'philip01',
                                                              'philip02' )
                                     THEN 'Location_Philippines'
                                     WHEN cds.wLocationGrp = 'viet01'
                                     THEN 'Location_Vietnam'
							  WHEN cds.wLocationGrp = 'camb01' THEN 'Area_Cambodia'
                                     ELSE 'NOGROUP'
                                END
                                + CASE WHEN ISNULL(cds.wRollingHKD, 0) > 0
                                       THEN '_Active'
                                       ELSE '_Inactive'
                                  END AS wGroupCode ,
                                IIF(cds.wLocationGrp IN ( 'philip01', 'philip02' ), N'菲律賓', IIF(cds.wLocationGrp IN (
                                'aust01', 'aust02' ), N'澳洲', mlu.wTitle))
                                + CASE WHEN ISNULL(cds.wRollingHKD, 0) > 0 THEN N'-有開工'
                                       ELSE N'-未開工'
                                  END AS wGroupName
                       FROM     cteDetailSummary cds
                                LEFT JOIN dbo.mLookUp mlu WITH ( NOLOCK ) ON mlu.wType = 'COUNTRY'
                                                              AND mlu.wCode = cds.wLocation
                     ),
                cteResult
                  AS ( SELECT   cd.wGroupCode ,
                                cd.wGroupName ,
                                COUNT(DISTINCT cd.wLvlAgentCodeIn) AS wGroupAgentCnt ,
                                ISNULL(SUM(cd.wRollingHKD), 0) AS wGroupAmtHKD ,
                                ISNULL(STUFF(( SELECT  DISTINCT
                                                        ','
                                                        + ccd.wLvlAgentCodeIn
                                               FROM     cteData ccd
                                               WHERE    ccd.wGroupCode = cd.wGroupCode
                                             FOR
                                               XML PATH('')
                                             ), 1, 1, ''), '') AS wGroupAgentList
                       FROM     cteData cd
                       GROUP BY cd.wGroupCode ,
                                cd.wGroupName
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
                    SELECT  'Location' ,
                            'Location' ,
                            cr.wGroupCode ,
                            cr.wGroupName ,
                            cr.wGroupAgentCnt ,
                            0 ,
                            cr.wGroupAmtHKD ,
                            0 ,
                            cr.wGroupAgentList ,
                            ''
                    FROM    cteResult cr;

        WITH    cteDetail
                  AS ( SELECT   tl.wLvlAgentCodeIn ,
                                SUM(mabrd.wForeignTranHKD) AS wForeignTranHKD
                       FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    mabrd.wYearMth = @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                     ),
                cteData
                  AS ( SELECT	  DISTINCT
                                IIF(cd.wForeignTranHKD = 0, '_Inactive', '_Active') AS wGroupCode ,
                                cd.wLvlAgentCodeIn ,
                                cd.wForeignTranHKD
                       FROM     cteDetail cd
                     ),
                cteResult
                  AS ( SELECT   'Location_Foreign' + cd.wGroupCode AS wGroupCode ,
                                N'海外團'
                                + IIF(cd.wGroupCode = '_Active', N'-有開工', N'-未開工') AS wGroupName ,
                                COUNT(DISTINCT cd.wLvlAgentCodeIn) AS wGroupAgentCnt ,
                                ISNULL(SUM(cd.wForeignTranHKD), 0) AS wGroupAmtHKD ,
                                ISNULL(STUFF(( SELECT  DISTINCT
                                                        ','
                                                        + ccd.wLvlAgentCodeIn
                                               FROM     cteData ccd
                                               WHERE    ccd.wGroupCode = cd.wGroupCode
                                             FOR
                                               XML PATH('')
                                             ), 1, 1, ''), '') AS wGroupAgentList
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
                    SELECT  'Location' ,
                            'Location' ,
                            cr.wGroupCode ,
                            cr.wGroupName ,
                            cr.wGroupAgentCnt ,
                            0 ,
                            cr.wGroupAmtHKD ,
                            0 ,
                            cr.wGroupAgentList ,
                            ''
                    FROM    cteResult cr;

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
        IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
            DROP TABLE #sTmpCurrRate;
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;	
    END;

GO
