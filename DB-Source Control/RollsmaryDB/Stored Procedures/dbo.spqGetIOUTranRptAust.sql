SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetIOUTranRptAust]
/*
	EXEC dbo.spqGetIOUTranRptAust 3100020049
	EXEC dbo.spqGetIOUTranRptAust 3100020052
*/
(
	@pRowID bigint
)
AS
BEGIN

DECLARE @sRefNo VARCHAR(15),
		@sCurDateTime DATETIME2(7),
		@sTotSetAmt DECIMAL(22,4),
		@sAmount DECIMAL(22,4)


SELECT @sRefNo = wRefNo FROM eIOUTran WHERE RowID = @pRowID
SELECT @sCurDateTime = wCurDateTime FROM eIOUTran WHERE RowID = @pRowID
SELECT @sTotSetAmt = ISNULL(SUM(wAmount), 0) FROM eIOUTran WHERE wRefNo = @sRefNo AND wCurDateTime <= @sCurDateTime AND wTranType NOT IN ('IO','SO','CIO','PO')
SELECT @sAmount = ISNULL(MIN(wAmount), 0) FROM eIOUTran WHERE wRefNo = @sRefNo AND wTranType IN ('IO','SO','CIO','PO')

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
			  IOU.wCurDateTime as wCurDateTime
			  
FROM          eIOUTran as IOU INNER JOIN
              mCustomer as C ON IOU.wCustomerRid = C.RowID  INNER JOIN
              mAgent as A ON IOU.wAgentCodeIn = A.wAgentCodeIn
WHERE         (IOU.RowID = @pRowID)


END



GO
