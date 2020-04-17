SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranMthForOpenTranRequest]
(
    @pAgentCodeIn VARCHAR(14),
    @pYearMthFrom VARCHAR(6),
    @pYearMthTo VARCHAR(6),
    @pPaidCompNo INT,
    @pPaidCageCodeIn VARCHAR(14),
    @pPageSize INT = 20,
    @pPageNum INT = 1
)
AS
BEGIN
    SET NOCOUNT ON;

    --DECLARE @sUseArch VARCHAR(1);
    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMthTo, '01'));
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMthTo, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

    SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
    SET @pYearMthFrom = ISNULL(@pYearMthFrom, '');
    SET @pYearMthTo = ISNULL(@pYearMthTo, '');
    SET @pPaidCompNo = ISNULL(@pPaidCompNo, 0);
    SET @pPaidCageCodeIn = ISNULL(@pPaidCageCodeIn, '');

    WITH cteAllSettleTran
    AS (SELECT est.wYearMth,
               est.wAgentCodeIn,
               est.wStatus,
               est.wPaidCompNo,
               est.wPaidCageCodeIn,
               est.wSettleLineGrp,
               est.wRecBy,
               est.wRemark,
               est.wUpdBy,
               est.wUpdDt,
               est.wCentralUpdBy,
               est.wCustomerRid,
               est.wGuid,
               est.wSettleTranNo
        FROM dbo.eSettleTran AS est
        UNION ALL
        SELECT vst.wYearMth,
               vst.wAgentCodeIn,
               vst.wStatus,
               vst.wPaidCompNo,
               vst.wPaidCageCodeIn,
               vst.wSettleLineGrp,
               vst.wRecBy,
               vst.wRemark,
               vst.wUpdBy,
               vst.wUpdDt,
               vst.wCentralUpdBy,
               vst.wCustomerRid,
               vst.wGuid,
               vst.wSettleTranNo
        FROM arch.vwSettleTran AS vst
        WHERE @sUseArchSettleTran = 'Y'),
         cteAllSettleTranDtlSum
    AS (SELECT RowID,
               wComm,
               wGuid,
               wAgentCodeIn,
               wSettleTranNo,
               wTranType,
               wSettleCurrCode
        FROM dbo.eSettleTranDtlSum AS estds WITH
            (NOLOCK)
        UNION ALL
        SELECT RowID,
               wComm,
               wGuid,
               wAgentCodeIn,
               wSettleTranNo,
               wTranType,
               wSettleCurrCode
        FROM arch.vwSettleTranDtlSum AS vstds WITH
            (NOLOCK)),
         cteAllIOUPenalty
    AS (SELECT wInAmtHKD,
               wTotSettleAmtHKD,
               wAgentCodeIn,
               wActionType,
               wStatus,
               wDisable_Permanent,
               wDisable_Current,
               wMType
        FROM dbo.eIOUPenalty AS eip
        UNION ALL
        SELECT wInAmtHKD,
               wTotSettleAmtHKD,
               wAgentCodeIn,
               wActionType,
               wStatus,
               wDisable_Permanent,
               wDisable_Current,
               wMType
        FROM arch.vwIOUPenalty AS vip),
         tResult
    AS (SELECT cst.wYearMth,
               cst.wAgentCodeIn,
               cst.wStatus,
               cst.wPaidCompNo,
               cst.wSettleLineGrp,
               cst.wRecBy,
               cst.wUpdBy,
               cst.wUpdDt,
               cst.wCentralUpdBy,
               cst.wRemark,
               cst.wPaidCageCodeIn,
               cst.wCustomerRid,
               cst.wGuid,
               SUM(   CASE
                          WHEN estds.wTranType = 'H_Paid' THEN
                              estds.wComm * mcp.wFxRate
                          ELSE
                              0
                      END
                  ) AS wRealCommissionCutoffHKD,
               ma.wCName AS wAgentCName,
               (CASE
                    WHEN cst.wCustomerRid IS NULL THEN
                        cst.wRecBy
                    ELSE
                        cust.wCustCName
                END
               ) AS wRecByCName,
               ISNULL(SUM(iou.wAmountHKD - iou.wTotSetAmtHKD), 0) AS wIOUAmt,
               ISNULL(SUM((ioup.wInAmtHKD - ioup.wTotSettleAmtHKD)), 0) AS wIOUPenaltyAmt
        FROM cteAllSettleTran cst
            LEFT JOIN cteAllSettleTranDtlSum estds
                ON cst.wGuid = estds.wGuid
                   AND cst.wAgentCodeIn = estds.wAgentCodeIn
                   AND cst.wSettleTranNo = estds.wSettleTranNo
                   AND estds.wTranType = 'H_Paid'
            LEFT JOIN
            (
                SELECT *
                FROM dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
            ) mcp
                ON estds.wSettleCurrCode = mcp.wCurr
            LEFT JOIN dbo.mAgent ma
                ON ma.wAgentCodeIn = cst.wAgentCodeIn
            LEFT JOIN dbo.mCustomer cust
                ON cst.wCustomerRid = cust.RowID
            LEFT JOIN dbo.eIOUTran iou
                ON iou.wAgentCodeIn = cst.wAgentCodeIn
                   AND iou.wTranType IN ( 'IO', 'SO', 'CIO' , 'PO')
                   AND iou.wStatus = 'O'
            LEFT JOIN cteAllIOUPenalty ioup
                ON ioup.wAgentCodeIn = cst.wAgentCodeIn
                   AND ISNULL(ioup.wActionType, '') = ''
                   AND ioup.wStatus = 'O'
                   AND ioup.wDisable_Permanent != 1
                   AND ioup.wDisable_Current != 1
                   AND ISNULL(ioup.wMType, 'IOU') = 'IOU'
        WHERE (cst.wStatus = 'O')
              AND
              (
                  @pAgentCodeIn = ''
                  OR cst.wAgentCodeIn = @pAgentCodeIn
              )
              AND (cst.wYearMth
              BETWEEN @pYearMthFrom AND @pYearMthTo
                  )
              AND
              (
                  @pPaidCompNo = ''
                  OR cst.wPaidCompNo = @pPaidCompNo
              )
              AND
              (
                  @pPaidCageCodeIn = ''
                  OR cst.wPaidCompNo = @pPaidCageCodeIn
              )
        GROUP BY cst.wYearMth,
                 cst.wAgentCodeIn,
                 cst.wStatus,
                 cst.wPaidCompNo,
                 cst.wSettleLineGrp,
                 cst.wRecBy,
                 cst.wUpdBy,
                 cst.wUpdDt,
                 cst.wCentralUpdBy,
                 cst.wRemark,
                 cst.wPaidCageCodeIn,
                 cst.wCustomerRid,
                 cst.wGuid,
                 ma.wCName,
                 (CASE
                      WHEN cst.wCustomerRid IS NULL THEN
                          cst.wRecBy
                      ELSE
                          cust.wCustCName
                  END
                 )
        HAVING SUM(   CASE
                          WHEN estds.wTranType = 'H_Paid' THEN
                              estds.wComm * mcp.wFxRate
                          ELSE
                              0
                      END
                  ) > 0),
         tCount
    AS (SELECT wCnt = COUNT(*)
        FROM tResult)
    SELECT t.*,
           tCount.wCnt
    FROM tResult t,
         tCount
    ORDER BY t.wYearMth OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);
END;
GO
