CREATE PROCEDURE [spq].[GetBFTran_ByGuid]
	/*
		版面:月結-->積分調整管理-->積分調整詳情,即右邊Lst

		EXEC [spq].[GetBFTran_ByGuid] '20160929115500300_1000_TRP'
	*/
	@pGuid VARCHAR(30)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT b.wCompNo, b.wOutAmt, c.wCName AS wCompCName, b.wExpirePeriod,
		   SUBSTRING(b.wPeriodCodeIn_Process, 4, 6) AS wYearMth_Process    
	FROM eBFTran b
	LEFT JOIN mCompany c ON c.wCompNo = b.wCompNo
	WHERE b.wGuid = @pGuid AND
	      b.wActionType = 'ADJ' AND
		  b.wIsTransfer = 'Y'
END
