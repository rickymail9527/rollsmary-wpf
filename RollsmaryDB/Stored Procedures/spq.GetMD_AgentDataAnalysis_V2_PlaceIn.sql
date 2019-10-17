SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_PlaceIn]
    (
      --EXEC [spq].[GetMD_AgentDataAnalysis_V2_PlaceIn] 10000000010060, 201510, '', 'LEADER', 10000000010039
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

		DECLARE @sCurYearMth VARCHAR(6),
				@sCurDateTime DATETIME2(7),
				@sCurMonthStartDate DATE,
				@sCurMonthEndDate DATE,
				@sCurMonthStartDateTime DATETIME2,
				@sCurMonthEndDateTime DATETIME2,
				@sIsCurrent VARCHAR(1) = 'Y',
				@sTeamList VARCHAR(1000),
				@sDefaultMainCompNo INT = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
				@sDefaultMainCageCodeIn VARCHAR(14) = '9500000001',
				@sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheCustWinLossTran VARCHAR(1);

        SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

	   --獲取當前月份	
	   --本月的開始時間和結束時間
	    ;
        SELECT  @sCurYearMth = wCurYearMth ,
                @sCurDateTime = wCurDateTime ,
                @sCurMonthStartDate = wCurMonthStartDate ,
                @sCurMonthEndDate = wCurMonthEndDate ,
				@sCurMonthStartDateTime = wCurMonthStartDateTime ,
                @sCurMonthEndDateTime = wCurMonthEndDateTime ,
                @sIsCurrent = wIsCurrent
        FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth)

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

	   -- 跟進戶口(轉碼數)
	   ;
	   CREATE TABLE #sTmpAgentListAmt (
		  wAgentCodeIn		  VARCHAR(14),
		  wRollingHKD		  NUMERIC(18, 4), --轉碼數，包括下線
		  wCreditAmt			  NUMERIC(18, 4), --批額戶口
		  wCreditCapitalAmt	  NUMERIC(18, 4), --U可簽額
		  wCreditAmtYellow	  NUMERIC(18, 4), --營運
		  wCreditAmtForeign	  NUMERIC(18, 4), --海外
		  wRollingRatio		  NUMERIC(18, 4), --轉碼倍數
		  wLineGroup			  NVARCHAR(10),   --線組
		  wIsOverdue			  VARCHAR(1),	   --是否過期
		  wDayPassed			  INT,		   --過期天數
		  wIsPlaceIn			  VARCHAR(1),	   --Y表示已入場，N表示未入場
		  wIsCredit			  VARCHAR(1),	   --Y表示批額戶口，N表示不是批額戶口
		  wIsContact			  VARCHAR(1),	   --Y表示已經接觸,N表示沒接觸過
		  wCapitalAmt		  NUMERIC(18, 4),
		  wMasterCasinoCreditAmt NUMERIC(18, 4)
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
                  wCapitalAmt,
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
                        0,
				    0
                FROM    #sTmpAgentList sa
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
                       WHERE    ect.wCreateDate < CAST(@sCurMonthEndDateTime AS DATE)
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
                       WHERE    vct.wCreateDate < CAST(@sCurMonthEndDateTime AS DATE)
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
                       FROM     #sTmpAgentListAmt a
                                LEFT JOIN cteAllCreditTran ct WITH ( NOLOCK ) ON a.wAgentCodeIn = ct.wAgentCodeIn
                                                              AND RN = 1
                                LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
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
                                                  END)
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
            FROM    #sTmpAgentListAmt sa
                    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

	   --判斷Agent是否入場
	   ;
        WITH    cteHaveRollTranAgent
                  AS ( SELECT   tgll.wLvlAgentCodeIn
                       FROM     dbo.eRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tgll.wLvlAgentCodeIn
                       UNION ALL
                       SELECT   tgll.wLvlAgentCodeIn
                       FROM     arch.vwRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       GROUP BY tgll.wLvlAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wIsPlaceIn = IIF(hrta.wLvlAgentCodeIn IS NULL, 'N', 'Y')
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteHaveRollTranAgent hrta ON hrta.wLvlAgentCodeIn = tala.wAgentCodeIn;

	   /****************/
	   /* Return value */
	   /****************/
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
                SELECT  'PlaceIn' ,
                        'CurYearMthPlaceIn' ,
                        'CurYearMthPlaceIn_NoPlaceIn' ,
                        N'未入場' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'CurYearMthPlaceIn' ,
                        'CurYearMthPlaceIn_YesPlaceIn' ,
                        N'已入場' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'CreditPlaceIn' ,
                        'CreditPlaceIn_NoPlaceIn' ,
                        N'未入場' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'CreditPlaceIn' ,
                        'CreditPlaceIn_YesPlaceIn' ,
                        N'已入場' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'CashAndMarkerPlaceIn' ,
                        'CashAndMarkerPlaceIn_Cash' ,
                        N'現金' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'CashAndMarkerPlaceIn' ,
                        'CashAndMarkerPlaceIn_Marker' ,
                        N'批額' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'TripType' ,
                        'TripType_Walkin' ,
                        N'Walkin' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'TripType' ,
                        'TripType_Booking' ,
                        N'预约' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'PlaceInGift' ,
                        'PlaceInGift_NoGift' ,
                        N'未禮遇' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'PlaceInGift' ,
                        'PlaceInGift_YesGift' ,
                        N'已禮遇' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'PlaceInRecord' ,
                        'PlaceInRecord_Flow' ,
                        N'流失' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'PlaceInRecord' ,
                        'PlaceInRecord_MoreSixtyOne_LessNinety' ,
                        N'61-90天前' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'PlaceInRecord' ,
                        'PlaceInRecord_MoreThirtyOne_LessSixty' ,
                        N'31-60天前' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        ''
                UNION ALL
                SELECT  'PlaceIn' ,
                        'PlaceInRecord' ,
                        'PlaceInRecord_CurMth' ,
                        N'本月' ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        '' ,
                        '';

	   --入場-->本月入場     (跟進戶口本月已入場(帳房轉碼卡)及未入場獨立戶口%)
	   --UNION ALL
	   --入場-->批額入場      (跟進戶口有批額本月已入場及未入場獨立戶口%)
	   --UNION ALL
	   --入場-->現金及借貸入場       (跟進戶口已入場有批額及無批額戶口獨立戶口%)
	   ;
        WITH    cteData
                  AS ( SELECT   IIF(tala.wIsPlaceIn = 'N', 'CurYearMthPlaceIn_NoPlaceIn', N'CurYearMthPlaceIn_YesPlaceIn') AS wGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
                       UNION ALL
                       SELECT   IIF(tala.wIsPlaceIn = 'N', 'CreditPlaceIn_NoPlaceIn', N'CreditPlaceIn_YesPlaceIn') AS wGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
                       WHERE    tala.wIsCredit = 'Y'
                       UNION ALL
                       SELECT   IIF(tala.wIsCredit = 'N', 'CashAndMarkerPlaceIn_Cash', N'CashAndMarkerPlaceIn_Marker') AS wGroupCode ,
                                tala.wAgentCodeIn
                       FROM     #sTmpAgentListAmt tala
                       WHERE    tala.wIsPlaceIn = 'Y'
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
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( rt.wGroupCode = cr.wGroupCode );

	   --入場-->類別       (跟進戶口已入場[WALKIN] 及 [預約] 次數入場%      已經有trip的接觸是預約，在接觸的時候新增的trip是WALKIN)
	   ;
        WITH    cteAllTripDtl
                  AS ( SELECT   RowID ,
                                wTripRid ,
                                wTableRid ,
                                wTableName ,
                                wStatus
                       FROM     dbo.eTripDtl AS etd WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wTripRid ,
                                wTableRid ,
                                wTableName ,
                                wStatus
                       FROM     arch.vwTripDtl AS vtd WITH ( NOLOCK )
                     ),
                cteAllTrip
                  AS ( SELECT   RowID ,
                                wType ,
                                wStatus
                       FROM     dbo.eTrip AS etd WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wType ,
                                wStatus
                       FROM     arch.vwTrip AS vtd WITH ( NOLOCK )
                     ),
                cteRollTranAgent
                  AS ( SELECT   tgll.wAgentCodeIn ,
                                tgll.wLvlAgentCodeIn ,
                                rt.RowID ,
                                rt.wTranNo
                       FROM     dbo.eRollTran rt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
                       WHERE    SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                       UNION ALL
                       SELECT   tgll.wAgentCodeIn ,
                                tgll.wLvlAgentCodeIn ,
                                vrt.RowID ,
                                vrt.wTranNo
                       FROM     arch.vwRollTran vrt WITH ( NOLOCK )
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = vrt.wAgentCodeIn
                       WHERE    SUBSTRING(vrt.wPeriodCodeIn, 4, 6) = @sCurYearMth
                     ),
                cteWinLossTran
                  AS ( SELECT   cwlt.wRollTranNo ,
                                cwlt.RowID
                       FROM     dbo.eCustWinLossTran cwlt WITH ( NOLOCK )
                       UNION ALL
                       SELECT   vcwlt.wRollTranNo ,
                                vcwlt.RowID
                       FROM     arch.vwCustWinLossTran vcwlt WITH ( NOLOCK )
                     ),
                cteTripAgentCnt
                  AS ( SELECT   DISTINCT
                                IIF(t.wType = 'WALKIN', 'TripType_Walkin', 'TripType_Booking') AS wGroupCode ,
                                rta.wLvlAgentCodeIn
                       FROM     cteAllTrip t WITH ( NOLOCK )
                                INNER JOIN cteAllTripDtl td WITH ( NOLOCK ) ON td.wTripRid = t.RowID
                                INNER JOIN cteWinLossTran wlt ON wlt.RowID = td.wTableRid
                                INNER JOIN cteRollTranAgent rta ON rta.wTranNo = wlt.wRollTranNo
                       WHERE    t.wStatus = 'A'
                                AND td.wTableName = 'eCustWinLossTran'
                                AND td.wStatus = 'A'
                     ),
                cteResult
                  AS ( SELECT   ctac.wGroupCode ,
                                COUNT(ctac.wLvlAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + cctac.wLvlAgentCodeIn
                                        FROM    cteTripAgentCnt cctac
                                        WHERE   cctac.wGroupCode = ctac.wGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList
                       FROM     cteTripAgentCnt ctac
                       GROUP BY ctac.wGroupCode
                     )
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( rt.wGroupCode = cr.wGroupCode );

	   --入場-->入場禮遇     (跟進戶口已入場有CRM禮遇及無禮遇的獨立戶口%)
	   ;
        WITH    cteCRMGift
                  AS ( SELECT   tala.wAgentCodeIn ,
                                SUM(gf.wAmount * tcr.wFxRate) AS wRollingHKD
                       FROM     #sTmpAgentListAmt tala
                                INNER JOIN #sTmpGrpLevelList tgll ON tgll.wLvlAgentCodeIn = tala.wAgentCodeIn
                                INNER JOIN CRM.dbo.eGift gf WITH ( NOLOCK ) ON gf.wReqAgentCodeIn = tgll.wAgentCodeIn
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = gf.wCurrCode
                       WHERE    CONVERT(VARCHAR(6), CAST(gf.wDate AS DATETIME2), 112) = @sCurYearMth
                                AND tala.wIsPlaceIn = 'Y'
                       GROUP BY tala.wAgentCodeIn
                     ),
                cteData
                  AS ( SELECT   IIF(cg.wAgentCodeIn IS NULL, 'PlaceInGift_NoGift', N'PlaceInGift_YesGift') AS wGroupCode ,
                                tala.wAgentCodeIn ,
                                ISNULL(cg.wRollingHKD, 0) AS wGroupOtherCnt
                       FROM     #sTmpAgentListAmt tala
                                LEFT JOIN cteCRMGift cg ON cg.wAgentCodeIn = tala.wAgentCodeIn
                       WHERE    tala.wIsPlaceIn = 'Y'
                     ),
                cteResult
                  AS ( SELECT   cd.wGroupCode ,
                                COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt ,
                                STUFF(( SELECT  ',' + ccd.wAgentCodeIn
                                        FROM    cteData ccd
                                        WHERE   ccd.wGroupCode = cd.wGroupCode
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wGroupAgentList ,
                                SUM(wGroupOtherCnt) AS wGroupOtherCnt
                       FROM     cteData cd
                       GROUP BY cd.wGroupCode
                     )
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupOtherCnt = rt.wGroupOtherCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( rt.wGroupCode = cr.wGroupCode );

	   --入場-->入場記錄      (跟進戶口[本月有入場] / [31-60天前有入場] / [61-90天前有入場] / [流失(90天以上無入場)] 獨立戶口%)

        --DECLARE @sUseArch VARCHAR(1);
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
                     ),
                cteData
                  AS ( SELECT DISTINCT
                                CASE WHEN rta.wLvlAgentCodeIn IS NULL
                                     THEN 'PlaceInRecord_Flow'
                                     WHEN rta.wInDateTime >= DATEADD(DAY, -61,
                                                              @sCurDateTime)
                                     THEN 'PlaceInRecord_MoreSixtyOne_LessNinety'
                                     WHEN rta.wInDateTime >= DATEADD(DAY, -31,
                                                              @sCurDateTime)
                                          AND rta.wInDateTime < DATEADD(DAY,
                                                              -61,
                                                              @sCurDateTime)
                                     THEN 'PlaceInRecord_MoreThirtyOne_LessSixty'
                                     WHEN rta.wInDateTime <= DATEADD(DAY, -30,
                                                              @sCurDateTime)
                                     THEN 'PlaceInRecord_CurMth'
                                END AS wGroupCode ,
                                tal.wAgentCodeIn
                       FROM     #sTmpAgentList tal
                                LEFT JOIN cteRollTranAgent rta ON rta.wLvlAgentCodeIn = tal.wAgentCodeIn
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
            UPDATE  rt
            SET     rt.wGroupAgentCnt = cr.wGroupAgentCnt ,
                    rt.wGroupOtherCnt = rt.wGroupOtherCnt ,
                    rt.wGroupAgentList = cr.wGroupAgentList
            FROM    #sRtnTable rt
                    INNER JOIN cteResult cr ON ( rt.wGroupCode = cr.wGroupCode );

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
        IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
            DROP TABLE #sTmpCurrRate;
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;
    END;

GO
