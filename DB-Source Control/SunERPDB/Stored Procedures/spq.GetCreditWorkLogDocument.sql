SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditWorkLogDocument]
(
	--EXEC [spq].[GetCreditWorkLogDocument] 1, 'O', 1, 20
	@pRowID					BIGINT,
	@pStatus				CHAR(1) = '',
	@pPageNum INT,
	@pPageSize INT
)
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE 
		@sRowID		BIGINT = @pRowID,
		@sStatus	CHAR(1) = @pStatus,
		@sPageSize	INT = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
		@sPageNum	INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	

	--DECLARE @rtn TABLE (	
	--	RowID				BIGINT NOT NULL,
	--	CompNo				INT NOT NULL,
	--	CageCodeIn			VARCHAR(14) NOT NULL,
	--	RefRID				BIGINT NOT NULL,
	--	FileDataStreamID	UNIQUEIDENTIFIER NOT NULL,
	--	-- FileData			VARBINARY(MAX), -- removed on 14/10/2019
	--	DocName			NVARCHAR(100), --附件
	--	DocExt				VARCHAR(5),
	--	Type				VARCHAR(20), --種類
	--	Category			VARCHAR(20),
	--	Des				NVARCHAR(100), -- 備註
	--	Status				NVARCHAR(10) NOT NULL, --狀態
	--	UpdBy				BIGINT,
	--	UpdDt				DATE, --日期
	--	SysRemark       nvarchar(200),
	--	AgentCodeIn		VARCHAR(14),
	--	AgentCode_Display	NVARCHAR(30),
	--	UpdByCName			NVARCHAR(30),
	--	Guid				VARCHAR(30),
	--	SizeType			char(1),
	--	RecordCount		INT
	--)
	--SELECT * FROM @rtn r RETURN

    
	;WITH tResult 
	AS
	(
    	SELECT 
    		doc.RowID,
			doc.wCompNo,
			doc.wCageCodeIn,
			doc.wRefTable,
			doc.wRefRID,
			doc.wFileDataStreamID,
			doc.wDocName,
			doc.wDocExt,
			doc.wType,
			doc.wCategory,
			doc.wDesc,
			doc.wStatus,
			doc.wUpdBy,
			doc.wUpdDt,
			doc.wSysRemark, 
			ISNULL(a.wAgentCodeIn, '') AS wAgentCodeIn,
			ISNULL(a.wAgentCode_Display, '') AS wAgentCode_Display,
			wUpdByCName = s.wCName,
			doc.wGuid,
			doc.wSizeType
		FROM RollsMary_Doc.dbo.eDocument doc
		LEFT JOIN dbo.CreditWorkLog cwl
			ON cwl.RowID = doc.wRefRID
		LEFT JOIN RollsMary.dbo.mUsr s 
			ON doc.wUpdBy = s.RowID
		LEFT JOIN RollsMary.dbo.mAgent a 
			ON cwl.AgentCodeIn = a.wAgentCodeIn
		WHERE			
			doc.wRefRID = @sRowID
			AND doc.wRefTable = 'CreditWorkLog'
			AND doc.wCategory = 'CREDITCONTROL'
			AND doc.wStatus != 'D'
			AND (@sStatus = '' OR doc.wStatus = @sStatus)
			AND (doc.wSizeType = 'O' OR doc.wGuid is null OR doc.wGuid = '' )
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT 
		t.RowID,
			t.wCompNo AS CompNo,
			t.wCageCodeIn AS CageCodeIn ,
			t.wRefTable AS RefTable,
			t.wRefRID AS RefRID,
			t.wFileDataStreamID AS FileDataStreamID,
			ISNULL(t.wDocName, '') AS DocName,
			ISNULL(t.wDocExt, '') AS DocExt,
			t.wType AS Type ,
			t.wCategory AS Category,
			t.wDesc AS Des,
			CASE WHEN t.wStatus = 'A' THEN N'有效' ELSE N'無效' END AS Status,
			t.wUpdBy AS UpdBy,
			CAST(t.wUpdDt AS DATE) AS UpdDt ,
			t.wSysRemark AS SysRemark,
			ISNULL(t.wUpdByCName, '') AS UpdByCName,
			ISNULL(t.wGuid, '') AS [Guid],
			t.wAgentCodeIn AS AgentCodeIn,
			t.wAgentCode_Display AS AgentCode_Display,
			t.wSizeType AS SizeType,
			c.wRecordCount AS RecordCount
	FROM tResult t,tCount c
	ORDER BY
    	wUpdDt DESC
	OFFSET @sPageSize * (@sPageNum - 1) ROWS

	FETCH NEXT @sPageSize ROWS ONLY
	

END


GO
