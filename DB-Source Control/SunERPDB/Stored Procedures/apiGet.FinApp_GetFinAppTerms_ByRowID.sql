SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetFinAppTerms_ByRowID]
(
	@pRowID		BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

CREATE TABLE #sResult_FinAppTermsRid (
    RowID bigint,
	TermsVer int,
	CrtTimestamp datetime2,
	RecStatus char (1),
	TermType varchar (30),
	IsConfirm bit,
	UpdBy bigint,
	UpdDT datetime2,
	UpdByName nvarchar (30),
	TermTypeDesc nvarchar (50),
	StatusDesc nvarchar (30),

	DtlRid bigint,
	DtlLangCode varchar (10),
	DtlTermsValue nvarchar (max),
	DtlUpdBy bigint,
	DtlUpdDT datetime2,
	DtlUpdByName nvarchar (30),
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
        fat.UpdBy,
        fat.UpdDT,
		UpdByName = mu.wCName,
		TermTypeDesc = ISNULL(lui.Title, ''),
		StatusDesc = CASE WHEN fat.IsConfirm = 'Y' THEN N'現時版本' ELSE N'待確認/修訂中' END,
		DtlRid = fatd.RowID,
        DtlLangCode = fatd.LangCode,
        DtlTermsValue = fatd.TermsValue,
        DtlUpdBy = fatd.UpdBy,
        DtlUpdDT = fatd.UpdDT,
		DtlUpdByName = muDtl.wCName
	FROM dbo.FinAppTerms AS fat
	LEFT JOIN dbo.FinAppTermsDtl AS fatd ON fatd.FinAppTermsRid = fat.RowID
	LEFT JOIN dbo.LookUpItem AS lui ON lui.RecCode = fat.TermType AND lui.RecType = 'SUPREME_APP_TERMTYPE'
	LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = fat.UpdBy
	LEFT JOIN RollsMary.dbo.mUsr AS muDtl ON muDtl.RowID = fatd.UpdBy
	WHERE 
	--	fat.RecStatus = 'A'
		(fat.RowID = @pRowID OR ISNULL(@pRowID, '') = '')
	), tCount AS (
		SELECT TotalCount = COUNT(1) FROM tResult
	)
	INSERT INTO #sResult_FinAppTermsRid
	(
	    RowID,
	    TermsVer,
	    CrtTimestamp,
	    RecStatus,
	    TermType,
	    IsConfirm,
	    UpdBy,
	    UpdDT,
	    UpdByName,
	    TermTypeDesc,
	    StatusDesc,
	    DtlRid,
	    DtlLangCode,
	    DtlTermsValue,
	    DtlUpdBy,
	    DtlUpdDT,
	    DtlUpdByName,
	    TotalCount
	)
	SELECT 
		tResult.RowID,
        tResult.TermsVer,
        tResult.CrtTimestamp,
        tResult.RecStatus,
        tResult.TermType,
        tResult.IsConfirm,
        tResult.UpdBy,
        tResult.UpdDT,
        tResult.UpdByName,
        tResult.TermTypeDesc,
        tResult.StatusDesc,
        tResult.DtlRid,
        tResult.DtlLangCode,
        tResult.DtlTermsValue,
        tResult.DtlUpdBy,
        tResult.DtlUpdDT,
        tResult.DtlUpdByName,
		TotalCount = tCount.TotalCount
	FROM tResult, tCount

	SELECT * FROM #sResult_FinAppTermsRid
	ORDER BY TermType, TermsVer DESC

	DROP TABLE IF EXISTS #sResult_FinAppTermsRid

END

GO
