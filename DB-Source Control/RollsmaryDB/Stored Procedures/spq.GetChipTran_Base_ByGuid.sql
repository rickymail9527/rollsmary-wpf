SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetChipTran_Base_ByGuid](
	@pRowID BIGINT,
	@pGuid VARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllChipTran AS (
		SELECT RowID, wCashChip, wTranType, wGrpTotAmt_Cash, wLocGrpTotAmt_Cash, wAgentCodeIn, wCurrCode, wGuid, wIsInternal, wPrtPage, wStoreType , ect.wType
		FROM dbo.eChipTran AS ect WITH (nolock) WHERE ect.wGuid = @pGuid
		UNION ALL
		SELECT RowID, wCashChip, wTranType, wGrpTotAmt_Cash, wLocGrpTotAmt_Cash, wAgentCodeIn, wCurrCode, wGuid, wIsInternal, wPrtPage, wStoreType , vct.wType
		FROM arch.vwChipTran AS vct WITH (nolock) WHERE vct.wGuid = @pGuid
	)
	SELECT SUM(ect.wCashChip) AS wSumCashChip, 
	CASE WHEN ect.wTranType = 'CS' THEN MAX(ect.wGrpTotAmt_Cash) ELSE MIN(ect.wGrpTotAmt_Cash) END AS wGrpTotAmt_Cash,
	CASE WHEN ect.wTranType = 'CS' THEN MAX(ect.wLocGrpTotAmt_Cash) ELSE MIN(ect.wLocGrpTotAmt_Cash) END AS wLocGrpTotAmt_Cash
	FROM cteAllChipTran ect
	INNER JOIN cteAllChipTran ectOrg
	ON ectOrg.RowID = @pRowID
	AND ect.wGuid = ectOrg.wGuid
	AND ect.wAgentCodeIn = ectOrg.wAgentCodeIn
	AND ect.wTranType = ectOrg.wTranType
	AND ect.wCurrCode = ectOrg.wCurrCode
	WHERE --ect.wStoreType IN ('STORE_C','WIN') AND 
		  ect.wIsInternal = 'N' AND   --不需要算內部數的
		  (ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) -- 只計算prtPage = 1
		  AND ect.wType = 'B'
	GROUP BY ect.wTranType
END
GO
