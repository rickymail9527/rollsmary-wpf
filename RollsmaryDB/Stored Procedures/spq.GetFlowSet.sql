SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFlowSet]
(
	@pFlowCd				VARCHAR(40)
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH ctemFunction AS (
		SELECT wFunctionCd
			,wNamespace
			,wDllName
		FROM dbo.mFunction
		GROUP BY wFunctionCd
			,wNamespace
			,wDllName
	)

	SELECT fs.*,f.wNamespace,f.wDllName
	FROM mFlowSet fs
	INNER JOIN ctemFunction f
	ON fs.wFunctionCd = f.wFunctionCd
	WHERE wFlowCd = @pFlowCd
	    
END

GO
