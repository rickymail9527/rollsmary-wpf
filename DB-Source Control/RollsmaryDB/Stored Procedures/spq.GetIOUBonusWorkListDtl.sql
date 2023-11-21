SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUBonusWorkListDtl]
(
	@pRollTranNo VARCHAR(14)
)
AS

--DECLARE
--	@pRollTranNo VARCHAR(14) = '52000000026574'
	
BEGIN
    SET NOCOUNT ON;

	--DECLARE @sResult TABLE
	--(
	--	[wRollingWithoutCash] DECIMAL(18, 4),
	--	[wRefNo] VARCHAR(15),
	--	[wBorrower] NVARCHAR(30),
	--	[wAmount] DECIMAL(18, 4),
	--	[wCurDateTime] DATETIME2(7),
	--	[wPendingAmount] DECIMAL(19, 4),
	--	[wTranType] VARCHAR(5),
	--	[wCreditDay] INT,
	--	[wRemark] NVARCHAR(1500),
	--	[wUserName] NVARCHAR(30),
	--	[wBorrowDatetime] DATETIME2(7),
	--	[wDataType] VARCHAR(4),
	--	[wDaysPassed] INT
	--);

	--SELECT * FROM @sResult
	--RETURN

	DECLARE @sChipTranRef TABLE (
		wIOURefNo VARCHAR(50)
	)

	------------------------------------------------------------------------------------------------------

    ;WITH cteAllRollTranDtl AS
    (
	   SELECT RowID, wTranNo, wIOURefNo FROM arch.vwRollTranDtl WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wTranNo, wIOURefNo FROM dbo.eRollTranDtl WITH (NOLOCK)
    )

	INSERT INTO @sChipTranRef
    SELECT wIOURefNo
	   FROM cteAllRollTranDtl AS rtd
	   WHERE rtd.wTranNo = @pRollTranNo
		    AND ISNULL(rtd.wIOURefNo, '') != ''
	   GROUP BY rtd.wIOURefNo;

	------------------------------------------------------------------------------------------------------
	-- 一條龍

	INSERT INTO @sChipTranRef
	SELECT rcd.wRefNo
	FROM dbo.eRollingCentreDtl rc 
	INNER JOIN dbo.eRollingCentreDtl rcd
	ON rc.wBatchGuid = rcd.wBatchGuid
	AND rcd.wType = 'EIOU'
	WHERE rc.wRefNo = @pRollTranNo 
	AND rc.wType = 'ROLLING'
	GROUP BY rcd.wRefNo

	------------------------------------------------------------------------------------------------------
	    

    ;WITH cteAllChipTran AS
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
	   INNER JOIN @sChipTranRef AS sctr ON sctr.wIOURefNo = ct.wIOURefNo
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
    ),   cRollingLst AS
    (
	   SELECT
		  0.00 AS wRollingWithoutCash, iou.wRefNo, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wAmount, iou.wCurDateTime,
		  CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO') THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount,
		  iou.wTranType, iou.wCreditDay, iou.wRemark, u.wCName AS wUserName, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS wBorrowDatetime,
		  DATEDIFF(dd, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), GETDATE()) + 1 AS wDaysPassed, 'IOUR' AS wDataType
	   FROM @sChipTranRef r
	   INNER JOIN cteAllIOUTran AS iou ON r.wIOURefNo = iou.wRefNo
	   LEFT OUTER JOIN cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR')
										AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO')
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
		  wRollingWithoutCash, wRefNo, wBorrower, wAmount, wCurDateTime, wPendingAmount, wTranType, wCreditDay, ISNULL(wRemark,'') AS wRemark, wUserName, wBorrowDatetime,
		  wDataType, wDaysPassed
	   FROM cRollingLst
	   UNION ALL
	   SELECT
		  0 AS wRollingWithoutCash, wRefNo, wDepositor AS wBorrower, wCashChip AS wAmount, wCurDateTime, 0 AS wPendingAmount, '' AS wTranType,
		  0 AS wCreditDay, wRemark, wUserName, NULL AS wBorrowDatetime, wDataType, 0 AS wDaysPassed
	   FROM #sChipTranLst
    ) AS b
    ORDER BY b.wCurDateTime DESC;

    DROP TABLE #sChipTranLst; 
END;






GO
