SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_Base_RptAust]
(
	@pRowID bigint,
	@pIsEnablePrintContractNo VARCHAR(1)
)
AS
BEGIN

DECLARE @sRefNo NVARCHAR(15),
		@sCurDateTime DATETIME2(7),
		@sTotSetAmt DECIMAL(22,4),
		@sAmount DECIMAL(22,4);

WITH cteAllIOUTran AS
(
    SELECT RowID, wRefNo, wCurDateTime FROM dbo.eIOUTran AS eit WITH (NOLOCK)
    UNION ALL
    SELECT RowID, wRefNo, wCurDateTime FROM arch.vwIOUTran AS vit WITH (NOLOCK)
)
SELECT @sRefNo = wRefNo, @sCurDateTime = wCurDateTime FROM cteAllIOUTran WHERE RowID = @pRowID;
--SELECT @sCurDateTime = wCurDateTime FROM eIOUTran WHERE RowID = @pRowID
WITH cteAllIOUTran AS
(
    SELECT RowID, wAmount, wRefNo, wCurDateTime, wTranType FROM dbo.eIOUTran AS eit WITH (NOLOCK)
    UNION ALL
    SELECT RowID, wAmount, wRefNo, wCurDateTime, wTranType FROM arch.vwIOUTran AS vit WITH (NOLOCK)
)
SELECT @sTotSetAmt = ISNULL(SUM(wAmount), 0)
FROM cteAllIOUTran
WHERE wRefNo = @sRefNo
	 AND wCurDateTime <= @sCurDateTime
	 AND wTranType NOT IN ('IO', 'SO', 'CIO','PO');

WITH cteAllIOUTran AS
(
    SELECT RowID, wAmount, wRefNo, wTranType FROM dbo.eIOUTran AS eit
    UNION ALL
    SELECT RowID, wAmount, wRefNo, wTranType FROM arch.vwIOUTran AS vit
)
SELECT @sAmount = ISNULL(MIN(wAmount), 0) FROM cteAllIOUTran WHERE wRefNo = @sRefNo AND wTranType IN ('IO', 'SO', 'CIO','PO');

WITH cteAllIOUTran AS
(
    SELECT RowID, wRefNo, wAmount, wCurDateTime, wIOUType, wTranType, wIOUContractNo, wCashIOUContractNo, wPenaltyRtnAmountHKD,
	wReturnType, wRemark, wCustomerRid, wAgentCodeIn 
	FROM dbo.eIOUTran AS eit WITH (NOLOCK)
    UNION ALL
    SELECT RowID, wRefNo, wAmount, wCurDateTime, wIOUType, wTranType, wIOUContractNo, wCashIOUContractNo, wPenaltyRtnAmountHKD,
	wReturnType, wRemark, wCustomerRid, wAgentCodeIn  
	FROM arch.vwIOUTran AS vit WITH (NOLOCK)
)
SELECT        IOU.RowID,
			  IOU.wRefNo,
			  C.wCustCName,
			  C.wIDNo AS wCustIDNo,
			  A.wAgentCode, 
              A.wCName AS wAgentCName,
			  A.wAddress AS wAgentAddress,
			  CAST('' AS NVARCHAR(4)) AS wAgentZip,
			  A.wTel AS wAgentTel,
			  @sTotSetAmt AS wTotSetAmt,
			  @sAmount - @sTotSetAmt AS wOutstanding,
			  IOU.wAmount,
			  IOU.wCurDateTime as wCurDateTime,
			  IOU.wIOUType,
			  IOU.wTranType,
			  IOU.wIOUContractNo,
			  IOU.wCashIOUContractNo,
			  @pIsEnablePrintContractNo AS wIsEnablePrintContractNo,
			  IOU.wPenaltyRtnAmountHKD,
			  IOU.wReturnType,
			  IOU.wRemark,
			  IOU.wAmount AS wOriginalAmount
INTO		#temp			  
FROM          cteAllIOUTran as IOU INNER JOIN
              mCustomer as C ON IOU.wCustomerRid = C.RowID  INNER JOIN
              mAgent as A ON IOU.wAgentCodeIn = A.wAgentCodeIn
WHERE         (IOU.RowID = @pRowID)

IF (SELECT COUNT(*) FROM #temp WHERE wTranType IN ('CIR','IR','SR','PR')) > 0
BEGIN
	DECLARE @pRefNo	 VARCHAR(15),
				@pBorrower	NVARCHAR(30),
				@pCustIDNo VARCHAR(30),
				@pResult DECIMAL(18,2)

	SELECT TOP 1 @pRefNo = wRefNo FROM #temp

	EXEC [spq].[GetVwIOUTran_ByRowIDOutStanding] @pRowID,@pRefNo,@pBorrower OUTPUT,@pCustIDNo OUTPUT,@pResult OUTPUT

	UPDATE #temp SET wOutstanding = @pResult, wAmount = @pResult,wCustCName = @pBorrower,wCustIDNo = @pCustIDNo
END

SELECT * FROM #temp
END


GO
