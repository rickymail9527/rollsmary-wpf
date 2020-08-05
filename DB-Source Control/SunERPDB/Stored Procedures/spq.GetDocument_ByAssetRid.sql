SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocument_ByAssetRid]
/*
	Description:
	************
	集團資產 -> 附件List

	Remarks: 
	********
	TypeDisplay --種類 logic 後補
	
	Example Execution:
	******************
	exec [spq].[GetDocument_ByAssetRid] 10000000010000, ''

	*/
    @pAssetRid BIGINT,
	@pStatus				CHAR(1) = ''
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT NOT NULL,
		UpdDT				DATETIME2(7), -- 
		DocName				NVARCHAR(100), --附件
		DocExt				VARCHAR(5),
		TypeDisplay			NVARCHAR(50), --種類
		Status				NVARCHAR(10) NOT NULL, --狀態
	)

	Select * from @sResult 
	RETURN;
	*/

	DECLARE 
	@sAssetRid BIGINT = @pAssetRid,
	@sStatus CHAR(1) = @pStatus
	

	SELECT 
	ed.RowID,
	ed.wUpdDt AS UpdDT,
	ed.wDocName AS DocName,
	ed.wDocExt AS DocExt,
	i.Title AS TypeDisplay,
	CASE WHEN ed.wStatus = 'A' THEN N'有效' ELSE N'無效' END AS Status
	FROM RollsMary_Doc.dbo.eDocument AS ed
	INNER JOIN dbo.LookUpItem i 
		ON i.RecCode = ed.wType
	WHERE
	i.RecType = 'ASSET_DOC_TYPE' 
	AND 
	ed.wRefTable = 'AssetProjectTran'
	AND
    ed.wRefRID = @sAssetRid
	AND
    ed.wSizeType = 'O'
	AND
    ed.wCategory = 'ASSETPROJECT'
	AND
    ed.wStatus <> 'D'
	AND  
	(@sStatus = '' OR ed.wStatus = @sStatus)

END
GO
