CREATE PROCEDURE [spq].[GetStoreChipByCard]
	@pCardNo			VARCHAR(50),
	@pStoreChip			DECIMAL(18,4) OUTPUT,
	@pStoreCashChip		DECIMAL(18,4) OUTPUT
AS
BEGIN	
	SET NOCOUNT ON;
	DECLARE @sAgentCodeIn	VARCHAR(14)

	SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn
	FROM [dbo].[mAgentCard] 
	WHERE wCardNo = @pCardNo AND
		  wStatus = 'A'
	SELECT @pStoreChip = SUM((CASE 
								WHEN wTranType = 'CS' THEN 1
								ELSE -1 END)* wNNChip),
			@pStoreCashChip = SUM((CASE 
								WHEN wTranType = 'CS' THEN 1
								ELSE -1 END)* wCashChip)
	FROM [dbo].[eChipTran]
	WHERE wAgentCodeIn = @sAgentCodeIn
END
