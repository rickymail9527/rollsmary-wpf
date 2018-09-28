SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTranTransfer_ByRowID]
	/*
		版面：月結-->積分調整管理Dtl
		EXEC [spq].[GetBFTranTransfer_ByRowID] 10000000010036
	*/
	@pRowID	Bigint
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllBFTranTransfer AS (
	   SELECT RowID, wGuid, wLocation, wLocationGrp, wFrAgentCodeIn, wToAgentCodeIn, wTotalAmt, wPeriodCodeIn, wCurrCode, wIsShare,
	   wPointType, wRemark, wCurDateTime, wUpdBy, wUpdDt 
	   FROM dbo.eBFTranTransfer AS ebtt WITH (nolock)
	--    UNION ALL
	--    SELECT RowID, wGuid, wLocation, wLocationGrp, wFrAgentCodeIn, wToAgentCodeIn, wTotalAmt, wPeriodCodeIn, wCurrCode, wIsShare,
	--    wPointType, wRemark, wCurDateTime, wUpdBy, wUpdDt  
	--    FROM arch.vwBFTranTransfer AS vbtt WITH (nolock)
	)
	SELECT bft.RowID, bft.wGuid, bft.wLocation, bft.wLocationGrp, bft.wFrAgentCodeIn, 
		   bft.wToAgentCodeIn, bft.wTotalAmt, SUBSTRING(bft.wPeriodCodeIn, 4, 6) AS wYearMth, 
		   bft.wPeriodCodeIn, bft.wCurrCode,bft.wIsShare,
		   bft.wPointType, bft.wRemark, bft.wCurDateTime, bft.wUpdBy, bft.wUpdDt
	FROM cteAllBFTranTransfer bft
	WHERE bft.RowID = @pRowID;
END
GO
