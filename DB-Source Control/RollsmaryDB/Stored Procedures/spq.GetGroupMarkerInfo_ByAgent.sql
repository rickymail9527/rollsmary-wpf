SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetGroupMarkerInfo_ByAgent]
    @pAgentCodeIn VARCHAR(14),
    @pCompNo INT,
    @pYearMth VARCHAR(6)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    SELECT fgclbd.wCurr,
           fgclbd.wCName,
           fgclbd.wEName,
           fgclbd.wFxRate,
           fgclbd.wFxRateDivide,
           fgclbd.wToCurr
    INTO #sCurrLst
    FROM dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now()) AS fgclbd;

    WITH cteAllCreditTran
    AS (SELECT RowID,
               wAgentCodeIn,
               wExtGrpCreditAmt,
               wCurrCode,
               wStatus
        FROM dbo.eCreditTran AS ect WITH (NOLOCK)
    -- UNION ALL
    -- SELECT RowID, wAgentCodeIn, wExtGrpCreditAmt, wCurrCode, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
    ),
         cteCreditAmt
    AS (SELECT ISNULL(SUM(ect.wExtGrpCreditAmt * cr.wFxRate), 0) AS wCreditAmt
        FROM cteAllCreditTran AS ect
            LEFT JOIN #sCurrLst cr
                ON cr.wCurr = ect.wCurrCode
        WHERE ect.wStatus = 'O'
              AND ect.wAgentCodeIn = @pAgentCodeIn
         --AND ect.wCompNo = @pCompNo
         ),
         cteAllRollTran
    AS (SELECT wAgentCodeIn,
               wWinLoss,
               wCageCodeIn,
               wCurrCode,
               wPeriodCodeIn,
               wShowType
        FROM arch.vwRollTran WITH (NOLOCK)
        UNION ALL
        SELECT wAgentCodeIn,
               wWinLoss,
               wCageCodeIn,
               wCurrCode,
               wPeriodCodeIn,
               wShowType
        FROM dbo.eRollTran WITH (NOLOCK)),
         cteWinLoss
    AS (SELECT ISNULL(SUM(ert.wWinLoss * cr.wFxRate), 0) AS wWinLoss
        FROM cteAllRollTran AS ert WITH (NOLOCK)
            INNER JOIN dbo.mSettlePeriod AS msp
                ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
                   AND msp.wYear + msp.wMonth = @pYearMth
                   AND msp.wCageCodeIn = ert.wCageCodeIn
            LEFT JOIN #sCurrLst cr
                ON cr.wCurr = ert.wCurrCode
        WHERE ert.wShowType = 'BG'
              --AND ert.wCompNo = @pCompNo
              AND ert.wAgentCodeIn = @pAgentCodeIn),
         cteAllCapitalTran
    AS (SELECT RowID,
               wAgentCodeIn,
               wType,
               wCurrCode,
               wAmount,
               wTranType
        FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wAgentCodeIn,
               wType,
               wCurrCode,
               wAmount,
               wTranType
        FROM arch.vwCapitalTran AS vct WITH (NOLOCK)),
         cteGroupMarkerAmt
    AS (SELECT ISNULL(SUM(   ect.wAmount * (CASE
                                                WHEN ect.wTranType = 'CS' THEN
                                                    1
                                                ELSE
                                                    -1
                                            END
                                           ) * cr.wFxRate
                         ),
                      0
                     ) AS wGroupMarkerAmt
        FROM cteAllCapitalTran AS ect
            LEFT JOIN #sCurrLst cr
                ON cr.wCurr = ect.wCurrCode
        WHERE ect.wType = 'G'
              AND ect.wAgentCodeIn = @pAgentCodeIn
         --AND ect.wCompNo = @pCompNo
         )
    SELECT @pAgentCodeIn AS wAgentCodeIn,
           ma.wAgentCode_Display,
           ma.wAgentCode_Old,
           ma.wCName AS wAgentCName,
           @pCompNo AS wCompNo,
           cteCreditAmt.wCreditAmt,
           cteWinLoss.wWinLoss,
           cteGroupMarkerAmt.wGroupMarkerAmt,
           (cteCreditAmt.wCreditAmt + cteGroupMarkerAmt.wGroupMarkerAmt) AS wRemainCreditAmt
    FROM dbo.mAgent AS ma,
         cteCreditAmt,
         cteGroupMarkerAmt,
         cteWinLoss
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
        DROP TABLE #sCurrLst;


END;






GO
