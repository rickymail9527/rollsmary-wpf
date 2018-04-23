CREATE PROCEDURE [spq].[GetChipTran_Base_ByGuid](
	@pRowID BIGINT,
	@pGuid VARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT SUM(ect.wCashChip) AS wSumCashChip, 
	CASE WHEN ect.wTranType = 'CS' THEN MAX(ect.wGrpTotAmt_Cash) ELSE MIN(ect.wGrpTotAmt_Cash) END AS wGrpTotAmt_Cash,
	CASE WHEN ect.wTranType = 'CS' THEN MAX(ect.wLocGrpTotAmt_Cash) ELSE MIN(ect.wLocGrpTotAmt_Cash) END AS wLocGrpTotAmt_Cash
	FROM eChipTran ect
	INNER JOIN eChipTran ectOrg
	ON ectOrg.RowID = @pRowID
	AND ect.wAgentCodeIn = ectOrg.wAgentCodeIn
	AND ect.wTranType = ectOrg.wTranType
	AND ect.wCurrCode = ectOrg.wCurrCode
	WHERE ect.wGuid = @pGuid AND
	      ect.wStoreType IN ('STORE_C','WIN') AND 
		  ect.wIsInternal = 'N' AND   --不需要算內部數的
		  (ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) -- 只計算prtPage = 1
	GROUP BY ect.wTranType
END