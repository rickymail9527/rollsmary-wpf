SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCounterRollingPrincipalDtlForRollingCentre] (@pBatchGuid VARCHAR(30), @pTranNo AS VARCHAR(14))
AS

--DECLARE

--	@pBatchGuid VARCHAR(30) = '20190424124605873_2900_CRL'
--	,@pTranNo AS 	VARCHAR(14) = '29000000010027'
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    WITH cteAllRollTran
    AS (SELECT wTranNo,
               wCardCode
        FROM arch.vwRollTran WITH (NOLOCK)
		WHERE wTranNo = @pTranNo
        UNION ALL
        SELECT wTranNo,
               wCardCode
        FROM dbo.eRollTran WITH(NOLOCK)
		WHERE wTranNo = @pTranNo
	), cteAllIOUTran
    AS (SELECT RowID,
               wTranType,
               wRefNo,
               wAmount,
               wTotSetAmt
        FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		WHERE eit.wTranType IN ('IO','CIO','SO','PO')
        UNION ALL
        SELECT RowID,
               wTranType,
               wRefNo,
               wAmount,
               wTotSetAmt
        FROM arch.vwIOUTran AS vit WITH (NOLOCK)
		WHERE vit.wTranType IN ('IO','CIO','SO','PO')
	), cteAllRollTranDtl
    AS (SELECT adtl.RowID,
               adtl.wAgentCodeIn,
               adtl.wTranNo,
			   STUFF((SELECT ',' + iou.wTranType FROM eRollTranDtlIOU riou
			   INNER JOIN cteAllIOUTran iou 
			   ON riou.wIOURefNo = iou.wRefNo
			   WHERE riou.wReferRID = adtl.RowID 
			   GROUP BY iou.wTranType
			   FOR XML PATH('')),1,1,'') as wTranType,
               STUFF((SELECT ',' + wIOURefNo FROM eRollTranDtlIOU iou WHERE iou.wReferRID = adtl.RowID FOR XML PATH('')),1,1,'') as wIOURefNo,
               adtl.wRolling,
               adtl.wRollDateTime,
               adtl.wRemark,
               adtl.wIsMthInterestRoll,
               adtl.wIsLocalCapital,
               adtl.wSetType,
               adtl.wCurrCode
        FROM arch.vwRollTranDtl adtl WITH (NOLOCK)
		WHERE adtl.wTranNo = @pTranNo
		AND adtl.wSetType = 'KEY'
        UNION ALL
        SELECT dtl.RowID,
               dtl.wAgentCodeIn,
               dtl.wTranNo,
			   STUFF((SELECT ',' + iou.wTranType FROM eRollTranDtlIOU riou
			   INNER JOIN cteAllIOUTran iou 
			   ON riou.wIOURefNo = iou.wRefNo
			   WHERE riou.wReferRID = dtl.RowID 
			   GROUP BY iou.wTranType
			   FOR XML PATH('')),1,1,'') as wTranType,
               STUFF((SELECT ',' + wIOURefNo FROM eRollTranDtlIOU iou WHERE iou.wReferRID = dtl.RowID FOR XML PATH('')),1,1,'') as wIOURefNo,
               dtl.wRolling,
               dtl.wRollDateTime,
               dtl.wRemark,
               dtl.wIsMthInterestRoll,
               dtl.wIsLocalCapital,
               dtl.wSetType,
               dtl.wCurrCode
        FROM dbo.eRollTranDtl dtl WITH (NOLOCK)
		WHERE dtl.wTranNo = @pTranNo
		AND dtl.wSetType = 'KEY'
	)
    SELECT cartd.RowID,
           cartd.wAgentCodeIn,
           (ISNULL(ma.wAgentCode_Display, '') + ISNULL(cart.wCardCode, '')) AS wAgentCardCodeDisplay,
           ma.wCName,
           ISNULL(cartd.wTranType, 'CASH') AS wTranType,
           cartd.wRolling / 10000 AS wRolling,
		   erc.wBatchGuid,
           erc.wRefNo AS wATARefNo,
		   cartd.wIOURefNo,
           cartd.wRollDateTime,
           cartd.wCurrCode,
           cartd.wRemark
    FROM dbo.eRollingCentre erc
        INNER JOIN dbo.eRollingCentreDtl ercd
            ON erc.wBatchGuid = ercd.wBatchGuid
               AND ercd.wType = 'ROLLING'
        LEFT JOIN cteAllRollTran cart
            ON cart.wTranNo = ercd.wRefNo
        LEFT JOIN cteAllRollTranDtl cartd
            ON cartd.wTranNo = ercd.wRefNo
               AND cartd.RowID = ercd.wRefRid
        LEFT JOIN mAgent ma
            ON ma.wAgentCodeIn = cartd.wAgentCodeIn
    WHERE erc.wBatchGuid = @pBatchGuid
          AND cartd.wSetType = 'KEY'
		  AND ercd.wStatus != 'L'
		  AND ercd.wRefNo = @pTranNo
    ORDER BY wRollDateTime DESC;
END;



GO
