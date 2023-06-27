SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRptAccountingShareholderProfitAndLoss] ( 
/*
		股東盈虧報表 (OP#15916)
		EXEC spq.GetRptAccountingShareholderProfitAndLoss '2015-10-09'	
		
		2020-02-21 OP#36884股東業績不計算澳洲場館負轉碼數(股東盈虧報表中的轉碼倍數，不計算澳洲場館負轉碼數)
		2020-03-11_17:10:10 OP#36884修改,澳洲場館, wAgentCodeIn參考原本的cteRolling 
	*/ @pDate AS DATETIME )
AS
    BEGIN
        SET NOCOUNT ON;
   
		-- For dbml
        /*
		DECLARE @rtn TABLE
            (
              wAgentCode NVARCHAR(20) NOT NULL ,			  
              wAgentCName NVARCHAR(60) NOT NULL ,
			  wAgentEName NVARCHAR(80) NOT NULL ,
              wAgentCode_Old NVARCHAR(40) NULL ,
              wAgentCode_Display NVARCHAR(60) NULL ,
			  wRptSection VARCHAR(30) NOT NULL,
			  wAgentCodeIn VARCHAR(14) NOT NULL ,              
			  wCapitalAmt NUMERIC(18, 4) NOT NULL DEFAULT 0 ,
              wAgentShareMultiple NUMERIC(18, 4) NOT NULL DEFAULT 0 ,
              wDividendsAmt NUMERIC(18, 4) NOT NULL DEFAULT 0 ,
              wAgentRollingMultiple NUMERIC(18, 4) NOT NULL DEFAULT 0 ,
              wOrgDividendsRate NUMERIC(14, 6) NOT NULL DEFAULT 0 ,
              wDividendsRate NUMERIC(14, 6) NOT NULL DEFAULT 0 ,
              wExtraBonusRate NUMERIC(14, 6) NOT  NULL DEFAULT 0 ,
              wRealDividendsRate NUMERIC(14, 6) NOT NULL DEFAULT 0 ,
              wDividends NUMERIC(18, 4) NOT NULL DEFAULT 0 ,
			  wExtraBonus NUMERIC(18, 4) NOT NULL DEFAULT 0 ,
			  wIOUPenality NUMERIC(18, 4) NOT NULL DEFAULT 0,
			  wNetBalance NUMERIC(18, 4) NOT NULL DEFAULT 0,
			  wNetCommDiff NUMERIC(18, 4) NOT NULL DEFAULT 0,
			  wProfitAndLossAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
			  wDeductAmt NUMERIC(18, 4) NOT NULL DEFAULT 0
            ); 
        SELECT  *
        FROM    @rtn;
        RETURN;
		*/

        DECLARE @sCapitalAmt NUMERIC(18, 6)= 5000000;        
        DECLARE @sDate AS DATE = CONVERT(DATE, @pDate);
        DECLARE @sYearMth VARCHAR(6);
        DECLARE @sStartDate AS DATETIME2(7);
        DECLARE @sEndDate AS DATETIME2(7);
        DECLARE @sDefaultMainCompNo INT;
        DECLARE @sDefaultMainCageCodeIn VARCHAR(14);  
        DECLARE @sLocationGrp NVARCHAR(15) = 'mac01';
        DECLARE @sRollingDividends NUMERIC(18, 6)= 0;        

        CREATE TABLE #sTmpList
            (
              wAgentCode NVARCHAR(20) NOT NULL ,
              wAgentCName NVARCHAR(60) NOT NULL ,
              wAgentEName NVARCHAR(80) NOT NULL ,
              wAgentCode_Old NVARCHAR(40) NULL ,
              wAgentCode_Display NVARCHAR(60) NULL ,
              wRptSection VARCHAR(30) NOT NULL ,
              wAgentCodeIn VARCHAR(14) NOT NULL ,
              wCapitalAmt NUMERIC(18, 4) NOT NULL ,
              wAgentShareMultiple NUMERIC(18, 4) NOT NULL ,
              wDividendsAmt NUMERIC(18, 4) NOT NULL ,
              wAgentRollingMultiple NUMERIC(18, 4) NOT NULL ,
              wOrgDividendsRate NUMERIC(14, 6) NOT NULL ,
              wDividendsRate NUMERIC(14, 6) NOT NULL ,
              wExtraBonusRate NUMERIC(14, 6) NOT  NULL ,
              wRealDividendsRate NUMERIC(14, 6) NOT NULL ,
              wDividends NUMERIC(18, 4) NOT NULL ,
              wExtraBonus NUMERIC(18, 4) NOT NULL ,
              wIOUPenality NUMERIC(18, 4) NOT NULL ,
              wNetBalance NUMERIC(18, 4) NOT NULL ,
              wNetCommDiff NUMERIC(18, 4) NOT NULL ,
              wProfitAndLossAmt NUMERIC(18, 4) NOT NULL ,
              wDeductAmt NUMERIC(18, 4) NOT NULL
            ); 

		--澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		CREATE TABLE #sAustCompList_Cal(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);

		---取得開數 Agent wRatio =0, 有B數單爲偷食
		CREATE TABLE #TelebetTranAPlayBEX_Cal
		(
			AdmissionID BIGINT
		)

		--澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		INSERT INTO #sAustCompList_Cal(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';
	
	
		INSERT INTO #TelebetTranAPlayBEX_Cal(AdmissionID )
						SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
						FROM SUNERP.dbo.TelebetTran tt
						INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
						INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
						INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
						WHERE ebpta.wRatio = 0;


        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp);


        SELECT  @sDefaultMainCageCodeIn = wCageCodeIn
        FROM    mCage
        WHERE   wCompNo = @sDefaultMainCompNo
                AND wCageCode = '001';

	
        SELECT  @sYearMth = wYear + wMonth ,
                @sStartDate = wStartDate ,
                @sEndDate = wEndDate
        FROM    dbo.mSettlePeriod
        WHERE   wCompNo = @sDefaultMainCompNo
                AND wCageCodeIn = @sDefaultMainCageCodeIn
                AND wStartDate <= @sDate
                AND wEndDate >= @sDate;
	
		
        WITH    cteAllCapitalTran
                  AS ( SELECT   ( CASE WHEN mag.wGroupID IS NOT NULL THEN mag.wGroupID
                                       ELSE wAgentCodeIn
                                  END ) AS wAgentCodeIn ,
                                wCompNo ,
                                wCageCodeIn ,
                                wCounter ,
                                ect.wType ,
                                wCurrCode ,
                                wTranType ,
                                wAmount
                       FROM     dbo.eCapitalTran AS ect WITH ( NOLOCK )
                                LEFT JOIN dbo.mAccountingGroup mag WITH ( NOLOCK ) ON mag.wForeignID = ect.wAgentCodeIn
                                                                                      AND mag.wType = 'SHAREHOLDER_PROFIT_AND_LOSS'
                                                                                      AND mag.wStatus = 'A'
                                                                                      AND mag.wEffectYearMth <= FORMAT(@sStartDate, 'yyyyMM')
                                                                                      AND ( ISNULL(mag.wExpiryYearMth, '') = ''
                                                                                            OR mag.wExpiryYearMth >= @pDate
                                                                                          )
                       WHERE    ( ect.wDate < @sStartDate
                                  OR ( ect.wDate >= @sStartDate
                                       AND ect.wDate <= @pDate
                                       AND ect.wType = 'S'
                                       AND ect.wTranType = 'CR'
                                     )
                                )
                       UNION ALL
                       SELECT   ( CASE WHEN mag.wGroupID IS NOT NULL THEN mag.wGroupID
                                       ELSE wAgentCodeIn
                                  END ) AS wAgentCodeIn ,
                                wCompNo ,
                                wCageCodeIn ,
                                wCounter ,
                                vct.wType ,
                                wCurrCode ,
                                wTranType ,
                                wAmount
                       FROM     arch.vwCapitalTran AS vct WITH ( NOLOCK )
                                LEFT JOIN dbo.mAccountingGroup mag WITH ( NOLOCK ) ON mag.wForeignID = vct.wAgentCodeIn
                                                                                      AND mag.wType = 'SHAREHOLDER_PROFIT_AND_LOSS'
                                                                                      AND mag.wStatus = 'A'
                                                                                      AND mag.wEffectYearMth <= FORMAT(@sStartDate, 'yyyyMM')
                                                                                      AND ( ISNULL(mag.wExpiryYearMth, '') = ''
                                                                                            OR mag.wExpiryYearMth >= @pDate
                                                                                          )
                       WHERE    ( vct.wDate < @sStartDate
                                  OR ( vct.wDate >= @sStartDate
                                       AND vct.wDate <= @pDate
                                       AND vct.wType = 'S'
                                       AND vct.wTranType = 'CR'
                                     )
                                )
                     ),
                cteCapital
                  AS ( SELECT   cap.wAgentCodeIn ,
                                cap.wCompNo ,
                                cap.wCurrCode ,
                                wCapitalAmt = SUM(CASE WHEN ( cap.wType = 'S' ) THEN CASE WHEN cap.wTranType = 'CS' THEN 1
                                                                                          ELSE -1
                                                                                     END * cap.wAmount
                                                       ELSE 0
                                                  END)
                       FROM     cteAllCapitalTran cap
                                LEFT JOIN dbo.mAgent ma WITH ( NOLOCK ) ON ma.wAgentCodeIn = cap.wAgentCodeIn
                                LEFT JOIN dbo.mCompanyLineGrp mclg WITH ( NOLOCK ) ON ma.wLineGrp = mclg.wLineGrp
                                                                                      AND cap.wCompNo = mclg.wCompNo
                                                                                      AND cap.wCageCodeIn = mclg.wCageCodeIn
                                                                                      AND mclg.wExpireYearMth = ''
                                                                                      AND mclg.wHaveCounter = 1
                       GROUP BY cap.wAgentCodeIn ,
                                cap.wCompNo ,
                                cap.wCurrCode
                     )
            SELECT  wRptSection = CAST('DTL' AS VARCHAR(30)) ,
                    wAgentCodeIn ,
					-- 股份
                    wCapitalAmt = SUM(c.wCapitalAmt * ISNULL(cp.wFxRate, 0)) ,
					-- 股數 ( @每手股)
                    wAgentShareMultiple = CAST(0 AS NUMERIC(18, 6)) ,
					--分紅金額
                    wDividendsAmt = CAST(0 AS NUMERIC(18, 6)) ,
					--轉碼倍數
                    wAgentRollingMultiple = CAST(0 AS NUMERIC(18, 6)) ,
                    wOrgDividendsRate = CAST(0 AS NUMERIC(18, 6)) ,
                    wDividendsRate = CAST(0 AS NUMERIC(18, 6)) ,
                    wExtraBonusRate = CAST(0 AS NUMERIC(18, 6)) ,
                    wRealDividendsRate = CAST(0 AS NUMERIC(18, 6)) ,					
					--扣減轉碼不達標後實收分紅金額
                    wDividends = CAST(0 AS NUMERIC(18, 6)) ,  					
					--分紅業績獎賞
                    wExtraBonus = CAST(0 AS NUMERIC(18, 6)) ,
					--付過期M息	refer Excel Col(M)	  
                    wIOUPenality = CAST(0 AS NUMERIC(18, 6)) ,
					--實收金額
                    wNetBalance = CAST(0 AS NUMERIC(18, 6)) ,
					--實收之佣金差額數	
                    wNetCommDiff = CAST(0 AS NUMERIC(18, 6)) ,
					--應收/付盈虧為
                    wProfitAndLossAmt = CAST(0 AS NUMERIC(18, 6)) ,
					--扣減金額
                    wDeductAmt = CAST(0 AS NUMERIC(18, 6))
            INTO    #sAgentCapitalLst
            FROM    cteCapital c
                    LEFT JOIN ( SELECT  *
                                FROM    dbo.fnGetCurrList('', 'HKD', '', '', '')
                              ) cp ON c.wCurrCode = cp.wCurr
            GROUP BY c.wAgentCodeIn
            HAVING  ( SUM(c.wCapitalAmt * ISNULL(cp.wFxRate, 0)) > = @sCapitalAmt );

        
		
		--SELECT *
  --      FROM    #sAgentCapitalLst
       
        SET @sRollingDividends = ( SELECT TOP 1
                                            ISNULL(aci.wAmt, 0)
                                   FROM     dbo.eAccountingIncome aci WITH ( NOLOCK )
                                            INNER JOIN dbo.mAccountingIncomeItem aii WITH ( NOLOCK ) ON aii.RowID = aci.wAccountingIncomeItemRid
                                   WHERE    aii.wItemCd = 'ROLLING_DIVIDENDS_FOREACH'
                                            AND aci.wStatus = 'A'
                                            AND aci.wYearMth = @sYearMth
                                 );
		--轉碼倍數分紅(每股)
        SET @sRollingDividends = ISNULL(@sRollingDividends, 0);

		--SELECT @sRollingDividends;

		--轉碼倍數: (全地區A轉碼 + (菲律賓B數轉碼 / 2)) / 全地區股本總數

		/*
		***當股東欠之過期利息大於分紅數, 即扣曬成份分紅後都係欠過期息者, 就不用考慮倍數問題, 所以 "原可得" 及 "實可得" 分紅百分比都以 "100%" 表示***																				
		***當股東欠之過期息小於分紅數, 即分紅數扣m息後仍有剩, 而 "實可得" 分紅百分比為100%者, 就直接分紅數減利息數就可***																				
		***當股東欠之過期息小於分紅數, 即分紅數扣m息後仍有剩, 而 "實可得" 分紅百分比小於100%者, 就要先用分紅數扣減左利息數後得出之數再作倍數% 計算***																				
		***由15年5月份起, 如股東轉碼倍數不達10倍者,分紅只分75%, 不達7.5倍者, 分紅只分50%, 不達5倍者, 分紅只分25%, 扣出金額將撥入當月達標股東分***																				
		*/

	
		-- Rolling
        WITH    cteAgentCapitalLst
                  AS ( SELECT   ( CASE WHEN mag.wGroupID IS NOT NULL THEN mag.wForeignID
                                       ELSE cap.wAgentCodeIn
                                  END ) AS wAgentCodeIn ,
                                mag.wGroupID
                       FROM     #sAgentCapitalLst cap
                                LEFT JOIN dbo.mAccountingGroup mag WITH ( NOLOCK ) ON mag.wGroupID = cap.wAgentCodeIn
                                                                                      AND mag.wType = 'SHAREHOLDER_PROFIT_AND_LOSS'
                                                                                      AND mag.wStatus = 'A'
                                                                                      AND mag.wEffectYearMth <= FORMAT(@sStartDate, 'yyyyMM')
                                                                                      AND ( ISNULL(mag.wExpiryYearMth, '') = ''
                                                                                            OR mag.wExpiryYearMth >= @pDate
                                                                                          )
                     ),
                cteRolling --OP#36884 先排除澳洲兩個場館
                  AS ( SELECT   ( CASE WHEN cap.wGroupID IS NOT NULL THEN cap.wGroupID
                                       ELSE cap.wAgentCodeIn
                                  END ) AS wAgentCodeIn ,
                                SUM(b.wRollingAPlayHKD) AS wRollingAPlayHKD ,
                                SUM(CASE WHEN ( mc.wLocationGrp = 'philip01'
                                                OR mc.wLocationGrp = 'philip02'
                                              ) THEN b.wRollingBPlayHKD
                                         ELSE 0
                                    END) AS wRollingBPlayHKD_Philip
                       FROM     dbo.mAgentBalRollingDay b WITH ( NOLOCK )
                                INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = b.wCompNo
                                INNER JOIN cteAgentCapitalLst cap ON cap.wAgentCodeIn = b.wAgentCodeIn
								LEFT  JOIN #sAustCompList_Cal sacl ON sacl.wCageCodeIn = b.wCageCodeIn
                       WHERE    b.wDate >= @sStartDate
                                AND b.wDate <= @sDate
								AND sacl.wCageCodeIn IS NULL
                       GROUP BY ( CASE WHEN cap.wGroupID IS NOT NULL THEN cap.wGroupID
                                       ELSE cap.wAgentCodeIn
                                  END )
                     ),cteRollTran AS (
						SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
									wTranNo, wStatus, wTelbSessionID, ert.wAgentCodeIn, wCurrCode 
								FROM Rollsmary.dbo.eRollTran AS ert
								INNER JOIN  cteRolling cr ON cr.wAgentCodeIn = ert.wAgentCodeIn
								LEFT JOIN #TelebetTranAPlayBEX_Cal AS ttapb ON wTelbSessionID = ttapb.AdmissionID
								WHERE ert.wDate >= @sStartDate AND ert.wDate <= @sDate
					),cteRollingAust AS (--OP#36884再加回澳洲兩個場館("墨爾本皇冠" 和 "悉尼星億"  eRollTranDtl.wSetType = 'KEY' 的負Rolling不計)
					--2020-03-11_17:10:10 OP#36884修改,澳洲場館, wAgentCodeIn參考原本的cteRolling  
					SELECT (CASE WHEN cap.wGroupID IS NOT NULL THEN cap.wGroupID
                                       ELSE cap.wAgentCodeIn
                                  END) AS wAgentCodeIn,
								 SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN  ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END)) AS wRollingAPlayHKD
						FROM Rollsmary.dbo.eRollTranDtl AS ertd 
						INNER JOIN cteAgentCapitalLst cap ON cap.wAgentCodeIn = ertd.wAgentCodeIn
						INNER JOIN cteRollTran rt ON ertd.wTranNo = rt.wTranNo
						INNER JOIN #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn 		  
						WHERE  NOT (ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0)
						GROUP BY  ( CASE WHEN cap.wGroupID IS NOT NULL THEN cap.wGroupID
                                       ELSE cap.wAgentCodeIn
                                  END )
					)
            UPDATE  cap
            SET     -- 股數  refer Excel Col(D)
                    wAgentShareMultiple = ROUND(cap.wCapitalAmt / @sCapitalAmt, 0, 1) ,
					--分紅金額 refer Excel Col(F)
                    wDividendsAmt = ROUND(ROUND(cap.wCapitalAmt / @sCapitalAmt, 0, 1) * @sRollingDividends, 2) ,

					--轉碼倍數 refer Excel Col(G)
                    wAgentRollingMultiple = ( CASE WHEN cap.wCapitalAmt = 0 THEN 0
                                                   ELSE ( ( ISNULL(r.wRollingAPlayHKD, 0) +ISNULL(raust.wRollingAPlayHKD, 0)+ ( ISNULL(r.wRollingBPlayHKD_Philip, 0) / 2 ) ) / cap.wCapitalAmt )
                                              END )
            FROM    #sAgentCapitalLst cap
                    LEFT JOIN cteRolling r ON r.wAgentCodeIn = cap.wAgentCodeIn
					LEFT JOIN cteRollingAust raust ON raust.wAgentCodeIn = cap.wAgentCodeIn;

		-- 付過期M息     

        WITH    cteAgentCapitalLst
                  AS ( SELECT   ( CASE WHEN mag.wGroupID IS NOT NULL THEN mag.wForeignID
                                       ELSE cap.wAgentCodeIn
                                  END ) AS wAgentCodeIn ,
                                mag.wGroupID
                       FROM     #sAgentCapitalLst cap
                                LEFT JOIN dbo.mAccountingGroup mag WITH ( NOLOCK ) ON mag.wGroupID = cap.wAgentCodeIn
                                                                                      AND mag.wType = 'SHAREHOLDER_PROFIT_AND_LOSS'
                                                                                      AND mag.wStatus = 'A'
                                                                                      AND mag.wEffectYearMth <= FORMAT(@sStartDate, 'yyyyMM')
                                                                                      AND ( ISNULL(mag.wExpiryYearMth, '') = ''
                                                                                            OR mag.wExpiryYearMth >= @pDate
                                                                                          )
                     ),
                cteIOUPen
                  AS ( SELECT   RowID AS wPenaltyRID ,
                                wCurrCode ,
                                SUM(wInAmt) AS wInAmt
                       FROM     eIOUPenalty ip WITH ( NOLOCK )
                                INNER JOIN cteAgentCapitalLst cap ON cap.wAgentCodeIn = ip.wAgentCodeIn
                       WHERE    ip.wActionType = ''
                                AND ( ip.wStatus <> 'O'
                                      OR ( ip.wStatus = 'C'
                                           AND ip.wLastSettleDate > @pDate
                                         )
                                    )
                       GROUP BY RowID ,
                                wCurrCode
                     ),
                cteIOUPenSet
                  AS ( SELECT   ps.wPenaltyRID ,
                                ip.wCurrCode ,
                                SUM(ps.wAmount) AS wOutAmt
                       FROM     eIOUPenalty ip WITH ( NOLOCK )
                                INNER JOIN cteAgentCapitalLst cap ON cap.wAgentCodeIn = ip.wAgentCodeIn
                                LEFT JOIN eIOUPenaltySettle ps WITH ( NOLOCK ) ON ps.wSettleRID = ip.RowID
                       WHERE    ip.wActionType = 'ADJ'
                                AND ip.wDate <= @pDate
                       GROUP BY ps.wPenaltyRID ,
                                ip.wCurrCode
                     ),
                cteTran
                  AS ( SELECT   p.wPenaltyRID ,
                                p.wCurrCode ,
                                --SUM(ISNULL(p.wInAmt, 0)) AS wInAmt ,
                                --SUM(ISNULL(ps.wOutAmt, 0)) AS wOutAmt ,
                                SUM(ISNULL(p.wInAmt, 0) - ISNULL(ps.wOutAmt, 0)) AS wBal
                       FROM     cteIOUPen p
                                LEFT JOIN cteIOUPenSet ps ON ps.wPenaltyRID = p.wPenaltyRID
                       GROUP BY p.wPenaltyRID ,
                                p.wCurrCode
                       HAVING   SUM(ISNULL(p.wInAmt, 0) - ISNULL(ps.wOutAmt, 0)) <> 0
                     ),
                cteGrpTran
                  AS ( SELECT   ( CASE WHEN cap.wGroupID IS NOT NULL THEN cap.wGroupID
                                       ELSE ioup.wAgentCodeIn
                                  END ) AS wAgentCodeIn ,
                                SUM(ip.wBal * cp.wFxRate) AS wBalance
                       FROM     cteTran ip
                                INNER JOIN dbo.eIOUPenalty ioup WITH ( NOLOCK ) ON ioup.RowID = ip.wPenaltyRID
                                INNER JOIN cteAgentCapitalLst cap ON cap.wAgentCodeIn = ioup.wAgentCodeIn
                                LEFT JOIN ( SELECT  *
                                            FROM    dbo.fnGetCurrList('', 'HKD', '', '', '')
                                          ) cp ON ip.wCurrCode = cp.wCurr
                       GROUP BY ( CASE WHEN cap.wGroupID IS NOT NULL THEN cap.wGroupID
                                       ELSE ioup.wAgentCodeIn
                                  END )
                     )
            UPDATE  cap
            SET     cap.wIOUPenality = c.wBalance
            FROM    #sAgentCapitalLst cap
                    INNER JOIN cteGrpTran c ON c.wAgentCodeIn = cap.wAgentCodeIn;
			



	    -- Get 原可得分紅(比例)
        UPDATE  cap
        SET     cap.wOrgDividendsRate = dbo.fnAccountingConditionResultValue('BONUS_ORIGINAL_PERCENT', cap.wAgentRollingMultiple, @sYearMth, wAgentCodeIn)
        FROM    #sAgentCapitalLst cap;

        UPDATE  cap
        SET     cap.wDividendsRate = cap.wOrgDividendsRate
        FROM    #sAgentCapitalLst cap;

		-- Get 分紅業績獎賞(比例)
        UPDATE  cap
        SET     cap.wExtraBonusRate = dbo.fnAccountingConditionResultValue('BONUS_ACHIEVEMENT_PERCENT', cap.wAgentRollingMultiple, @sYearMth, wAgentCodeIn)
        FROM    #sAgentCapitalLst cap;

				
		-- 扣減轉碼不達標後實收分紅金額 refer Excel Col(L)
        UPDATE  cap
        SET     cap.wDividends = ROUND(wDividendsAmt * wDividendsRate, 3, 1)
        FROM    #sAgentCapitalLst cap;
		

		-- 實可得分紅(比例) refer Excel Col(K)
        UPDATE  cap
        SET     cap.wRealDividendsRate = wDividendsRate + wExtraBonusRate
        FROM    #sAgentCapitalLst cap;

		----------------------------------------------------------------------------------------------------------------------------------------------------
		-- Remark Case 1: **當股東欠之過期利息大於分紅數, 即扣曬成份分紅後都係欠過期息者, 就不用考慮倍數問題, 所以 "原可得" 及 "實可得" 分紅百分比都以 "100%" 表示*
		----------------------------------------------------------------------------------------------------------------------------------------------------
        UPDATE  cap
        SET     cap.wDividendsRate = 1 ,
                cap.wDividends = ROUND(wDividendsAmt * 1, 3, 1)				-- 100%
        FROM    #sAgentCapitalLst cap
        WHERE   cap.wDividends <> 0
                AND ( cap.wDividends - cap.wIOUPenality ) <= 0
                AND cap.wIOUPenality <> 0
                AND cap.wRealDividendsRate <> 1;

        ------------------------------------------------------------------------------------------------------------------------------------------

		-------------------------------------------------------------------------------------------------------------------------------
		-- Remark Case 2: **當股東欠之過期息小於分紅數, 即分紅數扣m息後仍有剩, 而 "實可得" 分紅百分比為100%者, 就直接分紅數減利息數就可**
		-------------------------------------------------------------------------------------------------------------------------------
        UPDATE  cap
        SET     cap.wDividends = ( cap.wDividendsAmt - cap.wIOUPenality )
        FROM    #sAgentCapitalLst cap
        WHERE   cap.wDividends <> 0
                AND ( cap.wDividends - cap.wIOUPenality ) > 0
                AND cap.wIOUPenality <> 0
                AND cap.wRealDividendsRate = 1;
		------------------------------------------------------------------------------------------------------------------------------------------

		------------------------------------------------------------------------------------------------------------------------------------------------------
		-- Remark Case 3: **當股東欠之過期息小於分紅數, 即分紅數扣m息後仍有剩, 而 "實可得" 分紅百分比小於100%者, 就要先用分紅數扣減左利息數後得出之數再作倍數% 計算**
		------------------------------------------------------------------------------------------------------------------------------------------------------
        UPDATE  cap
        SET     cap.wDividends = ROUND(( cap.wDividendsAmt - cap.wIOUPenality ) * wDividendsRate, 3, 1)
        FROM    #sAgentCapitalLst cap
        WHERE   cap.wDividends <> 0
                AND ( cap.wDividends - cap.wIOUPenality ) > 0
                AND cap.wIOUPenality <> 0
                AND ( cap.wDividendsRate + cap.wExtraBonusRate ) < 1;
		------------------------------------------------------------------------------------------------------------------------------------------


		-- 實可得分紅(比例) refer Excel Col(K)
        UPDATE  cap
        SET     cap.wRealDividendsRate = wDividendsRate + wExtraBonusRate
        FROM    #sAgentCapitalLst cap;

		-- 分紅業績獎賞 refer Excel Col(M)
        UPDATE  cap
        SET     cap.wExtraBonus = ROUND(wDividendsAmt * wExtraBonusRate, 3, 1)
        FROM    #sAgentCapitalLst cap;
		

		-- 實收金額  refer Excel Col(P)= (L+M+N+O)  -- N  收過期M息 (唔計)
        UPDATE  cap
        SET     cap.wNetBalance = ROUND(cap.wDividends + cap.wExtraBonus + cap.wIOUPenality, 4, 1)
        FROM    #sAgentCapitalLst cap;

		-- 應收/付盈虧為 refer Excel Col(P+Q) 
        UPDATE  cap
        SET     cap.wProfitAndLossAmt = ROUND(cap.wNetBalance + cap.wNetCommDiff, 3, 1)
        FROM    #sAgentCapitalLst cap;

		-- 扣減金額 refer Excel Col (P-F-N-O-M) -- N  收過期M息 (唔計)
        UPDATE  cap
        SET     cap.wDeductAmt = ROUND(cap.wNetBalance - wDividendsAmt - cap.wIOUPenality - cap.wExtraBonus, 3, 1)
        FROM    #sAgentCapitalLst cap;

        INSERT  INTO #sTmpList
                ( wAgentCode ,
                  wAgentCName ,
                  wAgentEName ,
                  wAgentCode_Old ,
                  wAgentCode_Display ,
                  wRptSection ,
                  wAgentCodeIn ,
                  wCapitalAmt ,
                  wAgentShareMultiple ,
                  wDividendsAmt ,
                  wAgentRollingMultiple ,
                  wOrgDividendsRate ,
                  wDividendsRate ,
                  wExtraBonusRate ,
                  wRealDividendsRate ,
                  wDividends ,
                  wExtraBonus ,
                  wIOUPenality ,
                  wNetBalance ,
                  wNetCommDiff ,
                  wProfitAndLossAmt ,
                  wDeductAmt
		        )
                SELECT  ag.wAgentCode ,
                        ag.wCName AS wAgentCName ,
                        ag.wEName AS wAgentEName ,
                        ag.wAgentCode_Old ,
                        ag.wAgentCode_Display ,
                        cap.wRptSection ,
                        cap.wAgentCodeIn ,
                        cap.wCapitalAmt ,
                        cap.wAgentShareMultiple ,
                        cap.wDividendsAmt ,
                        cap.wAgentRollingMultiple ,
                        cap.wOrgDividendsRate ,
                        cap.wDividendsRate ,
                        cap.wExtraBonusRate ,
                        cap.wRealDividendsRate ,
                        cap.wDividends ,
                        cap.wExtraBonus ,
                        cap.wIOUPenality ,
                        cap.wNetBalance ,
                        cap.wNetCommDiff ,
                        cap.wProfitAndLossAmt ,
                        cap.wDeductAmt
                FROM    #sAgentCapitalLst cap
                        INNER JOIN dbo.mAgent ag WITH ( NOLOCK ) ON ag.wAgentCodeIn = cap.wAgentCodeIn;

		-- Add Other Records
		
		--公司儲備股(舊有馬尼拉儲備50股)
        INSERT  INTO #sTmpList
                ( wAgentCode ,
                  wAgentCName ,
                  wAgentEName ,
                  wAgentCode_Old ,
                  wAgentCode_Display ,
                  wRptSection ,
                  wAgentCodeIn ,
                  wCapitalAmt ,
                  wAgentShareMultiple ,
                  wDividendsAmt ,
                  wAgentRollingMultiple ,
                  wOrgDividendsRate ,
                  wDividendsRate ,
                  wExtraBonusRate ,
                  wRealDividendsRate ,
                  wDividends ,
                  wExtraBonus ,
                  wIOUPenality ,
                  wNetBalance ,
                  wNetCommDiff ,
                  wProfitAndLossAmt ,
                  wDeductAmt
		        )
                SELECT  wAgentCode = '' ,
                        wAgentCName = aii.wItemCName ,
                        wAgentEName = aii.wItemCd ,
                        wAgentCode_Old = '' ,
                        wAgentCode_Display = '' ,
                        wRptSection = 'DTL_EXTRA' ,
                        wAgentCodeIn = '' ,
                        wCapitalAmt = 0 ,
                        wAgentShareMultiple = ISNULL(acIncome.wAmt, 0) ,
                        wDividendsAmt = ROUND(ISNULL(acIncome.wAmt, 0) * @sRollingDividends, 2) ,
                        wAgentRollingMultiple = 0 ,
                        wOrgDividendsRate = 1 ,
                        wDividendsRate = 1 ,
                        wExtraBonusRate = 0 ,
                        wRealDividendsRate = 1 ,
                        wDividends = ROUND(ISNULL(acIncome.wAmt, 0) * @sRollingDividends, 2) ,
                        wExtraBonus = 0 ,
                        wIOUPenality = 0 ,
                        wNetBalance = ROUND(ISNULL(acIncome.wAmt, 0) * @sRollingDividends, 2) ,
                        wNetCommDiff = 0 ,
                        wProfitAndLossAmt = ROUND(ISNULL(acIncome.wAmt, 0) * @sRollingDividends, 2) ,
                        wDeductAmt = 0
                FROM    dbo.mAccountingIncomeItem aii
                        LEFT JOIN dbo.eAccountingIncome acIncome ON acIncome.wAccountingIncomeItemRid = aii.RowID
                WHERE   aii.wGroup = 'INCOME'
                        AND aii.wItemCd = 'COMPANY_RESERVE_DIVIDENDS'
                        AND aii.wLocationGrp = ''
                        AND aii.wStatus = 'A'
                        AND aii.wEffectYearMth <= @sYearMth
                        AND ( aii.wExpiryYearMth = ''
                              OR aii.wExpiryYearMth >= @sYearMth
                            )
                        AND acIncome.wYearMth = @sYearMth;
		-- Total
        INSERT  INTO #sTmpList
                ( wAgentCode ,
                  wAgentCName ,
                  wAgentEName ,
                  wAgentCode_Old ,
                  wAgentCode_Display ,
                  wRptSection ,
                  wAgentCodeIn ,
                  wCapitalAmt ,
                  wAgentShareMultiple ,
                  wDividendsAmt ,
                  wAgentRollingMultiple ,
                  wOrgDividendsRate ,
                  wDividendsRate ,
                  wExtraBonusRate ,
                  wRealDividendsRate ,
                  wDividends ,
                  wExtraBonus ,
                  wIOUPenality ,
                  wNetBalance ,
                  wNetCommDiff ,
                  wProfitAndLossAmt ,
                  wDeductAmt
		        )
                SELECT  '' AS wAgentCode ,
                        '' AS wAgentCName ,
                        '' AS wAgentEName ,
                        '' AS wAgentCode_Old ,
                        '' AS wAgentCode_Display ,
                        'TOTAL' AS wRptSection ,
                        '' AS wAgentCodeIn ,
                        0 AS wCapitalAmt ,
                        SUM(wAgentShareMultiple) ,
                        SUM(wDividendsAmt) ,
                        SUM(wAgentRollingMultiple) ,
                        0 AS wOrgDividendsRate ,
                        0 AS wDividendsRate ,
                        0 AS wExtraBonusRate ,
                        0 AS wRealDividendsRate ,
                        SUM(wDividends) ,
                        SUM(wExtraBonus) ,
                        SUM(wIOUPenality) ,
                        SUM(wNetBalance) ,
                        SUM(wNetCommDiff) ,
                        SUM(wProfitAndLossAmt) ,
                        SUM(wDeductAmt)
                FROM    #sTmpList
                WHERE   wRptSection = 'DTL'
                        OR wRptSection = 'DTL_EXTRA';
		-- Return 
        SELECT  *
        FROM    #sTmpList;

        IF OBJECT_ID('tempdb..#sTmpList') IS NOT NULL
            DROP TABLE #sTmpList;
        IF OBJECT_ID('tempdb..#sAgentCapitalLst') IS NOT NULL
            DROP TABLE #sAgentCapitalLst;
		IF OBJECT_ID('tempdb..#sAustCompList_Cal') IS NOT NULL
            DROP TABLE #sAustCompList_Cal;
		IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX_Cal') IS NOT NULL
            DROP TABLE #TelebetTranAPlayBEX_Cal;

    END;


GO
