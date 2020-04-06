SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetDLAgentExpCredit] (
	@pUpLvlAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ma.RowID,
		ma.wAgentCodeIn,
		ma.wAgentCode,
		ma.wAgentCode_Old,
		ma.wAgentCode_Display,
		isnull(mae.wExpCreditAmt, 0) AS wExpCreditAmt
	FROM dbo.mAgent ma
	LEFT JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE (ma.wUpLvlAgentCodeIn = @pUpLvlAgentCodeIn)
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'
		AND mae.wExpCreditAmt!=0 
		AND ma.wAgentLevel >= 3
END
GO
