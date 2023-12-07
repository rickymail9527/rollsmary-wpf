SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetLastFinAppTerms] (
	@pTermType		VARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT 
		fat.RowID,
		fatd.RowID AS DtlRid,
        fat.TermsVer,
		fat.TermType,
		ISNULL(lui.Title, '') AS TermTypeDesc,
        fat.CrtTimestamp,
        fat.RecStatus,
        fatd.LangCode,
		fatd.TermsValue,
        fat.IsConfirm,
        fatd.UpdBy,
		mu.wCName AS UpdByName,
        fatd.UpdDT 
	FROM dbo.FinAppTerms fat
	INNER JOIN dbo.FinAppTermsDtl fatd
		ON fatd.FinAppTermsRid = fat.RowID
	INNER JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = fatd.UpdBy
	LEFT JOIN dbo.LookUpItem lui
		ON lui.RecCode = fat.TermType
		AND lui.RecType = 'SUPREME_APP_TERMTYPE'
	WHERE 
	--	fat.RecStatus = 'A'
		(fat.TermType = @pTermType OR ISNULL(@pTermType, '') = '')
	ORDER BY fat.TermsVer DESC
END


GO
