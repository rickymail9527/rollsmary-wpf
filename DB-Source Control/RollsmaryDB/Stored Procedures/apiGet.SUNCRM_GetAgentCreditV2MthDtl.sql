SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCreditV2MthDtl]
(
    /*
		SUN CRM 1.5 GetAgentCreditV2 Month Dtl

		exec [apiGet].[SUNCRM_GetAgentCreditV2MthDtl] '1000010180'
		exec [apiGet].[SUNCRM_GetAgentCreditV2MthDtl] '9500027473'
	*/

    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN

    --For dbml
    /*
DECLARE @sTemp TABLE (
		wYearMth							VARCHAR(6),
		wHighestCreditSetAmountHKD			NUMERIC(18,4),
		wHighestCreditUseAmountHKD			NUMERIC(18,4),
		wMonthEndCreditAmountHKD			NUMERIC(18,4),
		wMonthEndExpiredMarkerAmountHKD		NUMERIC(18,4),
		wMonthEndNonExpiredMarkerAmountHKD	NUMERIC(18,4),
		wReturnMarkerAmountHKD				NUMERIC(18,4),
		wCashReturnMarkerAmountHKD			NUMERIC(18,4),
		wExpiredCount						INT,
		wRollingAndCreditRatio				NUMERIC(18,4)
)

SELECT
	*
FROM @sTemp
RETURN;
--*/


    -- CurrLst 
    SELECT wCurrCode,
           wCName,
           wEName,
           wFxRate,
           wFxRateDivide,
           wFxRate_Mth,
           wFxRateDivide_Mth,
           wToCurrCode,
           wCurrCodeAvailable
    INTO #sCurrLst
    FROM dbo.fnGetCurrList_All('', 'HKD', '', '');

    CREATE TABLE #sTmpGrpLevelList
    (
        wAgentCodeIn    VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wYearMth        VARCHAR(6)
    );

    CREATE TABLE #sRtn
    (
        wYearMth                           VARCHAR(6),
        wHighestCreditSetAmountHKD         NUMERIC(18, 4),
        wHighestCreditUseAmountHKD         NUMERIC(18, 4),
        wMonthEndCreditAmountHKD           NUMERIC(18, 4),
        wMonthEndExpiredMarkerAmountHKD    NUMERIC(18, 4),
        wMonthEndNonExpiredMarkerAmountHKD NUMERIC(18, 4),
        wReturnMarkerAmountHKD             NUMERIC(18, 4),
        wCashReturnMarkerAmountHKD         NUMERIC(18, 4),
        wExpiredCount                      INT,
        wRollingAndCreditRatio             NUMERIC(18, 4)
    );

    DECLARE @sNowDateTime DATETIME2,
            @sCurDateTime DATETIME2,
            @sCurYearMth VARCHAR(6),
            @sRuningIndex INT = 1,
            @sTotalMth INT = 6,
            @sCreditTranRuningIndex INT = 1,
            @sCreditTranCount INT,
            @sMonthStartDate DATE,
            @sMonthEndDate DATE,
            @sMonthStartDateTime DATETIME2,
            @sMonthEndDateTime DATETIME2;

    SET @sNowDateTime = dbo.fnUTC8Now();
    SET @sCurDateTime = dbo.fnUTC8Now();
    SET @sCurYearMth = FORMAT(@sCurDateTime, 'yyyyMM');

    SELECT @sMonthStartDate = msp.wStartDate,
           @sMonthEndDate = msp.wEndDate,
           @sMonthStartDateTime = msp.wStartDateTime,
           @sMonthEndDateTime = msp.wEndDateTime
    FROM dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 95
          AND msp.wCageCodeIn = '9500000001'
          AND msp.wYear + msp.wMonth = @sCurYearMth;

    WHILE @sRuningIndex <= @sTotalMth
    BEGIN
        INSERT INTO #sRtn
        (
            wYearMth,
            wHighestCreditSetAmountHKD,
            wHighestCreditUseAmountHKD,
            wMonthEndCreditAmountHKD,
            wMonthEndExpiredMarkerAmountHKD,
            wMonthEndNonExpiredMarkerAmountHKD,
            wReturnMarkerAmountHKD,
            wCashReturnMarkerAmountHKD,
            wExpiredCount,
            wRollingAndCreditRatio
        )
        SELECT @sCurYearMth,
               0,
               0,
               0,
               0,
               0,
               0,
               0,
               0,
               0
        ---------------------------------------------------------------------
        --最高批額
        ;
        WITH cteTempCreditTran AS
        (
            SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn,
                                                   ect.wCurrCode
                                      ORDER BY ect.wCurDateTime DESC
                                     ) AS wRowOrder,
                   ect.RowID,
                   ect.wAgentCodeIn,
                   ect.wCurDateTime,
                   ect.wCurrCode,
                   ect.wCreditCapitalAmt,
				   ect.wCreditAmt,
				   ect.wCapitalAmt,
				   ect.wMthInterestAmt,
				   ect.wCashLoanAmt,
				   ect.wMasterCasinoCreditAmt
            FROM dbo.eCreditTran AS ect
            WHERE ect.wAgentCodeIn = @pAgentCodeIn
                  AND ect.wCurDateTime < @sMonthStartDateTime
        ),
             cteLastMonthCreditTran AS
        (
            SELECT SUM((ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wMthInterestAmt, 0)
					 + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCashLoanAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)) * curr.wFxRate) AS wMonthEndCreditAmountHKD
            FROM cteTempCreditTran AS ct
            LEFT JOIN #sCurrLst AS curr
                ON curr.wCurrCode = ct.wCurrCode
            WHERE ct.wRowOrder = 1
        )
        UPDATE #sRtn
        SET wHighestCreditSetAmountHKD = lmct.wMonthEndCreditAmountHKD
        FROM cteLastMonthCreditTran AS lmct
        WHERE wYearMth = @sCurYearMth;

        SELECT @sCreditTranCount = COUNT(ect.RowID)
        FROM dbo.eCreditTran AS ect
        WHERE ect.wAgentCodeIn = @pAgentCodeIn
              AND ect.wCurDateTime
              BETWEEN @sMonthStartDateTime AND @sMonthEndDateTime;

        IF (@sCreditTranCount > 0)
        BEGIN
            WHILE @sCreditTranRuningIndex <= @sCreditTranCount
            BEGIN
                ;WITH cteTempCreditTran AS
                 (
                     SELECT ROW_NUMBER() OVER (ORDER BY ect.wCurDateTime DESC) AS wRowOrder,
                            ect.RowID,
                            ect.wAgentCodeIn,
                            ect.wCurDateTime,
                            ect.wCurrCode,
                            ect.wCreditCapitalAmt,
							ect.wCreditAmt,
							ect.wCapitalAmt,
							ect.wMthInterestAmt,
							ect.wCashLoanAmt,
							ect.wMasterCasinoCreditAmt
                     FROM dbo.eCreditTran AS ect
                     WHERE ect.wAgentCodeIn = @pAgentCodeIn
                           AND ect.wCurDateTime
                           BETWEEN @sMonthStartDateTime AND @sMonthEndDateTime
                 ),
                      cteCreditTranSum AS
                 (
                     SELECT SUM((ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wMthInterestAmt, 0)
					 + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCashLoanAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)) * curr.wFxRate) AS wCreditSetAmountHKD
                     FROM cteTempCreditTran AS ct
                     LEFT JOIN #sCurrLst AS curr
                         ON curr.wCurrCode = ct.wCurrCode
                     WHERE ct.wRowOrder = @sCreditTranRuningIndex
                 )
                UPDATE #sRtn
                SET wHighestCreditSetAmountHKD = lmct.wCreditSetAmountHKD
                FROM cteCreditTranSum AS lmct
                WHERE wYearMth = @sCurYearMth
                      AND
                      (
                          lmct.wCreditSetAmountHKD > wHighestCreditSetAmountHKD
                          OR wHighestCreditSetAmountHKD IS NULL
                      );

                SET @sCreditTranRuningIndex = @sCreditTranRuningIndex + 1;
            END;
        END
        ------------------------------------------------------------------
        -- 本月 最後一天批額
        ;
        WITH cteTempCreditTran AS
        (
            SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn,
                                                   ect.wCurrCode
                                      ORDER BY ect.wCurDateTime DESC
                                     ) AS wRowOrder,
                   ect.RowID,
                   ect.wAgentCodeIn,
                   ect.wCurDateTime,
                   ect.wCurrCode,
                   ect.wCreditCapitalAmt,
				   ect.wCreditAmt,
				   ect.wCapitalAmt,
				   ect.wMthInterestAmt,
				   ect.wCashLoanAmt,
				   ect.wMasterCasinoCreditAmt
            FROM dbo.eCreditTran AS ect
            LEFT JOIN dbo.eCreditTranPreset AS ectp
					ON ect.RowID = ectp.wCreditTranRefRID
				LEFT JOIN dbo.eCreditTranPreset AS ectp2
					ON ectp2.wCreditPresetEndRID = ect.RowID
            WHERE ect.wAgentCodeIn = @pAgentCodeIn
                  AND ect.wCurDateTime < @sMonthEndDateTime
                  AND ectp.RowID IS NULL
					  AND ectp2.RowID IS NULL
        ),
             cteLastDayCreditTran AS
        (
            SELECT SUM((ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wMthInterestAmt, 0)
					 + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wCashLoanAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0) - ISNULL(ectp.wCreditCapitalAmt, 0)) 
					 * curr.wFxRate) AS wMonthEndCreditAmountHKD
            FROM cteTempCreditTran AS ct
			LEFT JOIN dbo.eCreditTranPreset AS ectp
				ON CAST(ct.wCurDateTime AS DATE)
				   BETWEEN ectp.wCreditStartDate AND ectp.wCreditEndDate
				   AND ectp.wCreditTranRefRID IS NOT NULL
				   AND ectp.wAgentCodeIn = ct.wAgentCodeIn
				   AND ectp.wCurrCode = ct.wCurrCode
            LEFT JOIN #sCurrLst AS curr
                ON curr.wCurrCode = ct.wCurrCode
            WHERE ct.wRowOrder = 1
        )
        UPDATE #sRtn
        SET wMonthEndCreditAmountHKD = ldct.wMonthEndCreditAmountHKD
        FROM cteLastDayCreditTran AS ldct
        WHERE wYearMth = @sCurYearMth;

        ------------------------------------------------------------------
        -- 本月 本戶+下線 過期額&未過期額
        UPDATE #sRtn
        SET wMonthEndExpiredMarkerAmountHKD = wTTLOutstanding_CAP_OD + wTTLOutstanding_MTH_OD + wTTLOutstanding_MASTER_OD + wTTLOutstanding_CREDIT_OD
                                              + wTTLOutstanding_CH_OD + wTTLOutstanding_IOU_OD + wTTLOutstanding_CIO_OD + wTTLOutstanding_F_OD
                                              + wTTLOutstanding_Y_OD + wTTLOutstanding_POKER_OD,
            wMonthEndNonExpiredMarkerAmountHKD = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N
                                                 + wTTLOutstanding_IOU_N + wTTLOutstanding_CH_N + wTTLOutstanding_CIO_N + wTTLOutstanding_F_N
                                                 + wTTLOutstanding_Y_N + wTTLOutstanding_POKER_N
        FROM dbo.mAgentCredit AS ac
        WHERE (
                  FORMAT(@sNowDateTime, 'yyyyMM') = @sCurYearMth
                  OR ac.wDate = @sMonthEndDate
              )
              AND
              (
                  (
                      FORMAT(@sNowDateTime, 'yyyyMM') = @sCurYearMth
                      AND ac.wType = 'LIVE'
                  )
                  OR
                  (
                      FORMAT(@sNowDateTime, 'yyyyMM') != @sCurYearMth
                      AND ac.wType = 'DATE'
                  )
              )
              AND ac.wAgentCodeIn = @pAgentCodeIn
              AND
              (
                  FORMAT(@sNowDateTime, 'yyyyMM') = @sCurYearMth
                  OR wYearMth = FORMAT(ac.wDate, 'yyyyMM')
              );
        ------------------------------------------------------------------
        -- 本月的最高Credit借出額
        ;
        WITH cteHighestCreditAmt AS
        (
            SELECT MAX(eitb.wTotIOUAmtHKD) AS wHighestCreditUseAmountHKD
            FROM dbo.eIOUTranBal AS eitb
            WHERE eitb.wYearMth = @sCurYearMth
                  AND eitb.wAgentCodeIn = @pAgentCodeIn
        ),
             cteLastDateAmount AS
        (
            SELECT TOP 1
                   eitb.wTotIOUAmtHKD AS wLastMonthAmountHKD
            FROM dbo.eIOUTranBal AS eitb
            WHERE eitb.wAgentCodeIn = @pAgentCodeIn
                  AND eitb.wCurDateTime < @sMonthStartDateTime
                  AND eitb.wYearMth < @sCurYearMth
            ORDER BY eitb.wCurDateTime DESC
        )
        UPDATE #sRtn
        SET wHighestCreditUseAmountHKD = ISNULL(hca.wHighestCreditUseAmountHKD, lda.wLastMonthAmountHKD)
        FROM cteHighestCreditAmt AS hca,
             cteLastDateAmount AS lda
        WHERE wYearMth = @sCurYearMth
        ------------------------------------------------------------------
        -- 本月的現金回M數
        ;
        WITH cteAllIOUTran AS
        (
            SELECT eit.wAmountHKD,
                   eit.wPeriodCodeIn,
                   eit.wAgentCodeIn,
                   eit.wReturnType,
                   eit.wTranType
            FROM dbo.eIOUTran AS eit
            UNION ALL
            SELECT vit.wAmountHKD,
                   vit.wPeriodCodeIn,
                   vit.wAgentCodeIn,
                   vit.wReturnType,
                   vit.wTranType
            FROM arch.vwIOUTran AS vit
        ),
             cteAllSpecialIOUTran AS
        (
            SELECT esit.RowID,
                   esit.wAmountHKD,
                   esit.wPeriodCodeIn,
                   esit.wAgentCodeIn,
                   esit.wTranType,
                   esit.wReturnType
            FROM dbo.eSpecialIOUTran AS esit
            UNION ALL
            SELECT vsit.RowID,
                   vsit.wAmountHKD,
                   vsit.wPeriodCodeIn,
                   vsit.wAgentCodeIn,
                   vsit.wTranType,
                   vsit.wReturnType
            FROM arch.vwSpecialIOUTran AS vsit
        ),
             cteReturnM AS
        (
            SELECT 'IOU' AS wType,
                   (msp.wYear + msp.wMonth) AS wYearMth,
                   SUM(ISNULL(IOUT.wAmountHKD, 0)) AS wAmountHKD,
                   SUM(   CASE
                              WHEN (IOUT.wReturnType = 'C') THEN
                                  ISNULL(IOUT.wAmountHKD, 0)
                              ELSE
                                  0
                          END
                      ) AS wCashRtnAmountHKD
            FROM cteAllIOUTran AS IOUT
            INNER JOIN dbo.mSettlePeriod AS msp
                ON msp.wPeriodCodeIn = IOUT.wPeriodCodeIn
            WHERE --ISNULL(IOUT.wBPlayRefNo, '') = '' AND  -- A + B Remark by mark 2017-03-09 
                --IOUT.wReturnType = 'C' AND
                IOUT.wTranType IN ( 'SR', 'IR', 'CIR','PR')
                AND IOUT.wAgentCodeIn = @pAgentCodeIn
                AND (msp.wYear + msp.wMonth) = @sCurYearMth
            GROUP BY (msp.wYear + msp.wMonth)
            UNION
            SELECT 'SIOU' AS wType,
                   (msp.wYear + msp.wMonth) AS wYearMth,
                   SUM(ISNULL(SOUT.wAmountHKD, 0)) AS wAmountHKD,
                   SUM(   CASE
                              WHEN (SOUT.wReturnType = 'C') THEN
                                  ISNULL(SOUT.wAmountHKD, 0)
                              ELSE
                                  0
                          END
                      ) AS wCashRtnAmountHKD
            FROM cteAllSpecialIOUTran AS SOUT
            INNER JOIN dbo.mSettlePeriod AS msp
                ON msp.wPeriodCodeIn = SOUT.wPeriodCodeIn
            WHERE SOUT.wTranType IN ( 'SR', 'IR', 'CIR', 'TSR', 'CWR' )
                  --AND SOUT.wReturnType = 'C'
                  AND SOUT.wAgentCodeIn = @pAgentCodeIn
                  AND (msp.wYear + msp.wMonth) = @sCurYearMth
            GROUP BY (msp.wYear + msp.wMonth)
        ),
             cteReturnMSum AS
        (
            SELECT u.wYearMth,
                   SUM(   CASE
                              WHEN u.wType = 'IOU'
                                   OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN
                                  u.wAmountHKD
                              ELSE
                                  0
                          END
                      ) AS wAmountHKD,
                   SUM(   CASE
                              WHEN u.wType = 'IOU'
                                   OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN
                                  u.wCashRtnAmountHKD
                              ELSE
                                  0
                          END
                      ) AS wCashRtnAmountHKD
            FROM cteReturnM AS u
            GROUP BY u.wYearMth
        )
        UPDATE #sRtn
        SET wReturnMarkerAmountHKD = ec.wAmountHKD,
            wCashReturnMarkerAmountHKD = ec.wCashRtnAmountHKD
        FROM cteReturnMSum AS ec
        WHERE #sRtn.wYearMth = ec.wYearMth

        ------------------------------------------------------------------
        -- 本月過期次數
        ;
        WITH cteAllIOUTran AS
        (
            SELECT eit.wRefNo,
                   eit.wBPlayRefNo
            FROM dbo.eIOUTran AS eit
            UNION ALL
            SELECT vit.wRefNo,
                   vit.wBPlayRefNo
            FROM arch.vwIOUTran AS vit
        ),
             cteIOUTran AS
        (
            SELECT DISTINCT
                   cait.wRefNo
            FROM cteAllIOUTran AS cait
            WHERE ISNULL(cait.wBPlayRefNo, '') = ''
        ),
             cteExpireCount AS
        (
            SELECT CONVERT(VARCHAR(4), DATEPART(yyyy, miou.wCurDateTime)) + RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(mm, miou.wCurDateTime)), 2) AS wYearMth,
                   SUM(   CASE
                              WHEN miou.wOverdue = 'Y' THEN
                                  1
                              ELSE
                                  0
                          END
                      ) AS wExpiredCount
            FROM dbo.mAgentIOU AS miou
            INNER JOIN cteIOUTran AS ciou
                ON ciou.wRefNo = miou.wRefNo
            INNER JOIN dbo.mAgentLevel AS AL
                ON miou.wAgentCodeIn = AL.wAgentCodeIn
                   AND AL.wLvlAgentCodeIn = @pAgentCodeIn
                   AND AL.wExpireYearMth = ''
            WHERE miou.wCheckOutDateTime IS NOT NULL
                  AND @sCurYearMth = CONVERT(VARCHAR(4), DATEPART(yyyy, miou.wCurDateTime))
                                     + RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(mm, miou.wCurDateTime)), 2)
            GROUP BY CONVERT(VARCHAR(4), DATEPART(yyyy, miou.wCurDateTime)) + RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(mm, miou.wCurDateTime)), 2)
            HAVING SUM(   CASE
                              WHEN miou.wOverdue = 'Y' THEN
                                  1
                              ELSE
                                  0
                          END
                      ) > 0
        )
        UPDATE #sRtn
        SET wExpiredCount = ec.wExpiredCount
        FROM cteExpireCount AS ec
        WHERE #sRtn.wYearMth = ec.wYearMth;

        --Raito
        IF (
           (
               SELECT wMonthEndCreditAmountHKD FROM #sRtn WHERE wYearMth = @sCurYearMth
           ) > 0
           )
        BEGIN
            IF (
               (
                   SELECT ma.wType
                   FROM dbo.mAgent AS ma
                   WHERE ma.wAgentCodeIn = @pAgentCodeIn
               ) = 'AGENT'
               )
            BEGIN
                --get 本戶連下線		
                INSERT #sTmpGrpLevelList
                (
                    wAgentCodeIn,
                    wLvlAgentCodeIn,
                    wYearMth
                )
                SELECT mal.wAgentCodeIn,
                       mal.wLvlAgentCodeIn,
                       @sCurYearMth
                FROM dbo.mAgentLevel AS mal
                WHERE mal.wEffectYearMth <= @sCurYearMth
                      AND
                      (
                          mal.wExpireYearMth = ''
                          OR mal.wExpireYearMth >= @sCurYearMth
                      )
                      AND mal.wLvlAgentCodeIn = @pAgentCodeIn
                GROUP BY mal.wAgentCodeIn,
                         mal.wLvlAgentCodeIn;

                ;WITH cteRollingSUM AS
                (
                    SELECT SUM(mabrm.wRollingAPlayHKD_WithoutInstant+ mabrm.wRollingBPlayHKD_WithoutInstant + mabrm.wForeignTranHKD) AS wRollingSum,
                           mabrm.wYearMth
                    FROM dbo.mAgentBalRollingMonth AS mabrm
                    INNER JOIN #sTmpGrpLevelList AS ULL
                        ON ULL.wAgentCodeIn = mabrm.wAgentCodeIn
                           AND mabrm.wYearMth = ULL.wYearMth
                    WHERE mabrm.wYearMth = @sCurYearMth
                    GROUP BY mabrm.wYearMth
					UNION ALL
					SELECT SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate) AS wRollingSum,
							SUBSTRING(otds.wPeriodCodeIn, 4, 6) AS wYearMth
					FROM opt.eOPTranDtlSection AS otds WITH (NOLOCK)
					INNER JOIN #sCurrLst AS tcr
						ON tcr.wCurrCode = otds.wSettleCurrCode
					INNER JOIN #sTmpGrpLevelList AS ULL
						ON ULL.wAgentCodeIn = otds.wAgentCodeIn AND ULL.wYearMth = SUBSTRING(otds.wPeriodCodeIn, 4, 6)
					WHERE otds.wStatusOperate NOT IN ( '4', '9' )
						  AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
					GROUP BY SUBSTRING(otds.wPeriodCodeIn, 4, 6)
                ),
				cteTmpResult AS (
					SELECT SUM(rs.wRollingSum) AS wRollingSum,
                           rs.wYearMth FROM cteRollingSUM AS rs
						   GROUP BY rs.wYearMth
				)
                UPDATE #sRtn
                SET wRollingAndCreditRatio = ISNULL(rs.wRollingSum, 0) / wMonthEndCreditAmountHKD
                FROM cteTmpResult AS rs
                WHERE #sRtn.wYearMth = rs.wYearMth;
            END;
            ELSE
            BEGIN
                ;WITH cteRollingSUM AS
                 (
                     SELECT SUM(mabrm.wRollingAPlayHKD + mabrm.wRollingBPlayHKD) AS wRollingSum,
                            mabrm.wYearMth
                     FROM dbo.mAgentBalRollingMonth AS mabrm
                     WHERE mabrm.wYearMth = @sCurYearMth
                           AND mabrm.wAgentCodeIn = @pAgentCodeIn
                     GROUP BY mabrm.wYearMth
                 )
                UPDATE #sRtn
                SET wRollingAndCreditRatio = ISNULL(rs.wRollingSum, 0) / wMonthEndCreditAmountHKD
                FROM cteRollingSUM AS rs
                WHERE #sRtn.wYearMth = rs.wYearMth;
            END;
        END;

        --Set Previous Month
        DELETE #sTmpGrpLevelList;

        SET @sCurDateTime = DATEADD(MONTH, -1, @sCurDateTime);
        SET @sCurYearMth = FORMAT(@sCurDateTime, 'yyyyMM');
        SET @sCreditTranRuningIndex = 1;

        SELECT @sMonthStartDate = msp.wStartDate,
               @sMonthEndDate = msp.wEndDate,
               @sMonthStartDateTime = msp.wStartDateTime,
               @sMonthEndDateTime = msp.wEndDateTime
        FROM dbo.mSettlePeriod AS msp
        WHERE msp.wCompNo = 95
              AND msp.wCageCodeIn = '9500000001'
              AND msp.wYear + msp.wMonth = @sCurYearMth;
        SET @sRuningIndex = @sRuningIndex + 1;
    END;

    SELECT wYearMth,
           wHighestCreditSetAmountHKD,
           wHighestCreditUseAmountHKD,
           wMonthEndCreditAmountHKD,
           wMonthEndExpiredMarkerAmountHKD,
           wMonthEndNonExpiredMarkerAmountHKD,
           wReturnMarkerAmountHKD,
           wCashReturnMarkerAmountHKD,
           wExpiredCount,
           wRollingAndCreditRatio
    FROM #sRtn;

    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
        DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
        DROP TABLE #sCurrLst;
    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;
END;


GO
