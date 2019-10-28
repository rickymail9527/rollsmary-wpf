SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUBonusStatus]
(
	/*舊版:dbo.spqGetIOUBonusStatus
	 use by MarkerDtlViewModel 借貸管理
	*/
	@pRefNo				VARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON;

	With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wIOURefNo from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wIOURefNo  from dbo.eRollTranDtl WITH (nolock)
	), cteAllIOUTran AS (
		SELECT RowID, wRefNo, wTranType FROM dbo.eIOUTran AS eit WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo, wTranType FROM arch.vwIOUTran AS vit WITH (nolock)
	), cteAllIOUBonus AS (
		SELECT wRollTranNo, wHoldAgentCodeIn, wStatus FROM dbo.eIOUBonus AS eib WITH (nolock)
		UNION ALL
		SELECT wRollTranNo, wHoldAgentCodeIn, wStatus FROM arch.vwIOUBonus AS vib WITH (nolock)
	)
	SELECT
    	a.wAgentCode AS wHoldAgentCode, 
		a.wAgentCodeIn AS wHoldAgentCodeIn, a.wCName AS wHoldAgentCName
    FROM
    	cteAllIOUTran iou
    INNER JOIN
    	cteAllRollTranDtl rtd WITH (NOLOCK) ON iou.wRefNo = rtd.wIOURefNo
    INNER JOIN
    	cteAllIOUBonus iouB ON rtd.wTranNo = ioub.wRollTranNo
    INNER JOIN
    	mAgent a ON iouB.wHoldAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		cteAllRollTran rt WITH (nolock) ON rt.wTranNo = rtd.wTranNo
    WHERE
    	iou.wRefNo = @pRefNo
    AND
    	iou.wTranType IN ('SO','IO','CIO')
    AND
    	iouB.wStatus IN ('H','I','C')
	AND 
		ISNULL(rt.wShowType,'') in ('','BX','E')
    GROUP BY
    	a.wAgentCodeIn, a.wAgentCode, a.wCName, a.wLineGrp, a.wAgentCode_Old
END



GO
