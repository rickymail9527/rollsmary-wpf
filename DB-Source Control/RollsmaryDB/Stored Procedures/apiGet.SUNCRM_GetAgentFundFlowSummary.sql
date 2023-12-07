SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec [apiGet].[SUNCRM_GetAgentFundFlowSummary] '1000010180',''
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentFundFlowSummary] (
    @pAgentCodeIn AS VARCHAR(14),
    @pYearMth AS	 VARCHAR(6)
)
AS
--DECLARE @pAgentCodeIn AS VARCHAR(14) = '7000029673',
--        @pYearMth AS VARCHAR(6) = '201807';
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE
    (
        wChipCnt                INT,
        wWINCSAmt               NUMERIC(18, 4),
        wCSAmt                  NUMERIC(18, 4),
        wCRAmt                  NUMERIC(18, 4),
        wCSCnt                  NUMERIC(18, 4),
        wCRCnt                  NUMERIC(18, 4),
        wWINChipAmt             NUMERIC(18, 4),
        wSTORECChipAmt          NUMERIC(18, 4),
        wTtlChip                NUMERIC(18, 4),
        wIOUCnt                 INT,
        wIOUAmt                 NUMERIC(18, 4),
        wRTNCnt                 NUMERIC(18, 4),
        wWINCnt                 NUMERIC(18, 4),
        wSTORECCnt              NUMERIC(18, 4),
        wRTNAmt                 NUMERIC(18, 4),
        wWINAmt                 NUMERIC(18, 4),
        wSTORECAmt              NUMERIC(18, 4),
        wOverdueAmt             NUMERIC(18, 4),
        wNonOverdueAmt          NUMERIC(18, 4),
        wCurTtlCreditAmt        NUMERIC(18, 4),
        wTtlCreditAmtDiff       NUMERIC(18, 4),
        wCreditTranPresetCnt    NUMERIC(18, 4),
        wCreditTranPresetTtlAmt NUMERIC(18, 4),
        wCreditTranPresetAmt    NUMERIC(18, 4),
        wCreditTranCnt          NUMERIC(18, 4)
    );
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    DECLARE @sCurYearMth VARCHAR(6),
            @sCurDateTime DATETIME2(7),
            @sCurMonthStartDateTime DATETIME2(7),
            @sCurMonthEndDateTime DATETIME2(7),
            @sCurMonthStartDate DATE,
            @sCurMonthEndDate DATE,
            @sIsCurrent VARCHAR(1) = 'Y',
            @sDefaultMainCompNo INT = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001',
            @sOverdueCompareDate DATETIME2(7);

    --DECLARE @sUseArch VARCHAR(1) = 'N';
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchChipTran VARCHAR(1),
			@sUseArchIOUTran VARCHAR(1),
			@sUseArchSpecialIOUTran VARCHAR(1);	

    DECLARE @sChipCnt INT = 0,
            @sWINCSAmt NUMERIC(18, 4) = 0,
            @sCSAmt NUMERIC(18, 4) = 0,
            @sCRAmt NUMERIC(18, 4) = 0,
            @sCSCnt NUMERIC(18, 4) = 0,
            @sCRCnt NUMERIC(18, 4) = 0,
            @sTtlChip NUMERIC(18, 4) = 0,
            @sIOUCnt INT = 0,
            @sIOUAmt NUMERIC(18, 4) = 0,
            @sRTNCnt NUMERIC(18, 4) = 0,
            @sWINCnt NUMERIC(18, 4) = 0,
            @sSTORECCnt NUMERIC(18, 4) = 0,
            @sRTNAmt NUMERIC(18, 4) = 0,
            @sWINAmt NUMERIC(18, 4) = 0,
            @sSTORECAmt NUMERIC(18, 4) = 0,
            @sOverdueAmt NUMERIC(18, 4) = 0,
            @sNonOverdueAmt NUMERIC(18, 4) = 0,
            @sCurTtlCreditAmt NUMERIC(18, 4) = 0,
            @sLastMthTtlCreditAmt NUMERIC(18, 4) = 0,
            @sCreditTranPresetCnt NUMERIC(18, 4) = 0,
            @sCreditTranPresetTtlAmt NUMERIC(18, 4) = 0,
            @sCreditTranPresetMaxAmt NUMERIC(18, 4) = 0,
            @sCreditTranCnt NUMERIC(18, 4) = 0,
            @sWINChipAmt NUMERIC(18, 4),
            @sSTORECChipAmt NUMERIC(18, 4);

    SELECT @sCurYearMth = wCurYearMth,
           @sCurDateTime = wCurDateTime,
           @sCurMonthStartDate = wCurMonthStartDate,
           @sCurMonthStartDateTime = wCurMonthStartDateTime,
           @sCurMonthEndDate = wCurMonthEndDate,
           @sCurMonthEndDateTime = wCurMonthEndDateTime,
           @sIsCurrent = wIsCurrent
    FROM dbo.fnGetMD_MthPeriod(@pYearMth);

	IF ISNULL(@pYearMth, '') = '' BEGIN
	--SET @sCurYearMth = 
		SET @sCurMonthStartDate = '1900-01-01';
		SET @sCurMonthStartDateTime = '1900-01-01';
		SET @sCurMonthEndDate = dbo.fnUTC8Now()
		SET @sCurMonthEndDateTime = @sCurMonthEndDate
		SET @sIsCurrent = 'N'
	END

	--SELECT @sCurYearMth, @sCurDateTime,@sCurMonthStartDate,@sCurMonthStartDateTime,@sCurMonthEndDate,@sCurMonthEndDateTime,@sIsCurrent

    SET @sOverdueCompareDate = IIF(@sCurMonthEndDateTime > @sCurDateTime, @sCurDateTime, @sCurMonthEndDateTime);
    --PRINT @sCurDateTime;
    --PRINT @sOverdueCompareDate;

    --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthEndDate);
	SET @sTable = 'eChipTran';
	SET @sDateTime = @sCurMonthEndDate;
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchChipTran OUTPUT;	--varchar(1)

	SET @sTable = 'eIOUTran';
	SET @sDateTime = @sCurMonthEndDate;
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchIOUTran OUTPUT;	--varchar(1)

	SET @sTable = 'eSpecialIOUTran';
	SET @sDateTime = @sCurMonthEndDate;
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)


    SELECT wCurrCode,
           wFxRate
    INTO #sAllCurrLst
    FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');
    SELECT wCurr AS wCurrCode,
           wToCurr AS wToCurrCode,
           wFxRate,
           'D' AS wRateType
    INTO #sCurrRate
    FROM dbo.fnGetCurrListByDate('HKD', '', dbo.fnUTC8Now());

    WITH cteAllChipTran AS
    (
        SELECT ect.wTranType,
               ect.wStoreType,
               ect.wCashChip,
               ect.wPeriodCodeIn,
               ect.wIsInternal,
               ect.wAgentCodeIn,
               ect.wCurrCode,
               ect.wType
        FROM dbo.eChipTran AS ect
        UNION ALL
        SELECT vct.wTranType,
               vct.wStoreType,
               vct.wCashChip,
               vct.wPeriodCodeIn,
               vct.wIsInternal,
               vct.wAgentCodeIn,
               vct.wCurrCode,
               vct.wType
        FROM arch.vwChipTran AS vct
        WHERE @sUseArchChipTran = 'Y'
    ),
         cteData AS
    (
        SELECT ct.wTranType,
               ct.wStoreType,
               ct.wCashChip,
               sacl.wFxRate,
               ct.wPeriodCodeIn,
               ct.wIsInternal
        FROM cteAllChipTran AS ct
        LEFT JOIN #sAllCurrLst AS sacl
            ON sacl.wCurrCode = ct.wCurrCode
        WHERE ct.wAgentCodeIn = @pAgentCodeIn
              AND (SUBSTRING(ct.wPeriodCodeIn, 4, 6) <= @sCurYearMth OR ISNULL(@sCurYearMth,'') = '')
              AND ct.wType = 'B'
    )
    SELECT @sChipCnt = COUNT(IIF((SUBSTRING(d.wPeriodCodeIn, 4, 6) = @pYearMth OR ISNULL(@pYearMth, '') = '') AND d.wIsInternal = 'N', 1, NULL)),
           @sCSCnt
               = COUNT(IIF((SUBSTRING(d.wPeriodCodeIn, 4, 6) = @pYearMth OR ISNULL(@pYearMth, '') = '') AND d.wTranType = 'CS' AND d.wIsInternal = 'N', 1, NULL)),
           @sCRCnt
               = COUNT(IIF((SUBSTRING(d.wPeriodCodeIn, 4, 6) = @pYearMth OR ISNULL(@pYearMth, '') = '') AND d.wTranType = 'CR' AND d.wIsInternal = 'N', 1, NULL)),
           @sWINCSAmt = SUM(   IIF(
                                   (
                                       SUBSTRING(d.wPeriodCodeIn, 4, 6) = @pYearMth
                                       OR ISNULL(@pYearMth, '') = ''
                                   )
                                   AND d.wTranType = 'CS'
                                   AND d.wStoreType IN ('WIN','WIN_N')
                                   AND d.wIsInternal = 'N',
                                   d.wCashChip * d.wFxRate,
                                   0)
                           ),
           @sCSAmt = SUM(   IIF(
                                (
                                    SUBSTRING(d.wPeriodCodeIn, 4, 6) = @pYearMth
                                    OR ISNULL(@pYearMth, '') = ''
                                )
                                AND d.wTranType = 'CS'
                                AND d.wIsInternal = 'N',
                                d.wCashChip * d.wFxRate,
                                0)
                        ),
           @sCRAmt = SUM(   IIF(
                                (
                                    SUBSTRING(d.wPeriodCodeIn, 4, 6) = @pYearMth
                                    OR ISNULL(@pYearMth, '') = ''
                                )
                                AND d.wTranType = 'CR'
                                AND d.wIsInternal = 'N',
                                d.wCashChip * d.wFxRate,
                                0)
                        ),
           @sWINChipAmt = SUM(   IIF(
                                     /*
                                     	(
                                     	                                         SUBSTRING(d.wPeriodCodeIn, 4, 6) <= @pYearMth
                                     	                                         OR ISNULL(@pYearMth, '') = ''
                                     	                                     )
                                     	                                     AND
                                     */ d.wStoreType IN ('WIN','WIN_N')
                                     /*AND d.wIsInternal = 'N'*/,
                                     d.wCashChip * d.wFxRate * IIF(d.wTranType = 'CR', -1, 1),
                                     0)
                             ),
           @sSTORECChipAmt = SUM(   IIF(
                                        /*
                                        	(
                                        	                                            SUBSTRING(d.wPeriodCodeIn, 4, 6) <= @pYearMth
                                        	                                            OR ISNULL(@pYearMth, '') = ''
                                        	                                        )
                                        	                                        AND
                                        */ d.wStoreType IN ('STORE_C','STORE_C_N')
                                        /*AND d.wIsInternal = 'N'*/,
                                        d.wCashChip * d.wFxRate * IIF(d.wTranType = 'CR', -1, 1),
                                        0)
                                ),
           @sTtlChip = SUM(IIF(d.wTranType = 'CS', d.wCashChip * d.wFxRate, 0)) - SUM(IIF(d.wTranType = 'CR', d.wCashChip * d.wFxRate, 0))
    FROM cteData AS d;

    --SELECT SUM(mab.wStoreCashChip * sacl.wFxRate) AS wTtlAmt
    --FROM dbo.mAgentBal AS mab
    --LEFT JOIN #sAllCurrLst AS sacl ON sacl.wCurrCode = mab.wCurrCode
    --WHERE mab.wAgentCodeIn = @pAgentCodeIn;

    WITH cteAllIOU AS
    (
        SELECT eit.wAgentCodeIn,
               eit.wCheckOutDateTime,
               eit.wCurDateTime,
               eit.wRefNo,
               eit.wTranType,
               eit.wCurrCode,
               eit.wAmount,
               eit.wTotSetAmt,
               eit.wIOUType,
               eit.wReturnType,
               eit.wFxRate,
               eit.wRateType,
               eit.wLastSettleDate,
               eit.wCreditDay,
               eit.wStatus
        FROM dbo.eIOUTran AS eit
        UNION ALL
        SELECT vit.wAgentCodeIn,
               vit.wCheckOutDateTime,
               vit.wCurDateTime,
               vit.wRefNo,
               vit.wTranType,
               vit.wCurrCode,
               vit.wAmount,
               vit.wTotSetAmt,
               vit.wIOUType,
               vit.wReturnType,
               vit.wFxRate,
               vit.wRateType,
               vit.wLastSettleDate,
               vit.wCreditDay,
               vit.wStatus
        FROM arch.vwIOUTran AS vit
        WHERE @sUseArchIOUTran = 'Y'
    ),
         cteAllSIOU AS
    (
        SELECT esit.wAgentCodeIn,
               esit.wCheckOutDateTime,
               esit.wCurDateTime,
               esit.wRefNo,
               esit.wTranType,
               esit.wCurrCode,
               esit.wAmount,
               esit.wTotSetAmt,
               esit.wType,
               esit.wReturnType,
               esit.wFxRate,
               esit.wRateType,
               esit.wLastSettleDate,
               esit.wCreditDay,
               esit.wStatus
        FROM dbo.eSpecialIOUTran AS esit
        UNION ALL
        SELECT vsit.wAgentCodeIn,
               vsit.wCheckOutDateTime,
               vsit.wCurDateTime,
               vsit.wRefNo,
               vsit.wTranType,
               vsit.wCurrCode,
               vsit.wAmount,
               vsit.wTotSetAmt,
               vsit.wType,
               vsit.wReturnType,
               vsit.wFxRate,
               vsit.wRateType,
               vsit.wLastSettleDate,
               vsit.wCreditDay,
               vsit.wStatus
        FROM arch.vwSpecialIOUTran AS vsit
        WHERE @sUseArchSpecialIOUTran = 'Y'
    ),
         cteData AS
    (
        SELECT iou.wRefNo,
               iou.wTranType,
               iou.wCurrCode,
               iou.wAmount * (CASE
                                  WHEN ISNULL(iou.wRateType, 'D') = 'D' THEN
                                      1 / ISNULL(scr.wFxRate, 1)
                                  ELSE
                                      iou.wFxRate
                              END
                             ) AS wAmountHKD,
               iou.wIOUType,
               iou.wReturnType
        FROM cteAllIOU AS iou
        LEFT JOIN #sCurrRate AS scr
            ON iou.wCurrCode = scr.wToCurrCode
        WHERE iou.wAgentCodeIn = @pAgentCodeIn
              AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)
              BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
        UNION
        SELECT siou.wRefNo,
               siou.wTranType,
               siou.wCurrCode,
               siou.wAmount * (CASE
                                   WHEN ISNULL(siou.wRateType, 'D') = 'D' THEN
                                       1 / ISNULL(scr.wFxRate, 1)
                                   ELSE
                                       siou.wFxRate
                               END
                              ) AS wAmountHKD,
               siou.wType,
               siou.wReturnType
        FROM cteAllSIOU AS siou
        LEFT JOIN #sCurrRate AS scr
            ON siou.wCurrCode = scr.wToCurrCode
        WHERE siou.wAgentCodeIn = @pAgentCodeIn
              AND ISNULL(siou.wCheckOutDateTime, siou.wCurDateTime)
              BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
    ),
         cteMR_TypeReturn AS
    (
        SELECT d.wRefNo,
               d.wIOUAmountHKD,
               d.wAmountHKD
        FROM
        (
            SELECT iou.wRefNo,
                   iou.wTranType,
                   iou.wCurrCode,
                   d.wAmountHKD AS wIOUAmountHKD,
                   iou.wAmount * (CASE
                                      WHEN ISNULL(iou.wRateType, 'D') = 'D' THEN
                                          1 / ISNULL(scr.wFxRate, 1)
                                      ELSE
                                          iou.wFxRate
                                  END
                                 ) AS wAmountHKD,
                   iou.wIOUType,
                   iou.wReturnType
            FROM cteData AS d
            INNER JOIN cteAllIOU AS iou
                ON iou.wRefNo = d.wRefNo
                   AND iou.wTranType IN ( 'SR', 'IR', 'CIR','PR' )
            LEFT JOIN #sCurrRate AS scr
                ON iou.wCurrCode = scr.wToCurrCode
            WHERE d.wTranType LIKE '%O%'
                  AND iou.wReturnType IN ( 'R', 'M' )
            UNION
            SELECT siou.wRefNo,
                   siou.wTranType,
                   siou.wCurrCode,
                   d.wAmountHKD AS wIOUAmountHKD,
                   siou.wAmount * (CASE
                                       WHEN ISNULL(siou.wRateType, 'D') = 'D' THEN
                                           1 / ISNULL(scr.wFxRate, 1)
                                       ELSE
                                           siou.wFxRate
                                   END
                                  ) AS wAmountHKD,
                   siou.wType,
                   siou.wReturnType
            FROM cteData AS d
            INNER JOIN cteAllSIOU AS siou
                ON siou.wRefNo = d.wRefNo
                   AND siou.wTranType IN ( 'SR', 'IR', 'CIR' )
            LEFT JOIN #sCurrRate AS scr
                ON siou.wCurrCode = scr.wToCurrCode
            WHERE d.wTranType LIKE '%O%'
                  AND siou.wReturnType IN ( 'R', 'M' )
        ) AS d
    ),
         cteOverdueData AS
    (
        SELECT iou.wAgentCodeIn,
               iou.wRefNo,
               (iou.wAmount - iou.wTotSetAmt) * (CASE
                                                     WHEN ISNULL(iou.wRateType, 'D') = 'D' THEN
                                                         1 / ISNULL(scr.wFxRate, 1)
                                                     ELSE
                                                         iou.wFxRate
                                                 END
                                                ) AS wAmountHKD,
               (CASE
                    WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sOverdueCompareDate
                         AND iou.wCheckOutDateTime IS NOT NULL THEN
                        'Y'
                    ELSE
                        'N'
                END
               ) AS wIsOverdue,
               iou.wCurDateTime,
               ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS wCheckOutDateTime,
               iou.wLastSettleDate,
               iou.wCreditDay,
               iou.wStatus,
               (DATEDIFF(DAY, iou.wCurDateTime, @sOverdueCompareDate) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
        FROM cteAllIOU AS iou WITH (NOLOCK)
        LEFT JOIN #sCurrRate AS scr
            ON iou.wCurrCode = scr.wToCurrCode
        WHERE iou.wTranType IN ( 'SO', 'IO', 'CIO','PO' )
              AND
              (
                  ISNULL(iou.wLastSettleDate, '1900-01-01') > @sOverdueCompareDate
                  OR iou.wStatus = 'O'
              )
              AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < @sOverdueCompareDate
              AND iou.wAgentCodeIn = @pAgentCodeIn
        UNION
        SELECT iou.wAgentCodeIn,
               iou.wRefNo,
               (iou.wAmount - iou.wTotSetAmt) * (CASE
                                                     WHEN ISNULL(iou.wRateType, 'D') = 'D' THEN
                                                         1 / ISNULL(scr.wFxRate, 1)
                                                     ELSE
                                                         iou.wFxRate
                                                 END
                                                ) AS wAmountHKD,
               (CASE
                    WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sOverdueCompareDate
                         AND iou.wCheckOutDateTime IS NOT NULL THEN
                        'Y'
                    ELSE
                        'N'
                END
               ) AS wIsOverdue,
               iou.wCurDateTime,
               ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS wCheckOutDateTime,
               iou.wLastSettleDate,
               iou.wCreditDay,
               iou.wStatus,
               (DATEDIFF(DAY, iou.wCurDateTime, @sOverdueCompareDate) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
        FROM cteAllSIOU AS iou WITH (NOLOCK)
        LEFT JOIN #sCurrRate AS scr
            ON iou.wCurrCode = scr.wToCurrCode
        WHERE iou.wTranType IN ( 'SO', 'IO', 'CIO' )
              AND
              (
                  ISNULL(iou.wLastSettleDate, '1900-01-01') > @sOverdueCompareDate
                  OR iou.wStatus = 'O'
              )
              AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < @sOverdueCompareDate
              AND iou.wAgentCodeIn = @pAgentCodeIn
    ),
         cteTmpResult AS
    (
        SELECT COUNT(IIF(d.wTranType LIKE '%O%' AND d.wAmountHKD - ISNULL(tr.wAmountHKD, 0) <> 0, 1, NULL)) AS wIOUCnt,
               SUM(IIF(d.wTranType LIKE '%O%', d.wAmountHKD - ISNULL(tr.wAmountHKD, 0), 0)) AS wIOUAmt,
               COUNT(IIF(d.wTranType LIKE '%R%' AND d.wReturnType IN ( 'W', 'S', 'C', 'T' ), 1, NULL)) AS wRTNCnt,
               COUNT(IIF(d.wTranType LIKE '%R%' AND d.wReturnType IN ( 'W', 'S' ), 1, NULL)) AS wWINCnt,
               COUNT(IIF(d.wTranType LIKE '%R%' AND d.wReturnType IN ('C','T'), 1, NULL)) AS wSTORECCnt,
               SUM(IIF(d.wTranType LIKE '%R%' AND d.wReturnType IN ( 'W', 'S', 'C', 'T' ), d.wAmountHKD, 0)) AS wRTNAmt,
               SUM(IIF(d.wTranType LIKE '%R%' AND d.wReturnType IN ( 'W', 'S' ), d.wAmountHKD, 0)) AS wWINAmt,
               SUM(IIF(d.wTranType LIKE '%R%' AND d.wReturnType IN ('C','T'), d.wAmountHKD, 0)) AS wSTORECAmt
        FROM cteData AS d
        LEFT JOIN cteMR_TypeReturn AS tr
            ON tr.wRefNo = d.wRefNo
               AND d.wTranType LIKE '%O%'
    ),
         cteOverdueResult AS
    (
        SELECT ISNULL(SUM(IIF(odd.wIsOverdue = 'Y', odd.wAmountHKD, 0)), 0) AS wOverdueAmt,
               ISNULL(SUM(IIF(odd.wIsOverdue = 'N', odd.wAmountHKD, 0)), 0) AS wNonOverdueAmt
        FROM cteOverdueData AS odd
    )
    SELECT @sIOUCnt = r.wIOUCnt,
           @sIOUAmt = r.wIOUAmt,
           @sRTNCnt = r.wRTNCnt,
           @sWINCnt = r.wWINCnt,
           @sSTORECCnt = r.wSTORECCnt,
           @sRTNAmt = r.wRTNAmt,
           @sWINAmt = r.wWINAmt,
           @sSTORECAmt = r.wSTORECAmt,
           @sOverdueAmt = cor.wOverdueAmt,
           @sNonOverdueAmt = cor.wNonOverdueAmt
    FROM cteTmpResult AS r
    INNER JOIN cteOverdueResult AS cor
        ON 1 = 1;

    SELECT @sCurTtlCreditAmt
        = ISNULL(mac.wCreditAmt, 0) + ISNULL(mac.wCapitalAmt, 0) + ISNULL(mac.wMthInterestAmt, 0) + ISNULL(mac.wCreditCapitalAmt, 0)
          + ISNULL(mac.wMasterCasinoCreditAmt, 0) + ISNULL(mac.wCashLoanAmt, 0)
    FROM dbo.mAgentCredit AS mac
    WHERE mac.wAgentCodeIn = @pAgentCodeIn
          AND
          (
              (
                  mac.wDate = @sCurMonthEndDate
                  AND mac.wType = 'DATE'
              )
              OR
              (
                  @sCurMonthEndDate >= @sCurDateTime
                  AND mac.wType = 'LIVE'
              )
          );

    SELECT @sLastMthTtlCreditAmt
        = ISNULL(mac.wCreditAmt, 0) + ISNULL(mac.wCapitalAmt, 0) + ISNULL(mac.wMthInterestAmt, 0) + ISNULL(mac.wCreditCapitalAmt, 0)
          + ISNULL(mac.wMasterCasinoCreditAmt, 0) + ISNULL(mac.wCashLoanAmt, 0)
    FROM dbo.mAgentCredit AS mac
    WHERE mac.wAgentCodeIn = @pAgentCodeIn
          AND
          (
              mac.wDate = DATEADD(DAY, -1, @sCurMonthStartDate)
              AND mac.wType = 'DATE'
          );

    SELECT @sCreditTranPresetCnt = ISNULL(COUNT(1), 0),
           @sCreditTranPresetTtlAmt = ISNULL(SUM(ectp.wCreditCapitalAmt * sacl.wFxRate), 0),
           @sCreditTranPresetMaxAmt = ISNULL(MAX(ectp.wCreditCapitalAmt * sacl.wFxRate), 0)
    FROM dbo.eCreditTranPreset AS ectp
    LEFT JOIN #sAllCurrLst AS sacl
        ON sacl.wCurrCode = ectp.wCurrCode
    WHERE ectp.wAgentCodeIn = @pAgentCodeIn
          AND ectp.wCreditStartDate
          BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate;

    SELECT @sCreditTranCnt = ISNULL(COUNT(1), 0)
    FROM dbo.eCreditTran AS ect
    WHERE ect.wAgentCodeIn = @pAgentCodeIn
          AND ect.wCurDateTime
          BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate;

    SELECT ISNULL(@sChipCnt, 0) AS wChipCnt,
           ISNULL(@sWINCSAmt, 0) AS wWINCSAmt,
           ISNULL(@sCSAmt, 0) AS wCSAmt,
           ISNULL(@sCRAmt, 0) AS wCRAmt,
           ISNULL(@sCSCnt, 0) AS wCSCnt,
           ISNULL(@sCRCnt, 0) AS wCRCnt,
           ISNULL(@sWINChipAmt, 0) AS wWINChipAmt,
           ISNULL(@sSTORECChipAmt, 0) AS wSTORECChipAmt,
           ISNULL(@sTtlChip, 0) AS wTtlChip,
           ISNULL(@sIOUCnt, 0) AS wIOUCnt,
           ISNULL(@sIOUAmt, 0) AS wIOUAmt,
           ISNULL(@sRTNCnt, 0) AS wRTNCnt,
           ISNULL(@sWINCnt, 0) AS wWINCnt,
           ISNULL(@sSTORECCnt, 0) AS wSTORECCnt,
           ISNULL(@sRTNAmt, 0) AS wRTNAmt,
           ISNULL(@sWINAmt, 0) AS wWINAmt,
           ISNULL(@sSTORECAmt, 0) AS wSTORECAmt,
           ISNULL(@sOverdueAmt, 0) AS wOverdueAmt,
           ISNULL(@sNonOverdueAmt, 0) AS wNonOverdueAmt,
           ISNULL(@sCurTtlCreditAmt, 0) AS wCurTtlCreditAmt,
           ISNULL(@sCurTtlCreditAmt, 0) - ISNULL(@sLastMthTtlCreditAmt, 0) AS wTtlCreditAmtDiff,
           ISNULL(@sCreditTranPresetCnt, 0) AS wCreditTranPresetCnt,
           ISNULL(@sCreditTranPresetTtlAmt, 0) AS wCreditTranPresetTtlAmt,
           ISNULL(@sCreditTranPresetMaxAmt, 0) AS wCreditTranPresetAmt,
           ISNULL(@sCreditTranCnt, 0) AS wCreditTranCnt;

    IF OBJECT_ID('tempdb..#sAllCurrLst') IS NOT NULL
        DROP TABLE #sAllCurrLst;
    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;

END;









GO
