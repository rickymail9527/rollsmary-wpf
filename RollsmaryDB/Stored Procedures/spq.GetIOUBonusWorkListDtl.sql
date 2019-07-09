SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUBonusWorkListDtl]
(
	@pRollTranNo VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteAllRollTranDtl AS
    (
	   SELECT RowID, wTranNo, wIOURefNo FROM arch.vwRollTranDtl WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wTranNo, wIOURefNo FROM dbo.eRollTranDtl WITH (NOLOCK)
    )
    SELECT wIOURefNo
    INTO #sChipTranRef
	   FROM cteAllRollTranDtl AS rtd
	   WHERE rtd.wTranNo = @pRollTranNo
		    AND ISNULL(rtd.wIOURefNo, '') != ''
	   GROUP BY rtd.wIOURefNo;
    
    WITH cteAllChipTran AS
    (
	   SELECT
		  RowID, wRefNo, wCashChip, wRemark, wCurDateTime, wIOURefNo, wUpdBy, wCustomerRid, wType, wTranType, wStatus
	   FROM dbo.eChipTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID, wRefNo, wCashChip, wRemark, wCurDateTime, wIOURefNo, wUpdBy, wCustomerRid, wType, wTranType, wStatus
	   FROM arch.vwChipTran AS vct WITH (NOLOCK)
    )
    SELECT
		  ISNULL(mc.wCustCName, '') AS wDepositor, ct.wRefNo, ct.wCashChip, ct.wRemark, u.wCName AS wUserName, ct.wCurDateTime, 'CHIP' AS wDataType
		  INTO #sChipTranLst
	   FROM cteAllChipTran ct
	   INNER JOIN #sChipTranRef AS sctr ON sctr.wIOURefNo = ct.wIOURefNo
	   LEFT JOIN dbo.mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	   LEFT JOIN dbo.mCustomer mc ON ct.wCustomerRid = mc.RowID
	   WHERE ct.wType = 'I'
		    AND ct.wTranType = 'CS'
		    AND ct.wStatus = 'O';

    WITH cteAllRollTran AS
    (
	   SELECT RowID, wTranNo, wShowType FROM arch.vwRollTran WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wTranNo, wShowType FROM dbo.eRollTran WITH (NOLOCK)
    ),   cteAllRollTranDtl AS
    (
	   SELECT RowID, wTranNo, wIOURefNo FROM arch.vwRollTranDtl WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wTranNo, wIOURefNo FROM dbo.eRollTranDtl WITH (NOLOCK)
    ),   cteAllIOUTran AS
    (
	   SELECT
		  RowID, wRefNo, wAmount, wCurDateTime, wTranType, wTotSetAmt, wRemark, wCheckOutDateTime, wAgentCodeIn, wUpdBy, wCustomerRid, wCreditDay
	   FROM dbo.eIOUTran AS eit WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID, wRefNo, wAmount, wCurDateTime, wTranType, wTotSetAmt, wRemark, wCheckOutDateTime, wAgentCodeIn, wUpdBy, wCustomerRid, wCreditDay
	   FROM arch.vwIOUTran AS vit WITH (NOLOCK)
    ),   cteAllRollTranDtlRatio AS
    (
	   SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	   UNION ALL
	   SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK)
    ),   cteRolling AS
    (
	   SELECT
		  wIOURefNo, SUM(rtdr.wRollRatio) AS wRollingWithoutCash
	   FROM cteAllRollTranDtl AS rtd
	   INNER JOIN cteAllRollTranDtlRatio rtdr ON rtd.RowID = rtdr.wReferRID
	   INNER JOIN cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	   WHERE rtd.wTranNo = @pRollTranNo
		    AND rtdr.wRollTypeCode != 'C'
		    AND ISNULL(rtd.wIOURefNo, '') != ''
		    AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')
	   GROUP BY rtd.wIOURefNo
    ),   cRollingLst AS
    (
	   SELECT
		  r.wRollingWithoutCash, iou.wRefNo, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wAmount, iou.wCurDateTime,
		  CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO') THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount,
		  iou.wTranType, iou.wCreditDay, iou.wRemark, u.wCName AS wUserName, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS wBorrowDatetime,
		  DATEDIFF(dd, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), GETDATE()) + 1 AS wDaysPassed, 'IOUR' AS wDataType
	   FROM cteRolling r
	   INNER JOIN cteAllIOUTran AS iou ON r.wIOURefNo = iou.wRefNo
	   LEFT OUTER JOIN cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR')
										AND iouCS.wTranType IN ('SO', 'IO', 'CIO')
										AND iou.wRefNo = iouCS.wRefNo
	   INNER JOIN dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
	   LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID
	   LEFT OUTER JOIN dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	   WHERE RIGHT(iou.wTranType, 1) = 'O'
    )
    SELECT *
    FROM
    (
	   SELECT
		  wRollingWithoutCash, wRefNo, wBorrower, wAmount, wCurDateTime, wPendingAmount, wTranType, wCreditDay, wRemark, wUserName, wBorrowDatetime,
		  wDataType
	   FROM cRollingLst
	   UNION ALL
	   SELECT
		  0 AS wRollingWithoutCash, wRefNo, wDepositor AS wBorrower, wCashChip AS wAmount, wCurDateTime, 0 AS wPendingAmount, '' AS wTranType,
		  0 AS wCreditDay, wRemark, wUserName, NULL AS wBorrowDatetime, wDataType
	   FROM #sChipTranLst
    ) AS b
    ORDER BY b.wCurDateTime DESC;

    DROP TABLE #sChipTranLst; 
    DROP TABLE #sChipTranRef;
END;



GO
