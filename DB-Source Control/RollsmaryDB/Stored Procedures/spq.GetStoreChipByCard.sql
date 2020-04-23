SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	;WITH cteAllChipTran AS (
		SELECT RowID, wAgentCodeIn, wTranType, wNNChip, wCashChip FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wTranType, wNNChip, wCashChip FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT @pStoreChip = SUM((CASE 
								WHEN wTranType = 'CS' THEN 1
								ELSE -1 END)* wNNChip),
			@pStoreCashChip = SUM((CASE 
								WHEN wTranType = 'CS' THEN 1
								ELSE -1 END)* wCashChip)
	FROM cteAllChipTran
	WHERE wAgentCodeIn = @sAgentCodeIn
END
GO
