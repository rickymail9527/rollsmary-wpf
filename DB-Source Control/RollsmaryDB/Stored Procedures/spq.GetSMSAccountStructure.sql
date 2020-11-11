SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSAccountStructure]
    (
      @pAgentCodeIn VARCHAR(14)
	
	/*
	   EXEC spq.GetSMSAccountStructure '1000010180'
	*/
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    SET NOCOUNT ON;

    --DECLARE @sRtn TABLE (
	   --wAgentCodeIn VARCHAR(14),
	   --wGroupCode	  VARCHAR(50),
	   --wGroupName	  NVARCHAR(20)
    --);
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    DECLARE
	   @sCurYearMth			VARCHAR(6),
	   @sCurDateTime			DATETIME2(7) = dbo.fnUTC8Now(),
	   @sIsCurrent				VARCHAR(1)   = 'Y',
	   @sCurDateTimeBefore90Days	DATE,
	   @sCurDateTimeBefore180Days	DATE;

    SET @sCurYearMth = dbo.fnGetNowPeriodYearMonth(10); -- int

    SET @sCurDateTimeBefore90Days = DATEADD(DAY, -90, @sCurDateTime);

    SET @sCurDateTimeBefore180Days = DATEADD(DAY, -180, @sCurDateTime);

    --PRINT @sCurDateTime;
    --PRINT @sCurDateTimeBefore90Days;
    --PRINT @sCurDateTimeBefore180Days;


	   --返回的table
	   CREATE TABLE #sRtnTable (
		  wGroupCode			VARCHAR(50),
		  wGroupName			NVARCHAR(20)
	   );

	   -- 跟進戶口(轉碼數)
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
		  wRollingHKD90Days	  NUMERIC(18, 4), --轉碼數, 90日
		  wMasterCasinoCreditAmt NUMERIC(18, 4)
	   );

	   --當前港幣的匯率
	   CREATE TABLE #sTmpCurrRate (
		  wCurrCode VARCHAR(3),
		  wFxRate   DECIMAL(18, 6)
	   );

	   --當前所有貨幣換成港幣的匯率
	   INSERT INTO #sTmpCurrRate (	wCurrCode,
							   wFxRate
						    )
	   SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

	   SELECT
		  mal.wAgentCodeIn,
		  mal.wLvlAgentCodeIn
	   INTO #sAgentLevelLst
	   FROM dbo.mAgentLevel mal WITH (NOLOCK)
	   INNER JOIN dbo.mAgent ma ON mal.wAgentCodeIn = ma.wAgentCodeIn
	   WHERE mal.wEffectYearMth <= @sCurYearMth
		    AND (   mal.wExpireYearMth IS NULL
				  OR mal.wExpireYearMth = ''
				  OR mal.wExpireYearMth >= @sCurYearMth
			   )
		    AND mal.wLvlAgentCodeIn = @pAgentCodeIn;


	   INSERT INTO #sTmpAgentListAmt (   wAgentCodeIn,
								  wRollingHKD,
								  wCreditAmt,
								  wCreditCapitalAmt,
								  wCreditAmtYellow,
								  wCreditAmtForeign,
								  wRollingRatio,
								  wLineGroup,
								  wIsOverdue,
								  wDayPassed,
								  wIsPlaceIn,
								  wIsCredit,
								  wIsContact,
								  wCapitalAmt,
								  wRollingHKD90Days,
								  wMasterCasinoCreditAmt
							   )
	   SELECT
		  sa.wAgentCodeIn,
		  0,
		  0,
		  0,
		  0,
		  0,
		  0,
		  '',
		  '',
		  0,
		  '',
		  '',
		  '',
		  0,
		  0,
		  0
	   FROM dbo.mAgent AS sa
	   WHERE sa.wAgentCodeIn = @pAgentCodeIn;
	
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
			 ect.wUpdDt,
			 ect.wMasterCasinoCreditAmt
		  FROM dbo.eCreditTran AS ect WITH (NOLOCK)
		  WHERE ect.wCreateDate < @sCurDateTime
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
			 vct.wUpdDt,
			 vct.wMasterCasinoCreditAmt
		  FROM arch.vwCreditTran AS vct WITH (NOLOCK)
		  WHERE vct.wCreateDate < @sCurDateTime
	   ),
		   cteAllCreditTran AS
	   (
		  SELECT
			 ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, ect.wCurrCode ORDER BY ect.wCreateDate DESC, ect.wUpdDt DESC) RN,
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
	   (
		  --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
		  SELECT
			 a.wAgentCodeIn,
			 wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
			 wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			 wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
		  FROM #sTmpAgentListAmt a
		  LEFT JOIN cteAllCreditTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
											    AND ct.RN = 1
		  LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
		  GROUP BY a.wAgentCodeIn
	   ),
		   cteCreditRtn AS
	   (
		  SELECT
			 pv.wAgentCodeIn,
			 pv.wType,
			 pv.wAmount
		  FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN(wCreditAmt, wCreditCapitalAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt, wMasterCasinoCreditAmt))pv
	   ),
		   cteAgentSum AS
	   (
		  SELECT
			 rt.wAgentCodeIn,
			 wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),					 --信貸額
			 wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END),		 --可簽額
			 wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),			 --營運額
			 wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END),		 --海外額	
			 wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END),					 --股本,
			 wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt' THEN rt.wAmount ELSE 0 END) --娛樂場額
		  FROM cteCreditRtn rt
		  GROUP BY rt.wAgentCodeIn
	   )
	   UPDATE sa
	   SET
		  sa.wCreditAmt = rt.wCreditAmt,					    --信貸額
		  sa.wCreditCapitalAmt = rt.wCreditCapitalAmt,		    --可簽額
		  sa.wCreditAmtYellow = rt.wCreditAmtYellow,		    --營運額
		  sa.wCreditAmtForeign = rt.wCreditAmtForeign,		    --海外額	
		  sa.wMasterCasinoCreditAmt = rt.wMasterCasinoCreditAmt, --娛樂場額
		  sa.wIsCredit = IIF(
						 rt.wCreditAmt > 0 OR rt.wCreditCapitalAmt > 0 OR rt.wMasterCasinoCreditAmt > 0 OR rt.wCapitalAmt > 0,
						 'Y',
						 'N'),
		  sa.wCapitalAmt = rt.wCapitalAmt
	   FROM #sTmpAgentListAmt sa
	   LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

        WITH    cteData
                  AS ( SELECT   tl.wLvlAgentCodeIn ,
                                ISNULL(SUM(otds.wMutiplyPercentage / 100
                                           * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
                                ISNULL(SUM(IIF(otds.wDate BETWEEN @sCurDateTimeBefore90Days AND @sCurDateTime, 
											   otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0)), 0) AS wRollingHKD90Days
                       FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
                                INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                                INNER JOIN #sAgentLevelLst tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
                       WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
						  AND otds.wDate BETWEEN @sCurDateTimeBefore180Days AND @sCurDateTime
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
                       FROM     dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
                                INNER JOIN #sAgentLevelLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                       WHERE    mabrd.wDate BETWEEN @sCurDateTimeBefore180Days AND @sCurDateTime
                       GROUP BY tl.wLvlAgentCodeIn
                     ),
                cteAgentData
                  AS ( SELECT   cd.wLvlAgentCodeIn ,
                                ISNULL(SUM(cd.wRollingHKD), 0) AS wRollingHKD,
								ISNULL(SUM(cd.wRollingHKD90Days), 0) AS wRollingHKD90Days
                       FROM     cteData cd
                       GROUP BY cd.wLvlAgentCodeIn
                     )
            UPDATE  tala
            SET     tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0) ,
                    tala.wRollingRatio = IIF(ISNULL(tala.wCreditAmt
                                                    + tala.wCreditCapitalAmt
                                                    + tala.wCapitalAmt
                                                    + tala.wMasterCasinoCreditAmt, 0) = 0, 0, ISNULL(ad.wRollingHKD,
                                                              0)
                    / ( tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCapitalAmt
                        + tala.wMasterCasinoCreditAmt )),
					tala.wRollingHKD90Days = ISNULL(ad.wRollingHKD90Days, 0)
            FROM    #sTmpAgentListAmt tala
                    LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn;

	/****************/
	/* Return value */
	/****************/
        INSERT  INTO #sRtnTable
                ( wGroupCode ,
                  wGroupName
		      )
                SELECT  
                        'Active_NoCredit' ,
                        N'有效無批-90日活躍'
                UNION ALL
                SELECT  
                        'Credit_Active' ,
                        N'有效有批-180日活躍'
                UNION ALL
                SELECT  
                        'Credit_InActive' ,
                        N'有效有批-180日不活躍'
                UNION ALL
                SELECT  
                        'Boss_Special_Credit_Active' ,
                        N'特批有批-180日活躍'
                UNION ALL
                SELECT
                        'Boss_Special_Credit_InActive' ,
                        N'特批有批-180日不活躍'
                UNION ALL
                SELECT  
                        'Boss_Special_NoCredit_Active' ,
                        N'特批無批-90日活躍'
                UNION ALL
                SELECT  
                        'Boss_Special_NoCredit_InActive' ,
                        N'特批無批-90日不活躍'
                UNION ALL
                SELECT  
                        'BlackList' ,
                        N'壞賬/停M'
                UNION ALL
                SELECT  
                        'Inactive' ,
                        N'不活躍-180日流失'
			 UNION ALL
                SELECT  
                        'Inactive90' ,
                        N'不活躍-90日流失'
                UNION ALL
                SELECT  
                        'Inactive_NoReturn' ,
                        N'不活躍-欠M'
                UNION ALL
                SELECT  
                        'NOGROUP' ,
                        N'NO GORUP';

	   WITH cteBossSpecial AS
	   (
		  SELECT mai.wAgentCodeIn FROM dbo.mAgentIdentity mai WHERE mai.wType = 'BOSS_SPECIAL'
	   ),
		   cteAgentSummaryCredit AS
	   (
		  SELECT
			 mac.wAgentCodeIn,
			 ISNULL(
					 SUM(mac.wRealOutstanding_CAP_OD + mac.wRealOutstanding_MTH_OD + mac.wRealOutstanding_MASTER_OD + mac.wRealOutstanding_CREDIT_OD + mac.wRealOutstanding_IOU_OD
						+ mac.wRealOutstanding_CIO_OD + mac.wOutstanding_CH_OD + mac.wRealOutstanding_Y_OD + mac.wRealOutstanding_F_OD + mac.wRealOutstanding_POKER_OD
					    ), 0
				  ) AS wTTLOutstanding_OD -- 總過期
		  FROM dbo.mAgentCredit mac
		  WHERE ((	@sIsCurrent = 'Y'
				   AND mac.wType = 'LIVE'
			    )
			    OR (   @sIsCurrent = 'N'
					 AND mac.wDate = FORMAT(@sCurDateTime, 'yyyy-MM-dd')
			    )
			   )
		  GROUP BY mac.wAgentCodeIn
	   ),
		   cteRtnDetail AS
	   (
		  SELECT
			 tala.wAgentCodeIn,
			 CASE
				 WHEN mae.wCreditBlackList = 'Y'
					 OR mae.wStopM = 'Y' THEN 'BlackList'
				 WHEN casc.wTTLOutstanding_OD > 0 THEN 'Inactive_NoReturn'
				 WHEN ISNULL(cbs.wAgentCodeIn, 'N') = 'Y'
					 AND tala.wRollingHKD > 0
					 AND (	 tala.wIsCredit = 'Y'
						    OR tala.wCapitalAmt > 0
						) THEN 'Boss_Special_Credit_Active'
				 WHEN ISNULL(cbs.wAgentCodeIn, 'N') = 'Y'
					 AND tala.wRollingHKD = 0
					 AND (	 tala.wIsCredit = 'Y'
						    OR tala.wCapitalAmt > 0
						) THEN 'Boss_Special_Credit_InActive'
				 WHEN ISNULL(cbs.wAgentCodeIn, 'N') = 'Y'
					 AND tala.wRollingHKD90Days > 0 THEN 'Boss_Special_NoCredit_Active'
				 WHEN ISNULL(cbs.wAgentCodeIn, 'N') = 'Y'
					 AND tala.wRollingHKD90Days = 0 THEN 'Boss_Special_NoCredit_InActive'
				 WHEN (	  tala.wIsCredit = 'Y'
						OR tala.wCapitalAmt > 0
					 )
					 AND tala.wRollingHKD > 0 THEN 'Credit_Active'
				 WHEN (	  tala.wIsCredit = 'Y'
						OR tala.wCapitalAmt > 0
					 ) THEN 'Credit_InActive'
				 WHEN tala.wRollingHKD90Days > 0 THEN 'Active_NoCredit'
				 WHEN tala.wRollingHKD = 0 THEN 'Inactive'
				 WHEN tala.wRollingHKD90Days = 0 THEN 'Inactive90'
				 ELSE 'NOGROUP'
			 END AS wGroupCode
		  FROM #sTmpAgentListAmt tala
		  INNER JOIN dbo.mAgentExt mae ON (mae.wAgentCodeIn = tala.wAgentCodeIn)
		  LEFT JOIN cteBossSpecial cbs ON (cbs.wAgentCodeIn = tala.wAgentCodeIn)
		  LEFT JOIN cteAgentSummaryCredit casc ON (casc.wAgentCodeIn = tala.wAgentCodeIn)
	   ),
		   cteRtnResult AS
	   (
		  SELECT
			 crd.wGroupCode,
			 COUNT(crd.wAgentCodeIn) AS wGroupAgentCnt,
			 STUFF((SELECT ',' + rd.wAgentCodeIn FROM cteRtnDetail rd WHERE crd.wGroupCode = rd.wGroupCode FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
		  FROM cteRtnDetail crd
		  GROUP BY crd.wGroupCode
	   )
	   SELECT
		  rd.wAgentCodeIn,
		  rd.wGroupCode,
		  srt.wGroupName
	   FROM cteRtnDetail AS rd
	   INNER JOIN #sRtnTable AS srt ON srt.wGroupCode = rd.wGroupCode;

        IF OBJECT_ID('tempdb..#sAgentLevelLst') IS NOT NULL
            DROP TABLE #sAgentLevelLst;

        IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
            DROP TABLE #sRtnTable;

        IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
            DROP TABLE #sTmpAgentListAmt;

        IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
            DROP TABLE #sTmpCurrRate;
END;

GO
