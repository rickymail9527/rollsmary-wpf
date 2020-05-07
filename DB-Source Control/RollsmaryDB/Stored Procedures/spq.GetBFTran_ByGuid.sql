SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTran_ByGuid]
	/*
		版面:月結-->積分調整管理-->積分調整詳情,即右邊Lst

		EXEC [spq].[GetBFTran_ByGuid] '20160929115500300_1000_TRP'
	*/
	@pGuid VARCHAR(30)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllBFTran AS (
	   SELECT 
		  wCompNo, wCageCodeIn, wOutAmt, wExpirePeriod, wPeriodCodeIn_Process, wGuid, wActionType, wIsTransfer
	   FROM dbo.eBFTran AS ebt
	   UNION ALL 
	   SELECT 
		  wCompNo, wCageCodeIn, wOutAmt, wExpirePeriod, wPeriodCodeIn_Process, wGuid, wActionType, wIsTransfer
	   FROM arch.vwBFTran AS vbt
	)
	SELECT b.wCompNo, b.wCageCodeIn, b.wOutAmt, c.wCName AS wCompCName, cg.wCName, b.wExpirePeriod,
		   SUBSTRING(b.wPeriodCodeIn_Process, 4, 6) AS wYearMth_Process    
	FROM cteAllBFTran b
	LEFT JOIN mCompany c ON c.wCompNo = b.wCompNo
	LEFT JOIN mCage cg ON cg.wCageCodeIn = b.wCageCodeIn
	WHERE b.wGuid = @pGuid AND
	      b.wActionType = 'ADJ' AND
		  b.wIsTransfer = 'Y'
END
GO
