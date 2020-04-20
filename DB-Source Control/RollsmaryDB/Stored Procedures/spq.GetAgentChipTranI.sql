SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentChipTranI]
(
	@pCurrCode		VARCHAR(3),
	@pAgentCodeIn	VARCHAR(14)
)
	AS
	BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE (
		wRefNo				VARCHAR(15),
		wCurrCode			VARCHAR(3),
		wCashChip			NUMERIC(18,4)
	)
	--*/

	SELECT 
		ect.wRefNo,
		ect.wCurrCode,
		ect.wCashChip
	FROM dbo.eChipTran ect
	WHERE ect.wType = 'I'
	AND ect.wStatus = 'O'
	AND ect.wCurrCode = @pCurrCode
	AND ect.wAgentCodeIn = @pAgentCodeIn
	ORDER BY ect.wCurDateTime DESC

END
GO
