CREATE PROCEDURE [spq].[GetIOUBonusStatus]
(
	/*舊版:dbo.spqGetIOUBonusStatus
	 use by MarkerDtlViewModel 借貸管理
	*/
	@pRefNo				VARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON
	SELECT
    	a.wAgentCode AS wHoldAgentCode, 
		a.wAgentCodeIn AS wHoldAgentCodeIn, a.wCName AS wHoldAgentCName
    FROM
    	eIOUTran iou
    INNER JOIN
    	eROllTranDtl rtd WITH (NOLOCK) ON iou.wRefNo = rtd.wIOURefNo
    INNER JOIN
    	eIOUBonus iouB ON rtd.wTranNo = ioub.wRollTranNo
    INNER JOIN
    	mAgent a ON iouB.wHoldAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		eRollTran rt ON rt.wTranNo = rtd.wTranNo
    WHERE
    	iou.wRefNo = @pRefNo
    AND
    	iou.wTranType IN ('SO','IO','CIO')
    AND
    	iouB.wStatus IN ('H','I','C')
	AND 
		ISNULL(rt.wShowType,'') in ('','BX')
    GROUP BY
    	a.wAgentCodeIn, a.wAgentCode, a.wCName, a.wLineGrp, a.wAgentCode_Old
END