SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Manage_AccountStructure]
    (
      --EXEC [spq].[GetMD_AgentDataAnalysis_V2_Manage_AccountStructure] 10000000010060, 201510, '', 'LEADER', 10000000010039
	-- Add the parameters for the stored procedure here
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
		  @sCurMonthEndDateTime DATE ,
            @sCurMonthEndDate DATETIME2 ,
		  @sCurMonthStartDateTime DATETIME2 ,
            @sCurMonthStartDate DATE ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001' ,
            @sTeamList VARCHAR(1000) ,
            @sCurYearMthBeforeSixMth VARCHAR(6),
		  @sCurMonthStartDateBeforeSixMth DATE,
		  @sCurDateTimeBefore90Days DATE,
		  @sCurDateTimeBefore180Days DATE;

        SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	   SELECT
		   @sCurYearMth = wCurYearMth,
		   @sCurDateTime = wCurDateTime,
		   @sCurMonthStartDate = wCurMonthStartDate,
		   @sCurMonthStartDateTime = wCurMonthStartDateTime,
		   @sCurMonthEndDate = wCurMonthEndDate,
		   @sCurMonthEndDateTime = wCurMonthEndDateTime,
		   @sIsCurrent = wIsCurrent
	   FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

        SET @sCurYearMthBeforeSixMth = FORMAT(DATEADD(MONTH, -6,
                                                      DATEFROMPARTS(LEFT(@sCurYearMth,
                                                              4),
                                                              RIGHT(@sCurYearMth,
                                                              2), 1)),
                                              'yyyyMM');

	   SELECT  @sCurMonthStartDateBeforeSixMth = wCurMonthStartDate
        FROM    [dbo].[fnGetMD_MthPeriod](@sCurYearMthBeforeSixMth);

		SET @sCurDateTimeBefore90Days = DATEADD(DAY, -90, @sCurDateTime);

		SET @sCurDateTimeBefore180Days = DATEADD(DAY, -180, @sCurDateTime);

	    --返回的table
	    ;       	           
        CREATE TABLE #sMDAS_RtnTable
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
        CREATE TABLE #sMDAS_TmpAgentFollow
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
        CREATE TABLE #sMDAS_TmpAgentList
            (
              wUsrRiD BIGINT ,
              wRole VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wTeamRID BIGINT
            );
		CREATE CLUSTERED INDEX sMDAS_TmpAgentList_idx ON #sMDAS_TmpAgentList (wAgentCodeIn ASC)
		

	   -- 跟進戶口(轉碼數)
	   ;
        CREATE TABLE #sMDAS_TmpAgentListAmt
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
			  wRollingHKD90Days NUMERIC(18, 4), --轉碼數, 90日
			  wMasterCasinoCreditAmt NUMERIC(18, 4)
            );

		CREATE NONCLUSTERED INDEX sMDAS_TmpAgentListAmt_idx ON #sMDAS_TmpAgentListAmt (wAgentCodeIn ASC)
		INCLUDE ([wRollingHKD],[wIsCredit],[wCapitalAmt],[wRollingHKD90Days])

	--跟進戶口的下線
        CREATE TABLE #sMDAS_TmpGrpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wUsrRiD BIGINT ,
              wRole VARCHAR(30),
	       );

	--當前港幣的匯率
        CREATE TABLE #sMDAS_TmpCurrRate
            (
              wCurrCode VARCHAR(3) ,
              wFxRate DECIMAL(18, 6)
            );

	--當前所有貨幣換成港幣的匯率
        INSERT  INTO #sMDAS_TmpCurrRate
                ( wCurrCode ,
                  wFxRate
                )
                SELECT  wCurrCode ,
                        wFxRate
                FROM    dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

	--------------------------------------------------------------------------------------------------------------------------------------------

        INSERT  INTO #sMDAS_TmpAgentFollow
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

        INSERT  INTO #sMDAS_TmpAgentList
                ( wUsrRiD ,
                  wRole ,
                  wAgentCodeIn ,
                  wTeamRID
		      )
                SELECT  wUsrRiD ,
                        wRole ,
                        wAgentCodeIn ,
                        wTeamRID
                FROM    #sMDAS_TmpAgentFollow
                WHERE   wIsFollow = 'Y';

	--獲取戶口的所有下線
        INSERT  INTO #sMDAS_TmpGrpLevelList
                ( wAgentCodeIn ,
                  wLvlAgentCodeIn ,
                  wUsrRiD ,
                  wRole
		      )
                SELECT  wAgentCodeIn ,
                        wLvlAgentCodeIn ,
                        wUsrRiD ,
                        wRole
                FROM    #sMDAS_TmpAgentFollow;

        INSERT  INTO #sMDAS_TmpAgentListAmt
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
                  wCapitalAmt,
			   wRollingHKD90Days,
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
				    0,
				    0
                FROM    #sMDAS_TmpAgentList sa
                GROUP BY sa.wAgentCodeIn;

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
                                ect.wCapitalAmt,
						  ect.wUpdDt,
						  ect.wMasterCasinoCreditAmt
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
                                vct.wCapitalAmt,
						  vct.wUpdDt,
						  vct.wMasterCasinoCreditAmt
                       FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                       WHERE    vct.wCreateDate < @sCurMonthEndDate
                     ),
                cteAllCreditTran
                  AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY ect.wAgentCodeIn,
                                                    wCurrCode ORDER BY ect.wCreateDate DESC, ect.wUpdDt DESC ) RN ,
                                ect.RowID ,
                                ect.wAgentCodeIn ,
                                ect.wCreditAmt ,
                                ect.wCreditCapitalAmt ,
                                ect.wCreditAmtYellow ,
                                ect.wCreditAmtForeign ,
                                ect.wStatus ,
                                ect.wCurrCode ,
                                ect.wCapitalAmt,
						  ect.wMasterCasinoCreditAmt
                       FROM     cteAllCreditTranSource ect
                     ),
                cteAgentCredit
                  AS ( --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
                       SELECT   a.wAgentCodeIn ,
                                wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0)
                                                 * ISNULL(mcp.wFxRate, 1)) ,
                                wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt,
                                                              0)
                                                        * ISNULL(mcp.wFxRate,
                                                              1)) ,
                                wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow,
                                                              0)
                                                       * ISNULL(mcp.wFxRate, 1)) ,
                                wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign,
                                                              0)
                                                        * ISNULL(mcp.wFxRate,
                                                              1)) ,
                                wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0)
                                                  * ISNULL(mcp.wFxRate, 1)),
						  wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0)
                                                  * ISNULL(mcp.wFxRate, 1))
                       FROM     #sMDAS_TmpAgentListAmt a
                                LEFT JOIN cteAllCreditTran ct WITH ( NOLOCK ) ON a.wAgentCodeIn = ct.wAgentCodeIn
                                                              AND RN = 1
                                LEFT JOIN #sMDAS_TmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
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
                                                              [wCapitalAmt],
												  [wMasterCasinoCreditAmt] ) ) pv
                     ),
                cteAgentSum
                  AS ( SELECT   rt.wAgentCodeIn ,
                                wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt'
                                                      THEN rt.wAmount
                                                      ELSE 0
                                                 END) ,			--信貸額
                                wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt'
                                                             THEN rt.wAmount
                                                             ELSE 0
                                                        END) ,	--可簽額
                                wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow'
                                                            THEN rt.wAmount
                                                            ELSE 0
                                                       END) ,     --營運額
                                wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign'
                                                             THEN rt.wAmount
                                                             ELSE 0
                                                        END) ,	--海外額	
                                wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt'
                                                       THEN rt.wAmount
                                                       ELSE 0
                                                  END),	     --股本
						  wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt'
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
                    OR rt.wCapitalAmt > 0
                    OR rt.wMasterCasinoCreditAmt > 0, 'Y', 'N') ,
                    sa.wCapitalAmt = rt.wCapitalAmt,
				sa.wMasterCasinoCreditAmt = rt.wMasterCasinoCreditAmt
            FROM    #sMDAS_TmpAgentListAmt sa
                    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

        WITH    cteData
                  AS ( SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
                                ISNULL(SUM(IIF(otds.wDate BETWEEN @sCurDateTimeBefore90Days AND @sCurDateTime, 
											   otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0)), 0) AS wRollingHKD90Days
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sMDAS_TmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sMDAS_TmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
						  AND otds.wDate BETWEEN @sCurDateTimeBefore180Days AND @sCurDateTime
                                --AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) BETWEEN @sCurYearMthBeforeSixMth
                                --                              AND
                                --                              @sCurYearMth
                       GROUP BY tl.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
                                ISNULL(SUM(IIF(mabrd.wDate BETWEEN @sCurDateTimeBefore90Days AND @sCurDateTime, 
										   mabrd.wRollingAPlayHKD
                                           + mabrd.wRollingBPlayHKD
                                           + mabrd.wForeignTranHKD, 0)), 0) AS wRollingHKD90Days
                       --FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
                       --         INNER JOIN #sMDAS_TmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       --WHERE    mabrd.wYearMth BETWEEN @sCurYearMthBeforeSixMth
                       --                        AND     @sCurYearMth
				   FROM     dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                INNER JOIN #sMDAS_TmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    mabrd.wDate BETWEEN @sCurDateTimeBefore180Days AND @sCurDateTime
                       GROUP BY tl.wLvlAgentCodeIn
                     ),
                cteAgentData
                  AS ( SELECT   cd.wLvlAgentCodeIn ,
                                ISNULL(SUM(wRollingHKD), 0) AS wRollingHKD,
								ISNULL(SUM(wRollingHKD90Days), 0) AS wRollingHKD90Days
                       FROM     cteData cd
                       GROUP BY cd.wLvlAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0) ,
                    tala.wRollingRatio = IIF(ISNULL(wCreditAmt
                                                    + wCreditCapitalAmt
                                                    + wCapitalAmt
                                                    + wMasterCasinoCreditAmt, 0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                    / ( wCreditAmt + wCreditCapitalAmt + wCapitalAmt
                        + wMasterCasinoCreditAmt )),
					tala.wRollingHKD90Days = ISNULL(ad.wRollingHKD90Days, 0)
            FROM    #sMDAS_TmpAgentListAmt tala
                    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn;

	   /****************/
	   /* Return value */
	   /****************/	   
        WITH    cteOption
                  AS ( SELECT   'Active_NoCredit' AS wFirstGroupCode ,
                                N'有效無批-90日活躍' AS wFirstGroupName
                       UNION ALL
                       SELECT   'Credit_Active' AS wFirstGroupCode ,
                                N'有效有批-180日活躍' AS wFirstGroupName
                       UNION ALL
                       SELECT   'Credit_InActive' AS wFirstGroupCode ,
                                N'有效有批-180日不活躍' AS wFirstGroupName
                       UNION ALL
                       SELECT   'Boss_Special_Credit_Active' AS wFirstGroupCode ,
                                N'特批有批-180日活躍' AS wFirstGroupName
                       UNION ALL
                       SELECT   'Boss_Special_Credit_InActive' AS wFirstGroupCode ,
                                N'特批有批-180日不活躍' AS wFirstGroupName
                       UNION ALL
                       SELECT   'Boss_Special_NoCredit_Active' AS wFirstGroupCode ,
                                N'特批無批-90日活躍' AS wFirstGroupName
                       UNION ALL
                       SELECT   'Boss_Special_NoCredit_InActive' AS wFirstGroupCode ,
                                N'特批無批-90日不活躍' AS wFirstGroupName
                       UNION ALL
                       SELECT   'BlackList' AS wFirstGroupCode ,
                                N'壞賬/停M' AS wFirstGroupName
                       UNION ALL
                       SELECT   'Inactive' AS wFirstGroupCode ,
                                N'不活躍-180日流失' AS wFirstGroupName
                       UNION ALL
				   SELECT   'Inactive90' AS wFirstGroupCode ,
                                N'不活躍-90日流失' AS wFirstGroupName
                       UNION ALL
                       SELECT   'Inactive_NoReturn' AS wFirstGroupCode ,
                                N'不活躍-欠M' AS wFirstGroupName
                       UNION ALL
                       SELECT   'NOGROUP' AS wFirstGroupCode ,
                                N'NO GORUP' AS wFirstGroupName
                     )
            INSERT  INTO #sMDAS_RtnTable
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
                    SELECT DISTINCT
                            'AccountMainStructure' ,
                            co.wFirstGroupCode ,
                            co.wFirstGroupName ,
                            tal.wUsrRiD ,
                            mu.wCName ,
                            0 ,
                            0 ,
                            0 ,
                            0
                    FROM    #sMDAS_TmpAgentList tal
                            LEFT JOIN dbo.mUsr mu ON mu.RowID = tal.wUsrRiD
                            INNER JOIN cteOption co ON 1 = 1;

		SELECT   mac.wAgentCodeIn ,
                ISNULL(SUM(wRealOutstanding_CAP_OD
                            + wRealOutstanding_MTH_OD
                            + wRealOutstanding_MASTER_OD
                            + wRealOutstanding_CREDIT_OD
                            + wRealOutstanding_IOU_OD
                            + wRealOutstanding_CIO_OD
                            + wOutstanding_CH_OD
                            + wRealOutstanding_Y_OD
                            + wRealOutstanding_F_OD), 0) AS wTTLOutstanding_OD　-- 總過期
		INTO #sAgentCredit
        FROM     dbo.mAgentCredit mac
		INNER JOIN #sMDAS_TmpAgentList tal ON ( tal.wAgentCodeIn = mac.wAgentCodeIn )
        WHERE    ( ( @sIsCurrent = 'Y'
                    AND mac.wType = 'LIVE'
                    )
                    OR ( @sIsCurrent = 'N'
                        AND mac.wDate = FORMAT(@sCurDateTime,
                                                'yyyy-MM-dd')
                        )
                )
        GROUP BY mac.wAgentCodeIn

        ;WITH    cteBossSpecial
                  AS ( SELECT   mai.wAgentCodeIn
                       FROM     dbo.mAgentIdentity mai
                       WHERE    mai.wType = 'BOSS_SPECIAL'
                     ),
                 cteRtnDetail
                  AS ( SELECT   tal.wUsrRiD AS wSecondGroupCode ,
                                tala.wAgentCodeIn ,
                                CASE WHEN mae.wCreditBlackList = 'Y'
                                          OR mae.wStopM = 'Y' THEN 'BlackList'
                                     WHEN casc.wTTLOutstanding_OD > 0
                                     THEN 'Inactive_NoReturn'
                                     WHEN ISNULL(cbs.wAgentCodeIn, 'N') = 'Y'
                                          AND tala.wRollingHKD > 0
                                          AND ( tala.wIsCredit = 'Y'
                                                OR tala.wCapitalAmt > 0
                                              )
                                     THEN 'Boss_Special_Credit_Active'
                                     WHEN ISNULL(cbs.wAgentCodeIn, 'N') = 'Y'
                                          AND tala.wRollingHKD = 0
                                          AND ( tala.wIsCredit = 'Y'
                                                OR tala.wCapitalAmt > 0
                                              )
                                     THEN 'Boss_Special_Credit_InActive'
                                     WHEN ISNULL(cbs.wAgentCodeIn, 'N') = 'Y'
                                          AND tala.wRollingHKD90Days > 0
                                     THEN 'Boss_Special_NoCredit_Active'
                                     WHEN ISNULL(cbs.wAgentCodeIn, 'N') = 'Y'
								    AND tala.wRollingHKD90Days = 0
                                     THEN 'Boss_Special_NoCredit_InActive'
                                     WHEN ( tala.wIsCredit = 'Y'
                                            OR tala.wCapitalAmt > 0
                                          )
                                          AND tala.wRollingHKD > 0
                                     THEN 'Credit_Active'
                                     WHEN ( tala.wIsCredit = 'Y'
                                            OR tala.wCapitalAmt > 0
                                          ) THEN 'Credit_InActive'
                                     WHEN tala.wRollingHKD90Days > 0
                                     THEN 'Active_NoCredit'
							  WHEN tala.wRollingHKD = 0 THEN 'Inactive'
                                     WHEN tala.wRollingHKD90Days = 0 THEN 'Inactive90'
                                     ELSE 'NOGROUP'
                                END AS wFirstGroupCode
                       FROM     #sMDAS_TmpAgentListAmt tala
                                INNER JOIN #sMDAS_TmpAgentList tal ON ( tal.wAgentCodeIn = tala.wAgentCodeIn )
                                INNER JOIN dbo.mAgentExt mae ON ( mae.wAgentCodeIn = tala.wAgentCodeIn )
                                LEFT JOIN cteBossSpecial cbs ON ( cbs.wAgentCodeIn = tala.wAgentCodeIn )
                                LEFT JOIN #sAgentCredit casc ON ( casc.wAgentCodeIn = tala.wAgentCodeIn )
                     ),
                cteRtnResult
                  AS ( SELECT   crd.wFirstGroupCode ,
                                crd.wSecondGroupCode ,
                                COUNT(crd.wAgentCodeIn) AS wGroupAgentCnt
                       FROM     cteRtnDetail crd
                       GROUP BY crd.wFirstGroupCode ,
                                crd.wSecondGroupCode
                     )
            UPDATE  tbl
            SET     tbl.wGroupAgentCnt = rst.wGroupAgentCnt
            FROM    #sMDAS_RtnTable tbl
                    INNER JOIN cteRtnResult rst ON ( tbl.wFirstGroupCode = rst.wFirstGroupCode
                                                     AND tbl.wSecondGroupCode = rst.wSecondGroupCode
                                                   );	    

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
        FROM    #sMDAS_RtnTable;

        IF OBJECT_ID('tempdb..#sMDAS_TmpAgentList') IS NOT NULL
            DROP TABLE #sMDAS_TmpAgentList;
        IF OBJECT_ID('tempdb..#sMDAS_TmpGrpLevelList') IS NOT NULL
            DROP TABLE #sMDAS_TmpGrpLevelList;
        IF OBJECT_ID('tempdb..#sMDAS_RtnTable') IS NOT NULL
            DROP TABLE #sMDAS_RtnTable;
        IF OBJECT_ID('tempdb..#sMDAS_TmpAgentListAmt') IS NOT NULL
            DROP TABLE #sMDAS_TmpAgentListAmt;
        IF OBJECT_ID('tempdb..#sMDAS_TmpCurrRate') IS NOT NULL
            DROP TABLE #sMDAS_TmpCurrRate;
        IF OBJECT_ID('tempdb..#sMDAS_TmpAgentFollow') IS NOT NULL
            DROP TABLE #sMDAS_TmpAgentFollow;
		IF OBJECT_ID('tempdb..#sAgentCredit') IS NOT NULL
			DROP TABLE #sAgentCredit
    END;




GO
