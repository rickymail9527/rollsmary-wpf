SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFunctionSearchPanel] 
	@pFunctionCd VARCHAR(50)	
AS
BEGIN
	SET NOCOUNT ON;

	SELECT RowID
	,wFunctionCd
	,wFieldName
	,wFieldText
	,wSeq
	,wType
	,wDefaultValue
	,wVisDefault
	,wCanHidden
	,wHasCondition
	,wCondition
	,wListOpt
	,CHAR(1) AS wNum10K
	,wStatus 
	FROM dbo.mFunctionSearchPanel mfsp
	WHERE mfsp.wFunctionCd = @pFunctionCd
	AND mfsp.wStatus = 'A'
	ORDER BY mfsp.wSeq

END
GO
