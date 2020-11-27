SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftApprovalImportTranLst]
(
	@pFromDate			DATETIME2	= NULL,			-- 普通Filter Json
	@pToDate			DATETIME2	= NULL,
	@pUsrRid			BIGINT		= NULL
)
AS
BEGIN 
	SET NOCOUNT ON;

	SELECT
		  gait.RowID
		, gait.UploadRecordCnt
		, gait.CrtTimestamp
		, gait.CrtBy
		, CrtByCName = ISNULL(crtu.wCName, '')
		, DocumentRID = ISNULL(excelFile.RowID, 0)
		
	FROM dbo.GiftApprovalImportTran gait
	LEFT JOIN RollsMary.dbo.mUsr crtu
	ON crtu.RowID = gait.CrtBy
	LEFT JOIN SUNERP_Doc.dbo.Document excelFile
	ON excelFile.RefTable = 'GiftApprovalImportTran'
	AND excelFile.DocType = 'EXCEL'
	AND excelFile.RefRID = gait.RowID
	AND excelFile.RecStatus = 'A'
	WHERE 
	(
		(@pFromDate IS NULL OR gait.CrtTimestamp >= @pFromDate)
	AND (@pToDate IS NULL OR gait.CrtTimestamp < @pToDate)
	AND	(@pUsrRid IS NULL OR gait.CrtBy = @pUsrRid)
	)
	AND gait.RecStatus = 'A'


END
GO
