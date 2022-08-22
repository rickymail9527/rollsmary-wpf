SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4CreditHistory]
(
    @pAgentCodeIn AS VARCHAR(14),
    @pYearMth AS     VARCHAR(6)

/*		客戶報表V4 - 批額年資 + 長期批額＋3個月臨時批額記錄
		Remark:
		Clone from [spq].[GetMDCreditHistory]

		EXEC [spq].[GetRptMDV4CreditHistory] '1000010180', '201810'
	*/
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteData AS
    (
        SELECT ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCapitalAmt, 0) + ISNULL(ect.wForeignCapitalAmt, 0)
               + ISNULL(ect.wMasterCasinoCreditAmt, 0) + ISNULL(ect.wMthInterestAmt, 0) + ISNULL(ect.wPokerCreditAmt,0) AS wTotalAmt,
               ISNULL(ect.wCreditAmtDiff, 0) + ISNULL(ect.wCreditCapitalAmtDiff, 0) + ISNULL(ect.wCapitalAmtDiff, 0) + ISNULL(ect.wForeignCapitalAmtDiff, 0)
               + ISNULL(ect.wMasterCasinoCreditAmtDiff, 0) + ISNULL(ect.wMthInterestAmtDiff, 0) + ISNULL(ect.wPokerCreditAmtDiff,0) AS wTotalAmtDiff,
               ISNULL(ect.wCreditAmt, 0) AS wCreditAmt,
               ISNULL(ect.wCreditCapitalAmt, 0) - ISNULL(ect.wCreditPresetAmt, 0) AS wCreditCapitalAmt,
               ISNULL(ect.wCapitalAmt, 0) AS wCapitalAmt,
               ISNULL(ect.wForeignCapitalAmt, 0) AS wForeignCapitalAmt,
               ISNULL(ect.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt,
               ISNULL(ect.wMthInterestAmt, 0) AS wMthInterestAmt,
			   ISNULL(ect.wPokerCreditAmt,0) AS wPokerCreditAmt,
               ISNULL(ect.wCreditPresetAmt, 0) AS wCreditCapitalPresetAmt,
               ect.wCurrCode,
               ect.wCreateDate,
               ect.wCurDateTime,
               ect.wURemark,
               ISNULL(ectp.wCreditStartDate, ect.wCreateDate) AS wCreditStartDate,
               ectp.wCreditEndDate AS wCreditEndDate,
			   IIF(msp.wYear + msp.wMonth BETWEEN dbo.fnAddYearMth(@pYearMth, -2) AND @pYearMth, 'Y', 'N') AS wPresetWithinThreeMth
        FROM dbo.eCreditTran AS ect
		INNER JOIN dbo.mSettlePeriod AS msp ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
        LEFT JOIN dbo.eCreditTranPreset AS ectp
            ON ectp.wCreditTranRefRID = ect.RowID
        WHERE ect.wAgentCodeIn = @pAgentCodeIn
    ),
         cteOtherData AS
    (
        SELECT DATEDIFF(MONTH, MIN(d.wCreditStartDate), dbo.fnUTC8Now()) AS wPeriod_Mth,
               COUNT(IIF(d.wTotalAmtDiff > 0, 1, NULL)) AS wCreditIncreaseCnt,
               COUNT(IIF(d.wTotalAmtDiff < 0, 1, NULL)) AS wCreditDecreaseCnt,
               COUNT(IIF(d.wCreditCapitalPresetAmt > 0, 1, NULL)) AS wCreditPresetCnt,
               COUNT(IIF(d.wURemark LIKE '%PAUSE%', 1, NULL)) AS wStopMCnt
        FROM cteData AS d
    ),
         cteTmpResult AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY d.wCurrCode
                                  ORDER BY d.wCreditStartDate,
                                           d.wCurDateTime
                                 ) AS RN,
               CAST(d.wTotalAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wTotalAmtHKD,
               CAST(d.wTotalAmtDiff * fgcla.wFxRate AS NUMERIC(18, 4)) AS wTotalAmtDiffHKD,
               CAST(d.wCreditAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wCreditAmtHKD,
               CAST(d.wCreditCapitalAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wCreditCapitalAmtHKD,
               CAST(d.wCapitalAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wCapitalAmtHKD,
               CAST(d.wForeignCapitalAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wForeignCapitalAmtHKD,
               CAST(d.wMasterCasinoCreditAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wMasterCasinoCreditAmtHKD,
               CAST(d.wMthInterestAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wMthInterestAmtHKD,
			   CAST(d.wPokerCreditAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wPokerCreditAmtHKD,
               CAST(d.wCreditCapitalPresetAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wCreditCapitalPresetAmtHKD,
               d.wCurrCode,
               d.wCreateDate,
               d.wCurDateTime,
               d.wURemark,
               d.wCreditStartDate,
               d.wCreditEndDate,
               od.wPeriod_Mth,
               od.wCreditIncreaseCnt,
               od.wCreditDecreaseCnt,
               od.wCreditPresetCnt,
               od.wStopMCnt,
			   d.wPresetWithinThreeMth
        FROM cteData AS d
        LEFT JOIN cteOtherData AS od
            ON 1 = 1
        LEFT JOIN dbo.fnGetCurrList_All('', 'HKD', @pYearMth, '') AS fgcla
            ON fgcla.wCurrCode = d.wCurrCode
    ) /*,
       	    cteIsFirst AS
           (
       	   SELECT DISTINCT
       		  CAST(0 AS BIGINT) AS RN,
       		  CAST(0 AS NUMERIC(18, 4)) AS wTotalAmtHKD,
       		  r.wCurrCode,
       		  'N' AS wIsFirst
       	   FROM cteTmpResult AS r
       	   UNION ALL
       	   SELECT
       		  tr.RN,
       		  tr.wTotalAmtHKD,
       		  tr.wCurrCode,
       		  IIF(f.wTotalAmtHKD = 0 AND tr.wTotalAmtHKD > 0, 'Y', 'N') AS wIsFirst
       	   FROM cteIsFirst AS f
       	   INNER JOIN cteTmpResult AS tr ON tr.RN = f.RN + 1
       								 AND tr.wCurrCode = f.wCurrCode
           )*/
    SELECT r.wTotalAmtHKD,
           r.wTotalAmtDiffHKD,
           r.wCreditAmtHKD,
           r.wCreditCapitalAmtHKD,
           r.wCapitalAmtHKD,
           r.wForeignCapitalAmtHKD,
           r.wMasterCasinoCreditAmtHKD,
           r.wMthInterestAmtHKD,
		   r.wPokerCreditAmtHKD,
           IIF(r.wPresetWithinThreeMth = 'Y', r.wCreditCapitalPresetAmtHKD, 0) AS wCreditCapitalPresetAmtHKD,
           r.wCurrCode,
           mc.wCName AS wCurrCName,
           r.wCreateDate,
           r.wCurDateTime,
           r.wURemark,
           CAST(r.wCurDateTime AS DATE) AS wCreditStartDate, --r.wCreditStartDate,
           r.wCreditEndDate,
           r.wPeriod_Mth,
           r.wCreditIncreaseCnt,
           r.wCreditDecreaseCnt,
           r.wCreditPresetCnt,
           r.wStopMCnt,
           IIF(r.RN = 1, 'Y', 'N') AS wIsFirst,
           ma.wCreateDate AS wAgentCreateDate		   
    FROM cteTmpResult AS r
    INNER JOIN dbo.mAgent AS ma
        ON ma.wAgentCodeIn = @pAgentCodeIn
    LEFT JOIN dbo.mCurrency AS mc
        ON mc.wCurrCode = r.wCurrCode
    --INNER JOIN cteIsFirst AS f ON f.RN = r.RN
    --		    AND f.wCurrCode = r.wCurrCode
    ORDER BY /*r.wCreditStartDate DESC,*/
        r.wCurDateTime DESC
    OPTION (MAXRECURSION 0);
END;





GO
