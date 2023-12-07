SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFlowSet]
(
/*
版面:取得FlowSet

exec  [spq].[GetFlowSet] 'SCMv3_APlay'
*/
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
	FROM mFlowSet fs WITH(NOLOCK)
	INNER JOIN ctemFunction f
	ON fs.wFunctionCd = f.wFunctionCd
	WHERE wFlowCd = @pFlowCd
	    
END

GO
