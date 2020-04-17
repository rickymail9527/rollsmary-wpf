SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetIOUBonusStatus]
(
	@pRefNo				VARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON
	SELECT
    	a.wAgentCode AS wHoldAgentCode, a.wAgentCodeIn AS wHoldAgentCodeIn, a.wCName AS wHoldAgentCName
    FROM
    	eIOUTran iou
	INNER JOIN 
		dbo.eRollTranDtlIOU ertdi ON ertdi.wIOURefNo=iou.wRefNo
	INNER JOIN
    	eROllTranDtl rtd WITH (NOLOCK) ON ertdi.wReferRID = rtd.RowID
    INNER JOIN
    	eIOUBonus iouB ON rtd.wTranNo = ioub.wRollTranNo
    INNER JOIN
    	mAgent a ON iouB.wHoldAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		eRollTran rt ON rt.wTranNo = rtd.wTranNo
    WHERE
    (	iou.wRefNo = @pRefNo OR @pRefNo='')
    AND
    	iou.wTranType IN ('SO','IO','CIO','PO')
    AND
    	iouB.wStatus IN ('H','I','C')
	AND 
		ISNULL(rt.wShowType,'') in ('','BX','E')
    GROUP BY
    	a.wAgentCodeIn, a.wAgentCode, a.wCName
END








GO
