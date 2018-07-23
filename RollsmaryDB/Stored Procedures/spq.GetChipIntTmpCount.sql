SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipIntTmpCount]
	@pYear 					VARCHAR(4), 
	@pMonth 				VARCHAR(2), 
	@pLineGrp 				NVARCHAR(10), 
	@pLocationGrp 			VARCHAR(15),
	@pCount 				INT OUTPUT
AS
BEGIN
	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))

	;WITH cteAllChipIntTmp AS (
		SELECT RowID, wYear, wMonth, wInterest, wIsDividend, wUserLineGrp, wLocationGrp FROM dbo.eChipIntTmp AS ecit WITH (nolock)
		UNION ALL
		SELECT RowID, wYear, wMonth, wInterest, wIsDividend, wUserLineGrp, wLocationGrp FROM arch.vwChipIntTmp AS vcit WITH (nolock) WHERE @sUseArch = 'Y'
	)
	SELECT @pCount = COUNT(*) FROM cteAllChipIntTmp 
	WHERE wYear = @pYear AND wMonth = @pMonth AND wInterest > 0 AND wIsDividend = 'Y' 
		AND wUserLineGrp = @pLineGrp AND (@pLineGrp = '' OR wLocationGrp = @pLocationGrp)
END
GO
