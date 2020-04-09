SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentRollingAndWinLossRank]
    (
      /*
		EXEC [spq].[GetMD_AgentRollingAndWinLossRank] 1000000124,'201510','','MEMBER',99000000010023,'Rolling',1,20

		版面:市場系統-->客戶數據分析-->轉碼排名
	*/
      @pUsrRid BIGINT ,
      @pYearMth VARCHAR(6) ,
      @pLineGrp NVARCHAR(10) ,
      @pDataType VARCHAR(10) , -- Rolling, WinLoss  轉碼和輸贏數
      @pIsWin CHAR(1) ,
	 @pRole VARCHAR(10), --身份
	 @pTeamRID BIGINT, --組別
      @pPageNum INT ,
      @pPageSize INT
    )
AS
    BEGIN
  --返回的table
 --   DECLARE @sRtnTable AS TABLE (
	--   wAgentCodeIn varchar(14), 
	--   wAgentCode_Display nvarchar(30), 
	--   wAgentType varchar(15), 
	--   wAgentCode_Old nvarchar(20), 
	--   wCName nvarchar(50), 
	--   wIsStar varchar(1), 
	--   wIsShareHolder varchar(1), 
	--   wTotalRollingHKD decimal, 
	--   wTotalWinLossHKD decimal, 
	--   wRollingRank bigint, 
	--   wWinLossRank bigint, 
	--   wRecordCount int
 --   )
 --   SELECT * FROM @sRtnTable;
	--RETURN;


        SET NOCOUNT ON;

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurYear VARCHAR(4) ,
            @sCurMonth VARCHAR(2) ,
            @sCurDateTime DATETIME2 ,
            @sDefaultMainCompNo INT = 95 ,
            @sDefaultMainCageCodeIn VARCHAR(14);

        CREATE TABLE #sTmpAgentList
            (
              wAgentCodeIn VARCHAR(14)
            );

        CREATE TABLE #sTmpGrpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14)
            );

        SET @pIsWin = ISNULL(@pIsWin, 'Y');
        SET @pPageSize = ISNULL(@pPageSize, 0);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        IF @pPageSize <= 0
            SET @pPageSize = 0;

	--獲取當前月份
        SET @sCurDateTime = dbo.fnUTC8Now();
        IF ISNULL(@pYearMth, '') = ''
            BEGIN
		--SET @sCurYearMth = CONVERT(VARCHAR(6), @sCurDateTime, 112);
                SET @sDefaultMainCompNo = 95;

                SELECT  @sDefaultMainCageCodeIn = wCageCodeIn
                FROM    dbo.mCage WITH ( NOLOCK )
                WHERE   wCompNo = @sDefaultMainCompNo
                        AND wCageCode = '001';

                SELECT  @sCurYearMth = CONCAT(sp.wYear, sp.wMonth)
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND @sCurDateTime BETWEEN sp.wStartDateTime
                                          AND     sp.wEndDateTime;
            END;
        ELSE
            BEGIN
                SET @sCurYearMth = @pYearMth;
            END;
	
        SET @sCurYear = LEFT(@sCurYearMth, 4);
        SET @sCurMonth = RIGHT(@sCurYearMth, 2)

	--獲取User跟進的戶口
	;
        WITH    cteAllTeamMembers
                  AS ( SELECT   RowID ,
                                wTeamRID ,
                                wUsrRID ,
                                wStatus ,
                                wYearMth
                       FROM     dbo.eTeamMembers AS etm WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wTeamRID ,
                                wUsrRID ,
                                wStatus ,
                                wYearMth
                       FROM     arch.vwTeamMembers AS vtm WITH ( NOLOCK )
                     )
            INSERT  INTO #sTmpAgentList
                    ( wAgentCodeIn
                    )
                    SELECT  maf.wAgentCodeIn
                    FROM    cteAllTeamMembers etm WITH ( NOLOCK )
                            INNER JOIN dbo.mAgentFollowDtl mafd WITH ( NOLOCK ) ON mafd.wUsrRid = etm.wUsrRID
                            INNER JOIN dbo.mAgentFollow maf WITH ( NOLOCK ) ON maf.wOrgRID = mafd.wAgentFollowRid
                            LEFT JOIN dbo.mAgent ma WITH ( NOLOCK ) ON ma.wAgentCodeIn = maf.wAgentCodeIn
                    WHERE   etm.wTeamRID = @pTeamRID
                            AND ( ( @pRole = 'MEMBER'
                                    AND etm.wUsrRID = @pUsrRid
                                  )
                                  OR ( @pRole = 'VP' OR @pRole = 'DIRECTOR' OR @pRole = 'MANAGER' OR @pRole = 'LEADER' )
                                )
                            AND etm.wStatus = 'A'
                            AND etm.wYearMth = ''
                            AND maf.wStatus = 'A'
                            AND maf.wYearMth = ''
                            AND mafd.wUsrRid = etm.wUsrRID
                            AND mafd.wStatus = 'A'
                            AND mafd.wYearMth = ''
                            AND ( @pLineGrp = ''
                                  OR ma.wLineGrp = @pLineGrp
                                  OR ma.wViewGrp = @pLineGrp
                                )
                    GROUP BY maf.wAgentCodeIn;

	--獲取戶口的所有下線
        INSERT  INTO #sTmpGrpLevelList
                ( wAgentCodeIn ,
                  wLvlAgentCodeIn
                )
                SELECT  mal.wAgentCodeIn ,
                        mal.wLvlAgentCodeIn
                FROM    dbo.mAgentLevel mal
                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
                WHERE   ISNULL(mal.wExpireYearMth, '') = '';
        WITH    cteData
                  AS ( SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(od.wMutiplyPercentage / 100
                                           * od.wRolling * cr.wFxRate), 0) AS wRollingHKD ,
                                ISNULL(SUM(od.wMutiplyPercentage / 100
                                           * od.wWinLoss * cr.wFxRate), 0) AS wWinLossHKD
                       FROM     opt.eOPTranDtlSection od WITH ( NOLOCK )
                                INNER JOIN dbo.fnGetCurrList_All('', 'HKD', '',
                                                              '') cr ON cr.wCurrCode = od.wSettleCurrCode
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = od.wAgentCodeIn
                       WHERE    od.wStatusOperate NOT IN ( '4', '9' )
                                AND SUBSTRING(od.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tl.wLvlAgentCodeIn ,
                                SUM(mabrd.wRollingAPlayHKD
                                    + mabrd.wRollingBPlayHKD
                                    + mabrd.wForeignTranHKD) AS wRollingHKD ,
                                SUM(mabrd.wWinLossAPlayHKD
                                    + mabrd.wWinLossBPlayHKD
                                    + mabrd.wWinLossForeignHKD) AS wWinLossHKD
                       FROM     dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    mabrd.wYearMth = @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                     ),
                cteAllData
                  AS ( SELECT   tal.wAgentCodeIn ,
                                ISNULL(SUM(ISNULL(d.wRollingHKD, 0)), 0) AS wRollingHKD ,
                                ISNULL(SUM(ISNULL(d.wWinLossHKD, 0)), 0) AS wWinLossHKD
                       FROM     #sTmpAgentList tal
                                LEFT JOIN cteData d ON d.wLvlAgentCodeIn = tal.wAgentCodeIn
                       GROUP BY tal.wAgentCodeIn
                     ),
                cteRollingRank
                  AS ( SELECT   ad.wAgentCodeIn ,
                                ROW_NUMBER() OVER ( ORDER BY ad.wRollingHKD DESC ) AS wRollingRank
                       FROM     cteAllData ad
                     ),
                cteWinLossRank
                  AS ( SELECT   ad.wAgentCodeIn ,
                                ROW_NUMBER() OVER ( ORDER BY CASE
                                                              WHEN @pIsWin = 'Y'
                                                              THEN ad.wWinLossHKD
                                                             END DESC, CASE
                                                              WHEN @pIsWin = 'N'
                                                              THEN ad.wWinLossHKD
                                                              END ) AS wWinLossRank
                       FROM     cteAllData ad
                     ),
                cteAgentBal
                  AS ( SELECT	 DISTINCT
                                mab.wAgentCodeIn
                       FROM     dbo.mAgentBal mab
                       WHERE    (mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)
                     ),
                cteRtnData
                  AS ( SELECT   ad.wAgentCodeIn ,
                                ma.wAgentCode_Display ,
                                ma.wAgentType ,
                                ma.wAgentCode_Old ,
                                ma.wCName ,
                                CASE WHEN mai.wAgentCodeIn IS NOT NULL
                                     THEN 'Y'
                                     ELSE 'N'
                                END AS wIsStar ,
                                CASE WHEN cab.wAgentCodeIn IS NOT NULL
                                     THEN 'Y'
                                     ELSE 'N'
                                END AS wIsShareHolder ,
                                SUM(ad.wRollingHKD) AS wTotalRollingHKD ,
                                SUM(ad.wWinLossHKD) AS wTotalWinLossHKD ,
                                rr.wRollingRank ,
                                wr.wWinLossRank
                       FROM     cteAllData ad
                                LEFT JOIN cteRollingRank rr ON rr.wAgentCodeIn = ad.wAgentCodeIn
                                LEFT JOIN cteWinLossRank wr ON wr.wAgentCodeIn = ad.wAgentCodeIn
                                LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ad.wAgentCodeIn
                                LEFT JOIN dbo.mAgentIdentity mai ON mai.wAgentCodeIn = ma.wAgentCodeIn
                                                              AND mai.wType = 'STAR'
                                LEFT JOIN cteAgentBal cab ON cab.wAgentCodeIn = ma.wAgentCodeIn
                       GROUP BY ad.wAgentCodeIn ,
                                ma.wAgentCode_Display ,
						  ma.wAgentType ,
                                ma.wAgentCode_Old ,
                                ma.wCName ,
                                mai.wAgentCodeIn ,
                                cab.wAgentCodeIn ,
                                rr.wRollingRank ,
                                wWinLossRank
                     ),
                cteCnt
                  AS ( SELECT   COUNT(rd.wAgentCodeIn) AS wRecordCount
                       FROM     cteRtnData rd
                     )
            SELECT  *
            FROM    cteRtnData cd ,
                    cteCnt cc
            ORDER BY IIF(@pDataType = 'Rolling', cd.wRollingRank, cd.wWinLossRank)
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

        IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
            DROP TABLE #sTmpAgentList;
        IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
            DROP TABLE #sTmpGrpLevelList;
    END;
GO
