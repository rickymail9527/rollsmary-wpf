SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanDocument_ByRefNo]
/*
	Description:
	************
	現金借貸 -> 批額資料 -- 合同&附件

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCashLoanDocument_ByRefNo] 'H138373', '' , 1, 20

	*/
    @pRefNo				VARCHAR(15),
	@pStatus				CHAR(1) = '',
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT NOT NULL,
		DocDate				Date, --  日期
		DocDesc				NVARCHAR(100), -- 備註
		DocName				NVARCHAR(100), --附件
		TypeDisplay			NVARCHAR(50), --種類
		Status				NVARCHAR(10) NOT NULL, --狀態
	)

	Select * from @sResult 
	RETURN;
	*/

	DECLARE 
	@sRefNo VARCHAR(15) = @pRefNo,
	@sRefRID BIGINT = 0,
	@sStatus CHAR(1) = @pStatus,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	
	SELECT 
	@sRefRID = eit.RowID
	FROM RollsMary.dbo.eIOUTran AS eit
	WHERE
    eit.wRefNo = @sRefNo
	AND
    eit.wIOUType = 'CH' 
	AND
	RIGHT(eit.wTranType,1)='O'
	
	;WITH tResult AS(
		SELECT 
		ed.RowID,
		ed.wUpdDt AS UpdDT,
		ed.wDesc AS DocDesc,
		ed.wDocName AS DocName,
		i.Title AS TypeDisplay,
		CASE WHEN ed.wStatus = 'A' THEN N'有效' ELSE N'無效' END AS [Status]
		FROM RollsMary_Doc.dbo.eDocument AS ed
		INNER JOIN dbo.LookUpItem i 
			ON i.RecCode = ed.wType
		WHERE
		i.RecType = 'CREDIT_DOC_TYPE' 
		AND 
		ed.wRefTable = 'eIOUTran'
		AND
		ed.wRefRID = @sRefRID
		AND
		ed.wSizeType = 'O'
		AND
		ed.wCategory = 'CASHLOAN'
		AND  
		(@sStatus = '' OR ed.wStatus = @sStatus)
	),
	tCount AS (
			SELECT COUNT(*) AS RecordCount FROM tResult
	)
	SELECT
		tr.RowID,
		CAST(tr.UpdDT AS DATE) AS DocDate,
		tr.DocDesc,
		tr.DocName,
		tr.TypeDisplay,
		tr.[Status],
		tc.RecordCount
	FROM tResult tr,tCount tc
	ORDER BY
    	tr.UpdDT DESC
	OFFSET @sPageSize * (@sPageNum - 1) ROWS

	FETCH NEXT @sPageSize ROWS ONLY

END
GO
