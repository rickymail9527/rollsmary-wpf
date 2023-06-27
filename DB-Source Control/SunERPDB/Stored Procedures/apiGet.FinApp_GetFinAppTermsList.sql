SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetFinAppTermsList]
(
	@pTermType		VARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;

CREATE TABLE #sResult_FinAppTermsList (
    RowID bigint,
	TermsVer int,
	CrtTimestamp datetime2,
	RecStatus char (1),
	TermType varchar (30),
	IsConfirm bit,
	IsConfirmStatus CHAR(1),
	UpdBy bigint,
	UpdDT datetime2,
	UpdByName nvarchar (30),
	TermTypeDesc nvarchar (50),
	StatusDesc nvarchar (30),
	TotalCount int
)

	
	; WITH tResult AS (
	SELECT 
		fat.RowID,
        fat.TermsVer,
        fat.CrtTimestamp,
        fat.RecStatus,
        fat.TermType,
        IsConfirm = CASE WHEN fat.IsConfirm = 'Y' THEN 1 ELSE 0 END,
		IsConfirm AS IsConfirmStatus,
        fat.UpdBy,
        fat.UpdDT,
		UpdByName = mu.wCName,
		TermTypeDesc = ISNULL(lui.Title, ''),
		StatusDesc = CASE WHEN fat.IsConfirm = 'Y' THEN N'現時版本' ELSE N'待確認/修訂中' END
	FROM dbo.FinAppTerms AS fat
	LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = fat.UpdBy
	LEFT JOIN dbo.LookUpItem AS lui ON lui.RecCode = fat.TermType AND lui.RecType = 'SUPREME_APP_TERMTYPE'
	WHERE 
	--	fat.RecStatus = 'A'
		(fat.TermType = @pTermType OR ISNULL(@pTermType, '') = '')
	), tCount AS (
		SELECT TotalCount = COUNT(1) FROM tResult
	)
	INSERT INTO #sResult_FinAppTermsList
	(
	    RowID,
	    TermsVer,
	    CrtTimestamp,
	    RecStatus,
	    TermType,
	    IsConfirm,
		IsConfirmStatus,
	    UpdBy,
	    UpdDT,
	    UpdByName,
	    TermTypeDesc,
	    StatusDesc,
		TotalCount
	)
	SELECT 
		tResult.RowID,
        tResult.TermsVer,
        tResult.CrtTimestamp,
        tResult.RecStatus,
        tResult.TermType,
        tResult.IsConfirm,
		tResult.IsConfirmStatus,
        tResult.UpdBy,
        tResult.UpdDT,
        tResult.UpdByName,
        tResult.TermTypeDesc,
        tResult.StatusDesc
		, TotalCount = tCount.TotalCount
	FROM tResult, tCount

	SELECT * FROM #sResult_FinAppTermsList
	ORDER BY TermType, TermsVer DESC


	DROP TABLE IF EXISTS #sResult_FinAppTermsList

END

GO
