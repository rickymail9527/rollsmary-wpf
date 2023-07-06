SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetTermTypeInfoList]

AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #sResult_TermTypeInfoList (
		TermType varchar (30),
		TermTypeDesc nvarchar (50),
		RecCount int,
		HasActiveRec bit
	)

	INSERT INTO #sResult_TermTypeInfoList
	(
		TermType,
		TermTypeDesc,
		RecCount,
		HasActiveRec
	)
	SELECT 
		TermType = lui.RecCode,
		lui.Title,
		RecCount = COUNT(fat.RowID),
		HasActiveRec = CASE WHEN COUNT(fat.RowID) > 0 THEN 1 ELSE 0 END	
	FROM SUNERP.dbo.LookUpItem AS lui 
	LEFT JOIN SUNERP.dbo.FinAppTerms AS fat ON fat.TermType = lui.RecCode AND fat.RecStatus = 'A'
	WHERE lui.RecType = 'SUPREME_APP_TERMTYPE' AND lui.RecStatus = 'A'
	GROUP BY lui.RecCode, lui.Title

	SELECT * FROM #sResult_TermTypeInfoList
	ORDER BY TermTypeDesc


	DROP TABLE IF EXISTS #sResult_TermTypeInfoList
END

GO
