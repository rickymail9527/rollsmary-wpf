SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [util].[CheckRollsMaryVersion] 
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sVersion VARCHAR(50), @sUpdDt DATETIME2

	SELECT TOP 1 @sVersion = wVersion, @sUpdDt = mv.wUpdDt FROM Rollsmary.dbo.mVersion mv WHERE mv.wType = 'ROLLSMARY' ORDER BY mv.wUpdDt desc

	SELECT @sVersion AS wCurrent_Version, @sUpdDt AS wUpdDt

	SELECT euel.wComputerName 
	INTO #sCheckList
	FROM RollsMary_Sync.dbo.eUserEnquiryLog euel WITH (NOLOCK) WHERE euel.wAction ='login' 
	AND euel.wActionDesc NOT IN (@sVersion,'')
	AND euel.wDateTime > @sUpdDt
	GROUP BY euel.wComputerName 

	;WITH cteNotUpdateList AS (
	SELECT euel.wComputerName, RN = ROW_NUMBER() OVER (PARTITION BY euel.wComputerName ORDER BY euel.RowID desc), euel.wDateTime  , euel.wActionDesc
	FROM RollsMary_Sync.dbo.eUserEnquiryLog euel WITH (NOLOCK) 
	INNER JOIN #sCheckList cl
	ON euel.wComputerName = cl.wComputerName
	WHERE euel.wAction ='login' 
	AND euel.wActionDesc != ''
	AND euel.wDateTime > @sUpdDt
	)

	SELECT ul.wComputerName, ul.wDateTime AS wLstLogin, ul.wActionDesc AS wVersion FROM cteNotUpdateList ul WHERE ul.RN = 1 AND ul.wActionDesc != @sVersion

	IF object_id('tempdb..#sCheckList') IS NOT NULL
	DROP TABLE #sCheckList
END



GO
GRANT EXECUTE ON  [util].[CheckRollsMaryVersion] TO [ITUserSU]
GO
