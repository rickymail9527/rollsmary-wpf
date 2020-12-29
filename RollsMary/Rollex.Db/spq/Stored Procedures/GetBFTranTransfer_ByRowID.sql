CREATE PROCEDURE [spq].[GetBFTranTransfer_ByRowID]
	/*
		版面：月結-->積分調整管理Dtl
		EXEC [spq].[GetBFTranTransfer_ByRowID] 10000000010036
	*/
	@pRowID	Bigint
AS
BEGIN
	SET NOCOUNT ON;
	SELECT bft.RowID, bft.wGuid, bft.wLocation, bft.wLocationGrp, bft.wFrAgentCodeIn, 
		   bft.wToAgentCodeIn, bft.wTotalAmt, SUBSTRING(bft.wPeriodCodeIn, 4, 6) AS wYearMth, 
		   bft.wPeriodCodeIn, bft.wCurrCode,bft.wIsShare,
		   bft.wPointType, bft.wRemark, bft.wCurDateTime, bft.wUpdBy, bft.wUpdDt
	FROM dbo.eBFTranTransfer bft
	WHERE bft.RowID = @pRowID;
END
